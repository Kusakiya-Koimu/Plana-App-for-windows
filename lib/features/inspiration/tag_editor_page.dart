import '../../l10n/l10n.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/bot_session_store.dart';
import '../../core/net/backend_client.dart';
import '../../core/net/remote_image.dart';
import '../../core/platform/desktop.dart';
import '../../core/store/ui_prefs.dart';
import '../../core/util/nai_tokenizer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/image_drop.dart';
import '../../core/util/image_pick.dart';
import '../gallery/gallery_state.dart';
import '../gallery/widgets/gallery_grid_sheet.dart';
import '../generate/generate_state.dart';
import '../generate/style_recipes.dart';
import '../generate/widgets/common.dart'
    show ExpandBody, confirmDialog, hintSnack, measureText, sharedAxisRoute;
import 'artist_models.dart';
import 'external/oc_sources.dart' show OcSource;
import 'public_tags.dart';
import 'tag_library.dart';
import 'tag_models.dart';
import 'tag_preview_gen.dart';

// One editor per window, including calls from the embedded inspiration pane.
// Rapid/repeated invocations must not leave stacked modal barriers behind.
final _openTagEditors = Expando<Future<void>>('tag-editors');

Future<void> showTagEditor(
  BuildContext context, {
  required TagCategory cat,
  TagEntry? edit,
  TagDraft? draft,
  List<TagCategory>? categories,
  String? lastPageKey,
  bool allowNegativeOnly = false,
  OcSource? externalSource,
  ValueChanged<TagEntry>? onSaved,
}) {
  void saved(TagEntry? entry) {
    if (entry != null) onSaved?.call(entry);
  }

  final desktop = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(desktopModeProvider);
  if (!desktop) {
    return Navigator.of(context)
        .push<TagEntry>(
          sharedAxisRoute(
            TagEditorPage(
              cat: cat,
              edit: edit,
              draft: draft,
              categories: categories,
              lastPageKey: lastPageKey,
              allowNegativeOnly: allowNegativeOnly,
              externalSource: externalSource,
            ),
          ),
        )
        .then(saved);
  }
  final navigator = Navigator.of(context, rootNavigator: true);
  final existing = _openTagEditors[navigator];
  if (existing != null) return existing;
  final opened = showDialog<TagEntry>(
    context: context,
    useRootNavigator: true,
    requestFocus: true,
    barrierDismissible: false,
    builder: (_) => Dialog(
      key: const ValueKey('tag-editor-dialog'),
      constraints: const BoxConstraints(maxWidth: 920, maxHeight: 680),
      insetPadding: const EdgeInsets.all(24),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 920,
        height: 680,
        child: TagEditorPage(
          cat: cat,
          edit: edit,
          draft: draft,
          floating: true,
          categories: categories,
          lastPageKey: lastPageKey,
          allowNegativeOnly: allowNegativeOnly,
          externalSource: externalSource,
        ),
      ),
    ),
  );
  final result = opened
      .then(saved)
      .whenComplete(() => _openTagEditors[navigator] = null);
  _openTagEditors[navigator] = result;
  return result;
}

/// 新建时预填的名字和正负向(创作页「存到灵感库」带进来的)。
typedef TagDraft = ({
  String name,
  String positive,
  String negative,
  List<String> tags,
});

/// 折叠式条目编辑器(创建/编辑统一,4 分类字段差异由配置驱动;
/// UI 框架对齐设计稿 handoff 的手风琴方案,配色走 app 主题):
/// 头部(返回/图标块/标题/已发布 chip/创建态进度环)→ 校验横幅 →
/// 手风琴字段卡(名称+编号+别名 / 提示词+导入+粘贴+token / 预览图 / 标签)
/// → 编辑态管理动作行 → 底部按钮矩阵。
/// 必填未齐时主按钮视觉禁用但可点(点了亮校验并展开缺失卡);
/// 收藏副本(favorited)内容只读、仅标签可改。
class TagEditorPage extends ConsumerStatefulWidget {
  const TagEditorPage({
    super.key,
    required this.cat,
    this.edit,
    this.draft,
    this.floating = false,
    this.categories,
    this.lastPageKey,
    this.allowNegativeOnly = false,
    this.externalSource,
  }) : assert(externalSource == null || edit != null);

  final TagCategory cat;
  final TagEntry? edit;
  final bool floating;
  final List<TagCategory>? categories;
  final String? lastPageKey;
  final bool allowNegativeOnly;
  final OcSource? externalSource;
  bool get external => externalSource != null;

  /// 新建时预填;[edit] 不为 null 时不看它。
  final TagDraft? draft;

  @override
  ConsumerState<TagEditorPage> createState() => _TagEditorPageState();
}

/// 预览槽:既有引用(http URL / 本机路径)或本轮新图字节。
class _Slot {
  String? ref;
  Uint8List? bytes;

  bool get filled => bytes != null || (ref?.isNotEmpty ?? false);

  void clear() {
    ref = null;
    bytes = null;
  }
}

class _TagEditorPageState extends ConsumerState<TagEditorPage> {
  final _categoryMenu = MenuController();
  late TagCategory _category = widget.cat;
  TagCategoryDef get _def => tagCategoryDef(_category);
  late final TagEntry? _edit = widget.edit;
  late final bool _isEdit = _edit != null;
  bool get _locked => widget.external || _edit?.origin == TagOrigin.favorited;
  late final String _entryId = _edit?.id ?? TagLibrary.newId(_category);

  late final _name = TextEditingController(
    text: _edit?.name ?? widget.draft?.name ?? '',
  );
  late final _positive = TextEditingController(
    text: _edit?.positive ?? widget.draft?.positive ?? '',
  );
  late final _negative = TextEditingController(
    text: _edit?.negative ?? widget.draft?.negative ?? '',
  );
  late final List<String> _aliases = [...?_edit?.aliases];
  late final Set<String> _tags = {
    ...?((widget.external
            ? ref.read(tagLibraryProvider).value?.externalTags[_entryId]
            : null) ??
        _edit?.tags ??
        widget.draft?.tags),
  };

  /// 适用模型(仅画风)。空 = 通用 —— 这是默认档,不是"没填完"。
  late final Set<String> _models = {...?_edit?.models};

  /// 推荐参数(仅画风),从创作页当前那张画布导入。
  late StyleRecipe? _recipe = _edit?.recipe;

  int get _slotCount => !_hasPreview
      ? 0
      : _category == TagCategory.artist
      ? 4
      : 1;
  List<_Slot> get _slots => _allSlots.take(_slotCount).toList();
  _Slot? get _coverSlot {
    final slots = _slots;
    if (_cover < slots.length && slots[_cover].filled) return slots[_cover];
    return slots.where((slot) => slot.filled).firstOrNull;
  }

  late final List<_Slot> _allSlots = List.generate(4, (i) {
    final s = _Slot();
    final prev = _edit?.previews ?? const [];
    if (i < prev.length) s.ref = prev[i];
    return s;
  });

  String? _open = 'name';
  int _cover = 0; // 画师四格的封面槽(保存时排到首位,发布传封面图)
  bool _showNegative = false;
  bool _showAliases = false;
  bool _validationVisible = false;
  bool _busy = false;

  int? _genIndex;
  (int, int)? _genProgress;

  bool get _hasPreview => _def.hasPreview;
  bool get _canGenerate =>
      _category == TagCategory.character || _category == TagCategory.artist;
  bool get _generating => _genIndex != null;

  bool get _nameOk => _name.text.trim().isNotEmpty;
  bool get _positiveOk => _positive.text.trim().isNotEmpty;
  bool get _negativeOnlyAllowed =>
      widget.allowNegativeOnly ||
      (_edit != null && _edit.positive.isEmpty && _edit.negative.isNotEmpty);
  bool get _promptOk =>
      _positiveOk || (_negativeOnlyAllowed && _negative.text.trim().isNotEmpty);
  bool get _canSave => _locked || (_nameOk && _promptOk);

  @override
  void initState() {
    super.initState();
    _showNegative = _negative.text.trim().isNotEmpty;
    _showAliases = _aliases.isNotEmpty;
    // 必填联动进度环/校验态
    _name.addListener(() => setState(() {}));
    _positive.addListener(() => setState(() {}));
    if (_negativeOnlyAllowed) _negative.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _positive.dispose();
    _negative.dispose();
    super.dispose();
  }

  /// NAI 口径的 token 数(同创作页角色卡的读数);空着算 0。
  int _tokens(String s) => s.trim().isEmpty
      ? 0
      : totalPromptTokens(ref.watch(naiTokenizerProvider).value, main: s);

  // ---- 构建与保存 ----

  /// 落盘内存字节 → 路径,拼出最终 previews(封面槽排首位,空槽跳过)。
  /// 存为副本(forId ≠ 本条目)时,本机文件引用也复制一份——
  /// 否则与原条目共用文件,原条目删除会连带毁掉副本预览。
  Future<List<String>> _buildPreviews(String forId) async {
    final slots = [
      ..._slots,
      // A character has one editable cover, but a saved form can also have
      // alternate previews. Editing its name or prompt preserves those files.
      if (_category == TagCategory.character && _edit != null)
        for (final path in _edit.previews.skip(1)) _Slot()..ref = path,
    ];
    final order = [
      if (_cover < slots.length) _cover,
      for (var i = 0; i < slots.length; i++)
        if (i != _cover) i,
    ];
    final out = <String>[];
    final cover = _coverSlot;
    for (final i in order) {
      final s = slots[i];
      var bytes = s.bytes;
      final r = s.ref;
      // An imported style can have several URL previews. A newly promoted
      // one needs a local file just like an uploaded cover.
      if (bytes == null &&
          identical(s, cover) &&
          r != null &&
          r.startsWith('http') &&
          r != _edit?.previewUrl) {
        bytes = await fetchRemoteImageBytes(r);
      }
      if (bytes == null &&
          forId != _entryId &&
          r != null &&
          r.isNotEmpty &&
          !r.startsWith('http')) {
        try {
          bytes = await File(r).readAsBytes();
        } catch (_) {}
      }
      if (bytes != null) {
        out.add(await TagLibrary.savePreviewBytes(forId, i, bytes));
      } else if (r?.isNotEmpty ?? false) {
        out.add(r!);
      }
    }
    return out;
  }

  Future<TagEntry> _buildEntry({
    String? id,
    String? name,
    TagOrigin? origin,
  }) async {
    final eid = id ?? _entryId;
    return TagEntry(
      id: eid,
      category: _category,
      name: name ?? _name.text.trim(),
      positive: _positive.text.trim(),
      negative: _negative.text.trim(),
      aliases: _def.key == TagCategory.character ? [..._aliases] : const [],
      tags: _tags.toList()..sort(),
      models: _category == TagCategory.artist
          ? normalizeArtistModels(_models.toList())
          : const [],
      origin: origin ?? _edit?.origin ?? TagOrigin.local,
      favorite: eid == _edit?.id ? _edit?.favorite : null,
      publicId: origin == TagOrigin.local ? null : _edit?.publicId,
      previews: await _buildPreviews(eid),
      createdAt: _edit?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
      createdBy: _edit?.createdBy,
      recipe: _category == TagCategory.artist ? _recipe : null,
      extra: _edit?.extra ?? const {},
    );
  }

  /// 点主按钮但必填未齐:亮出校验并展开第一个缺失卡。
  bool _guardValidation() {
    if (_canSave) return false;
    setState(() {
      _validationVisible = true;
      _open = !_nameOk ? 'name' : 'prompt';
    });
    return true;
  }

  Future<void> _run(Future<void> Function() op) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await op();
    } on BackendException catch (e) {
      if (mounted) hintSnack(context, e.message, icon: Icons.error_outline);
    } catch (e) {
      if (mounted) hintSnack(context, '$e', icon: Icons.error_outline);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<TagEntry> _persistEntry() async {
    final library = ref.read(tagLibraryProvider.notifier);
    final entry = await _buildEntry();
    await library.upsert(entry, requirePersistence: true);
    return entry;
  }

  Future<void> _saveLocal() async {
    if (_guardValidation()) return;
    await _run(() async {
      final entry = await _persistEntry();
      if (!mounted) return;
      _rememberCategory();
      Navigator.pop(context, entry);
      hintSnack(
        context,
        context.l10n.savedLabel,
        icon: Icons.check_circle_outline,
      );
    });
  }

  void _rememberCategory() {
    final key = widget.lastPageKey;
    if (key == null || _isEdit) return;
    ref.read(uiPrefsProvider.notifier).setLastPage(key, _def.webId);
  }

  bool get _switchable =>
      !_isEdit &&
      !_busy &&
      !_generating &&
      (widget.categories?.length ?? 0) > 1;

  /// 新建时原位切换类别。保留名称、正负向、标签与预览槽；无图类别不保存预览。
  Future<void> _pickMobileCategory() async {
    final cats = widget.categories!;
    final picked = await showModalBottomSheet<TagCategory>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheet) => _CategoryPickSheet(cats: cats, current: _category),
    );
    if (picked != null && mounted) _switchCategory(picked);
  }

  void _switchCategory(TagCategory picked) {
    if (picked == _category) return;
    setState(() {
      _category = picked;
      _cover = 0;
    });
  }

  /// favorited:内容锁定,仅保存标签改动。
  Future<void> _saveTagsOnly() async {
    await _run(() async {
      final source = _edit!;
      final entry = source.copyWith(
        tags: _tags.toList()..sort(),
        models: normalizeArtistModels(_models.toList()),
        recipe: _recipe ?? TagEntry.clearRecipe,
      );
      final library = ref.read(tagLibraryProvider.notifier);
      if (widget.external) {
        await library.saveExternalTags(source, entry.tags);
      } else {
        await library.upsert(entry, requirePersistence: true);
      }
      if (!mounted) return;
      Navigator.pop(context, entry);
      hintSnack(
        context,
        context.l10n.savedLabel,
        icon: Icons.check_circle_outline,
      );
    });
  }

  Future<String?> _coverPreviewBase64(
    TagEntry entry, {
    bool publishing = false,
  }) async {
    final cover = entry.previewUrl;
    if (cover == null) return null;
    if (cover.startsWith('http')) {
      return publishing
          ? base64Encode(await fetchRemoteImageBytes(cover))
          : null;
    }
    final file = File(cover);
    if (!publishing && !await file.exists()) return null;
    return base64Encode(await file.readAsBytes());
  }

  /// 发布前提醒。**按类目分文案**,对齐 web `PublishGuidelinesDialog` ——
  /// 原先是一份「内容为本人创作/提示词不含违规/发布后所有用户可见」的通用话术,
  /// 三条都对,但没一条告诉用户**这一类**具体该怎么整理,读完还是不知道该改什么。
  ///
  /// 措辞跟着 app 自己的类目名走:web 那边叫「画师串」,app 一路叫「画风」,
  /// 提醒里跟着叫画风,免得弹窗自造一个用户在别处没见过的词。
  Future<bool> _publishGuidelines() {
    final isChar = _category == TagCategory.character;
    final bullets = isChar
        ? const [
            '必须是原创角色(OC),请勿上传二创 / 同人角色',
            '仅保留与角色外貌相关的提示词(服装 / 发型 / 瞳色等),'
                '请去除场景 / 背景 / 动作等无关内容',
            '尽量避免明显 R18 / 裸露描写,保持适度',
          ]
        : const [
            '请先自行测试过画风效果,确认品质后再发布',
            '未经原作者授权请勿搬运他人发布的画风',
            '剔除与画风无关的 tag(角色 / 动作 / 构图等),仅描述画风',
          ];
    final name = _name.text.trim();
    return confirmDialog(
      context,
      title: isChar ? '发布到公共角色库' : '发布到公共画风库',
      message: [
        '发布前请阅读以下规范\n',
        for (final b in bullets) '· $b',
        if (name.isNotEmpty) '\n即将发布:$name',
      ].join('\n'),
      confirmLabel: '我已确认,发布',
      danger: false, // 发布不毁数据,别用红底吓人
    );
  }

  /// 创建态「保存并发布」:发布成功后本地落 created 副本(对齐 web)。
  Future<void> _publish() async {
    if (_guardValidation()) return;
    final session = ref.read(botSessionProvider).value;
    if (session == null) {
      hintSnack(
        context,
        l10nNow.desktopPublishingRequiresBotAuthorization,
        icon: Icons.cloud_off_outlined,
      );
      return;
    }
    if (!_slots.any((s) => s.filled)) {
      hintSnack(
        context,
        l10nNow.desktopAddAPreviewImageBeforePublishing,
        icon: Icons.image_not_supported_outlined,
      );
      setState(() => _open = 'preview');
      return;
    }
    if (!await _publishGuidelines()) return;
    await _run(() async {
      final client = ref.read(backendClientProvider);
      final library = ref.read(tagLibraryProvider.notifier);
      final local = await _persistEntry();
      if (!mounted) return;
      _rememberCategory();
      late final TagEntry entry;
      try {
        final preview = await _coverPreviewBase64(local, publishing: true);
        if (local.category == TagCategory.character) {
          final id = await client.createPublicOc(
            sessionId: session.sessionId,
            zhName: local.name,
            aliases: local.aliases,
            tagGroup: local.positive,
            negativePrompt: local.negative,
            previewBase64: preview,
            createdBy: session.botUserId,
          );
          entry = local.copyWith(origin: TagOrigin.created, publicId: id);
        } else {
          final result = await client.createPublicArtist(
            sessionId: session.sessionId,
            name: local.name,
            artistString: local.positive,
            negative: local.negative,
            previewBase64: preview,
            addedBy: session.botUserId,
            models: local.models,
            recipe: local.recipe?.toJson(),
          );
          entry = local.copyWith(
            origin: TagOrigin.created,
            publicId: result.id,
            name: result.name,
          );
        }
      } catch (error) {
        if (mounted) _finishPublicSave(local, error: error);
        return;
      }
      await library.upsert(entry, requirePersistence: true);
      if (!mounted) return;
      _finishPublicSave(entry, published: true);
    });
  }

  /// 先提交本机版本。公共库请求失败时仍可重开条目，再同步已落盘的封面。
  Future<void> _syncPublic() async {
    if (_guardValidation()) return;
    final session = ref.read(botSessionProvider).value;
    await _run(() async {
      final client = ref.read(backendClientProvider);
      final entry = await _persistEntry();
      if (!mounted) return;
      if (session == null) {
        _finishPublicSave(
          entry,
          error: l10nNow.desktopSyncRequiresBotAuthorization,
        );
        return;
      }
      try {
        final preview = await _coverPreviewBase64(entry);
        if (entry.category == TagCategory.character) {
          await client.updatePublicOc(
            sessionId: session.sessionId,
            enName: entry.publicId!,
            zhName: entry.name,
            aliases: entry.aliases,
            tagGroup: entry.positive,
            negativePrompt: entry.negative,
            previewBase64: preview,
          );
        } else {
          await client.updatePublicArtist(
            sessionId: session.sessionId,
            id: entry.publicId!,
            artistString: entry.positive,
            negative: entry.negative,
            previewBase64: preview,
            models: entry.models,
            recipe: entry.recipe?.toJson() ?? const {},
          );
        }
      } catch (error) {
        if (mounted) _finishPublicSave(entry, error: error);
        return;
      }
      if (mounted) _finishPublicSave(entry);
    });
  }

  void _finishPublicSave(
    TagEntry entry, {
    Object? error,
    bool published = false,
  }) {
    if (error == null) ref.invalidate(publicTagsProvider(entry.category));
    Navigator.pop(context, entry);
    if (error != null) {
      final reason = error is BackendException
          ? error.message
          : error.toString();
      hintSnack(
        context,
        l10nNow.tagSavedLocallySyncFailed(reason),
        icon: Icons.cloud_off_outlined,
      );
    } else {
      hintSnack(
        context,
        published
            ? l10nNow.desktopPublishedToThePublicLibrary
            : l10nNow.desktopSavedAndSynced,
        icon: published ? Icons.public : Icons.cloud_done_outlined,
      );
    }
  }

  /// 将公共条目另存为可独立编辑的本地副本。
  Future<void> _saveAsCopy() async {
    if (_guardValidation()) return;
    await _run(() async {
      final lib = ref.read(tagLibraryProvider.notifier);
      final TagEntry entry;
      if (widget.external) {
        entry = await lib.saveExternalCopy(_edit!, _tags.toList()..sort());
      } else {
        entry = await _buildEntry(
          id: TagLibrary.newId(_category),
          name: lib.uniqueName(_category, _name.text.trim()),
          origin: TagOrigin.local,
        );
        await lib.upsert(entry, requirePersistence: true);
      }
      if (!mounted) return;
      Navigator.pop(context, entry);
      hintSnack(
        context,
        l10nNow.desktopSavedAsALocalCopy,
        icon: Icons.file_copy_outlined,
      );
    });
  }

  Future<void> _unpublish() async {
    final edit = _edit!;
    final ok = await confirmDialog(
      context,
      title: l10nNow.desktopUnpublishFromThePublicLibrary,
      message: '将从公共库撤回「${edit.name}」,本地保留一份可继续编辑的副本。',
      confirmLabel: '撤回',
    );
    if (!ok || !mounted) return;
    final session = ref.read(botSessionProvider).value;
    if (session == null) {
      hintSnack(
        context,
        l10nNow.desktopBotAuthorizationRequired,
        icon: Icons.cloud_off_outlined,
      );
      return;
    }
    await _run(() async {
      final client = ref.read(backendClientProvider);
      try {
        if (_category == TagCategory.character) {
          await client.deletePublicOc(session.sessionId, edit.publicId!);
        } else {
          await client.deletePublicArtist(session.sessionId, edit.publicId!);
        }
      } on BackendException catch (e) {
        if (e.status != 404) rethrow;
      }
      await ref
          .read(tagLibraryProvider.notifier)
          .upsert(
            edit.copyWith(
              origin: TagOrigin.local,
              publicId: TagEntry.clearPublicId,
            ),
          );
      ref.invalidate(publicTagsProvider(_category));
      if (!mounted) return;
      Navigator.pop(context);
      hintSnack(
        context,
        l10nNow.desktopUnpublishedTheLocalCopyIsSaved,
        icon: Icons.undo,
      );
    });
  }

  /// 转让所有者:说明 + ID 输入 + 红色确认,单弹窗完成。
  Future<void> _transfer() async {
    final edit = _edit!;
    final input = TextEditingController();
    final target = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.manage_accounts_outlined,
              size: 20,
              color: context.scheme.primary,
            ),
            const SizedBox(width: 8),
            Text(l10nNow.desktopTransferOwnership),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                text: '把「${edit.name}」的所有权转让给其他用户,转让后你将',
                children: [
                  TextSpan(
                    text: '失去管理权',
                    style: TextStyle(
                      color: context.scheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const TextSpan(text: '(不能再编辑/撤回此条目)。'),
                ],
              ),
              style: context.texts.bodySmall!.copyWith(height: 1.5),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: input,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                isDense: true,
                labelText: l10nNow.desktopNewOwnerIDQQNumber,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          ValueListenableBuilder(
            valueListenable: input,
            builder: (context, v, _) => FilledButton(
              onPressed: v.text.trim().isEmpty
                  ? null
                  : () => Navigator.pop(context, v.text.trim()),
              style: FilledButton.styleFrom(
                backgroundColor: context.scheme.error,
                foregroundColor: context.scheme.onError,
              ),
              child: Text(l10nNow.desktopConfirmTransfer),
            ),
          ),
        ],
      ),
    );
    input.dispose();
    if (target == null || target.isEmpty || !mounted) return;
    final session = ref.read(botSessionProvider).value;
    if (session == null) {
      hintSnack(
        context,
        l10nNow.desktopBotAuthorizationRequired,
        icon: Icons.cloud_off_outlined,
      );
      return;
    }
    await _run(() async {
      final client = ref.read(backendClientProvider);
      try {
        if (_category == TagCategory.character) {
          await client.updatePublicOc(
            sessionId: session.sessionId,
            enName: edit.publicId!,
            createdBy: target,
          );
        } else {
          await client.updatePublicArtist(
            sessionId: session.sessionId,
            id: edit.publicId!,
            addedBy: target,
          );
        }
      } on BackendException catch (e) {
        if (e.status == 404) throw BackendException('公共库里已没有这条');
        rethrow;
      }
      ref.invalidate(publicTagsProvider(_category));
      if (!mounted) return;
      Navigator.pop(context);
      hintSnack(
        context,
        l10nNow.desktopOwnershipTransferred,
        icon: Icons.manage_accounts_outlined,
      );
    });
  }

  Future<void> _deleteExternal() async {
    final source = _edit!;
    final copies = ref
        .read(tagLibraryProvider)
        .requireValue
        .externalCopies(source.id);
    TagEntry? copy = copies.firstOrNull;
    if (copies.length > 1) {
      copy = await showDialog<TagEntry>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text(ctx.l10n.delete),
          children: [
            for (final entry in copies)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, entry),
                child: Text(entry.name),
              ),
          ],
        ),
      );
      if (copy == null || !mounted) return;
    }
    final ok = await confirmDialog(
      context,
      title: context.l10n.deleteNamedQ(copy?.name ?? source.name),
      message: copy == null
          ? context.l10n.externalOcResetTags
          : context.l10n.localOnlyDeleteBody,
      confirmLabel: context.l10n.delete,
    );
    if (!ok || !mounted) return;
    await _run(() async {
      await ref
          .read(tagLibraryProvider.notifier)
          .removeExternalLocalData(source.id, copyId: copy?.id);
      if (!mounted) return;
      Navigator.pop(context);
      hintSnack(context, context.l10n.deletedLabel, icon: Icons.delete_outline);
    });
  }

  Future<void> _delete() async {
    final edit = _edit!;
    final isCreated = edit.origin == TagOrigin.created;
    final ok = await confirmDialog(
      context,
      title: context.l10n.deleteNamedQ(edit.name),
      message: isCreated
          ? '将同时删除公共库条目与本地副本,不可恢复。'
          : context.l10n.localOnlyDeleteBody,
      confirmLabel: context.l10n.delete,
    );
    if (!ok) return;
    await _run(() async {
      if (isCreated) {
        final session = ref.read(botSessionProvider).value;
        if (session == null) throw BackendException('需要 Bot 授权');
        final client = ref.read(backendClientProvider);
        try {
          if (_category == TagCategory.character) {
            await client.deletePublicOc(session.sessionId, edit.publicId!);
          } else {
            await client.deletePublicArtist(session.sessionId, edit.publicId!);
          }
        } on BackendException catch (e) {
          // 公共条目早被删了(404):当作已删,接着删本地副本
          if (e.status != 404) rethrow;
        }
        ref.invalidate(publicTagsProvider(_category));
      }
      await ref.read(tagLibraryProvider.notifier).remove(edit.id);
      if (!mounted) return;
      Navigator.pop(context);
      hintSnack(context, context.l10n.deletedLabel, icon: Icons.delete_outline);
    });
  }

  // ---- 名称 / 提示词工具 ----

  void _suggestCode() {
    final lib = ref.read(tagLibraryProvider).value;
    final pub = ref.read(publicTagsProvider(TagCategory.artist)).value;
    final occupied = <String>{
      ...?lib?.of(TagCategory.artist).map((e) => e.name),
      ...?pub?.map((e) => e.name),
    };
    final code = suggestArtistCode(occupied);
    if (code == null) {
      hintSnack(
        context,
        context.l10n.numbersExhausted,
        icon: Icons.error_outline,
      );
      return;
    }
    setState(() => _name.text = code);
  }

  /// 导入:角色分类优先取启用的角色卡提示词,否则主提示词(对齐 web)。
  (String label, VoidCallback run)? _importSource() {
    final gen = ref.read(generateProvider);
    if (_category == TagCategory.character) {
      final usable = [
        for (final c in gen.characters)
          if (c.enabled && c.positive.trim().isNotEmpty) c,
      ];
      if (usable.isNotEmpty) {
        return (
          context.l10n.importCharPrompt,
          () => setState(() {
            _positive.text = usable.first.positive.trim();
            final neg = usable.first.negative.trim();
            if (neg.isNotEmpty) {
              _negative.text = neg;
              _showNegative = true;
            }
          }),
        );
      }
    }
    if (gen.prompt.trim().isEmpty) return null;
    return (
      context.l10n.importMainPrompt,
      () => setState(() {
        _positive.text = gen.prompt.trim();
        final neg = gen.negativePrompt.trim();
        // The artist action imports the positive style string only. Restoring
        // its negative editor must not start replacing a separately edited UC.
        if (_category != TagCategory.artist && neg.isNotEmpty) {
          _negative.text = neg;
          _showNegative = true;
        }
      }),
    );
  }

  Future<void> _paste(TextEditingController c) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;
    setState(() => c.text = text);
  }

  // ---- 预览图操作 ----

  Future<void> _pickImages({int? into}) async {
    if (_slotCount == 1 || into != null) {
      final f = await pickImageFile(context);
      if (f == null || !mounted) return;
      _applyPickedImages([f], into: into ?? 0);
      return;
    }
    final files = await pickImageFiles(context);
    if (files.isEmpty || !mounted) return;
    _applyPickedImages(files);
  }

  void _applyPickedImages(List<PickedImage> files, {int? into}) {
    if (!mounted || files.isEmpty || _locked || _busy || _generating) return;
    if (into != null) {
      setState(() {
        _slots[into]
          ..bytes = files.first.bytes
          ..ref = null;
      });
      return;
    }
    final list = [for (final f in files.take(_slotCount)) f.bytes];
    setState(() {
      var idx = 0;
      for (final b in list) {
        // 先填空槽,满了从头覆盖
        var target = _slots.indexWhere((s) => !s.filled);
        if (target < 0) target = idx % _slotCount;
        _slots[target]
          ..bytes = b
          ..ref = null;
        idx++;
      }
    });
  }

  Future<void> _pickFromGallery({int? into}) async {
    final picked = await showGalleryGrid(
      context,
      desktop: ref.read(desktopModeProvider),
      pickImage: true,
    );
    if (picked == null || !mounted) return;
    final bytes =
        picked.bytes ?? await ref.read(galleryImageProvider(picked.id).future);
    if (!mounted) return;
    if (bytes == null || bytes.isEmpty) {
      hintSnack(
        context,
        context.l10n.readImageFailed,
        icon: Icons.error_outline,
      );
      return;
    }
    _applyPickedImages([PickedImage(picked.id, bytes)], into: into);
  }

  Future<void> _generateInto(List<int> indexes) async {
    if (_positive.text.trim().isEmpty) {
      hintSnack(
        context,
        context.l10n.enterPositiveFirst,
        icon: Icons.error_outline,
      );
      return;
    }
    if (_generating) return;
    for (final i in indexes) {
      setState(() {
        _genIndex = i;
        _genProgress = null;
      });
      try {
        final bytes = await generateTagPreview(
          ref,
          cat: _category,
          positive: _positive.text,
          slot: i,
          onStep: (s, t) {
            if (mounted) setState(() => _genProgress = (s, t));
          },
        );
        if (!mounted) return;
        setState(() {
          _slots[i]
            ..bytes = bytes
            ..ref = null;
        });
      } catch (e) {
        if (mounted) {
          hintSnack(
            context,
            e is BackendException ? e.message : '$e',
            icon: Icons.error_outline,
          );
        }
        break;
      }
    }
    if (mounted) {
      setState(() {
        _genIndex = null;
        _genProgress = null;
      });
    }
  }

  void _slotMenu(int i) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_slotCount > 1 && i != _cover)
              ListTile(
                leading: const Icon(Icons.star_outline),
                title: Text(l10nNow.setAsCover),
                onTap: () {
                  Navigator.pop(sheet);
                  setState(() => _cover = i);
                },
              ),
            ListTile(
              leading: const Icon(Icons.image_outlined),
              title: Text(context.l10n.replace),
              onTap: () {
                Navigator.pop(sheet);
                _pickImages(into: i);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(context.l10n.pickFromGallery),
              onTap: () {
                Navigator.pop(sheet);
                _pickFromGallery(into: i);
              },
            ),
            if (_canGenerate)
              ListTile(
                leading: const Icon(Icons.auto_fix_high_outlined),
                title: Text(context.l10n.regenerate),
                onTap: () {
                  Navigator.pop(sheet);
                  _generateInto([i]);
                },
              ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: context.scheme.error),
              title: Text(
                context.l10n.remove,
                style: TextStyle(color: context.scheme.error),
              ),
              onTap: () {
                Navigator.pop(sheet);
                setState(() => _slots[i].clear());
              },
            ),
          ],
        ),
      ),
    );
  }

  // ---- build ----

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final desktop = ref.watch(desktopModeProvider);
    if (desktop) {
      return CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () {
            if (_categoryMenu.isOpen) {
              _categoryMenu.close();
            } else if (widget.floating && !_busy && !_generating) {
              Navigator.pop(context);
            }
          },
        },
        child: Focus(autofocus: widget.floating, child: _desktopEditor(scheme)),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: desktop ? 12 : 0),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              key: const ValueKey('tag-editor-form'),
              constraints: BoxConstraints(
                maxWidth: desktop ? 880 : double.infinity,
              ),
              child: Column(
                children: [
                  _header(scheme),
                  if (_validationVisible && !_canSave)
                    _validationBanner(scheme),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                      children: [
                        _section(
                          id: 'name',
                          title: l10nNow.name,
                          required: true,
                          filled: _nameOk,
                          collapsedValue: _name.text.trim().isEmpty
                              ? null
                              : _name.text.trim(),
                          body: _nameBody(scheme),
                        ),
                        _section(
                          id: 'prompt',
                          title: l10nNow.prompt,
                          required: true,
                          filled: _promptOk,
                          collapsedValue: _positive.text.trim().isEmpty
                              ? null
                              : _positive.text.trim(),
                          body: _promptBody(scheme),
                        ),
                        if (_hasPreview)
                          _section(
                            id: 'preview',
                            title: l10nNow.previewImage,
                            filled: _slots.any((s) => s.filled),
                            collapsedValue: _slots.any((s) => s.filled)
                                ? '${_slots.where((s) => s.filled).length} 张'
                                : null,
                            body: _previewBody(scheme),
                          ),
                        // 只有画风有这一档 —— 角色/场景/其他标模型没有意义
                        if (_category == TagCategory.artist)
                          _section(
                            id: 'models',
                            title: l10nNow.applicableModels,
                            filled: _models.isNotEmpty,
                            collapsedValue: _models.isEmpty
                                ? kGenericModelLabel
                                : normalizeArtistModels(
                                    _models.toList(),
                                  ).map(artistModelShort).join(' · '),
                            body: _modelsBody(scheme),
                          ),
                        if (_category == TagCategory.artist)
                          _section(
                            id: 'recipe',
                            title: l10nNow.recommendedParams,
                            filled: _recipe != null,
                            body: _recipeBody(scheme),
                          ),
                        _section(
                          id: 'tags',
                          title: l10nNow.tagLabel,
                          filled: _tags.isNotEmpty,
                          collapsedValue: _tags.isEmpty
                              ? null
                              : _tags.map((t) => '#$t').join(' '),
                          body: _tagsBody(scheme),
                        ),
                        if (_isEdit) _managementRow(scheme),
                      ],
                    ),
                  ),
                  _footer(scheme),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _desktopEditor(ColorScheme scheme) {
    final fields = <Widget>[
      _desktopField('名称', _nameBody(scheme), invalid: !_nameOk, required: true),
      _desktopField(
        '提示词',
        _promptBody(scheme),
        invalid: !_promptOk,
        required: true,
      ),
      if (_category == TagCategory.artist)
        _desktopField('适用模型', _modelsBody(scheme)),
      if (_category == TagCategory.artist)
        _desktopField('推荐参数', _recipeBody(scheme)),
      _desktopField('标签', _tagsBody(scheme)),
      if (_isEdit) _managementRow(scheme),
    ];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              key: const ValueKey('tag-editor-form'),
              constraints: const BoxConstraints(maxWidth: 920),
              child: Column(
                children: [
                  _header(scheme),
                  if (_validationVisible && !_canSave)
                    _validationBanner(scheme),
                  const SizedBox(height: 12),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final split =
                            _hasPreview && constraints.maxWidth >= 720;
                        final preview = _hasPreview
                            ? Padding(
                                key: const ValueKey('tag-editor-preview'),
                                padding: const EdgeInsets.all(12),
                                child: _previewBody(scheme, desktop: true),
                              )
                            : const SizedBox.shrink();
                        final form = Column(
                          key: const ValueKey('tag-editor-details'),
                          children: [
                            Expanded(
                              child: ListView(
                                padding: const EdgeInsets.fromLTRB(0, 0, 0, 12),
                                children: [
                                  if (_hasPreview && !split)
                                    SizedBox(height: 460, child: preview),
                                  ...fields,
                                ],
                              ),
                            ),
                            _footer(scheme),
                          ],
                        );
                        if (!split) return form;
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: preview),
                            const SizedBox(width: 20),
                            SizedBox(
                              width: constraints.maxWidth >= 840 ? 440 : 380,
                              child: form,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _desktopField(
    String title,
    Widget body, {
    bool invalid = false,
    bool required = false,
  }) {
    final scheme = context.scheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _validationVisible && invalid
              ? scheme.error
              : scheme.outlineVariant.withValues(alpha: .5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(required ? '$title *' : title, style: context.texts.titleSmall),
          const SizedBox(height: 8),
          body,
        ],
      ),
    );
  }

  Widget _header(ColorScheme scheme) {
    final isCreated = !widget.external && _edit?.origin == TagOrigin.created;
    Widget title(VoidCallback? open) => InkWell(
      key: const ValueKey('tag-editor-category'),
      onTap: open,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                _isEdit ? '编辑${_def.label}' : '新建${_def.label}',
                overflow: TextOverflow.ellipsis,
                style: context.texts.titleMedium!.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (_switchable) const Icon(Icons.keyboard_arrow_down, size: 20),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 14, 4),
      child: Row(
        children: [
          if (!widget.floating)
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_def.icon, size: 19, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: _switchable && ref.watch(desktopModeProvider)
                  ? MenuAnchor(
                      controller: _categoryMenu,
                      useRootOverlay: true,
                      consumeOutsideTap: true,
                      alignmentOffset: const Offset(0, 4),
                      style: MenuStyle(
                        alignment: AlignmentDirectional.bottomStart,
                        minimumSize: const WidgetStatePropertyAll(Size(160, 0)),
                        maximumSize: WidgetStatePropertyAll(
                          Size(
                            224,
                            math.min(
                              320,
                              MediaQuery.sizeOf(context).height * .58,
                            ),
                          ),
                        ),
                        backgroundColor: WidgetStatePropertyAll(
                          scheme.surfaceContainerLow,
                        ),
                        side: WidgetStatePropertyAll(
                          BorderSide(color: scheme.outlineVariant),
                        ),
                      ),
                      menuChildren: [
                        for (final cat in widget.categories!)
                          MenuItemButton(
                            key: ValueKey('tag-editor-destination-${cat.name}'),
                            leadingIcon: Icon(
                              tagCategoryDef(cat).icon,
                              size: 18,
                            ),
                            trailingIcon: cat == _category
                                ? Icon(
                                    Icons.check,
                                    size: 18,
                                    color: scheme.primary,
                                  )
                                : null,
                            onPressed: () => _switchCategory(cat),
                            child: Text(
                              tagCategoryDef(cat).label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      builder: (_, menu, _) =>
                          title(() => menu.isOpen ? menu.close() : menu.open()),
                    )
                  : title(_switchable ? _pickMobileCategory : null),
            ),
          ),
          if (isCreated) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                l10nNow.desktopPublished,
                style: context.texts.labelSmall!.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          if (_locked) ...[
            const SizedBox(width: 8),
            Icon(Icons.lock_outline, size: 15, color: scheme.onSurfaceVariant),
          ],
          if (widget.floating) ...[
            IconButton(
              tooltip: l10nNow.desktopCloseEditor,
              icon: const Icon(Icons.close),
              onPressed: _busy || _generating
                  ? null
                  : () => Navigator.pop(context),
            ),
          ],
        ],
      ),
    );
  }

  Widget _validationBanner(ColorScheme scheme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 16, color: scheme.onErrorContainer),
          const SizedBox(width: 8),
          Text(
            l10nNow.desktopCompleteTheRequiredFieldsMarkedInRed,
            style: context.texts.bodySmall!.copyWith(
              color: scheme.onErrorContainer,
            ),
          ),
        ],
      ),
    );
  }

  /// 手风琴字段卡:同刻最多展开一张;必填缺失且校验可见时红框+「必填」。
  /// 底色同创作页的卡(亮色是灰底上的白卡),卡里的输入框、小按钮那一档灰
  /// 才分得出来;收起的卡不描边,展开的描主色。
  Widget _section({
    required String id,
    required String title,
    bool required = false,
    required bool filled,
    String? collapsedValue,
    required Widget body,
  }) {
    final scheme = context.scheme;
    final expanded = _open == id;
    final errored = _validationVisible && required && !filled;
    return AnimatedContainer(
      duration: Motion.medium,
      curve: Motion.standard,
      margin: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: errored
              ? scheme.error.withValues(alpha: .55)
              : expanded
              ? scheme.primary.withValues(alpha: .45)
              : Colors.transparent,
        ),
      ),
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => setState(() => _open = expanded ? null : id),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                title,
                                style: context.texts.labelLarge!.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (required)
                                Text(
                                  ' *',
                                  style: TextStyle(
                                    color: errored
                                        ? scheme.error
                                        : scheme.tertiary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                            ],
                          ),
                          // 与正文同一套收放动效,避免两段动画节奏打架;
                          // 撑满宽度,收放动画期间不会被居中。
                          ExpandBody(
                            expanded: !expanded,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: SizedBox(
                                width: double.infinity,
                                child: Text(
                                  collapsedValue ?? (required ? '待填写' : '未设置'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.start,
                                  style: context.texts.bodySmall!.copyWith(
                                    color: errored
                                        ? scheme.error
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (errored)
                      Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.errorContainer,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          l10nNow.desktopRequired,
                          style: context.texts.labelSmall!.copyWith(
                            color: scheme.onErrorContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    AnimatedRotation(
                      turns: expanded ? 0.25 : 0,
                      duration: Motion.fast,
                      child: Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: expanded
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ExpandBody(
            expanded: expanded,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: body,
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDeco(String hint) => InputDecoration(
    isDense: true,
    hintText: hint,
    filled: true,
    fillColor: context.scheme.surfaceContainerHigh,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  );

  Widget _tokenPill(int n) {
    final scheme = context.scheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text('$n tokens', style: mono(context, size: 10.5)),
    );
  }

  Widget _miniAction(IconData icon, String label, VoidCallback onTap) {
    final scheme = context.scheme;
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Material(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 13, color: scheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: context.texts.labelSmall!.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 折叠小节头:chevron 旋转 + 标题 + 状态后缀(可选/已加 N 个)。
  Widget _foldHeader({
    required bool open,
    required String title,
    required String suffix,
    required VoidCallback onTap,
    List<Widget> actions = const [],
  }) {
    final scheme = context.scheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            AnimatedRotation(
              turns: open ? 0 : -0.25,
              duration: Motion.fast,
              child: Icon(
                Icons.expand_more,
                size: 17,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              title,
              style: context.texts.labelMedium!.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              suffix,
              style: context.texts.labelSmall!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            ...actions,
          ],
        ),
      ),
    );
  }

  Widget _nameBody(ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _name,
          readOnly: _locked,
          style: context.texts.bodyLarge!.copyWith(fontWeight: FontWeight.w700),
          decoration: _fieldDeco('给${_def.label}起个名字').copyWith(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            suffixIcon: _category == TagCategory.artist && !_locked
                ? Padding(
                    padding: const EdgeInsets.only(right: 5),
                    child: FilledButton.tonalIcon(
                      onPressed: _suggestCode,
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      icon: const Icon(Icons.auto_awesome, size: 13),
                      label: Text(l10nNow.numberLabel),
                    ),
                  )
                : null,
            suffixIconConstraints: const BoxConstraints(
              minHeight: 32,
              minWidth: 40,
            ),
          ),
        ),
        if (widget.external && (_edit?.createdBy ?? '').isNotEmpty) ...[
          const SizedBox(height: 8),
          SelectableText('${context.l10n.author} · ${_edit!.createdBy}'),
        ],
        if (_category == TagCategory.character) ...[
          const SizedBox(height: 10),
          _foldHeader(
            open: _showAliases,
            title: l10nNow.aliasLabel,
            suffix: _aliases.isEmpty ? '(可选)' : '(已加 ${_aliases.length} 个)',
            onTap: () => setState(() => _showAliases = !_showAliases),
          ),
          ExpandBody(
            expanded: _showAliases,
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: _ChipPicker(
                selected: _aliases,
                locked: _locked,
                placeholder: '输入别名…',
                onAdd: (t) => setState(() => _aliases.add(t)),
                onRemove: (t) => setState(() => _aliases.remove(t)),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _promptBody(ColorScheme scheme) {
    final import = _locked ? null : _importSource();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => Row(
            children: [
              Text(
                l10nNow.positiveLabel,
                style: context.texts.labelMedium!.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              _tokenPill(_tokens(_positive.text)),
              const Spacer(),
              if (import != null)
                constraints.maxWidth < 380
                    ? IconButton(
                        tooltip: import.$1,
                        onPressed: import.$2,
                        icon: const Icon(Icons.download_outlined, size: 16),
                      )
                    : _miniAction(
                        Icons.download_outlined,
                        import.$1,
                        import.$2,
                      ),
              if (!_locked)
                _miniAction(Icons.content_paste, '粘贴', () => _paste(_positive)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _positive,
          readOnly: _locked,
          maxLines: widget.floating ? 7 : 8,
          minLines: widget.floating ? 4 : 5,
          style: mono(context, size: 12.5).copyWith(height: 1.6),
          decoration: _fieldDeco(switch (_category) {
            TagCategory.artist => '例如: wlop, rurudo',
            TagCategory.character => '例如: 1girl, cat ears, white hair',
            TagCategory.scene => '例如: cherry blossoms, garden, sunlight',
            _ => '输入提示词…',
          }),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 10),
        _foldHeader(
          open: _showNegative,
          title: l10nNow.negativePromptAlt,
          suffix: _negative.text.trim().isEmpty ? '(可选)' : '',
          onTap: () => setState(() => _showNegative = !_showNegative),
          actions: [
            if (_negative.text.trim().isNotEmpty)
              _tokenPill(_tokens(_negative.text)),
            if (_showNegative && !_locked)
              _miniAction(
                Icons.content_paste,
                context.l10n.paste,
                () => _paste(_negative),
              ),
          ],
        ),
        ExpandBody(
          expanded: _showNegative,
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: TextField(
              controller: _negative,
              readOnly: _locked,
              maxLines: 4,
              minLines: 3,
              style: mono(context, size: 12.5).copyWith(height: 1.6),
              decoration: _fieldDeco(context.l10n.exampleNegative),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ),
      ],
    );
  }

  Widget _previewBody(
    ColorScheme scheme, {
    bool desktop = false,
    bool fitted = false,
  }) {
    if (desktop && !fitted && _slotCount == 1) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final width = math.min(
            constraints.maxWidth,
            math.max(180, constraints.maxHeight - (_locked ? 0 : 92)) *
                _def.previewAspect,
          );
          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: width,
              child: _previewBody(scheme, desktop: true, fitted: true),
            ),
          );
        },
      );
    }
    final hint = switch (_category) {
      TagCategory.character => '建议竖图 832×1216,用于展示角色全身',
      TagCategory.artist => '横图 1216×832 · 四格画风样例,首张为封面',
      _ when _def.layout == TagCardLayout.portrait => '建议竖图 832×1216',
      _ when _def.layout == TagCardLayout.landscape => '建议横图 1216×832',
      _ => '建议方图 1024×1024,展示场景氛围',
    };
    final single = _slotCount == 1;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (desktop && single)
          AspectRatio(
            key: const ValueKey('tag-editor-portrait'),
            aspectRatio: _def.previewAspect,
            child: _slotView(0, fit: BoxFit.contain),
          )
        else if (desktop)
          Expanded(
            child: single
                ? _slotView(0, fit: BoxFit.contain)
                : GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: _def.previewAspect,
                    children: [
                      for (var i = 0; i < _slotCount; i++)
                        _slotView(i, fit: BoxFit.contain),
                    ],
                  ),
          )
        else if (single)
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: _def.previewAspect < 1 ? 210 : 250,
              ),
              child: AspectRatio(
                aspectRatio: _def.previewAspect,
                child: _slotView(0),
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14),
            ),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: _def.previewAspect,
              children: [for (var i = 0; i < _slotCount; i++) _slotView(i)],
            ),
          ),
        if (!_locked) ...[
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final count = _canGenerate ? 3 : 2;
              final available =
                  (constraints.maxWidth - 8 * (count - 1)) / count;
              final labels = [
                context.l10n.upload,
                context.l10n.history,
                if (_canGenerate) ...[
                  context.l10n.generate,
                  context.l10n.generating,
                ],
              ];
              final icons = labels.every(
                (label) =>
                    measureText(context, label, context.texts.labelLarge!) +
                        64 <=
                    available,
              );
              final style = icons
                  ? (desktop ? _previewButtonStyle() : null)
                  : const ButtonStyle(
                      padding: WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: 8),
                      ),
                    );
              return Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: style,
                      onPressed: _generating ? null : () => _pickImages(),
                      icon: icons
                          ? const Icon(Icons.upload_outlined, size: 16)
                          : null,
                      label: Text(l10nNow.upload, maxLines: 1, softWrap: false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: style,
                      onPressed: _generating ? null : () => _pickFromGallery(),
                      icon: icons ? const Icon(Icons.history, size: 16) : null,
                      label: Text(
                        context.l10n.history,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                  ),
                  if (_canGenerate) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        style: style,
                        onPressed: _generating || _positive.text.trim().isEmpty
                            ? null
                            : () => _generateInto([
                                for (var i = 0; i < _slotCount; i++) i,
                              ]),
                        icon: !icons
                            ? null
                            : _generating
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.auto_fix_high_outlined,
                                size: 16,
                              ),
                        label: Text(
                          _generating
                              ? context.l10n.generating
                              : context.l10n.generate,
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              hint,
              textAlign: TextAlign.center,
              style: context.texts.labelSmall!.copyWith(color: scheme.outline),
            ),
          ),
        ],
      ],
    );
    return desktop
        ? ImageDropRegion(
            key: const ValueKey('tag-preview-image-drop'),
            label: l10nNow.desktopImportPreviewImage,
            enabled: !_locked && !_busy && !_generating,
            multiple: !single,
            onDrop: (images, _) async {
              if (images.length > _slotCount) {
                throw FormatException('预览最多接收 $_slotCount 张图片，请减少后重试');
              }
              _applyPickedImages(images);
            },
            child: content,
          )
        : content;
  }

  ButtonStyle _previewButtonStyle() => FilledButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    minimumSize: const Size(0, 36),
    textStyle: context.texts.labelLarge?.copyWith(fontSize: 12),
    visualDensity: VisualDensity.compact,
  );

  Widget _slotView(int i, {BoxFit fit = BoxFit.cover}) {
    final scheme = context.scheme;
    final s = _slots[i];
    final generating = _genIndex == i;
    final isCover = _slotCount > 1 && s.filled && i == _cover;
    Widget content;
    if (s.bytes != null) {
      content = Image.memory(s.bytes!, fit: fit);
    } else if (s.ref?.isNotEmpty ?? false) {
      final r = s.ref!;
      content = r.startsWith('http')
          ? RemoteImage(
              r,
              fit: fit,
              errorBuilder: (_, _, _) => _emptySlotIcon(scheme),
            )
          : Image.file(
              File(r),
              fit: fit,
              errorBuilder: (_, _, _) => _emptySlotIcon(scheme),
            );
    } else {
      content = _emptySlotIcon(scheme);
    }
    final tile = Material(
      color: scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(11),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _locked || generating
            ? null
            : () => s.filled ? _slotMenu(i) : _pickImages(into: i),
        child: Stack(
          fit: StackFit.expand,
          children: [
            content,
            if (isCover)
              Positioned(
                top: 5,
                right: 5,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    l10nNow.desktopCover,
                    style: context.texts.labelSmall!.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
            if (generating)
              Container(
                color: scheme.scrim.withValues(alpha: .68),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_genProgress != null && _genProgress!.$2 > 0) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: _genProgress!.$1 / _genProgress!.$2,
                          minHeight: 5,
                          backgroundColor: Colors.white24,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        '${_genProgress!.$1} / ${_genProgress!.$2}',
                        style: mono(context, size: 11, color: Colors.white),
                      ),
                    ] else
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
    return ref.watch(desktopModeProvider)
        ? ImageDropRegion(
            key: ValueKey('tag-preview-slot-drop-$i'),
            label: l10nNow.desktopReplaceThisPreview,
            enabled: !_locked && !_busy && !_generating,
            onDrop: (images, _) async => _applyPickedImages(images, into: i),
            child: tile,
          )
        : tile;
  }

  Widget _emptySlotIcon(ColorScheme scheme) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate_outlined,
          size: 26,
          color: scheme.outline,
        ),
        const SizedBox(height: 3),
        Text(
          context.l10n.tapToUpload,
          style: context.texts.labelSmall!.copyWith(
            color: scheme.outline,
            fontSize: 10,
          ),
        ),
      ],
    ),
  );

  /// 适用模型多选。按分档分组列 —— 十二个模型平铺一屏放不下,
  /// 而用户心里本来就是「这串是给 V5 调的」这个粒度。
  Widget _modelsBody(ColorScheme scheme) {
    final groups = <ArtistModelGroup, List<ArtistModelDef>>{};
    for (final m in kArtistModels) {
      (groups[m.group] ??= []).add(m);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _models.isEmpty ? '一个都不选 = 通用,在所有模型下都会出现' : '已选 ${_models.length} 个',
          style: context.texts.labelSmall!.copyWith(color: scheme.outline),
        ),
        const SizedBox(height: 10),
        for (final e in groups.entries) ...[
          Text(
            e.key.filterLabel,
            style: context.texts.labelMedium!.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final m in e.value)
                FilterChip(
                  label: Text(m.short),
                  selected: _models.contains(m.id),
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  shape: const StadiumBorder(),
                  labelStyle: context.texts.labelMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: _models.contains(m.id)
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                  ),
                  selectedColor: scheme.primary,
                  backgroundColor: scheme.surfaceContainerHigh,
                  side: BorderSide.none,
                  onSelected: (on) => setState(
                    () => on ? _models.add(m.id) : _models.remove(m.id),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        // 目录里没有的 id(模型下线 / 来自更新的客户端)也要能看见并取消,
        // 否则它会一直挂在这条画风上、还没法处理。
        if (_models.any((id) => findArtistModel(id) == null)) ...[
          Text(
            context.l10n.unknownModelOtherVersion,
            style: context.texts.labelMedium!.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final id in _models.where((i) => findArtistModel(i) == null))
                InputChip(
                  label: Text(id),
                  visualDensity: VisualDensity.compact,
                  shape: const StadiumBorder(),
                  backgroundColor: scheme.surfaceContainerHigh,
                  side: BorderSide.none,
                  onDeleted: () => setState(() => _models.remove(id)),
                ),
            ],
          ),
        ],
      ],
    );
  }

  /// 推荐参数:从创作页当前那张画布导入,连同当前模型。用这条画风时模型
  /// 对得上才提示套用,不切模型。
  ///
  /// 没导入时只摆按钮,不预览创作页的参数 —— 压暗的参数表看着像已经存了。
  /// 按钮用预览图那排同款的整宽描边按钮。
  Widget _recipeBody(ColorScheme scheme) {
    final r = _recipe;
    final importButton = OutlinedButton.icon(
      onPressed: () {
        final current = ref.read(generateProvider);
        setState(
          () => _recipe = recipeOf(
            current.params,
            promptPresetId: current.promptPresetId,
          ),
        );
      },
      icon: const Icon(Icons.download_outlined, size: 16),
      label: Text(l10nNow.importToCreatePage, maxLines: 1, softWrap: false),
    );
    if (r == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          importButton,
          const SizedBox(height: 8),
          Center(
            child: Text(
              l10nNow.desktopOfferToApplyTheseSettingsWhenTheStyle,
              style: context.texts.labelSmall!.copyWith(color: scheme.outline),
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
          ),
          child: StyleRecipeTable(r),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: importButton),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _recipe = null),
                icon: const Icon(Icons.close, size: 16),
                label: Text(
                  context.l10n.clearMeta,
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _tagsBody(ColorScheme scheme) {
    final library = ref.watch(tagLibraryProvider).value;
    final known = {
      ...?library?.knownTags(_category),
      if (widget.externalSource case final source?)
        ...source.tagsWithEdits(library?.externalTags ?? const {}),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '已选 ${_tags.length}',
              style: context.texts.labelMedium!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _ChipPicker(
          selected: _tags.toList(),
          pool: [
            for (final t in known)
              if (!_tags.contains(t)) t,
          ],
          chipPrefix: '#',
          placeholder: '新建标签…',
          onAdd: (t) => setState(() => _tags.add(t)),
          onRemove: (t) => setState(() => _tags.remove(t)),
        ),
      ],
    );
  }

  /// 编辑态管理动作行(平铺常驻,不藏菜单)。
  Widget _managementRow(ColorScheme scheme) {
    final origin = _edit!.origin;
    final library = widget.external
        ? ref.watch(tagLibraryProvider).value
        : null;
    final onDelete = widget.external ? _deleteExternal : _delete;
    final hasLocalData =
        library != null &&
        (library.externalTags.containsKey(_entryId) ||
            library.externalCopies(_entryId).isNotEmpty);
    final buttons = <Widget>[
      if (!widget.external && origin == TagOrigin.created) ...[
        OutlinedButton.icon(
          onPressed: _busy ? null : _unpublish,
          icon: const Icon(Icons.undo, size: 16),
          label: Text(l10nNow.desktopUnpublish),
        ),
        OutlinedButton.icon(
          onPressed: _busy ? null : _transfer,
          icon: const Icon(Icons.manage_accounts_outlined, size: 16),
          label: Text(l10nNow.desktopTransfer),
        ),
      ],
      if (widget.external ||
          origin == TagOrigin.favorited ||
          origin == TagOrigin.created)
        OutlinedButton.icon(
          onPressed: _busy ? null : _saveAsCopy,
          icon: const Icon(Icons.file_copy_outlined, size: 16),
          label: Text(l10nNow.desktopSaveAsALocalCopy),
        ),
      OutlinedButton.icon(
        onPressed: _busy || (widget.external && !hasLocalData)
            ? null
            : onDelete,
        style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
        icon: const Icon(Icons.delete_outline, size: 16),
        label: Text(context.l10n.delete),
      ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 14, 2, 4),
      child: Wrap(spacing: 10, runSpacing: 8, children: buttons),
    );
  }

  // ---- Footer ----

  ButtonStyle _outStyle() => OutlinedButton.styleFrom(
    minimumSize: Size(0, widget.floating ? 44 : 52),
    side: widget.floating ? BorderSide.none : null,
    backgroundColor: widget.floating ? context.scheme.primaryContainer : null,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  );

  Widget _footer(ColorScheme scheme) {
    final origin = _edit?.origin;
    final List<Widget> children;
    if (!_isEdit) {
      children = _def.hasPublic
          ? [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : _saveLocal,
                  style: _outStyle(),
                  child: Text(context.l10n.saveLocal, maxLines: 1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _primaryBtn(
                  icon: Icons.public,
                  label: context.l10n.saveAndPublish,
                  onPressed: _negativeOnlyAllowed && !_positiveOk
                      ? null
                      : _publish,
                ),
              ),
            ]
          : [
              Expanded(
                child: _primaryBtn(
                  icon: Icons.save_outlined,
                  label: context.l10n.save,
                  onPressed: _saveLocal,
                ),
              ),
            ];
    } else if (!widget.external && origin == TagOrigin.created) {
      children = [
        Expanded(
          child: OutlinedButton(
            onPressed: _busy ? null : _saveLocal,
            style: _outStyle(),
            child: Text(context.l10n.saveLocal, maxLines: 1),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _primaryBtn(
            icon: Icons.cloud_sync_outlined,
            label: l10nNow.desktopSaveAndSync,
            onPressed: _negativeOnlyAllowed && !_positiveOk
                ? null
                : _syncPublic,
          ),
        ),
      ];
    } else if (!widget.external &&
        _def.hasPublic &&
        origin == TagOrigin.local) {
      // 本地条目也该有发布的路。以前编辑态只有 created 给两个按钮,本地条目
      // 只剩一个「保存修改」—— 想把攒好的本地 OC / 画风发出去,只能照着重新
      // 建一条,原来那条还得手动删。版式与创建态对齐:左保存、右发布。
      //
      // 发布成功后在原条目上记录公共编号；收藏的条目可以另存为独立副本。
      children = [
        Expanded(
          child: OutlinedButton(
            onPressed: _busy ? null : _saveLocal,
            style: _outStyle(),
            child: Text(context.l10n.saveChanges, maxLines: 1),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _primaryBtn(
            icon: Icons.public,
            label: context.l10n.saveAndPublish,
            onPressed: _negativeOnlyAllowed && !_positiveOk ? null : _publish,
          ),
        ),
      ];
    } else {
      children = [
        Expanded(
          child: _primaryBtn(
            icon: Icons.save_outlined,
            label: _locked
                ? context.l10n.saveTagChanges
                : context.l10n.saveChanges,
            onPressed: _locked ? _saveTagsOnly : _saveLocal,
          ),
        ),
      ];
    }
    return Material(
      key: const ValueKey('tag-editor-save-actions'),
      color: widget.floating ? Colors.transparent : scheme.surfaceContainer,
      child: Padding(
        padding: widget.floating
            ? const EdgeInsets.only(top: 10)
            : const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: Row(children: children),
      ),
    );
  }

  /// 主按钮:必填未齐时视觉禁用但可点(点了亮校验并展开缺失卡),忙时真禁用。
  Widget _primaryBtn({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
  }) {
    return Opacity(
      opacity: _canSave ? 1 : .45,
      child: FilledButton.icon(
        onPressed: _busy ? null : onPressed,
        style: FilledButton.styleFrom(
          minimumSize: Size(0, widget.floating ? 44 : 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: _busy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon, size: 17),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }
}

/// 三段式 chip 选择器:已选实底 chip(点 × 移除)→ 可选描边 chip(点 + 加入)
/// → 「+ 新建」点击原地变内联输入(提交/失焦空则收起)。别名场景无池。
class _ChipPicker extends StatefulWidget {
  const _ChipPicker({
    required this.selected,
    this.pool = const [],
    this.chipPrefix = '',
    required this.placeholder,
    required this.onAdd,
    required this.onRemove,
    this.locked = false,
  });

  final List<String> selected;
  final List<String> pool;
  final String chipPrefix;
  final String placeholder;
  final ValueChanged<String> onAdd;
  final ValueChanged<String> onRemove;
  final bool locked;

  @override
  State<_ChipPicker> createState() => _ChipPickerState();
}

class _ChipPickerState extends State<_ChipPicker> {
  bool _creating = false;
  final _input = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus && _input.text.trim().isEmpty && _creating) {
        setState(() => _creating = false);
      }
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    final t = _input.text.trim();
    if (t.isNotEmpty && !widget.selected.contains(t)) {
      widget.onAdd(t);
    }
    _input.clear();
    setState(() => _creating = false);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final t in widget.selected)
            _chip(
              scheme,
              label: '${widget.chipPrefix}$t',
              filled: true,
              trailing: widget.locked ? null : Icons.close,
              onTap: widget.locked ? null : () => widget.onRemove(t),
            ),
          for (final t in widget.pool)
            _chip(
              scheme,
              label: '${widget.chipPrefix}$t',
              leading: Icons.add,
              onTap: widget.locked ? null : () => widget.onAdd(t),
            ),
          if (!widget.locked)
            _creating
                ? Container(
                    height: 34,
                    padding: const EdgeInsets.only(left: 12, right: 4),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(
                        color: scheme.primary.withValues(alpha: .6),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 110,
                          child: TextField(
                            controller: _input,
                            focusNode: _focus,
                            autofocus: true,
                            style: context.texts.labelLarge,
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText: widget.placeholder,
                            ),
                            onSubmitted: (_) => _submit(),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.add,
                            size: 17,
                            color: scheme.primary,
                          ),
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  )
                : _chip(
                    scheme,
                    label: l10nNow.newLabel,
                    leading: Icons.add,
                    dashed: true,
                    onTap: () => setState(() => _creating = true),
                  ),
        ],
      ),
    );
  }

  Widget _chip(
    ColorScheme scheme, {
    required String label,
    bool filled = false,
    bool dashed = false,
    IconData? leading,
    IconData? trailing,
    VoidCallback? onTap,
  }) {
    final fg = filled ? scheme.onPrimary : scheme.onSurfaceVariant;
    return Material(
      color: filled ? scheme.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(17),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: filled
              ? null
              : BoxDecoration(
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                    // Flutter 无原生虚线边框,「新建」以浅色实线近似
                    color: dashed ? scheme.outline : scheme.outlineVariant,
                  ),
                ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[
                Icon(leading, size: 14, color: fg),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: context.texts.labelLarge!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 4),
                Icon(trailing, size: 14, color: fg),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 新建页换类别的面板:每类一行(图标 + 名字),当前那类打勾。
class _CategoryPickSheet extends StatelessWidget {
  const _CategoryPickSheet({required this.cats, required this.current});

  final List<TagCategory> cats;
  final TagCategory current;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .82,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(0, 14, 0, 10),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 6),
              child: Text(
                context.l10n.storeIn,
                style: context.texts.titleMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final c in cats)
              ListTile(
                leading: Icon(
                  tagCategoryDef(c).icon,
                  color: c == current
                      ? scheme.primary
                      : scheme.onSurfaceVariant,
                ),
                title: Text(
                  tagCategoryDef(c).label,
                  style: TextStyle(
                    fontWeight: c == current
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: c == current ? scheme.primary : null,
                  ),
                ),
                trailing: c == current
                    ? Icon(Icons.check, color: scheme.primary)
                    : null,
                onTap: () => Navigator.pop(context, c),
              ),
          ],
        ),
      ),
    );
  }
}
