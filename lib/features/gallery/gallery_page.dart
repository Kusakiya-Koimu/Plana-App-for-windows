import 'dart:math' as math;

import 'albums/album_state.dart';
import 'albums/album_ui.dart';

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/store/app_stores.dart';
import '../../core/platform/desktop.dart';
import '../import/desktop_image_drop.dart';
import '../../core/theme/app_theme.dart';
import '../generate/generation_controller.dart';
import '../generate/generate_state.dart';
import '../generate/widgets/common.dart' show hintSnack;
import '../inpaint/inpaint_overlay.dart';
import 'gallery_state.dart';
import 'desktop_image_save.dart' show desktopAutoSaveProvider;
import '../desktop/desktop_library_state.dart';
import 'models.dart';
import 'result_clipboard.dart';
import 'save_settings.dart';
import 'share_pipeline.dart';
import 'widgets/film_strip.dart';
import 'widgets/gallery_trash_actions.dart';
import 'widgets/gallery_trash_content.dart';
import 'widgets/desktop_canvas_gutters.dart';
import 'widgets/result_canvas.dart';
import '../../l10n/l10n.dart';

/// 图库页:上方结果画布(大图 + 操作轨 + seed)、下方历史胶片条。
/// 生成链路产出的结果落在这里查看与二次操作。
/// 重绘会话期间 keep-alive:切去其他 tab 再回来,编辑面板(遮罩等)原样保留。
///
/// 画布是一条真正的 PageView(一页一张,与胶片条同序:0=最新在左,左滑看更旧),
/// 图跟手走、松手吸附 —— 以前那套「raw pointer 认快滑 + 自己放一段推移动画」的
/// 假翻页已删。shell 的 tab 横滑同时关掉了,横向手势这一层现在归画布独占。
class GalleryPage extends ConsumerStatefulWidget {
  const GalleryPage({super.key, this.desktop = false, this.libraryControl});
  final Widget? libraryControl;
  final bool desktop;

  @override
  ConsumerState<GalleryPage> createState() => _GalleryPageState();
}

/// 图库的一次性引导。提示过就记在 `settings.json`,不再打扰。
///
/// **一次只提一条**:hintSnack 是全局单例,后一条会把前一条顶掉;而且一进
/// 图库连弹两条本身就很吵。按下面的顺序挑第一条没提过的,剩下的等下次进
/// 图库(下次冷启动)再说 —— 这两个手势都藏得深,不说没人发现,但也不急在
/// 同一秒说完。
const _kGalleryHints = <({String key, String text, IconData icon})>[
  (
    key: 'hint_save_longpress',
    text: '长按「保存」可进入下载设置',
    icon: Icons.download_outlined,
  ),
  (
    key: 'hint_strip_swipe',
    text: '底部胶片条里的图,向上滑可以分享或删除',
    icon: Icons.swipe_up_outlined,
  ),
];

String _hintText(AppLocalizations l, String key) => switch (key) {
  'hint_save_longpress' => l.hintSaveLongPress,
  _ => l.hintStripSwipe,
};

class _GalleryPageState extends ConsumerState<GalleryPage>
    with AutomaticKeepAliveClientMixin {
  bool _keep = false;
  bool _hintChecked = false;
  bool _historyOpen = true;
  final _historyFocus = FocusNode(debugLabel: 'Canvas and history');
  bool _importingHistory = false;

  /// 读到 PNG 字节不代表已能显示。跨越邻页预取范围时，持有上一张已解码
  /// 画面直到新页首帧就绪，不能让新建的空 Image 遮住它。
  ImageInfo? _shownFrame;
  Uint8List? _decodedBytes;
  Uint8List? _requestedBytes;
  String? _requestedImageId;
  ImageStream? _selectedStream;
  ImageStreamListener? _selectedListener;
  int _decodeRequest = 0;
  bool _decodeFailed = false;
  String? _viewKey;
  String? _viewSelectedId;

  /// 冷启动直接停在上次选中的那一页(索引查不到就落到最新一张)。
  late final int _initialPage = () {
    final s = ref.read(creationFilmViewProvider);
    final i = s.results.indexWhere((r) => r.id == s.selectedId);
    return i < 0 ? 0 : i;
  }();
  late final PageController _pv = PageController(
    initialPage: _initialPage,
    keepPage: false,
  );

  /// PageView **实际**停的页码,只由 [_onPageChanged] 写。build 里拿它和选中项
  /// 索引比对:不等 = 有人从外面改了选中(点胶片条/网格跳选、新图前插、删图后
  /// 索引平移),得把页跳过去。拖动切页来的两者天生一致,不会进这条路。
  int _pageAt = 0;

  /// 已排队等 post-frame 生效的跳页目标(去重,免得每帧都排一发)。
  int? _jumpTo;

  /// 同步页码只反映已有选中项，不能被当成用户改选来打断新图入库。
  bool _syncingPage = false;

  /// 当前滚动是否来自用户翻页。手拖期间不盖顶图层，避免挡住跟手画面。
  bool _userDrag = false;

  @override
  void initState() {
    super.initState();
    _pageAt = _initialPage;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 离开页面时结束手拖标记，恢复后允许顶图层桥接新的选中项。
    if (!TickerMode.valuesOf(context).enabled) _userDrag = false;
  }

  @override
  void dispose() {
    _clearSelectedFrame();
    _pv.dispose();
    _historyFocus.dispose();
    super.dispose();
  }

  void _stopSelectedDecode() {
    _decodeRequest++;
    final listener = _selectedListener;
    if (listener != null) _selectedStream?.removeListener(listener);
    _selectedStream = null;
    _selectedListener = null;
  }

  void _clearSelectedFrame() {
    _stopSelectedDecode();
    _shownFrame?.dispose();
    _shownFrame = null;
    _decodedBytes = null;
    _requestedBytes = null;
    _requestedImageId = null;
    _decodeFailed = false;
  }

  void _prepareSelectedFrame(String? id, Uint8List? bytes) {
    if (_requestedImageId == id && identical(_requestedBytes, bytes)) return;
    _stopSelectedDecode();
    _requestedImageId = id;
    _requestedBytes = bytes;
    _decodedBytes = null;
    _decodeFailed = false;
    if (bytes == null) return;
    final request = _decodeRequest;
    var resolving = true;
    final stream = MemoryImage(
      bytes,
    ).resolve(createLocalImageConfiguration(context));
    _selectedStream = stream;
    _selectedListener = ImageStreamListener(
      (frame, synchronous) {
        if (!mounted || request != _decodeRequest) {
          frame.dispose();
          return;
        }
        final previous = _shownFrame;
        _shownFrame = frame;
        _decodedBytes = bytes;
        // 本帧 RawImage 仍可能持有旧句柄，帧结束后再释放。
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => previous?.dispose(),
        );
        if (!resolving) setState(() {});
      },
      onError: (Object error, StackTrace? stack) {
        if (!mounted || request != _decodeRequest) return;
        _decodeFailed = true;
        if (!resolving) setState(() {});
      },
    );
    // 保持监听直到改选，让跳页后的 Image 命中同一份已解码帧，即使缓存正回收。
    stream.addListener(_selectedListener!);
    resolving = false;
  }

  @override
  bool get wantKeepAlive => widget.desktop || _keep;

  Widget _canvasDrop(Widget child) =>
      widget.desktop ? DesktopImportRegion(canvas: true, child: child) : child;

  void _selectHistory(String id) {
    if (widget.desktop) _historyFocus.requestFocus();
    ref.read(galleryResultPreviewProvider.notifier).clear();
    ref.read(generationProvider.notifier).select(null);
    ref.read(galleryProvider.notifier).select(id);
  }

  Future<void> _importHistory(String id) async {
    if (_importingHistory) return;
    final image = ref
        .read(galleryProvider)
        .results
        .where((r) => r.id == id)
        .firstOrNull;
    if (image == null) return;
    _importingHistory = true;
    try {
      await openResultImport(context, ref, image);
    } finally {
      _importingHistory = false;
    }
  }

  KeyEventResult _onHistoryKey(FocusNode node, KeyEvent event) {
    if (!widget.desktop ||
        event is KeyUpEvent ||
        HardwareKeyboard.instance.isAltPressed ||
        HardwareKeyboard.instance.isShiftPressed ||
        HardwareKeyboard.instance.isMetaPressed ||
        ref.read(inpaintSessionProvider) != null) {
      return KeyEventResult.ignored;
    }
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused?.widget is EditableText ||
        focused?.findAncestorStateOfType<EditableTextState>() != null) {
      return KeyEventResult.ignored;
    }
    if (HardwareKeyboard.instance.isControlPressed) {
      if (event is KeyDownEvent &&
          event.logicalKey == LogicalKeyboardKey.keyC) {
        final history = ref.read(creationFilmViewProvider);
        final result = history.results
            .where((r) => r.id == history.selectedId)
            .firstOrNull;
        if (result != null) {
          copyResultToClipboard(context, ref, result);
          return KeyEventResult.handled;
        }
      }
      return KeyEventResult.ignored;
    }
    if (ref.read(galleryZoomedProvider)) return KeyEventResult.ignored;
    final delta = event.logicalKey == LogicalKeyboardKey.arrowLeft
        ? -1
        : event.logicalKey == LogicalKeyboardKey.arrowRight
        ? 1
        : 0;
    if (delta == 0) return KeyEventResult.ignored;
    final history = ref.read(creationFilmViewProvider);
    if (history.results.isEmpty) return KeyEventResult.ignored;
    final current = history.results.indexWhere(
      (r) => r.id == history.selectedId,
    );
    final next = ((current < 0 ? 0 : current) + delta).clamp(
      0,
      history.results.length - 1,
    );
    _selectHistory(history.results[next].id);
    return KeyEventResult.handled;
  }

  Widget _historyHeader(int count) {
    final label = ref.watch(desktopAutoSaveProvider)
        ? desktopLibraryLabel(
            ref.watch(desktopLibraryProvider),
            ref.watch(albumsProvider),
          )
        : context.l10n.generationHistory;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        key: const ValueKey('desktop-history-header'),
        onTap: _historyOpen ? null : () => setState(() => _historyOpen = true),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Row(
            children: [
              IconButton(
                tooltip: _historyOpen ? '收起缩略图' : '展开缩略图',
                onPressed: () => setState(() => _historyOpen = !_historyOpen),
                icon: Icon(
                  _historyOpen ? Icons.expand_more : Icons.expand_less,
                  size: 18,
                ),
              ),
              Expanded(
                child: Text(
                  '$label · $count',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.bodySmall,
                ),
              ),
              if (widget.libraryControl != null)
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: widget.libraryControl!,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 跳页只能在帧后做(build 里动 controller 会打断本帧布局)。空窗这一两帧
  /// 由 build 里的「顶图层」盖着,看不出断层。
  void _requestPage(int i) {
    if (_jumpTo == i) return;
    _jumpTo = i;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final t = _jumpTo;
      _jumpTo = null;
      if (!mounted || t == null) return;
      // jumpToPage 会同步派 ScrollUpdate → onPageChanged 把 _pageAt 校正过来
      if (_pv.hasClients && (_pv.page?.round() ?? -1) != t) {
        _syncingPage = true;
        try {
          _pv.jumpToPage(t);
        } finally {
          _syncingPage = false;
        }
      }
      // 兜底:目标页恰好已经是当前页(列表裁剪把页码挤过去了),或控制器还没
      // 挂上 —— 这两种都不会有 onPageChanged,得自己把 _pageAt 收平,
      // 否则 desynced 永远为真,顶图层就一直盖着撤不掉。
      if (_pageAt != t) setState(() => _pageAt = t);
    });
  }

  void _onPageChanged(int i) {
    // 后台 Consumer 会暂停更新，分页回调却仍可能到达。只同步实际页码，
    // 不让旧页面覆盖入库后的选择；前台保留手势及惯性吸附产生的改选。
    if (_pageAt != i) setState(() => _pageAt = i);
    if (_syncingPage ||
        !TickerMode.valuesOf(context).enabled ||
        ref.read(galleryResultPreviewProvider) != null) {
      return;
    }
    final results = ref.read(creationFilmViewProvider).results;
    if (i < 0 || i >= results.length) return;
    ref.read(galleryProvider.notifier).select(results[i].id);
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    // 拖动全程(含松手后的吸附)标志位都是真:ScrollStart 只在拖动起手时发一次,
    // 惯性吸附不会再发,所以 ScrollEnd 之前一直有效。
    if (n is ScrollStartNotification) {
      _userDrag = n.dragDetails != null && TickerMode.valuesOf(context).enabled;
    } else if (n is ScrollEndNotification) {
      _userDrag = false;
    }
    return false;
  }

  /// 胶片条上滑分享:单张,与网格弹层那条同一套管线(见 [prepareShareFiles])。
  Future<void> _shareOne(String id) async {
    final r = ref
        .read(galleryProvider)
        .results
        .where((e) => e.id == id)
        .firstOrNull;
    if (r == null) return;
    final settings = await ref.read(saveSettingsProvider.future);
    if (!mounted) return;
    final prep = await prepareShareFiles(
      [r],
      store: ref.read(appStoresProvider).gallery,
      settings: settings,
    );
    if (!mounted) return;
    if (prep.files.isEmpty) {
      hintSnack(
        context,
        context.l10n.nothingToShare,
        icon: Icons.error_outline,
      );
      return;
    }
    await SharePlus.instance.share(ShareParams(files: prep.files));
  }

  /// 图库里有图了 → 提一条还没提过的引导(见 [_kGalleryHints])。
  /// 每进程只判一次(_hintChecked),真正的"提过没"以落盘的标记为准。
  void _maybeHint(bool hasImage) {
    if (widget.desktop) return;
    if (_hintChecked || !hasImage) return;
    _hintChecked = true;
    final prefs = ref.read(prefsStoreProvider);
    for (final h in _kGalleryHints) {
      if (prefs.get(h.key) != null) continue;
      prefs.write(key: h.key, value: '1');
      // build 里不能直接弹 overlay,推到帧后
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          hintSnack(context, _hintText(context.l10n, h.key), icon: h.icon);
        }
      });
      return; // 一次一条
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget.desktop) {
      ref.listen(desktopAutoSaveProvider, (previous, next) {
        ref.read(galleryResultPreviewProvider.notifier).clear();
      });
    }
    final history = ref.watch(creationFilmViewProvider);
    final scope = widget.desktop && !ref.watch(desktopAutoSaveProvider)
        ? 'history'
        : ref.watch(galleryBrowseAlbumProvider);
    final preview = ref.watch(galleryResultPreviewProvider);
    final previewImage = preview == null
        ? null
        : ref
              .watch(galleryProvider)
              .results
              .where((r) => r.id == preview.imageId)
              .firstOrNull;
    final state = previewImage == null
        ? history
        : GalleryState(results: [previewImage], selectedId: previewImage.id);
    final viewKey = '${scope ?? ''}/${previewImage?.id ?? ''}';
    final changedScope = _viewKey != viewKey;
    if (changedScope) {
      _viewKey = viewKey;
      _clearSelectedFrame();
    }
    final pool = ref.watch(generationProvider);
    final gen = ref.watch(genStatusProvider);
    final inpaint = ref.watch(inpaintSessionProvider);
    final selected = state.selected;
    final changedSelection = _viewSelectedId != selected?.id;
    _viewSelectedId = selected?.id;

    // 重绘会话开/关时更新 keep-alive(仅编辑期间常驻,平时随 PageView 回收)
    final keep = inpaint != null;
    if (keep != _keep) {
      _keep = keep;
      updateKeepAlive();
    }

    _maybeHint(!state.isEmpty);

    if (!gen.busy && state.isEmpty && inpaint == null && pool.jobs.isEmpty) {
      return Column(
        children: [
          if (widget.desktop)
            const ResultActions(result: null, canvasBar: CanvasActionBar.top),
          Expanded(
            child: widget.desktop
                ? _canvasDrop(const _DesktopEmptyCanvas())
                : const _EmptyGallery(),
          ),
          if (widget.desktop)
            const ResultActions(
              result: null,
              canvasBar: CanvasActionBar.bottom,
            ),
          if (!widget.desktop) const GalleryContextBar(),
          if (ref.watch(galleryProvider).libraryTrash.isNotEmpty)
            TextButton.icon(
              key: const ValueKey('empty-gallery-trash'),
              onPressed: () => showGalleryTrash(context),
              icon: const Icon(Icons.delete_outline),
              label: Text(l10nNow.trashName),
            ),
          if (widget.desktop) _historyHeader(0),
        ],
      );
    }

    // 画布跟随哪条任务由任务池说了算(GenPool.selectedId):
    // 点历史缩略图 = 解除跟随(任务继续后台跑,进度在胶片条的卡上),
    // 点任务卡 = 跟随那一条。gen 就是被跟随那条的扁平视图,没跟随时它 idle。
    final showGen = gen.busy;

    // 选中图字节不在内存(重启水合/RAM 减负)时按需从盘读。
    var selBytes = selected?.bytes;
    var readFailed = false;
    if (selBytes == null && selected != null) {
      final image = ref.watch(galleryImageProvider(selected.id));
      selBytes = image.value;
      readFailed = image.hasError || (image.hasValue && selBytes == null);
    }
    _prepareSelectedFrame(selected?.id, selBytes);
    final decoded = selBytes != null && identical(selBytes, _decodedBytes);
    final unavailable = readFailed || _decodeFailed;
    final showChrome = !showGen && selected != null;

    final results = state.results;
    final selIdx = selected == null
        ? -1
        : results.indexWhere((r) => r.id == selected.id);

    // 左右邻页预取(不在内存的起读盘)+ 预解码(同引用字节命中 ImageCache)。
    // 拖到一半才起读盘的话,滑进来的是个空画框 —— 邻页必须提前备好。
    for (final k in [selIdx - 1, selIdx + 1]) {
      if (k < 0 || k >= results.length) continue;
      final nb =
          results[k].bytes ??
          ref.watch(galleryImageProvider(results[k].id)).value;
      if (nb != null) precacheImage(MemoryImage(nb), context);
    }

    // 选中项被外面改了(点胶片条/网格跳选、新图前插、删图平移)→ 排一次跳页。
    final desynced = selIdx >= 0 && selIdx != _pageAt;
    // 相册首图生成后，新旧选中项都可能位于第 0 页。操作栏随图片换 key 时，
    // PageView 可能重建并回到控制器的 initialPage，而 _pageAt 仍是 0。
    // 图片身份变化也要在布局完成后核对实际页码，不能只比较旧的页码记录。
    if (desynced || changedScope || (changedSelection && !_userDrag)) {
      _requestPage(selIdx < 0 ? 0 : selIdx);
    }

    // 只拿已经解码的帧桥接分页，不用刚读到、还不能显示的 PNG 字节。
    //
    // **手拖期间一律不盖**:拖到过半就发 onPageChanged,此刻若入场页的字节碰巧
    // 还在读盘,盖上去的是上一张,等于把跟手的半页画面糊死,比露一格空画框糟得多。
    // 拖动时露空画框也几乎见不着 —— 邻页在上面预取过了。
    final bridge =
        !showGen && !_userDrag && !unavailable && (desynced || !decoded)
        ? _shownFrame
        : null;

    // 缩放态把翻页物理整个撤掉,横向拖动让回 InteractiveViewer 做平移。
    final zoomed = ref.watch(galleryZoomedProvider);

    return Focus(
      focusNode: _historyFocus,
      onKeyEvent: _onHistoryKey,
      child: Listener(
        onPointerDown: widget.desktop && inpaint == null
            ? (_) {
                if (!_historyFocus.hasFocus) _historyFocus.requestFocus();
              }
            : null,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Column(
              children: [
                if (widget.desktop)
                  ResultActions(
                    key: ValueKey('canvas-top-${selected?.id}'),
                    result: selected,
                    canvasBar: CanvasActionBar.top,
                    enabled: showChrome,
                  ),
                Expanded(
                  child: _canvasDrop(
                    Stack(
                      fit: StackFit.expand,
                      children: [
                        // 分页画布:一页一张结果,图跟手走、松手吸附。
                        // 未缩放时横向拖动归 PageView(触摸 slop 18 先于
                        // InteractiveViewer 的 pan slop 36 判定成立,竞技场稳赢);
                        // 缩放后 physics 撤成 NeverScrollable,Scrollable 干脆不装
                        // 拖动识别器,横向拖动整个让回去做平移。
                        NotificationListener<ScrollNotification>(
                          onNotification: _onScroll,
                          child: PageView.builder(
                            key: ValueKey(viewKey),
                            controller: _pv,
                            physics: zoomed
                                ? const NeverScrollableScrollPhysics()
                                : null,
                            itemCount: results.length,
                            onPageChanged: _onPageChanged,
                            itemBuilder: (_, i) =>
                                _ResultPage(result: results[i]),
                          ),
                        ),
                        // 顶图层:跳页空窗 / 老图还没读上来时顶住,不露空画框
                        if (bridge != null)
                          IgnorePointer(
                            child: ColoredBox(
                              color: context.scheme.surfaceContainerHigh,
                              child: Center(
                                child: RawImage(
                                  image: bridge.image,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                        // 生成视角:预览层盖住分页画布。预览没有邻居语义,不参与翻页;
                        // 它自带 opaque 命中行为,底下的 PageView 拿不到指针,不会误翻。
                        // 撤层那一帧,page 0 画的是同一份终帧字节(入库与预览同引用,
                        // ImageCache 直接命中),所以「生成中 → 出图」照旧不闪。
                        if (showGen)
                          // 局部重绘:发出去的只是那块裁切区,流帧本身是一小张。拿整
                          // 张原图垫底、把流帧盖回原位,画面才和入库结果(贴回后的整图)
                          // 是同一个东西 —— 否则生成中看一张小图、出图那一刻啪地换成
                          // 整图。整图生成时 pasteUnder 为空,走原来那条。
                          _ZoomableImage(
                            bytes: gen.pasteUnder ?? gen.preview ?? selBytes,
                            width: gen.pasteSize?.w ?? gen.width,
                            height: gen.pasteSize?.h ?? gen.height,
                            overlay: gen.pasteUnder == null
                                ? null
                                : gen.preview,
                            overlayAt: gen.pasteAt,
                          ),
                        // 结果操作层:非生成态淡入,生成时淡出
                        if (widget.desktop &&
                            !showGen &&
                            !zoomed &&
                            inpaint == null &&
                            previewImage == null &&
                            selected != null)
                          DesktopCanvasGutters(
                            imageSize: Size(
                              selected.width.toDouble(),
                              selected.height.toDouble(),
                            ),
                            onPrevious: selIdx > 0
                                ? () => _selectHistory(results[selIdx - 1].id)
                                : null,
                            onNext: selIdx >= 0 && selIdx < results.length - 1
                                ? () => _selectHistory(results[selIdx + 1].id)
                                : null,
                          ),
                        AnimatedOpacity(
                          duration: Motion.medium,
                          curve: Motion.standard,
                          opacity: showChrome ? 1 : 0,
                          child: IgnorePointer(
                            ignoring: !showChrome,
                            child: selected != null
                                ? ResultChrome(
                                    result: selected,
                                    showActions: !widget.desktop,
                                    desktop: widget.desktop,
                                    enabled: showChrome,
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                        // 进度胶囊:渐显+上滑进 / 渐隐+下滑出
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 22,
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: Motion.medium,
                              switchInCurve: Motion.emphasized,
                              switchOutCurve: Motion.standard,
                              transitionBuilder: (child, anim) =>
                                  FadeTransition(
                                    opacity: anim,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, 0.5),
                                        end: Offset.zero,
                                      ).animate(anim),
                                      child: child,
                                    ),
                                  ),
                              // 切看历史图时胶囊让位(进度看占位卡),不挡图
                              child: showGen
                                  ? ProgressPill(
                                      key: const ValueKey('pill'),
                                      status: gen,
                                      // 取消**跟随的这一条**,不动循环/队列 ——
                                      // 那是「停这一条」,不是「别再续了」(后者在
                                      // 创作页那颗生成按钮内部的停止区)。
                                      onCancel: () {
                                        final id = pool.selectedId;
                                        if (id != null) {
                                          ref
                                              .read(generationProvider.notifier)
                                              .cancelJob(id);
                                        }
                                      },
                                    )
                                  : const SizedBox.shrink(
                                      key: ValueKey('nopill'),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.desktop)
                  ResultActions(
                    key: ValueKey('canvas-bottom-${selected?.id}'),
                    result: selected,
                    canvasBar: CanvasActionBar.bottom,
                    enabled: showChrome,
                  ),
                if (previewImage != null && !showGen)
                  Material(
                    color: context.scheme.surfaceContainer,
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: l10nNow.backToHistory,
                          onPressed: () => ref
                              .read(galleryResultPreviewProvider.notifier)
                              .clear(),
                          icon: const Icon(Icons.close),
                        ),
                        Expanded(
                          child: Text(
                            previewImage.isHistoryEntry
                                ? context.l10n.generationHistory
                                : '已保存到 ${ref.watch(albumsProvider).name(preview!.target.albumId)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!previewImage.isHistoryEntry)
                          TextButton(
                            onPressed: () => ref
                                .read(albumsProvider.notifier)
                                .browse(
                                  ref
                                          .read(albumsProvider)
                                          .exists(preview!.target.albumId)
                                      ? preview.target.albumId
                                      : null,
                                ),
                            child: Text(l10nNow.desktopBrowseGallery),
                          ),
                      ],
                    ),
                  ),
                if (!widget.desktop) const GalleryContextBar(),
                if (widget.desktop) _historyHeader(history.results.length),
                if (!widget.desktop || _historyOpen)
                  FilmStrip(
                    desktop: widget.desktop,
                    onImport: _importHistory,
                    showMore: !widget.desktop,
                    results: history.results,
                    selectedId: previewImage == null
                        ? history.selectedId
                        : null,
                    onSelect: _selectHistory,
                    onShare: _shareOne,
                    onDelete: (id) => moveGalleryImagesToTrash(context, [id]),
                    jobs: pool.newestFirst,
                    selectedJobId: pool.selectedId,
                    onSelectJob: (id) {
                      ref.read(galleryResultPreviewProvider.notifier).clear();
                      ref.read(generationProvider.notifier).select(id);
                    },
                  ),
              ],
            ),
            // 重绘编辑面板:原地切入覆盖(出入场动画由 overlay 自己编排,
            // 收起动画结束后 session 置空、此层卸载)
            if (inpaint != null)
              InpaintOverlay(key: ObjectKey(inpaint), session: inpaint),
          ],
        ),
      ),
    );
  }
}

/// 分页画布的一页:一张结果大图。字节不在内存(重启水合/RAM 减负)时按需读盘,
/// 读到之前画空画框 —— 外层还有顶图层兜着,正常翻页看不到这一格。
class _ResultPage extends ConsumerWidget {
  const _ResultPage({required this.result});

  final ResultImage result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes =
        result.bytes ?? ref.watch(galleryImageProvider(result.id)).value;
    // 按住对比只作用在**当前这张**上:PageView 会把左右邻页也建出来,
    // 不判一下的话邻页也跟着换图(看不见,但白解码)。
    final selected =
        ref.watch(creationFilmViewProvider).selectedId == result.id ||
        ref.watch(galleryResultPreviewProvider)?.imageId == result.id;
    final comparison = selected ? ref.watch(comparePreviewProvider) : null;
    final image = _ZoomableImage(
      bytes: bytes,
      width: result.width,
      height: result.height,
      desktopDrag: ref.watch(desktopModeProvider),
      compare: comparison?.resultId == result.id ? comparison?.bytes : null,
    );
    if (!ref.watch(desktopModeProvider)) return image;
    return GalleryImageDrag(
      result: result,
      canvas: true,
      // A fitted image can be carried to another pane. Zooming keeps the
      // existing pan gesture; double-click returns to fit before carrying it.
      enabled: !ref.watch(galleryZoomedProvider),
      child: image,
    );
  }
}

/// 可缩放大图:双指缩放/拖动 + 双击放大(以双击点为焦点)/还原。
///
/// 缩放状态经 [galleryZoomedProvider] 报给画布,由它撤掉 PageView 的翻页物理。
/// 这里**不再碰横滑** —— 翻页是 PageView 的事,未缩放时它凭更小的触摸 slop
/// 稳赢竞技场;从前那套「手指一碰就锁 + 自己认快滑」的 raw pointer 补丁是给
/// shell 级横滑擦屁股用的,shell 横滑关掉后连同快滑识别一起删了。
///
/// 每页各自持有变换控制器,滑走即销毁 —— 「换图回到 fit」不用再写重置逻辑。
class _ZoomableImage extends ConsumerStatefulWidget {
  const _ZoomableImage({
    required this.bytes,
    required this.width,
    required this.height,
    this.overlay,
    this.overlayAt,
    this.compare,
    this.desktopDrag = false,
  });

  final Uint8List? bytes;
  final int width;
  final int height;
  final bool desktopDrag;

  /// 盖在底图上的一小张(局部重绘的流帧),[overlayAt] 是它在**原图坐标**里的位置。
  /// 两个都为空 = 普通生成,只画底图。
  final Uint8List? overlay;
  final ({int x, int y, int w, int h})? overlayAt;

  /// 「旧的」按住时显示的合成对比图；只替换蒙版区域，满幅尺寸不变。
  ///
  /// **必须画在这里面**,不能在外层 Stack 上另起一层:缩放/平移是
  /// InteractiveViewer 做的,外层那层不吃这个变换 —— 图放大之后一按对比,
  /// 屏幕上就是一张放大的和一张原大的在比。
  final Uint8List? compare;

  @override
  ConsumerState<_ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends ConsumerState<_ZoomableImage>
    with SingleTickerProviderStateMixin {
  final _tc = TransformationController();
  late final AnimationController _ac = AnimationController(
    vsync: this,
    duration: Motion.medium,
  );
  late final CurvedAnimation _zoomCurve = CurvedAnimation(
    parent: _ac,
    curve: Motion.emphasized,
  );
  Animation<Matrix4>? _zoomAnim;
  Offset? _doubleTapPos;
  Offset _panScene = Offset.zero;
  double _panScale = 1;
  late final GalleryZoomedNotifier _zoomed;

  double get _scale => _tc.value.getMaxScaleOnAxis();

  @override
  void initState() {
    super.initState();
    _zoomed = ref.read(galleryZoomedProvider.notifier);
    // 缩放态如实上报(双向):捏大即锁翻页,捏回 1 即放开。
    // 1.02 的余量是给浮点残差留的,别改成 == 1。
    _tc.addListener(() => _zoomed.set(_scale > 1.02));
    _ac.addListener(() {
      final a = _zoomAnim;
      if (a != null) _tc.value = a.value;
    });
  }

  @override
  void dispose() {
    // 离屏销毁时放开翻页锁;dispose 内不能同步改 provider → microtask
    Future.microtask(() => _zoomed.set(false));
    _zoomCurve.dispose();
    _ac.dispose();
    _tc.dispose();
    super.dispose();
  }

  /// 双击:已放大 → 动画还原 fit;否则以双击点为焦点放大 2.5×。
  void _onDoubleTap() {
    final Matrix4 target;
    if (_scale > 1.3) {
      target = Matrix4.identity();
    } else {
      final f = _doubleTapPos;
      if (f == null) return;
      const k = 2.5;
      target = Matrix4.identity()
        ..translateByDouble(f.dx, f.dy, 0, 1)
        ..scaleByDouble(k, k, 1, 1)
        ..translateByDouble(-f.dx, -f.dy, 0, 1);
    }
    _zoomAnim = Matrix4Tween(begin: _tc.value, end: target).animate(_zoomCurve);
    _ac.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: (d) => _doubleTapPos = d.localPosition,
      onDoubleTap: _onDoubleTap,
      child: widget.desktopDrag
          ? _desktopViewport()
          : InteractiveViewer(
              transformationController: _tc,
              maxScale: 10,
              child: _layer(),
            ),
    );
  }

  /// InteractiveViewer always installs a mouse scale recognizer, even with
  /// panEnabled:false. Its 2px threshold would steal fitted-image drags before
  /// the image's 4px threshold. Here only fitted mouse motion is excluded;
  /// touch/trackpad zoom and zoomed mouse pan keep the same controller.
  Widget _desktopViewport() => LayoutBuilder(
    builder: (context, box) {
      final viewport = box.biggest;
      return Listener(
        onPointerSignal: (event) {
          if (event is! PointerScrollEvent && event is! PointerScaleEvent) {
            return;
          }
          GestureBinding.instance.pointerSignalResolver.register(event, (
            event,
          ) {
            _ac.stop();
            final focal = event.localPosition;
            final scene = _tc.toScene(focal);
            if (event is PointerScrollEvent &&
                event.kind == PointerDeviceKind.trackpad) {
              _setDesktopTransform(
                _scale,
                focal - event.scrollDelta,
                scene,
                viewport,
              );
              return;
            }
            final factor = event is PointerScaleEvent
                ? event.scale
                : math.exp(-(event as PointerScrollEvent).scrollDelta.dy / 200);
            _setDesktopTransform(_scale * factor, focal, scene, viewport);
          });
        },
        child: AnimatedBuilder(
          animation: _tc,
          child: _layer(),
          builder: (context, image) => ClipRect(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              supportedDevices: _scale > 1.02
                  ? null
                  : {
                      for (final kind in PointerDeviceKind.values)
                        if (kind != PointerDeviceKind.mouse) kind,
                    },
              onScaleStart: (details) {
                _ac.stop();
                _panScale = _scale;
                _panScene = _tc.toScene(details.localFocalPoint);
              },
              onScaleUpdate: (details) => _setDesktopTransform(
                _panScale * details.scale,
                details.localFocalPoint,
                _panScene,
                viewport,
              ),
              child: Transform(
                key: const ValueKey('desktop-canvas-transform'),
                transform: _tc.value,
                child: image,
              ),
            ),
          ),
        ),
      );
    },
  );

  void _setDesktopTransform(
    double scale,
    Offset focal,
    Offset scene,
    Size viewport,
  ) {
    final zoom = scale.clamp(1.0, 10.0);
    final offset = focal - scene * zoom;
    // The fitted layer occupies the viewport; avoid moving its edges inside it.
    final dx = offset.dx.clamp(viewport.width * (1 - zoom), 0.0);
    final dy = offset.dy.clamp(viewport.height * (1 - zoom), 0.0);
    _tc.value = Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..scaleByDouble(zoom, zoom, 1, 1);
  }
}

/// 底图 + 可选的贴回覆盖层。覆盖层按**原图坐标**定位,所以要跟底图共用同一个
/// 等比盒子 —— 用 AspectRatio + FractionallySizedBox 换算,不必自己量像素。
extension on _ZoomableImageState {
  Widget _layer() {
    final over = widget.overlay;
    final at = widget.overlayAt;
    final cmp = widget.compare;
    // 对比图和底图共用同一套布局参数(同一个盒子、同样 contain),
    // 所以叠上去必然严丝合缝,不用自己算位置。
    final base = cmp != null
        ? GalleryImageLayer(
            bytes: cmp,
            width: widget.width,
            height: widget.height,
          )
        : GalleryImageLayer(
            bytes: widget.bytes,
            width: widget.width,
            height: widget.height,
          );
    if (over == null || at == null || widget.width <= 0 || widget.height <= 0) {
      return base;
    }
    final w = widget.width.toDouble(), h = widget.height.toDouble();
    return Stack(
      fit: StackFit.passthrough,
      children: [
        base,
        Positioned.fill(
          child: LayoutBuilder(
            builder: (_, c) {
              // 图在盒子里是 contain 的,先算出它实际占的矩形
              final scale = (c.maxWidth / w) < (c.maxHeight / h)
                  ? c.maxWidth / w
                  : c.maxHeight / h;
              final dw = w * scale, dh = h * scale;
              final dx = (c.maxWidth - dw) / 2, dy = (c.maxHeight - dh) / 2;
              return Stack(
                children: [
                  Positioned(
                    left: dx + at.x * scale,
                    top: dy + at.y * scale,
                    width: at.w * scale,
                    height: at.h * scale,
                    child: Image.memory(
                      over,
                      fit: BoxFit.fill,
                      gaplessPlayback: true,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DesktopEmptyCanvas extends ConsumerWidget {
  const _DesktopEmptyCanvas();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(generateProvider).params;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: AspectRatio(
          aspectRatio: p.width / p.height,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 720),
            decoration: BoxDecoration(
              color: context.scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: context.scheme.outlineVariant),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_outlined,
                  size: 38,
                  color: context.scheme.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  l10nNow.desktopReadyToCreate,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Text(
                  l10nNow.desktopEnterAPromptToCreateYourFirstImage,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '${p.width} × ${p.height}',
                  style: TextStyle(fontSize: 11, color: context.scheme.outline),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyGallery extends ConsumerWidget {
  const _EmptyGallery();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = context.scheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.photo_library_outlined, size: 56, color: scheme.outline),
          const SizedBox(height: 12),
          Text(
            ref.watch(galleryBrowseAlbumProvider) == null
                ? '还没有作品'
                : '这个图库还没有照片',
            style: context.texts.titleMedium!.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: () => showAlbumLibrary(context),
            child: Text(l10nNow.desktopChooseOrCreateAGallery),
          ),
          if (ref.watch(galleryBrowseAlbumProvider) != null) ...[
            TextButton(
              onPressed: () async {
                final target = ref.read(galleryBrowseAlbumProvider);
                final photo = await pickAlbumPhoto(context);
                if (photo == null || !context.mounted || target == null) return;
                try {
                  await ref
                      .read(albumsProvider.notifier)
                      .organize({photo.id}, {target});
                } catch (e) {
                  if (context.mounted) albumError(context, e);
                }
              },
              child: Text(l10nNow.desktopAddFromAllImages),
            ),
            TextButton(
              onPressed: () => ref
                  .read(albumsProvider.notifier)
                  .setSave(ref.read(galleryBrowseAlbumProvider)),
              child: Text(l10nNow.desktopSaveNewImagesHere),
            ),
          ],
          Text(
            context.l10n.goCreateFirst,
            style: context.texts.bodySmall!.copyWith(color: scheme.outline),
          ),
        ],
      ),
    );
  }
}
