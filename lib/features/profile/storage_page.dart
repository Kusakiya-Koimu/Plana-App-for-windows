import '../../core/ui/settings_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/net/remote_image.dart';
import '../../core/store/app_stores.dart';
import '../../core/store/cache_sweep.dart';
import '../../core/store/inpaint_history_cleanup.dart';
import '../../core/store/storage_settings.dart';
import '../../core/store/storage_stats.dart';
import '../../core/theme/app_theme.dart';
import '../char_library/char_library.dart';
import '../gallery/gallery_state.dart';
import '../generate/generation_controller.dart' show generationProvider;
import '../generate/vibe_cache.dart';
import '../generate/widgets/common.dart' show confirmDialog, hintSnack;
import '../inspiration/codex/codex_providers.dart';
import '../inspiration/tag_library.dart';
import '../vibe_library/vibe_library.dart';
import 'widgets/settings_ui.dart';
import '../../l10n/l10n.dart';

/// 存储管理:占用一览、自动清理上限、一键清理。
class StoragePage extends ConsumerStatefulWidget {
  const StoragePage({super.key});

  @override
  ConsumerState<StoragePage> createState() => _StoragePageState();
}

class _CatSpec {
  const _CatSpec(this.keys, this.icon);

  /// 一行可以盖住多个扫描分类:占用取和,清理时逐个执行。
  /// 首个 key 兼作行 id(忙碌态与释放量都按它记)。
  final List<String> keys;
  final IconData icon;

  String get id => keys.first;
}

/// 免费重建的那几样:导入临时文件、在线图缓存、法典缓存。合成一行 ——
/// 没人需要知道它们在磁盘上分了几个目录。清理时顺带回收没人引用的参考图。
const _kCacheKeys = ['temp', 'imgCache', 'codexCache'];

/// 参考图仓绝大部分是作品参数快照引用的,算在图库那行:清空图库才放得掉。
const _kGalleryKeys = ['gallery', 'blobs'];

/// 「可清理」只此一组。合并看的是**重建代价**,不是目录结构:
/// - 头一行全是删了自动重建、不花钱也不花流量的,合成一条即可;
/// - 往下每一条的代价都不一样(重编码扣 Anlas / 重下 10.9 MB 模型 /
///   预览要重新做 / 作品和素材库直接不可恢复)。代价不同就得让人分开选,
///   不能为了少几行把它们捆成一键。
const _cleanable = <_CatSpec>[
  _CatSpec(_kCacheKeys, Icons.cached),
  _CatSpec(['inpaintHistory'], Icons.layers_clear_outlined),
  _CatSpec(['vibeEnc'], Icons.bolt_outlined),
  _CatSpec(['models'], Icons.hd_outlined),
  _CatSpec(['tagPrev'], Icons.lightbulb_outline),
  _CatSpec(_kGalleryKeys, Icons.photo_library_outlined),
  _CatSpec(['vibeLib'], Icons.palette_outlined),
  _CatSpec(['charLib'], Icons.person_outline),
];

class _StoragePageState extends ConsumerState<StoragePage> {
  StorageReport? _report = lastStorageReport;
  String? _busy; // 正在清理的分类 key
  bool _scanning = false;
  InpaintHistoryUsage? _inpaintHistory;
  String? _inpaintScanError;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _scanning = true);
    final rep = await _scanStorage();
    await _scanInpaintHistory();
    if (!mounted) return;
    setState(() {
      _report = rep;
      _scanning = false;
    });
  }

  Future<StorageReport> _scanStorage() {
    final stores = ref.read(appStoresProvider);
    final output = stores.desktopOutput;
    return scanStorage(
      desktopOutputRoots: [output.root, ...output.legacyRoots],
      historyDirectory: stores.gallery.historyDirectory,
    );
  }

  Future<void> _scanInpaintHistory() async {
    try {
      _inpaintHistory = await InpaintHistoryCleanup.forStores(
        ref.read(appStoresProvider),
      ).scan();
      _inpaintScanError = null;
    } catch (_) {
      _inpaintHistory = null;
      _inpaintScanError = '无法确认数据引用，请稍后重新扫描';
    }
  }

  /// 各分类占用之和(合并行按它取数)。
  int _bytesOf(StorageReport? rep, List<String> keys) {
    var sum = 0;
    for (final k in keys) {
      sum += k == 'inpaintHistory'
          ? _inpaintHistory?.releasableBytes ?? 0
          : rep?[k]?.bytes ?? 0;
    }
    return sum;
  }

  /// 清理动作前后各扫一次,提示释放量。
  Future<void> _run(List<String> keys, Future<void> Function() job) async {
    if (_busy != null) return;
    final before = _bytesOf(_report, keys);
    setState(() => _busy = keys.first);
    try {
      await job();
      // 等 store 的串行删除链走完再重扫,数字才准
      await ref.read(appStoresProvider).gallery.idle;
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final rep = await _scanStorage();
      await _scanInpaintHistory();
      if (!mounted) return;
      final freed = before - _bytesOf(rep, keys);
      setState(() {
        _report = rep;
        _busy = null;
      });
      hintSnack(
        context,
        freed > 0
            ? context.l10n.freedSize(fmtBytes(freed))
            : context.l10n.nothingToClean,
        icon: Icons.check_circle_outline,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = null);
      hintSnack(
        context,
        context.l10n.cleanFailed('$e'),
        icon: Icons.error_outline,
      );
    }
  }

  /// 改上限后立即触发各仓库裁剪,再刷新数字。
  Future<void> _applyCaps(
    StorageSettings Function(StorageSettings) change,
  ) async {
    await ref.read(storageSettingsProvider.notifier).patch(change);
    await ref.read(galleryProvider.notifier).enforceCap();
    await ref.read(vibeLibraryProvider.notifier).enforceCap();
    await ref.read(charLibraryProvider.notifier).enforceCap();
    await ref.read(appStoresProvider).gallery.idle;
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (mounted) await _refresh();
  }

  /// 孤儿参考图回收:活引用之外的 blob 才删,给个新鲜窗口防并发写。
  Future<void> _gcBlobs() async {
    final stores = ref.read(appStoresProvider);
    stores.flushNow();
    await Future.wait([
      stores.gallery.idle,
      stores.workspace.idle,
      stores.assistant.idle,
    ]);
    final live = <String>{
      ...await stores.workspace.liveRefs(),
      ...await stores.gallery.liveRefs(),
      ...await stores.assistant.liveRefs(),
      ...await stores.history.liveRefs(),
    };
    await stores.blobs.gc(live, minAge: const Duration(minutes: 5));
  }

  Future<void> _onAction(String key) async {
    final stores = ref.read(appStoresProvider);
    switch (key) {
      case 'inpaintHistory':
        await _clearInpaintHistory();
      // 合并行「缓存文件」:四样一起清。全是免费重建的,不必确认。
      case 'temp':
        await _run(const [..._kCacheKeys, 'blobs'], () async {
          await sweepPickerCache(minAge: Duration.zero);
          await RemoteImageStore.clear();
          await ref.read(codexServiceProvider).clearCache();
          await _gcBlobs();
        });
      case 'tagPrev':
        final n = _report?['tagPrev']?.count;
        final ok = await confirmDialog(
          context,
          title: context.l10n.clearTagPreviews,
          message: n == null
              ? context.l10n.clearTagPreviewsBody
              : context.l10n.clearTagPreviewsBodyN(n),
          confirmLabel: context.l10n.clear,
        );
        if (!ok) return;
        await _run([
          key,
        ], () => ref.read(tagLibraryProvider.notifier).clearLocalPreviews());
      case 'gallery':
        final n = ref
            .read(galleryProvider)
            .results
            .where((r) => !r.isHistoryEntry)
            .length;
        final ok = await confirmDialog(
          context,
          title: l10nNow.desktopClearAllGalleryData,
          message:
              '将删除全部 $n 张作品与参数快照，以及自建图库和封面，不可恢复。'
              '已保存到系统相册的图片不受影响。',
          confirmLabel: '清空',
        );
        if (!ok) return;
        // 快照没了,顺手清孤儿参考图;释放量把这部分也算进去
        await _run(_kGalleryKeys, () async {
          await ref.read(galleryProvider.notifier).clearAll();
          await stores.gallery.idle;
          await stores.albums.idle;
          await _gcBlobs();
        });
      case 'vibeEnc':
        final ok = await confirmDialog(
          context,
          title: context.l10n.clearEncodingCache,
          message: context.l10n.clearEncodingCacheBody,
          confirmLabel: context.l10n.clear,
        );
        if (!ok) return;
        await _run([key], () async {
          final cache = await ref.read(vibeCacheProvider.future);
          await cache.clear();
        });
      case 'vibeLib':
        final n = _report?['vibeLib']?.count;
        final ok = await confirmDialog(
          context,
          title: context.l10n.clearVibeLib,
          message: n == null
              ? context.l10n.clearVibeLibBody
              : context.l10n.clearVibeLibBodyN(n),
          confirmLabel: context.l10n.clear,
        );
        if (!ok) return;
        await _run([
          key,
        ], () => ref.read(vibeLibraryProvider.notifier).clearAll());
      case 'charLib':
        final n = _report?['charLib']?.count;
        final ok = await confirmDialog(
          context,
          title: context.l10n.clearCharRefLib,
          message: n == null
              ? context.l10n.clearCharRefLibBody
              : context.l10n.clearCharRefLibBodyN(n),
          confirmLabel: context.l10n.clear,
        );
        if (!ok) return;
        await _run([
          key,
        ], () => ref.read(charLibraryProvider.notifier).clearAll());
      case 'models':
        final ok = await confirmDialog(
          context,
          title: context.l10n.deleteUpscaleModels,
          message: context.l10n.deleteUpscaleModelsBody(
            fmtBytes(_report?['models']?.bytes ?? 0),
          ),
          confirmLabel: context.l10n.delete,
        );
        if (!ok) return;
        await _run([key], clearUpscaleModels);
    }
  }

  Future<void> _clearInpaintHistory() async {
    if (_busy != null || ref.read(generationProvider).busy) return;
    final ok = await confirmDialog(
      context,
      title: l10nNow.desktopCleanUpOriginalInpaintImagesAndMasks,
      message:
          '清理后，历史作品将不能查看“旧的”对比，也不能恢复当时的蒙版继续编辑。'
          '生成成品、提示词和普通生成设置会保留。\n\n'
          '当前工作台仍在使用，以及其他图片参数或 AI 助手共用的数据会保留。'
          '此操作不可恢复。',
      confirmLabel: '清理',
    );
    if (!ok || !mounted) return;
    setState(() => _busy = 'inpaintHistory');
    try {
      final result = await ref
          .read(galleryProvider.notifier)
          .clearInpaintHistory();
      final rep = await _scanStorage();
      await _scanInpaintHistory();
      if (!mounted) return;
      setState(() {
        _report = rep;
        _busy = null;
      });
      final extra = result.failedIds.isNotEmpty
          ? '；部分数据未清理，请重试'
          : result.reclamationDeferred
          ? '；正在使用的数据已保留'
          : '';
      hintSnack(
        context,
        '已清理 ${result.clearedIds.length} 条重绘历史，释放 ${fmtBytes(result.releasedBytes)}$extra',
        icon: Icons.check_circle_outline,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = null);
      hintSnack(context, '清理失败：$error', icon: Icons.error_outline);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rep = _report;
    final generating = ref.watch(
      generationProvider.select((pool) => pool.busy),
    );
    return SettingsScaffold(
      appBar: AppBar(
        title: Text(context.l10n.storage),
        actions: [
          IconButton(
            onPressed: _scanning ? null : _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: context.l10n.rescan,
          ),
        ],
      ),
      body: rep == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
                children: [
                  const SettingsPageHeader(),
                  _TotalCard(report: rep, scanning: _scanning),
                  const SizedBox(height: 16),
                  SettingsLabel(context.l10n.autoCleanLimits),
                  _CapsCard(onPatch: _applyCaps),
                  const SizedBox(height: 16),
                  SettingsLabel(context.l10n.cleanable),
                  SettingsCard(
                    children: [
                      for (final spec in _cleanable)
                        _CleanRow(
                          spec: spec,
                          bytes: _bytesOf(rep, spec.keys),
                          busy: _busy == spec.id,
                          enabled:
                              _busy == null &&
                              (spec.id != 'inpaintHistory' ||
                                  (!generating && _inpaintHistory != null)),
                          hasContent: spec.id == 'inpaintHistory'
                              ? (_inpaintHistory?.count ?? 0) > 0
                              : null,
                          description: spec.id == 'inpaintHistory'
                              ? _inpaintScanError ??
                                    (generating
                                        ? '生成或保存完成后可清理'
                                        : '${_inpaintHistory?.count ?? 0} 条历史 · 仅显示可释放空间\n工作台及其他地方共用的数据会保留')
                              : null,
                          onAction: () => _onAction(spec.id),
                        ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.report, required this.scanning});

  final StorageReport report;
  final bool scanning;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return SettingsCard(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10nNow.desktopAppStorageUsage,
                      style: context.texts.bodySmall!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fmtBytes(report.appBytes),
                      style: context.texts.headlineSmall!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10nNow.appDataAndCacheHint,
                      style: context.texts.bodySmall!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      children: [
                        if (report['history'] case final history?
                            when history.bytes > 0)
                          Text(
                            '${context.l10n.generationHistory} ${fmtBytes(history.bytes)}',
                            style: context.texts.labelSmall!.copyWith(
                              color: scheme.outline,
                            ),
                          ),
                        Text(
                          context.l10n.otherSize(fmtBytes(report.otherBytes)),
                          style: context.texts.labelSmall!.copyWith(
                            color: scheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (scanning)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
        ),
        if (report['outputs'] case final outputs?) ...[
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: Text(context.l10n.worksDirectory),
            trailing: Text(
              fmtBytes(outputs.bytes),
              style: context.texts.titleMedium,
            ),
          ),
        ],
      ],
    );
  }
}

class _CapsCard extends ConsumerWidget {
  const _CapsCard({required this.onPatch});

  final Future<void> Function(StorageSettings Function(StorageSettings))
  onPatch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s =
        ref.watch(storageSettingsProvider).value ?? const StorageSettings();
    return SettingsCard(
      children: [
        _CapRow(
          label: context.l10n.catGallery,
          unit: context.l10n.unitImages,
          value: s.galleryCap,
          onChanged: (v) => onPatch((x) => x.copyWith(galleryCap: v)),
        ),
        _CapRow(
          label: context.l10n.vibeLibrary,
          unit: context.l10n.unitItems,
          value: s.vibeCap,
          onChanged: (v) => onPatch((x) => x.copyWith(vibeCap: v)),
        ),
        _CapRow(
          label: context.l10n.catCharLib,
          unit: context.l10n.unitImages,
          value: s.charRefCap,
          onChanged: (v) => onPatch((x) => x.copyWith(charRefCap: v)),
        ),
      ],
    );
  }
}

/// 上限行:点按弹输入框,自定义数字或设为无上限。
class _CapRow extends StatelessWidget {
  const _CapRow({
    required this.label,
    required this.unit,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String unit;
  final int value;
  final ValueChanged<int> onChanged;

  Future<void> _edit(BuildContext context) async {
    final ctl = TextEditingController(text: value > 0 ? '$value' : '');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.capOf(label)),
        content: TextField(
          controller: ctl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(suffixText: unit),
          onSubmitted: (v) =>
              Navigator.of(ctx).pop(int.tryParse(v.trim()) ?? 0),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(0),
            child: Text(context.l10n.noLimit),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(ctx).pop(int.tryParse(ctl.text.trim()) ?? 0),
            child: Text(context.l10n.ok),
          ),
        ],
      ),
    );
    if (result != null) onChanged(result.clamp(0, 999999));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return InkWell(
      onTap: () => _edit(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: context.texts.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              value > 0 ? '$value $unit' : context.l10n.noLimit,
              style: value > 0
                  ? mono(context, size: 13, color: scheme.onSurfaceVariant)
                  : context.texts.bodySmall!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
            ),
            const SizedBox(width: 5),
            Icon(Icons.edit_outlined, size: 15, color: scheme.outline),
          ],
        ),
      ),
    );
  }
}

class _CleanRow extends StatelessWidget {
  const _CleanRow({
    required this.spec,
    required this.bytes,
    required this.busy,
    required this.enabled,
    required this.onAction,
    this.description,
    this.hasContent,
  });

  final _CatSpec spec;
  final int bytes;
  final bool busy;
  final bool enabled;
  final VoidCallback onAction;
  final String? description;
  final bool? hasContent;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final canAct = enabled && (hasContent ?? bytes > 0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
      child: Row(
        children: [
          Icon(spec.icon, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _catLabel(context.l10n, spec),
                  style: context.texts.bodyMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (description != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    description!,
                    style: context.texts.bodySmall!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            fmtBytes(bytes),
            style: mono(context, size: 12, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(width: 4),
          SizedBox(
            height: 32,
            width: 64,
            child: busy
                ? const Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : TextButton(
                    onPressed: canAct ? onAction : null,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                    child: Text(_catAction(context.l10n, spec)),
                  ),
          ),
        ],
      ),
    );
  }
}

String _catLabel(AppLocalizations l, _CatSpec spec) => switch (spec.id) {
  'temp' => l.catCache,
  'inpaintHistory' =>
    l.localeName == 'en' ? 'Inpaint originals and masks' : '历史重绘原图与蒙版',
  'vibeEnc' => l.catVibeEnc,
  'models' => l.catModels,
  'tagPrev' => l.catTagPrev,
  'gallery' => l.catGallery,
  'vibeLib' => l.vibeLibrary,
  'charLib' => l.catCharLib,
  _ => spec.id,
};

String _catAction(AppLocalizations l, _CatSpec spec) => switch (spec.id) {
  'temp' || 'inpaintHistory' => l.actClean,
  'models' => l.delete,
  _ => l.clear,
};
