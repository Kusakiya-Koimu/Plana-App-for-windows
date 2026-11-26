import '../generate/section_layout.dart';
import 'dart:typed_data';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/store/app_stores.dart';
import '../../core/store/inpaint_history_cleanup.dart';
import '../../core/platform/desktop.dart';
import '../../core/store/date_album.dart';
import '../../core/store/storage_settings.dart';
import '../generate/models.dart' show GenerateState;
import '../generate/generation_controller.dart'
    show genNoticeProvider, generationProvider;
import 'albums/album_models.dart';
import 'albums/album_state.dart';
import 'desktop_image_save.dart' show desktopAutoSaveProvider;
import 'gallery_search.dart';
import 'gallery_dates.dart';
import 'models.dart';
import '../../l10n/l10n.dart';

final galleryProvider = NotifierProvider<GalleryNotifier, GalleryState>(
  GalleryNotifier.new,
);

/// 结果原图懒读(重启水合/RAM 减负后 bytes 不在内存时用)。
/// autoDispose:画布/操作层不看了就释放,不在内存里囤整库。
final galleryImageProvider = FutureProvider.autoDispose
    .family<Uint8List?, String>(
      (ref, id) => ref.watch(appStoresProvider).gallery.readImage(id),
    );

/// Saved generation parameters, loaded alongside the full image in the viewer.
final galleryInputProvider = FutureProvider.autoDispose
    .family<GenerateState?, String>(
      (ref, id) => ref.watch(appStoresProvider).gallery.readInput(id),
    );

/// 结果缩略图懒读(胶片条/网格用,缺缩略图时店内退回原图)。
final galleryThumbProvider = FutureProvider.autoDispose
    .family<Uint8List?, String>(
      (ref, id) => ref.watch(appStoresProvider).gallery.readThumb(id),
    );

/// 图库大图是否已放大(scale > 1)。画布据此撤掉分页 PageView 的翻页物理,
/// 把横向拖动整个让回 InteractiveViewer 做平移 —— 否则缩放后想拖着看细节,
/// 拖动会被翻页抢走(不跟手的根源)。shell 的 tab 横滑已关,与这里无关。
final galleryZoomedProvider = NotifierProvider<GalleryZoomedNotifier, bool>(
  GalleryZoomedNotifier.new,
);

// 「生成中画布视角」那个开关(galleryViewGenProvider)在并行化时删了:
// 画布跟随哪条任务已经由 GenPool.selectedId 说了算,一个布尔值表达不了
// 「跟着第几条」,两份状态并存只会打架。

/// 入库的参数快照:**只留启用的角色卡**。
///
/// 快照记的是「这张图是怎么出来的」,而禁用的卡根本没发出去(见 nai_request 的
/// `c.enabled` 过滤)。留着它们只有坏处:检索索引会把它们的标签当成这张图的,
/// 搜得到没画的东西,按角色分组还会归进没画的角色 —— 切模型时超出槽位的卡会被
/// 自动停用(见 generate_state 的 `_capEnabled`),所以这不是偶发。
///
/// 丢掉也不损失什么,快照的用处逐个核过:重新生成 / 重绘放大是直接拿快照出图
/// (本来就只发启用的);放大 / 重绘只是把快照带给新图;长按「导入」读的是 PNG
/// 里嵌的元数据,不读快照。
///
/// 升级前的老快照盘上还带着禁用卡,检索那边按 `enabled` 再筛一道兜住。
GenerateState gallerySnapshotOf(GenerateState s) =>
    s.characters.every((c) => c.enabled)
    ? s
    : s.copyWith(
        characters: [
          for (final c in s.characters)
            if (c.enabled) c,
        ],
      );

class GalleryZoomedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool v) {
    if (ref.mounted && state != v) state = v;
  }
}

class GalleryState {
  const GalleryState({
    required this.results,
    required this.selectedId,
    this.trash = const [],
  });

  final List<ResultImage> results;
  final String? selectedId;
  final List<TrashedImage> trash;

  bool get isEmpty => results.isEmpty;
  List<TrashedImage> get libraryTrash =>
      trash.where((entry) => !entry.image.isHistoryEntry).toList();

  /// 当前选中项;selectedId 失效时回退到最新一张。
  ResultImage? get selected {
    for (final r in results) {
      if (r.id == selectedId) return r;
    }
    return results.isEmpty ? null : results.first;
  }

  GalleryState copyWith({
    List<ResultImage>? results,
    String? selectedId,
    bool clearSelection = false,
    List<TrashedImage>? trash,
  }) => GalleryState(
    results: results ?? this.results,
    trash: trash ?? this.trash,
    selectedId: clearSelection ? null : selectedId ?? this.selectedId,
  );
}

class GalleryNotifier extends Notifier<GalleryState> {
  int _seq = 0;
  int _selectionRevision = 0;
  int _clearRevision = 0;
  int get selectionRevision => _selectionRevision;
  final _pendingHistory = <String>{};
  final _writes = <String, Future<void>>{};
  Future<void> _changes = Future.value();

  Future<T> _serializeChange<T>(Future<T> Function() action) {
    final work = _changes.then((_) => action());
    _changes = work.then<void>((_) {}, onError: (Object _) {});
    ref.read(appStoresProvider).gallery.trackChange(work);
    return work;
  }

  /// 最近这么多张保留内存字节;更旧的卸掉(盘上有,再看懒读),
  /// 挂机循环几百张不再无限吃 RAM。
  static const _keepBytesFor = 30;

  @override
  GalleryState build() {
    // 启动水合:索引给顺序/尺寸/选中,像素与快照按需懒读
    final store = ref.watch(appStoresProvider).gallery;
    _seq = store.seq;
    // 上限设置就绪/变更时裁剪(冷启动水合的超长历史也在这里收口)
    ref.listen(storageSettingsProvider, (_, next) {
      if (next.hasValue) unawaited(enforceCap());
    });
    Future.microtask(() {
      if (ref.mounted) {
        unawaited(enforceCap());
        unawaited(purgeExpiredTrash());
      }
    });
    return GalleryState(
      results: store.initialResults,
      selectedId: store.initialSelectedId,
      trash: store.initialTrash,
    );
  }

  /// History expires independently of archived works; in-flight results finish saving first.
  Future<void> enforceCap() async {
    final settings = ref.read(storageSettingsProvider).value;
    if (settings == null) return;
    final histories = state.results.where((r) => r.isHistoryEntry);
    final works = state.results.where((r) => !r.isHistoryEntry);
    final expired = [
      for (final r in histories.skip(settings.historyCap))
        if (!_pendingHistory.contains(r.id)) r.id,
      if (settings.galleryCap > 0)
        for (final r in works.skip(settings.galleryCap)) r.id,
    ];
    if (expired.isNotEmpty) await deleteResultsVerified(expired);
  }

  void _persistIndex() {
    ref
        .read(appStoresProvider)
        .gallery
        .scheduleIndex(
          results: state.results,
          trash: state.trash,
          selectedId: state.selectedId,
          seq: _seq,
        );
  }

  void select(String? id) {
    _selectionRevision++;
    ref.read(galleryResultPreviewProvider.notifier).clear();
    if (id == state.selectedId) return;
    state = state.copyWith(selectedId: id, clearSelection: id == null);
    ref.read(appStoresProvider).gallery.scheduleSelection(id);
  }

  void toggleFavorite(String id) {
    final image = state.results.where((r) => r.id == id).firstOrNull;
    if (image != null) setFavorite(id, !image.favorite);
  }

  void setFavorite(String id, bool favorite) {
    if (!state.results.any((r) => r.id == id)) return;
    state = state.copyWith(
      results: [
        for (final r in state.results)
          r.id == id ? r.withFavorite(favorite) : r,
      ],
    );
    _persistIndex();
  }

  Future<void> _saveOriginal(ResultImage image, {String? albumId}) {
    final stores = ref.read(appStoresProvider);
    if (image.isHistoryEntry || !ref.read(desktopModeProvider)) {
      return stores.gallery.persistResult(image);
    }
    final target =
        isDailyAlbum(albumId) || ref.read(albumsProvider).exists(albumId)
        ? albumId
        : null;
    return stores.gallery.saveDesktopWork(
      image,
      stores.desktopOutput,
      albumId: target,
    );
  }

  /// 生成链路产出真实结果:前插并选中,同时落盘(原图/缩略图/参数快照)。
  ResultImage addResult({
    required Uint8List bytes,
    required int width,
    required int height,
    required int seed,
    ResultBadge badge = ResultBadge.none,
    GenerateState? input,
    ImageOperation? operation,

    /// 重绘产物的源图 id(供「按住对比」取原图);非重绘为 null。
    String? inpaintFrom,

    /// 这张在批次里的位置(-1 = 不是批次产物)。与 seed 一起决定这张图
    /// 将来还能不能复现,见 [ResultImage.batchIndex]。
    int batchIndex = -1,

    /// 是否顺带选中新图。并行出图时只有「画布正跟着的那条」才该抢选中 ——
    /// 后台某一条出完就把用户正看的图换掉,是并行最容易踩的坑。
    bool select = true,
    bool history = false,
    String? albumId,
  }) {
    final snap = input == null ? null : gallerySnapshotOf(input);
    final r = ResultImage(
      id: history ? 'history_${_seq++}' : 'gen${_seq++}',
      width: width,
      height: height,
      seed: seed,
      badge: badge,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      batchIndex: batchIndex,
      inpaintFrom: inpaintFrom,
      bytes: input == null
          ? bytes
          : withSectionLayout(bytes, input.composedSections),
      input: snap,
      operation: operation,
    );
    // 检索索引同帧写入(input 在内存,零 IO)
    if (snap != null) {
      ref.read(gallerySearchProvider.notifier).put(r.id, snap);
    }
    var list = [r, ...state.results];
    if (list.length > _keepBytesFor) {
      list = [
        for (var i = 0; i < list.length; i++)
          i < _keepBytesFor ? list[i] : list[i].stripped(),
      ];
    }
    state = state.copyWith(
      results: list,
      selectedId: select ? r.id : state.selectedId,
    );
    // 蒙版不再按图存盘:它跟着创作页的重绘状态走(见 InpaintJob.grid),
    // 所以这里也没有「产物继承源图蒙版」这回事了。
    final write = _saveOriginal(r, albumId: albumId);
    _writes[r.id] = write;
    // addResult 仍供旧调用方同步使用；错误由异步入库接口报告。
    unawaited(
      write.then(
        (_) => _writes.remove(r.id),
        onError: (Object _, StackTrace _) {},
      ),
    );
    _persistIndex();
    if (!history) unawaited(enforceCap());
    return r;
  }

  /// 所有生成/处理产物经此提交：先保存原图，再提交归属，最后按视角选中。
  Future<ResultImage> addResultToGallery({
    required Uint8List bytes,
    required int width,
    required int height,
    required int seed,
    required GallerySaveTarget target,
    ResultBadge badge = ResultBadge.none,
    GenerateState? input,
    ImageOperation? operation,
    String? inpaintFrom,
    int batchIndex = -1,
    bool select = true,
    bool Function()? canSelect,
    bool notify = true,
    ResultImage? retryResult,
    bool generated = false,
  }) async {
    final history = generated && ref.read(desktopModeProvider);
    final revision = _selectionRevision;
    if (retryResult != null &&
        !state.results.any((image) => image.id == retryResult.id)) {
      throw StateError('待保存的图片已被移除');
    }
    final r =
        retryResult ??
        addResult(
          bytes: bytes,
          width: width,
          height: height,
          seed: seed,
          badge: badge,
          input: input,
          operation: operation,
          inpaintFrom: inpaintFrom,
          batchIndex: batchIndex,
          select: false,
          history: history,
          albumId: target.albumId,
        );
    final store = ref.read(appStoresProvider).gallery;
    if (history) _pendingHistory.add(r.id);
    if (retryResult != null) {
      _writes[r.id] = _saveOriginal(r, albumId: target.albumId);
    }
    try {
      await _writes[r.id];
      await store.flushIndex();
    } catch (_) {
      _pendingHistory.remove(r.id);
      unawaited(_writes.remove(r.id)?.catchError((Object _) {}));
      rethrow;
    }
    if (!ref.mounted || !state.results.any((e) => e.id == r.id)) {
      _pendingHistory.remove(r.id);
      return r;
    }
    var displayId = r.id;
    var actual = target;
    if (history) {
      if (ref.read(desktopAutoSaveProvider)) {
        try {
          displayId = await saveHistoryToLibrary(r.id, target: target);
        } catch (_) {
          if (ref.mounted) {
            ref
                .read(genNoticeProvider.notifier)
                .show('已保留生图历史，自动保存到图库失败。可以点击「保存」重试。');
          }
        }
      }
      _pendingHistory.remove(r.id);
    } else if (target.albumId != null) {
      try {
        if (ref.read(desktopModeProvider) && isDailyAlbum(target.albumId)) {
          await ref
              .read(albumsProvider.notifier)
              .ensureDailyAlbum(target.albumId!);
        }
        await ref
            .read(albumsProvider.notifier)
            .organize({r.id}, {target.albumId!});
      } catch (_) {
        actual = const GallerySaveTarget.all();
        ref.read(genNoticeProvider.notifier).show(l10nNow.savedAllAlbumFailed);
      }
    }
    if (!ref.mounted) return r;
    final historyView = history && !ref.read(desktopAutoSaveProvider);
    if (historyView) displayId = r.id;
    final displayed = state.results.where((e) => e.id == displayId).firstOrNull;
    if (displayed == null) return r;
    final albums = ref.read(albumsProvider);
    final inScope =
        historyView ||
        (!displayed.isHistoryEntry &&
            albums.contains(ref.read(galleryBrowseAlbumProvider), displayId));
    if (history &&
        displayId != r.id &&
        !albums.contains(target.albumId, displayId)) {
      actual = const GallerySaveTarget.all();
    }
    if (select &&
        revision == _selectionRevision &&
        (canSelect?.call() ?? true)) {
      if (inScope) {
        this.select(displayId);
      } else {
        ref.read(galleryResultPreviewProvider.notifier).show(displayId, actual);
      }
    } else if (notify && !inScope) {
      ref.read(gallerySavedNoticeProvider.notifier).show(displayId, actual);
    }
    if (history) await enforceCap();
    return r;
  }

  /// History and its saved work have separate lifetimes. Repeated saves of
  /// the same history entry reuse the live work, including after a restart.
  Future<String> saveHistoryToLibrary(String id, {GallerySaveTarget? target}) {
    final GallerySaveTarget destination =
        target ?? ref.read(gallerySaveTargetProvider);
    return _serializeChange(() async {
      final source = state.results
          .where((r) => r.id == id && r.isHistoryEntry)
          .firstOrNull;
      if (source == null) throw StateError('这张历史图已不存在');
      final stores = ref.read(appStoresProvider);
      final albumId = destination.albumId;
      if (isDailyAlbum(albumId)) {
        await ref.read(albumsProvider.notifier).ensureDailyAlbum(albumId!);
      }
      final album = ref.read(albumsProvider).exists(albumId) ? albumId : null;
      final saved = state.results
          .where((r) => r.savedFromHistory == id)
          .firstOrNull;
      if (saved != null) {
        if (album != null &&
            !ref.read(albumsProvider).contains(album, saved.id)) {
          await ref.read(albumsProvider.notifier).organize({saved.id}, {album});
        }
        await stores.gallery.flushIndex();
        return saved.id;
      }
      final bytes = source.bytes ?? await stores.gallery.readImage(id);
      final input = source.input ?? await stores.gallery.readInput(id);
      if (bytes == null || (source.hasInput && input == null)) {
        throw StateError('无法读取历史原图或生成参数');
      }
      final work = ResultImage(
        id: 'gen${_seq++}',
        savedFromHistory: id,
        bytes: bytes,
        input: input,
        width: source.width,
        height: source.height,
        seed: source.seed,
        badge: source.badge,
        createdAt: source.createdAt,
        batchIndex: source.batchIndex,
        inpaintFrom: source.inpaintFrom,
        operation: source.operation,
        inpaintHistoryCleared: source.inpaintHistoryCleared,
      );
      try {
        await stores.gallery.saveDesktopWork(
          work,
          stores.desktopOutput,
          albumId: album,
          historyId: id,
        );
      } catch (_) {
        await stores.gallery.deleteResultFilesVerified([work.id]);
        rethrow;
      }
      state = state.copyWith(results: [work.stripped(), ...state.results]);
      _persistIndex();
      if (input != null) {
        ref.read(gallerySearchProvider.notifier).put(work.id, input);
      }
      await stores.gallery.flushIndex();
      if (album != null) {
        try {
          await ref.read(albumsProvider.notifier).organize({work.id}, {album});
        } catch (_) {
          ref
              .read(genNoticeProvider.notifier)
              .show(l10nNow.savedAllAlbumFailed);
        }
      }
      return work.id;
    });
  }

  /// Physical copies have their own ID, original PNG, thumbnail and parameter
  /// snapshot. Each destination gets one, without changing the canvas selection.
  Future<Set<String>> copyResults(
    Set<String> ids,
    Set<String> targets, {
    String? sourceAlbum,
  }) async {
    final stores = ref.read(appStoresProvider);
    final albums = ref.read(albumsProvider.notifier);
    final data = ref.read(albumsProvider);
    if (targets.isEmpty ||
        targets.contains(sourceAlbum) ||
        !targets.every(data.exists) ||
        !data.exists(sourceAlbum)) {
      throw StateError('请选择有效的其他图库');
    }
    final sources = state.results
        .where((r) => ids.contains(r.id) && data.contains(sourceAlbum, r.id))
        .toList();
    if (sources.isEmpty) throw StateError('所选图片已不存在，请重新选择');
    final revision = _clearRevision;
    final copies = <ResultImage>[];
    final destinations = <String, String>{};
    bool stillValid() =>
        ref.mounted &&
        revision == _clearRevision &&
        sources.every((r) => state.results.any((live) => live.id == r.id));
    try {
      await stores.gallery.idle;
      for (final source in sources) {
        if (!stillValid()) throw StateError('来源图片已变化，请重新复制');
        final bytes = source.bytes ?? await stores.gallery.readImage(source.id);
        final input = source.input ?? await stores.gallery.readInput(source.id);
        if (bytes == null || (source.hasInput && input == null)) {
          throw StateError('无法读取图片或生成参数，已停止复制');
        }
        for (final target in targets) {
          final copy = ResultImage(
            id: 'gen${_seq++}',
            width: source.width,
            height: source.height,
            seed: source.seed,
            badge: source.badge,
            createdAt: source.createdAt,
            batchIndex: source.batchIndex,
            bytes: bytes,
            input: input,
            inpaintFrom: source.inpaintFrom,
            inpaintHistoryCleared: source.inpaintHistoryCleared,
            favorite: source.favorite,
            hasInput: source.hasInput,
            operation: source.operation,
          );
          copies.add(copy);
          destinations[copy.id] = target;
          _persistIndex(); // Reserve IDs even if saving fails or is interrupted.
          await _saveOriginal(copy, albumId: target);
        }
      }
      if (!stillValid()) throw StateError('来源图片已变化，请重新复制');
      state = state.copyWith(results: [...copies.reversed, ...state.results]);
      _persistIndex();
      await stores.gallery.flushIndex();
      await albums.placeCopies(
        destinations,
        sources: sources.map((r) => r.id).toSet(),
        sourceAlbum: sourceAlbum,
      );
    } catch (error) {
      // Roll back only the fresh IDs. Originals and other albums are untouched.
      final removable = await stores.desktopOutput.deleteResults(copies);
      final removed = await stores.gallery.deleteResultFilesVerified(
        removable.toList(),
      );
      if (ref.mounted) {
        _removeResults(removed.toList());
        final known = state.results.map((r) => r.id).toSet();
        final remaining = copies.where(
          (r) => !removed.contains(r.id) && !known.contains(r.id),
        );
        state = state.copyWith(results: [...remaining, ...state.results]);
        _persistIndex();
        await stores.gallery.flushIndex();
      }
      rethrow;
    }
    for (final copy in copies) {
      if (copy.input != null) {
        ref.read(gallerySearchProvider.notifier).put(copy.id, copy.input!);
      }
    }
    // Release large cached inputs after durable writes, as for generated images.
    state = state.copyWith(
      results: [
        for (var i = 0; i < state.results.length; i++)
          i < _keepBytesFor ? state.results[i] : state.results[i].stripped(),
      ],
    );
    _persistIndex();
    await enforceCap();
    return copies.map((r) => r.id).toSet();
  }

  void _removeMemberships(List<String> ids) {
    unawaited(
      ref.read(albumsProvider.notifier).removeImages(ids.toSet()).catchError((
        Object _,
      ) {
        if (ref.mounted) {
          ref
              .read(genNoticeProvider.notifier)
              .show(l10nNow.deletedAlbumCleanupFailed);
        }
      }),
    );
    final preview = ref.read(galleryResultPreviewProvider);
    if (preview != null && ids.contains(preview.imageId)) {
      ref.read(galleryResultPreviewProvider.notifier).clear();
    }
  }

  /// 普通删除保留文件和归属。索引写失败时保留内存更改供重试。
  Future<Set<String>> deleteResults(List<String> ids, {DateTime? now}) async {
    // Reserve the user's selection intent before awaiting pending saves.
    if (ref.mounted && ids.contains(state.selectedId)) _selectionRevision++;
    try {
      return await _serializeChange(() async {
        if (!ref.mounted) return <String>{};
        final want = ids.toSet();
        final pending = [
          for (final id in want)
            if (_writes[id] != null) _writes[id]!,
        ];
        await Future.wait(pending);
        if (!ref.mounted) return <String>{};
        final store = ref.read(appStoresProvider).gallery;
        await store.idle;
        if (!ref.mounted) return <String>{};
        final images = state.results.where((r) => want.contains(r.id)).toList();
        // A failed initial save must be retried before discarding cached bytes.
        for (final image in images) {
          if (image.bytes != null &&
              !await store.imageFileForPreview(image.id).exists()) {
            await _saveOriginal(image);
          }
        }
        if (!ref.mounted) return <String>{};
        final moved = state.results
            .where((r) => want.contains(r.id))
            .map((r) => r.id)
            .toSet();
        _removeResults(
          moved.toList(),
          toTrash: true,
          deletedAt: now?.millisecondsSinceEpoch,
        );
        await store.flushIndex();
        return moved;
      });
    } catch (_) {
      if (ref.mounted) {
        ref.read(genNoticeProvider.notifier).show('回收站更改尚未保存，图片仍保留，请检查磁盘后重试');
      }
      return {};
    }
  }

  /// Reconstruct relative order through surviving neighbours, including other
  /// trashed entries. Copies may have old creation dates but a newer position.
  List<ResultImage> _restoredOrder(Set<String> restore) {
    final out = List<ResultImage>.of(state.results);
    final trashById = {for (final t in state.trash) t.image.id: t};
    // Undo deletion batches newest first. A later batch's neighbours already
    // exclude earlier deletions; reversing that sequence restores each anchor.
    final entries = state.trash;
    for (final t in entries) {
      if (out.any((r) => r.id == t.image.id)) continue;
      int anchor(String? id, bool next) {
        final seen = <String>{};
        while (id != null && seen.add(id)) {
          final at = out.indexWhere((r) => r.id == id);
          if (at >= 0) return at;
          final other = trashById[id];
          id = next ? other?.afterId : other?.beforeId;
        }
        return -1;
      }

      var at = anchor(t.afterId, true);
      if (at < 0) {
        final before = anchor(t.beforeId, false);
        if (before >= 0) at = before + 1;
      }
      if (at < 0) {
        at = out.indexWhere(
          (r) =>
              r.createdAt < t.image.createdAt ||
              (r.createdAt == t.image.createdAt &&
                  (int.tryParse(r.id.replaceFirst('gen', '')) ?? -1) <
                      (int.tryParse(t.image.id.replaceFirst('gen', '')) ?? -1)),
        );
      }
      out.insert(at < 0 ? out.length : at, t.image);
    }
    return [
      for (final r in out)
        if (!trashById.containsKey(r.id) || restore.contains(r.id)) r,
    ];
  }

  Future<int> restoreTrash(Iterable<String> ids) =>
      _serializeChange(() async {
        if (!ref.mounted) return 0;
        final want = ids.toSet();
        final back = state.trash
            .where((t) => want.contains(t.image.id))
            .toList();
        if (back.isEmpty) return 0;
        final store = ref.read(appStoresProvider).gallery;
        for (final t in back) {
          if (!await store.imageFileForPreview(t.image.id).exists()) {
            throw StateError('原图不存在，无法恢复；可以重试彻底删除以完成清理');
          }
        }
        if (ref.read(desktopModeProvider)) {
          for (final entry in back) {
            final image = entry.image;
            if (!image.isHistoryEntry &&
                store.publicOriginal(image.id) == null) {
              final album = ref
                  .read(albumsProvider)
                  .ofImage(image.id)
                  .firstOrNull;
              await _saveOriginal(image, albumId: album);
            }
          }
        }
        if (!ref.mounted) return 0;
        final results = _restoredOrder(want);
        state = state.copyWith(
          results: results,
          trash: [
            for (final t in state.trash)
              if (!want.contains(t.image.id)) t,
          ],
        );
        _persistIndex();
        await store.flushIndex();
        return back.length;
      }).then((count) async {
        if (count > 0 && ref.mounted) await enforceCap();
        return count;
      });

  Future<Set<String>> purgeTrash(Iterable<String> ids, {DateTime? expiredAt}) =>
      _serializeChange(() async {
        if (!ref.mounted) return <String>{};
        final want = ids.toSet();
        final images = [
          for (final t in state.trash)
            if (want.contains(t.image.id) &&
                (expiredAt == null ||
                    galleryDaysSince(t.deletedAt, expiredAt) >= kTrashKeepDays))
              t.image,
        ];
        if (images.isEmpty) return <String>{};
        if (ref.read(appStoresProvider).albums.readOnly) {
          throw StateError('图库数据需要恢复，暂时不能彻底删除');
        }
        final deleted = await _deleteFiles(images);
        if (!ref.mounted) return deleted;
        // Keep retryable trash records if membership persistence fails.
        await ref.read(albumsProvider.notifier).removeImages(deleted);
        if (!ref.mounted) return deleted;
        state = state.copyWith(
          trash: [
            for (final t in state.trash)
              if (!deleted.contains(t.image.id)) t,
          ],
        );
        ref.read(gallerySearchProvider.notifier).removeAll(deleted.toList());
        _persistIndex();
        await ref.read(appStoresProvider).gallery.flushIndex();
        return deleted;
      });

  Future<void> purgeExpiredTrash({DateTime? now}) async {
    if (!ref.mounted) return;
    final when = now ?? DateTime.now();
    final ids = [
      for (final t in state.trash)
        if (galleryDaysSince(t.deletedAt, when) >= kTrashKeepDays) t.image.id,
    ];
    if (ids.isEmpty) return;
    try {
      await purgeTrash(ids, expiredAt: when);
    } catch (_) {
      if (ref.mounted) {
        ref.read(genNoticeProvider.notifier).show('过期图片清理尚未完成，请稍后重试');
      }
    }
  }

  /// Export cleanup removes membership/index entries only after the original
  /// file is gone. A locked file remains in its original library for retry.
  Future<Set<String>> deleteResultsVerified(
    List<String> ids, {
    bool Function(String id)? canDelete,
  }) => _serializeChange(() async {
    if (!ref.mounted) return <String>{};
    final drop = ids.toSet();
    final images = state.results.where((r) => drop.contains(r.id)).toList();
    if (images.isEmpty) return {};
    if (drop.contains(state.selectedId)) _selectionRevision++;
    final deleted = await _deleteFiles(images, canDelete: canDelete);
    if (ref.mounted) _removeResults(deleted.toList());
    return deleted;
  });

  Future<Set<String>> _deleteFiles(
    List<ResultImage> images, {
    bool Function(String id)? canDelete,
  }) async {
    final stores = ref.read(appStoresProvider);
    await stores.gallery.idle;
    final works = images.where((r) => !r.isHistoryEntry).toList();
    final ready = await stores.gallery.preparePublicPurge(
      works.map((r) => r.id),
    );
    if (ready.isNotEmpty) {
      await stores.gallery.retainHistoryBeforePurge({
        for (final r in images)
          if ((r.isHistoryEntry || ready.contains(r.id)) &&
              canDelete?.call(r.id) != false)
            r.id,
      });
    }
    final managedDeleted = {
      for (final r in images)
        if (r.isHistoryEntry) r.id,
      if (ready.isNotEmpty)
        ...await stores.desktopOutput.deleteResults(
          works.where((r) => ready.contains(r.id)).toList(),
          canDelete: canDelete,
        ),
    };
    final deleted = await stores.gallery.deleteResultFilesVerified(
      managedDeleted.toList(),
      canDelete: canDelete,
    );
    return deleted;
  }

  void _removeResults(
    List<String> ids, {
    bool toTrash = false,
    int? deletedAt,
  }) {
    if (ids.isEmpty) return;
    final drop = ids.toSet();
    final keep = [
      for (final r in state.results)
        if (!drop.contains(r.id)) r,
    ];
    if (keep.length == state.results.length) return;
    // 不读取依赖本 provider 的 galleryViewProvider，避免循环依赖。
    final scope = ref.read(galleryBrowseAlbumProvider);
    final albums = ref.read(albumsProvider);
    final visible = state.results
        .where((r) => albums.contains(scope, r.id))
        .toList();
    final current = visible.any((r) => r.id == state.selectedId)
        ? state.selectedId
        : visible.firstOrNull?.id;
    var sel = state.selectedId;
    if (drop.contains(current) || drop.contains(sel)) {
      // 使用删除前的浏览集合，避免跨到其他图库或因索引平移跳回第一张。
      final at = visible.indexWhere((r) => r.id == current);
      sel = null;
      for (var i = at; i >= 0 && i < visible.length; i++) {
        if (!drop.contains(visible[i].id)) {
          sel = visible[i].id;
          break;
        }
      }
      if (sel == null) {
        for (var i = at - 1; i >= 0; i--) {
          if (!drop.contains(visible[i].id)) {
            sel = visible[i].id;
            break;
          }
        }
      }
      // 删除产生的新选择也优先于仍在异步入库的结果。
      _selectionRevision++;
    }
    final stamp = deletedAt ?? DateTime.now().millisecondsSinceEpoch;
    final trash = [
      if (toTrash)
        for (var i = 0; i < state.results.length; i++)
          if (drop.contains(state.results[i].id))
            TrashedImage(
              state.results[i].stripped(),
              stamp,
              position: i,
              beforeId: i == 0 ? null : state.results[i - 1].id,
              afterId: i + 1 == state.results.length
                  ? null
                  : state.results[i + 1].id,
            ),
      ...state.trash,
    ];
    state = GalleryState(results: keep, selectedId: sel, trash: trash);
    if (!toTrash) {
      ref.read(gallerySearchProvider.notifier).removeAll(ids);
      _removeMemberships(ids);
    } else {
      final preview = ref.read(galleryResultPreviewProvider);
      if (preview != null && drop.contains(preview.imageId)) {
        ref.read(galleryResultPreviewProvider.notifier).clear();
      }
    }
    _persistIndex();
  }

  /// 清理历史重绘输入，保留成品并使已打开的参数面板立即重新读取。
  Future<InpaintHistoryCleanupResult> clearInpaintHistory() async {
    bool canClear() => ref.mounted && !ref.read(generationProvider).busy;
    if (!canClear()) throw StateError('正在生成或保存图片，请完成后再清理');
    final result = await InpaintHistoryCleanup.forStores(
      ref.read(appStoresProvider),
    ).clear(canClear: canClear);
    if (!ref.mounted) return result;
    state = state.copyWith(
      trash: [
        for (final t in state.trash)
          result.clearedIds.contains(t.image.id)
              ? t.withImage(t.image.withoutInpaintHistory())
              : t,
      ],
      results: [
        for (final image in state.results)
          result.clearedIds.contains(image.id)
              ? image.withoutInpaintHistory()
              : image,
      ],
    );
    for (final id in result.clearedIds) {
      ref.invalidate(galleryInputProvider(id));
    }
    return result;
  }

  /// 清空图库(存储管理):内存态与盘上文件一并清,发号器保留不复用。
  Future<void> clearAll() async {
    _clearRevision++;
    final store = ref.read(appStoresProvider).gallery;
    final albums = ref.read(albumsProvider.notifier);
    _selectionRevision++;
    await deleteResultsVerified(
      state.results.where((r) => !r.isHistoryEntry).map((r) => r.id).toList(),
    );
    if (!ref.mounted) return;
    await purgeTrash(state.libraryTrash.map((t) => t.image.id).toList());
    if (!ref.mounted ||
        state.results.any((r) => !r.isHistoryEntry) ||
        state.libraryTrash.isNotEmpty) {
      throw StateError('部分图片或作品文件未能删除，请稍后重试');
    }
    if (state.results.isEmpty) ref.read(gallerySearchProvider.notifier).clear();
    await albums.clearAll();
    await store.flushIndex();
  }
}
