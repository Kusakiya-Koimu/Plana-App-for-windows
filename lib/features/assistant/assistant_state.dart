/// AI 助手的状态机:跑一轮对话、把结果写进创作页、撤销、会话归档。
///
/// 写回规则只有一条 —— **这一轮 AI 给了绘图产出([AgentResult.hasDraw]),才写
/// 创作页、才出结果卡、才点亮导航角标**。纯聊天轮三样都不做。这条规则是整套
/// 设计的地基:每轮都弹一张卡,卡就退化成背景板了。
///
/// **读画布恒为一次性**:发送前点一下「引用创作页」([send] 的 `withCanvas`),
/// 发完就回到关,没有「总是引用」那档设置。写画布默认也要点「导入」
/// ([applyProposal]),但可以在设置里改成自动([AssistantSettings.autoImport])。
///
/// 两个方向不对称是有意的:自动写进去的词,下一轮要是又被自动读回来当基底,
/// 用户改的和 AI 改的就分不清谁覆盖谁了。读那一头每轮现按一次,这种咬合不成立。
library;

import '../../core/net/gen_abort.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math' show max;
import 'package:http/http.dart' as http;
import '../../core/util/image_ops.dart' show decodeImageSize, ensurePng;
import '../../core/platform/session_history.dart';
import '../../core/platform/generation_trace.dart';
import '../../core/util/prompt_block.dart';
import '../../core/theme/theme_settings.dart';
import '../../l10n/l10n.dart';
import '../gallery/albums/album_state.dart' show gallerySaveTargetProvider;
import '../editor/data/tag_completion.dart' show tagCompletionProvider;
import 'domain/image_gen.dart';
import 'domain/agent_event.dart' show AgentFailure, AgentChannelUnavailable;
import 'domain/turn_request.dart';
import 'image_gen/image_gen_client.dart';
import 'image_gen/image_models.dart';
import 'llm/llm_image.dart' show prepareLlmImage;
import 'runtime/agent_runtime.dart';
import 'runtime/library_reply.dart' show legacyLibraryReply;
import 'runtime/placeholders.dart' show collapseArtistStrings;
import 'tools/my_library.dart' show libArtistsOf, libOcsOf, matchArtists;
import 'tools/oc_tool.dart';
import 'tools/tool_context.dart' show ToolContext;
import 'tools/offline_tags.dart';
import 'tools/online_tags.dart';
import 'tools/tool_settings.dart';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_info.dart' show kAppVersion;
import '../../core/auth/bot_session_store.dart';
import '../../core/net/agent_stream.dart';
import '../../core/net/backend_client.dart';
import '../../core/net/backend_config.dart';
import '../../core/store/app_stores.dart';
import '../generate/agent_chars.dart';
import '../generate/prompt_import_binding.dart';
import '../generate/canvas_state.dart';
import '../generate/prompt_sections.dart'
    show composeSections, joinSections, SectionImport, importPromptsInto;
import '../inspiration/public_tags.dart'
    show publicTagsProvider, publicPreviewsOf, tagPreviewOf;
import '../inspiration/character_library_cover.dart';
import '../inspiration/public_tag_blocks.dart';
import '../inspiration/external/oc_sources.dart';
import '../inspiration/external/oc_blocks.dart';
import 'runtime/reference_library.dart';
import '../editor/editor_models.dart' show outputOf, parseFolds, pickEditorText;
import '../editor/editor_state.dart' show editorSessionsProvider;
import '../generate/char_position.dart';
import '../gallery/gallery_state.dart' show galleryProvider;
import '../generate/gen_modules.dart';
import '../generate/generate_state.dart';
import '../generate/generation_controller.dart'
    show GenOutcome, generationProvider;
import '../generate/models.dart'
    show
        GenerateState,
        imageSizeOf,
        Panel,
        isAnimaModel,
        isKreaModel,
        isNai5Model;
import '../inspiration/tag_library.dart';
import '../inspiration/tag_models.dart';
import 'agent_model.dart';
import 'agent_trace.dart';
import 'assistant_mode.dart';
import 'semantic_blocks.dart';
import 'assistant_images.dart';
import 'assistant_models.dart';
import 'assistant_settings.dart';
import 'custom_endpoint.dart' show CustomEndpoint, customEndpointsProvider;
import 'preset_rules.dart';
import 'subscription/plan_accounts.dart';
import 'subscription/plan_runtime.dart';
import 'protocol/reply_parser.dart' show parseReply, OutputFailure;
import 'runtime/prompt_assets.dart' show PromptTexts;
import 'session_store.dart';

/// 正在跑时发的那几句:排着,上一轮跑完依次发出去。不落盘。
///
/// 发出去时那条用户消息沿用这里的 [id],对话里的气泡原地转正。
class QueuedAsk {
  const QueuedAsk({
    required this.id,
    required this.text,
    required this.at,
    this.images = const [],
    this.withCanvas = false,
    required this.sourceCanvasId,
    required this.sourceState,
    required this.mode,
    this.planSelection,
  });

  final String id;
  final String text;

  /// 排进来的时刻(UNIX 毫秒)。
  final int at;
  final List<Uint8List> images;

  /// 排队时冻结来源与内容，等待期间切画布不会改变引用或自动导入目标。
  final bool withCanvas;
  final String sourceCanvasId;
  final GenerateState sourceState;
  final AssistantMode mode;
  final String? planSelection;
}

class AssistantState {
  const AssistantState({
    this.msgs = const [],
    this.sessions = const [],
    this.currentMeta,
    this.temporary = false,
    this.running = false,
    this.queue = const [],
    this.liveTools = const [],
    this.stage = '',
    this.liveText = '',
    this.liveReasoning = '',
    this.changedUnseen = false,
    this.jobs = const {},
    this.mode = AssistantMode.normal,
  });

  /// 当前这段对话。
  final List<AssistantMsg> msgs;

  /// 输入框上方选着的模式。跟着对话走:开新对话回到「无」,打开历史回到它最后用的
  /// 那个(见 [conversationMode])。
  ///
  /// 不单独落盘:发出去的每条用户消息都记着当时的模式,重启后从最后一条读回来;
  /// 选了还没发就重启,丢了也无妨。
  final AssistantMode mode;

  /// 已归档的历史(新的在前)。
  final List<ArchivedSession> sessions;
  final ConversationMeta? currentMeta;
  final bool temporary;

  bool get canChooseTemporary => isEmpty && !running && queue.isEmpty;
  String get conversationTitle =>
      temporary ? '临时聊天' : currentSession?.title ?? '新对话';

  ArchivedSession? get currentSession {
    if (temporary || !msgs.any((m) => m.role == MsgRole.user)) return null;
    var meta = currentMeta;
    if (meta == null) {
      var id = msgs.first.at;
      while (sessions.any((s) => s.id == id)) {
        id++;
      }
      meta = ConversationMeta(id: id, at: msgs.last.at);
    }
    return meta.withMessages(msgs);
  }

  List<ArchivedSession> get history =>
      sortedConversations([...sessions, ?currentSession]);

  final bool running;

  /// 排着等发的几句(先进先出)。停下或出错后不自动接着发,等用户再按一次发送。
  /// 队首那句在用户消息真追进 [msgs] 的同一刻才出队。
  final List<QueuedAsk> queue;

  /// 正在跑的那一轮已经查了哪些资料。跑完并进 [AssistantMsg.tools],这里清空。
  final List<ToolTrace> liveTools;

  /// 等待期的阶段文案。一轮要 20~40 秒,光转圈会让人以为死了。
  final String stage;

  /// 正在写的这一跳的正文(自填接口那条才有,见 [AgentDelta])。每帧整块替换,
  /// 不是往后拼;换一跳会从头再来。跑完并进 [AssistantMsg.text],这里清空。
  final String liveText;

  /// 同上,模型这一跳的思考过程。跑完**不留**:最终消息里本来就不带它。
  final String liveReasoning;

  /// 正在为某条消息出的图:消息 id → 出图任务 id。**只在「图片显示在对话里」
  /// 开着时才记** —— 关了的话页面已经切去图库看进度了,对话里再画一条是重复。
  ///
  /// 不落盘:任务 id 是本次运行内的序号,重启就没了,而那时候任务本来也没了。
  final Map<String, String> jobs;

  /// 有写回、但用户还没切去创作页看过 —— 底部导航「创作」上那颗角标。
  /// 独立 tab 没有「改动就在眼皮底下」的同屏感,这颗点是全部的补偿。
  final bool changedUnseen;

  bool get isEmpty => msgs.isEmpty;

  AssistantState copyWith({
    List<AssistantMsg>? msgs,
    List<ArchivedSession>? sessions,
    ConversationMeta? currentMeta,
    bool clearCurrentMeta = false,
    bool? temporary,
    bool? running,
    List<QueuedAsk>? queue,
    List<ToolTrace>? liveTools,
    String? stage,
    String? liveText,
    String? liveReasoning,
    bool? changedUnseen,
    Map<String, String>? jobs,
    AssistantMode? mode,
  }) => AssistantState(
    msgs: msgs ?? this.msgs,
    sessions: sessions ?? this.sessions,
    currentMeta: clearCurrentMeta ? null : currentMeta ?? this.currentMeta,
    temporary: temporary ?? this.temporary,
    running: running ?? this.running,
    queue: queue ?? this.queue,
    liveTools: liveTools ?? this.liveTools,
    stage: stage ?? this.stage,
    liveText: liveText ?? this.liveText,
    liveReasoning: liveReasoning ?? this.liveReasoning,
    changedUnseen: changedUnseen ?? this.changedUnseen,
    jobs: jobs ?? this.jobs,
    mode: mode ?? this.mode,
  );
}

/// 当前显示模型 → 后端 agent 认的**图片生成模型**档位。
///
/// 服务端只看三件事:是不是 `anima`、是不是 `krea`、是不是以 `nai_v5` 开头,
/// 其余一律回落 4.5(见 `agent_router/router.py:resolve_preset_and_backend`)。
/// 所以这里的后缀写什么都行,分档正确即可。
///
/// 不发这个字段的话服务端恒用 4.5 的预设 —— 对 krea 来说基本等于没写提示词。
String agentImageModel(String displayModel) {
  if (isAnimaModel(displayModel)) return 'anima';
  if (isKreaModel(displayModel)) return 'krea';
  if (isNai5Model(displayModel)) return 'nai_v5_full';
  return 'nai_v45_full';
}

/// 这个图片模型能不能用 AI 助手。
///
/// Anima / Krea 一律不行:那两条走服务端 Modal,提示词体系与 NAI 完全不同
/// (krea 吃的是连贯自然语言),而助手的预设、工具、`nai_draw` 围栏都是按 NAI 写的。
/// 硬跑也出得来东西,只是对那两个模型基本等于没写 —— 挡住比让人对着一个看不出
/// 哪儿不对的结果琢磨强。将来自定义接口那条也照这个判,内置预设同样只有 NAI 两份。
bool assistantSupportsModel(String displayModel) =>
    !isAnimaModel(displayModel) && !isKreaModel(displayModel);

/// 一份提议**拿去生成**时发出的状态。纯函数,不碰任何 provider。
///
/// 提议按 [mode] 写入提示词与角色。采样、Vibe、精确参考和图生图
/// 均沿用目标画布的配置与启用状态；重绘遮罩只用于原来的重绘任务。
///
/// 坐标开关虽然挂在参数里,却是**角色分区的一部分**:它决定分区里那几个坐标
/// 算不算数。分区只认 AI 的,开关也跟着 AI 走 —— 沿用画布上开着的开关,
/// AI 没摆位时那几个默认空格就会被当成用户指定的站位发出去。
GenerateState proposalSendState(
  GenerateState canvas,
  DrawProposal r,
  SectionImport mode, {
  required String Function() newId,
  List<CharacterLibrarySource?> characterSources = const [],
  bool allowEditNegative = false,
  bool disablePreviousSection = false,
  bool foldLibraryImports = true,
  PromptImportBinding binding = const PromptImportBinding(),
  void Function(PromptImportBinding)? onBinding,
}) {
  final built = buildAgentCharacters(
    [
      for (final c in r.characters)
        (
          name: c.name,
          positive: c.positive,
          negative: c.negative,
          position: c.position,
        ),
    ],
    model: canvas.params.model,
    newId: newId,
  );
  final blocks = r.libraryBlocksOnly && !foldLibraryImports
      ? const <PromptBlock>[]
      : r.blocks;
  final globals = blocks
      .where((b) => b.character == -1 && (allowEditNegative || !b.negative))
      .toList();
  final firstSubject = r.blocks
      .where(
        (b) =>
            !b.negative &&
            (b.kind == PromptBlockKind.character ||
                b.kind == PromptBlockKind.scene),
      )
      .firstOrNull;
  final subjectName = assistantSectionName(
    firstSubject?.name ?? r.characters.firstOrNull?.name,
  );
  return importPromptsInto(
    canvas,
    r.positive,
    r.negative,
    mode,
    newId: newId,
    sectionName: assistantSectionName(r.section),
    fallbackName: subjectName.isEmpty ? 'AI' : subjectName,
    binding: binding,
    clearNegative: r.clearNegative,
    allowEditNegative: allowEditNegative,
    disablePreviousAiSection: disablePreviousSection,
    onBinding: onBinding,
    decorate: globals.isEmpty
        ? null
        : (row, retained, reserved) =>
              decorateProposalRow(row, globals, retained, reserved, newId),
  ).copyWith(
    characters: [
      for (final (index, character) in decorateProposalCharacters(
        built.chars,
        blocks,
        newId,
      ).indexed)
        if (characterSources.elementAtOrNull(index) case final source?)
          character.copyWith(source: source.id, avatar: source.preview)
        else
          character,
    ],
    inpaint: null,
    params: canvas.params.copyWith(useCoords: built.placed),
  );
}

List<CharacterLibrarySource?> proposalCharacterSources(
  DrawProposal draw,
  Iterable<TagEntry> entries,
  Map<String, String> publicCovers, {
  Map<String, String> usedOcs = const {},
}) {
  if (entries.isEmpty) return const [];
  // Semantic presets can rename both the role and its block. A lookup
  // still identifies a copy of the OC inside this particular character.
  final evidence = [
    ...draw.blocks,
    if (usedOcs.isNotEmpty)
      ...PromptBlock.fromLibraryParts(draw.toJson(includeBlocks: false), {
        'oc': usedOcs,
      }),
  ];
  final sources = <CharacterLibrarySource?>[];
  for (final (index, c) in draw.characters.indexed) {
    final query = CharacterLibraryQuery([
      (c.name, c.positive),
      for (final block in evidence)
        if (block.character == index &&
            !block.negative &&
            block.kind == PromptBlockKind.character)
          (block.name, block.libraryText ?? block.text),
    ]);
    final entry = query.match(entries);
    sources.add(
      entry == null
          ? null
          : (id: entry.id, preview: tagPreviewOf(entry, publicCovers)),
    );
  }
  return sources;
}

/// 提议里用到的库内画师串,把它们的负面补进负向(去重,同灵感页加画风)。
///
/// 画师串是占位符换回来的,内容逐字不动,按整串出现在正向(含角色正向)里认。
DrawProposal proposalWithArtistNegatives(
  DrawProposal r,
  Iterable<TagEntry> artists, {
  Iterable<String> previousPositives = const [],
  DrawProposal? previousDraw,
}) {
  if (previousDraw != null) r = _restoreRevisionBlocks(r, previousDraw);
  if (r.clearNegative) return r;
  final existing = {
    ...previousPositives,
    if (previousDraw != null) ...[
      previousDraw.positive,
      for (final c in previousDraw.characters) c.positive,
    ],
  }.map(outputOf).toList();
  final texts = [
    r.positive,
    for (final c in r.characters) c.positive,
  ].map(outputOf).toList(growable: false);
  final used = <TagEntry, RegExp>{};
  for (final e in artists) {
    final body = _libraryBody(e.positive);
    if (body.isEmpty || _libraryBody(e.negative).isEmpty) continue;
    final pattern = _librarySpan(body, insideWeight: true);
    if (texts.any(pattern.hasMatch)) used[e] = pattern;
  }
  if (used.isEmpty) return r;

  // Offset annotations refer to the returned prompt. Only its outer whitespace
  // changes before the new library terms are appended.
  final shift = r.negative.length - r.negative.trimLeft().length;
  final blocks = [
    for (final b in r.blocks)
      if (shift > 0 && b.negative && b.character == -1)
        b.atSpan(b.start - shift, b.text)
      else
        b,
  ];
  final added = <TagEntry, (int, String)>{};
  final negative = appendTagNegatives(
    r.negative,
    used.keys.where((entry) => !existing.any(used[entry]!.hasMatch)),
    onAdded: (entry, at, body) => added[entry] = (at, body),
  );
  final before = r.negative.trim();
  final spec = {'positive': r.positive};
  final recovered = PromptBlock.fromKnownParts(spec, {
    'artist': {for (final e in used.keys) e.name: _libraryBody(e.positive)},
  });
  final styles = [
    for (final b in blocks)
      if (!b.negative && b.character == -1 && b.kind == PromptBlockKind.style)
        b,
    for (final b in completePromptBlocks(recovered, spec))
      if (!blocks.any((existing) => _overlapsBlock(existing, b))) b,
  ];
  // Older chats and a first canvas reference may only have library text.
  // Keep all used sources in the comparison so shared exclusions are ambiguous.
  Map<TagEntry, (int, String)> legacySpans() {
    final source = StringBuffer();
    final entries = <PromptBlock, TagEntry>{};
    for (final entry in used.keys) {
      if (source.isNotEmpty) source.write(', ');
      final text = _libraryBody(entry.negative);
      entries[PromptBlock(
            kind: PromptBlockKind.style,
            name: entry.name,
            text: text,
            start: source.length,
            negative: true,
          )] =
          entry;
      source.write(text);
    }
    final spans = revisedNegativeSpans(
      source.toString(),
      entries.keys,
      before,
      libraryFallback: true,
    );
    return {for (final e in spans.entries) entries[e.key]!: e.value};
  }

  Map<TagEntry, (int, String)>? legacy;
  for (final entry in used.keys) {
    final owner = styles
        .where((b) => used[entry]!.hasMatch(b.text))
        .singleOrNull;
    if (owner == null ||
        used.values.where((match) => match.hasMatch(owner.text)).length != 1) {
      continue;
    }
    if (blocks.any(
      (b) =>
          b.negative &&
          b.character == -1 &&
          b.kind == owner.kind &&
          b.name == owner.name,
    )) {
      if (!blocks.contains(owner)) blocks.add(owner);
      continue;
    }
    final sourceNegative = _libraryBody(entry.negative);
    final copy = _librarySpan(sourceNegative).allMatches(before).singleOrNull;
    // Prefer an exact copy or a span we appended ourselves.
    final shared = used.keys.any(
      (e) => e != entry && _libraryBody(e.negative) == sourceNegative,
    );
    var span = !shared && copy != null
        ? (copy.end - copy[1]!.length, copy[1]!)
        : added[entry];
    final inferred = span == null;
    if (span == null &&
        !shared &&
        existing.any(used[entry]!.hasMatch) &&
        (previousDraw == null ||
            previousDraw.negative.isNotEmpty &&
                !previousDraw.blocks.any(
                  (b) => b.negative && b.character == -1,
                ))) {
      span = (legacy ??= legacySpans())[entry];
    }
    if (span == null) continue;
    final block = PromptBlock(
      kind: owner.kind,
      name: owner.name,
      icon: owner.icon,
      text: span.$2,
      start: span.$1,
      negative: true,
    );
    final overlap = blocks.where((b) => _overlapsBlock(b, block)).toList();
    if (overlap.isNotEmpty) {
      if (inferred) continue;
      // An exact echo may already have a generic "exclusions" label.
      // Never take part of a larger annotation or another style's pair.
      final previous = overlap.singleOrNull;
      if (previous == null ||
          previous.text != block.text ||
          previous.start != block.start ||
          previous.counterpartIn(blocks) != null) {
        continue;
      }
      blocks.remove(previous);
    }
    if (!blocks.contains(owner)) blocks.add(owner);
    blocks.add(block);
  }
  return DrawProposal(
    section: r.section,
    libraryBlocksOnly: r.libraryBlocksOnly,
    positive: r.positive,
    negative: negative,
    clearNegative: r.clearNegative && negative.isEmpty,
    characters: r.characters,
  ).withValidatedBlocks(blocks);
}

DrawProposal _restoreRevisionBlocks(
  DrawProposal current,
  DrawProposal previous,
) {
  final spans = revisedNegativeSpans(
    previous.negative,
    previous.blocks,
    current.negative,
  );
  final blocks = [...current.blocks];
  // A negative-only edit may omit the positive labels as well.
  if (current.positive == previous.positive) {
    for (final b in previous.blocks) {
      if (b.character == -1 &&
          !b.negative &&
          !blocks.any((other) => _overlapsBlock(b, other))) {
        blocks.add(b);
      }
    }
  }
  for (final entry in spans.entries) {
    final old = entry.key;
    final (at, text) = entry.value;
    final candidate = old.atSpan(at, text);
    if (blocks.any(
      (b) =>
          _overlapsBlock(b, candidate) &&
          (b.kind != old.kind || b.name != old.name),
    )) {
      continue;
    }
    var label = old;
    final partner = old.counterpartIn(previous.blocks);
    if (partner != null &&
        !blocks.any(
          (b) =>
              !b.negative &&
              b.character == -1 &&
              b.kind == partner.kind &&
              b.name == partner.name,
        )) {
      final match = _librarySpan(
        partner.text,
      ).allMatches(current.positive).singleOrNull;
      if (match != null) {
        final body = match[1]!;
        final positive = partner.atSpan(match.end - body.length, body);
        final overlap = blocks.where((b) => _overlapsBlock(b, positive));
        if (overlap.isEmpty) {
          blocks.add(positive);
        } else if (overlap.singleOrNull case final b?
            when b.start == positive.start &&
                b.text == body &&
                b.kind == partner.kind) {
          label = b;
        }
      }
    }
    final block = label.atSpan(at, text, negative: true);
    if (!blocks.any(
      (b) =>
          _overlapsBlock(b, block) ||
          b.negative &&
              b.character == -1 &&
              b.kind == block.kind &&
              b.name == block.name,
    )) {
      blocks.add(block);
    }
  }
  return blocks.length == current.blocks.length
      ? current
      : current.withValidatedBlocks(blocks);
}

String _libraryBody(String text) =>
    text.replaceAll(RegExp(r'^[,，\s]+|[,，\s]+$'), '');

/// Match whole tags and tolerate spacing around separators while preserving
/// all weight syntax. Capture only the body so its exact offsets survive.
RegExp _librarySpan(String body, {bool insideWeight = false}) {
  final terms = body.split(RegExp(r'\s*[,，]\s*')).map(RegExp.escape);
  final edge = insideWeight ? r'[,，{}\[\]\n]|::' : r'[,，\n]';
  final content = terms.join(r'\s*[,，]\s*');
  return RegExp('(?:^|$edge)\\s*($content)(?=\\s*(?:\$|$edge))');
}

bool _overlapsBlock(PromptBlock a, PromptBlock b) =>
    a.negative == b.negative &&
    a.character == b.character &&
    a.start < b.start + b.text.length &&
    b.start < a.start + a.text.length;

String withArtistNegatives(DrawProposal r, Iterable<TagEntry> artists) =>
    proposalWithArtistNegatives(r, artists).negative;

/// 创作页有没有可带给 AI 的东西。全空时「引用创作页」那颗按钮没意义,置灰。
///
/// 角色要连正向词一起看:一个刚加出来、名字都还没填的空角色带过去等于噪音。
String canvasPositive(GenerateState g) =>
    joinSections(g.sections, g.prompt, positive: true);
String canvasNegative(GenerateState g) =>
    joinSections(g.sections, g.negativePrompt, positive: false);

String assistantCanvasBlockSummary(
  GenerateState canvas,
  PromptImportBinding binding,
) => assistantCanvasBlockContext(
  canvas,
  binding,
  binding.sectionId != null
      ? SectionImport.aiSection
      : SectionImport.appendMain,
).summary;

/// Only folds at this conversation's import destination supply edit anchors.
({String summary, DrawProposal? source}) assistantCanvasBlockContext(
  GenerateState canvas,
  PromptImportBinding binding,
  SectionImport mode,
) {
  final dedicated = mode == SectionImport.aiSection;
  final row = dedicated
      ? canvas.sections
            .where((r) => !r.isMain && r.id == binding.sectionId)
            .firstOrNull
      : null;
  if (mode == SectionImport.newSection || dedicated && row == null) {
    return (summary: '', source: null);
  }
  final links = row?.foldLinks ?? canvas.promptFoldLinks;
  final positive = row?.positive ?? canvas.prompt;
  final negativeText = row?.negative ?? canvas.negativePrompt;
  final blocks = <PromptBlock>[];
  final summary = <String>[if (row != null) 'AI 分区「${row.name}」'];
  for (final negative in [false, true]) {
    final plain = negative ? negativeText : positive;
    final draft = pickEditorText(
      negative
          ? row?.negativeRaw ?? canvas.negativePromptRaw
          : row?.positiveRaw ?? canvas.promptRaw,
      plain,
    );
    final ids = (negative ? binding.negative : binding.positive)?.linkIds;
    final byName = {
      for (final link in links)
        if (mode != SectionImport.appendMain || ids?.contains(link.id) == true)
          (negative ? link.negativeName : link.positiveName): link,
    };
    final enabled =
        row?.enabled ??
        (negative ||
            canvas.sections.where((s) => s.isMain).firstOrNull?.enabled !=
                false);
    final labels = <String>[];
    for (final fold in parseFolds(draft)) {
      final link = byName[fold.name];
      if (mode == SectionImport.appendMain && link == null) continue;
      final body = outputOf(draft.substring(fold.bodyStart, fold.bodyEnd));
      final contents = negative && enabled && body.isNotEmpty
          ? ' → ${jsonEncode(body)}'
          : '';
      labels.add('${labels.length + 1}. ${fold.name}$contents');
      if (!enabled || body.isEmpty) continue;
      // Use the existing category and editor title to recover the wire label.
      // A manual fold can still be read by name without inventing a pairing.
      final kind = PromptBlockKind.values
          .where((k) => k.libraryId == link?.temporaryCategory)
          .firstOrNull;
      if (kind == null) continue;
      final title = fold.name;
      final suffix = title.lastIndexOf(' · ${kind.label}');
      final prefix = '${kind.glyph} ';
      if (!title.startsWith(prefix) || suffix <= prefix.length) continue;
      final match = _librarySpan(body).allMatches(plain).singleOrNull;
      if (match == null) continue;
      final matched = match[1]!;
      blocks.add(
        PromptBlock(
          kind: kind,
          name: title.substring(prefix.length, suffix),
          text: matched,
          start: match.end - matched.length,
          icon: link?.temporaryIcon,
          negative: negative,
        ),
      );
    }
    if (labels.isNotEmpty) {
      summary.add(
        '${row == null ? "主体" : ""}${negative ? "负面" : ""}块顺序：${labels.join(negative ? "\n" : "、")}',
      );
    }
  }
  return (
    summary: summary.join('\n'),
    source: blocks.any((b) => b.negative)
        ? DrawProposal(
            positive: positive,
            negative: negativeText,
          ).withValidatedBlocks(blocks)
        : null,
  );
}

bool canvasHasContent(GenerateState g) {
  final composed = composeSections(g);
  return composed.prompt.trim().isNotEmpty ||
      composed.negativePrompt.trim().isNotEmpty ||
      composed.characters.any((c) => c.enabled && c.positive.trim().isNotEmpty);
}

final assistantProvider = NotifierProvider<AssistantNotifier, AssistantState>(
  AssistantNotifier.new,
);

/// 历史里保留 `nai_draw` 围栏的 AI 轮数。取舍见 [historyFenceIds]。
const _keepFences = 2;

class AssistantNotifier extends Notifier<AssistantState> {
  final _legacyAgentServers = <String>{};

  StreamSubscription<AgentEvent>? _sub;
  GenAbort? _turnAbort;
  final _generating = <String>{};
  void _cancelTurn() {
    _turnAbort?.abort();
    _turnAbort = null;
  }

  final _imageClients = <http.Client>{};
  http.Client? _activeImage;
  bool _preparing = false;

  /// 发号作废:取消 / 又发了一次时,回来的旧事件对不上号,整轮丢弃。
  int _seq = 0;

  String? _preparingQueueId;
  QueuedAsk? _runningAsk;

  bool get _busy => state.running || _preparing;

  /// The current turn can be preparing attachments before the first reply.
  bool get canChangeConversation => !_busy && state.queue.isEmpty;

  int _idSeq = 0;

  AssistantStore get _store => ref.read(appStoresProvider).assistant;

  /// 当前对话每一轮的调试记录(见 [AgentTrace]),助手设置里导出用。
  /// 开新对话、打开历史会话时清掉 —— 导出的是「当前对话」。
  List<AgentTrace> _traces = const [];

  /// 正在跑的那一轮的记录。收尾(完成、失败、停下)时进 [_traces]。
  AgentTrace? _liveTrace;

  @override
  AssistantState build() {
    ref.onDispose(() {
      for (final client in _imageClients) {
        client.close();
      }
      _imageClients.clear();
      _cancelTurn();
      _sub?.cancel();
      _sub = null;
    });
    final s = _store;
    _traces = s.initialTraces;
    return AssistantState(
      msgs: s.initialCurrent,
      sessions: s.initialSessions,
      currentMeta: s.initialCurrentMeta,
      mode: conversationMode(s.initialCurrent),
    );
  }

  /// 换模式。只影响之后发的消息,已经发出去的那几轮不动。
  void setMode(AssistantMode mode) {
    if (state.mode == mode) return;
    _set(state.copyWith(mode: mode), persist: false);
  }

  String _newId() => '${DateTime.now().microsecondsSinceEpoch}-${_idSeq++}';

  AssistantMsg? _msg(String id) =>
      state.msgs.where((m) => m.id == id).firstOrNull;

  int get _now => DateTime.now().millisecondsSinceEpoch;

  /// 先改状态(立即生效),再尽力落盘。[persist] = false 用于纯运行态
  /// (工具轨迹、阶段文案)的改动,不值得为它写盘。
  void _set(AssistantState next, {bool persist = true}) {
    if (!next.temporary && next.currentMeta == null) {
      next = next.copyWith(currentMeta: next.currentSession?.meta);
    }
    state = next;
    if (persist) {
      _store.schedule(
        next.temporary ? const [] : next.msgs,
        next.sessions,
        currentMeta: next.temporary ? null : next.currentMeta,
      );
    }
  }

  // ---- 排队 ----

  /// 发一句。正在跑或前面还排着别的,就排到队尾,按顺序一句句发。
  Future<void> submit(
    String text, {
    Uint8List? image,
    List<Uint8List> images = const [],
    bool withCanvas = false,
    void Function()? onAccepted,
  }) {
    final attachments = [?image, ...images];
    if (text.trim().isEmpty && attachments.isEmpty) return Future.value();
    // 空闲时沿用即时发送的接纳点：校验/存图失败仍保留输入框。
    if (!_busy && state.queue.isEmpty) {
      return send(
        text,
        images: attachments,
        withCanvas: withCanvas,
        onAccepted: onAccepted,
      );
    }
    if (attachments.length > kAssistantMaxAttachments ||
        attachments.any((bytes) => bytes.isEmpty)) {
      return Future.error(
        StateError('图片附件无效或超过 $kAssistantMaxAttachments 张，未加入队列。'),
      );
    }
    ref.read(editorSessionsProvider).flushPending();
    final ask = QueuedAsk(
      id: _newId(),
      text: text,
      at: _now,
      images: List.unmodifiable([
        for (final bytes in attachments)
          Uint8List.fromList(bytes).asUnmodifiableView(),
      ]),
      withCanvas: withCanvas,
      sourceCanvasId: ref.read(canvasWorkspaceProvider).activeId,
      sourceState: ref.read(generateProvider),
      mode: state.mode,
      planSelection: _selectedPlan(),
    );
    _set(state.copyWith(queue: [...state.queue, ask]), persist: false);
    onAccepted?.call();
    return _drain();
  }

  /// 停下 / 出错之后接着发排着的。
  Future<void> resumeQueue() => _drain();

  String? _selectedPlan() {
    final key = ref.read(effectiveAssistantModelKeyProvider);
    return planChoiceOf(key) == null ? null : key;
  }

  void unqueue(String id) {
    _set(
      state.copyWith(
        queue: [
          for (final q in state.queue)
            if (q.id != id) q,
        ],
      ),
      persist: false,
    );
    // 正在准备的队首也能取消。旧授权/存图完成后由序号检查拦住。
    if (_preparingQueueId == id) {
      _seq++;
      _preparing = false;
      _preparingQueueId = null;
      unawaited(_drain());
    }
  }

  Future<void> _drain() {
    if (!ref.mounted || _busy || state.queue.isEmpty) return Future.value();
    final next = state.queue.first;
    return _send(
      next.text,
      images: next.images,
      withCanvas: next.withCanvas,
      queued: next,
    );
  }

  // ---- 发一轮 ----

  /// 已完成回合的对话历史。**这条链路服务端不存历史**,不回带就等于每轮都是新对话。
  ///
  /// AI 轮要带上当初那个 `nai_draw` 围栏(见 [replayText])。只回正文的话模型看不见
  /// 自己上一轮写了什么,「把头发改成金色」得从头推一遍,连角色和画风都要重新查
  /// 一次工具 —— 用户看到的就是「怎么又查了一遍」。
  ///
  /// 但**只留最近 [_keepFences] 个**。围栏装的是完整提示词不是增量,再往前翻是同一幅画的
  /// 旧版本,按每个一两百 token 算,一屏历史堆下来比整份预设还大,而且每个请求都付一遍。
  ///
  /// 为什么不是只留一个:最新那条说的是**现在**什么样,而「还是把刚才那个加回来吧」
  /// 指的是上一版 —— 只留一个的话模型看不见刚被去掉的是什么。再往前的只留正文,
  /// 正文本来就写着「给你加了氛围词」这类交代,读起来不断。
  ///
  /// bot 那条是每轮都堆的(它的历史落在服务端,那边另有取舍),这儿不跟。
  ///
  /// 失败的那一轮连同它的用户提问一起丢掉:留一条没有回复的 user 轮在历史里,
  /// 下一轮模型会以为自己上次没答上来。
  ///
  /// 轮数按助手设置里的「上下文轮数」截([recentTurns])。两条路都在这儿截:自定义接口
  /// 没人替它截;后端那条服务端也按同一个数截(随请求发过去),两边对得上。
  ///
  /// **不往这里补「用户手改了什么」的合成消息。** 试过一版,撤了:用户要让模型
  /// 看见自己改成什么样,勾一下「引用创作页」就是了,那份是全量的、也不会说错;
  /// 合成消息反而会跟用户打架 —— 它写死「别改回去」,而用户下一句完全可能就是
  /// 「还是把刚才那个加回来吧」。
  List<Map<String, String>> _history([List<AssistantMsg>? messages]) {
    final msgs = messages ?? state.msgs;
    final withFence = historyFenceIds(msgs, _keepFences);
    final out = <Map<String, String>>[];
    String? pendingUser;
    for (final m in msgs) {
      switch (m.role) {
        case MsgRole.user:
          pendingUser = m.text;
        case MsgRole.ai:
          if (pendingUser != null) {
            out.add({'role': 'user', 'content': pendingUser});
            pendingUser = null;
          }
          final replay = withFence.contains(m.id) ? replayText(m) : m.text;
          if (replay.trim().isNotEmpty) {
            out.add({'role': 'assistant', 'content': replay});
          }
        case MsgRole.error:
          pendingUser = null;
      }
    }
    return recentTurns(out, assistantSettingsOf(ref).historyTurns);
  }

  /// 当前画面的角色,转成后端要的形状。
  ///
  /// **站位要换算**:app 里存的是网格 id(`B2`)或自由坐标,后端认的是归一化
  /// `"x,y"` 四位小数。直接发 `B2` 模型看不懂,构图信息等于没给。
  List<Map<String, dynamic>> _charsForAgent(GenerateState g) => [
    for (final c in g.characters)
      if (c.enabled)
        {
          'name': c.name,
          'positive': c.positive,
          'negative': c.negative,
          'position': switch (resolveCharacterCenter(c.position)) {
            final p? => formatFreeformPosition(p.x, p.y),
            null => '',
          },
        },
  ];

  Future<List<TagEntry>> _turnCatalog(
    TagCategory category,
    LibraryScope scope,
  ) async {
    if (scope != LibraryScope.all) return const [];
    try {
      return await ref.read(publicTagsProvider(category).future);
    } catch (_) {
      return const [];
    }
  }

  /// 发一轮。[images] 是用户带的全部原图，按顺序存进 blob。
  /// [image] 保留旧单图调用兼容；同时传入时放在 [images] 前面。
  ///
  /// [withCanvas] = 把创作页**当前**的正向/负向/角色一并发过去,让 AI 在它上面改。
  /// **默认不发**,与「导入」同一个道理:AI 碰用户的画布,两个方向都得用户按一下。
  /// 自动发的毛病在于「画个赛博朋克少女」这种明明想从头来的请求,也会被预设里那句
  /// 「把它作为基线改写」拽着把旧词拖进来,而用户看不出是谁干的。
  ///
  /// 不发时后端那块 `current_prompt_context` 整块不拼(三项全空即视为没有),
  /// 所以这里传空串/空表就够,不需要另加开关字段。
  ///
  /// 模式用输入框上方现在选着的([AssistantState.mode]),重新生成也是 —— 按钮上写着
  /// 什么就按什么发。「纯文本格式」看助手设置里现在的开关。
  Future<void> send(
    String text, {
    Uint8List? image,
    List<Uint8List> images = const [],
    bool withCanvas = false,
    void Function()? onAccepted,
  }) => _send(
    text,
    images: [?image, ...images],
    withCanvas: withCanvas,
    onAccepted: onAccepted,
  );

  Future<void> _send(
    String text, {
    List<Uint8List> images = const [],
    bool withCanvas = false,
    AssistantMsg? replacing,
    QueuedAsk? queued,
    void Function()? onAccepted,
  }) async {
    if (state.running || _preparing) return;
    final trimmed = text.trim();
    if (trimmed.isEmpty && images.isEmpty) return;
    final original = state.msgs;
    final temporary = state.temporary;
    final replaceAt = replacing == null
        ? original.length
        : original.indexOf(replacing);
    if (replaceAt < 0) return;
    ref.read(editorSessionsProvider).flushPending();
    final sourceCanvasId =
        queued?.sourceCanvasId ?? ref.read(canvasWorkspaceProvider).activeId;
    final GenerateState sourceState =
        queued?.sourceState ?? ref.read(generateProvider);
    _preparing = true;
    _preparingQueueId = queued?.id;
    final seq = ++_seq;
    bool valid() =>
        ref.mounted &&
        seq == _seq &&
        identical(state.msgs, original) &&
        !state.running &&
        (queued == null || state.queue.any((q) => q.id == queued.id));
    try {
      if (images.length > kAssistantMaxAttachments) {
        throw StateError('一条消息最多添加 $kAssistantMaxAttachments 张图片');
      }
      if (images.any((image) => image.isEmpty)) {
        throw StateError('图片附件为空，未发送本轮消息。');
      }
      // 界面已经挡了(见 _ModelGate),这儿再挡一道:自动生成、重试这些不经过界面。
      await ref.read(assistantModelPrefProvider.future);
      if (!valid()) return;
      final model = sourceState.params.model;
      final imageKey = imageChoiceKeyOf(
        ref.read(effectiveAssistantModelKeyProvider),
      );
      if (imageKey == null && !assistantSupportsModel(model)) {
        _pushError(
          'AI 助手暂不支持 Anima / Krea,去创作页换成 NAI 再来',
          AssistErrorKind.unknown,
        );
        return;
      }

      if (_selectedPlan() != null) {
        await ref.read(planAccountsProvider.future);
        if (!valid()) return;
      }
      final endpoint = ref.read(assistantEndpointProvider);
      final plan = endpoint is PlanEndpoint;
      final modelKey = ref.read(effectiveAssistantModelKeyProvider);
      final acceptsApiSupplement =
          endpoint != null &&
          !plan &&
          customEndpointIdOf(modelKey) == endpoint.id;
      if (queued != null && queued.planSelection != _selectedPlan()) {
        _pushError(
          '排队时选择的 ChatGPT 账户或模型已有变化，请移除这条消息后重新发送。',
          AssistErrorKind.auth,
        );
        return;
      }
      final base = plan ? '' : ref.read(backendBaseProvider).value ?? '';
      final sid = plan
          ? ''
          : (await ref.read(botSessionProvider.future))?.sessionId ?? '';
      if (!valid()) {
        return;
      }
      // 选了自定义接口就在本机跑 agent 循环,否则打 Plana 后端那条 SSE。
      // 没有 Bot 授权只能走前一条:后端渠道要授权(界面上也不列)。
      if (imageKey == null && sid.isEmpty && endpoint == null) {
        try {
          await ref.read(agentModelsProvider.future);
        } catch (_) {}
        if (!valid()) {
          return;
        }
        if (ref.read(assistantModelKeyProvider).isEmpty) {
          _pushError('没有 Bot 授权时只能用免费模型或自定义接口,先在顶部选一个', AssistErrorKind.auth);
          return;
        }
      }
      if (imageKey == null && endpoint == null && base.trim().isEmpty) {
        _pushError('未配置后端地址，原对话已保留。', AssistErrorKind.unknown);
        return;
      }

      // 历史必须在把这条 user 消息追进去**之前**取,否则本轮问题会重复一遍。
      final preceding = original.take(replaceAt).toList();

      // 画布是空的就当没勾 —— 记在消息上的也是这个结果,免得气泡挂着「引用了创作页」
      // 而实际什么都没发出去。
      final g = composeSections(sourceState);
      final canvas = imageKey == null && withCanvas && canvasHasContent(g);
      final picked = queued?.mode ?? state.mode;
      final noDraw = assistantSettingsOf(ref).noDraw;

      var hashes = const <String>[];
      if (images.isNotEmpty) {
        if (endpoint == null && imageKey == null && images.length > 1) {
          for (final image in images) {
            await decodeImageSize(image);
          }
          if (!valid()) return;
        }
        hashes =
            replacing?.imageHashes ??
            await _store.putImages(images, temporary: temporary);
      }
      if (!valid()) {
        return;
      }

      final askId = queued?.id ?? _newId();
      _runningAsk = QueuedAsk(
        id: askId,
        text: trimmed,
        at: _now,
        images: images,
        withCanvas: canvas,
        sourceCanvasId: sourceCanvasId,
        sourceState: sourceState,
        mode: picked,
      );
      _set(
        state.copyWith(
          currentMeta: _acceptedTurnMeta(),
          msgs: [
            ...preceding,
            AssistantMsg(
              id: askId,
              role: MsgRole.user,
              text: trimmed,
              at: _now,
              imageHashes: hashes,
              withCanvas: canvas,
              mode: picked,
            ),
          ],
          queue: [
            for (final q in state.queue)
              if (q.id != queued?.id) q,
          ],
          running: true,
          liveTools: const [],
          liveText: '',
          liveReasoning: '',
          // 一开始是模型在想,不是在查资料:大多数轮次根本不调工具,开场就报「查资料」
          // 是在说一件还没发生、多半也不会发生的事。真调了工具再切过去(见下面的事件)。
          stage: imageKey == null ? l10nNow.thinking : l10nNow.drawingImage,
        ),
      );
      _preparing = false;
      _preparingQueueId = null;
      onAccepted?.call();
      if (imageKey != null) {
        await _imageTurn(imageKey, trimmed, images, seq);
        return;
      }
      // 记录跟着这条提问一起开:下面还要等灵感库、规则这些,这期间按了停止也得收尾。
      // 设置快照等那些取齐了再补上。
      final trace = AgentTrace(
        startedAt: _now,
        route: plan
            ? AgentTrace.routePlan
            : endpoint != null
            ? AgentTrace.routeCustom
            : AgentTrace.routeBackend,
        userText: trimmed,
        settings: <String, Object?>{},
      );
      _liveTrace = trace;

      final preferences = await ref.read(assistantSettingsProvider.future);
      final selection = preferences.libraries;
      var libraryAuthorized = sid.isNotEmpty;
      if (plan &&
          !selection.paused &&
          selection.enabled.contains(LibrarySelection.public)) {
        try {
          libraryAuthorized = await ref.read(botSessionProvider.future) != null;
        } catch (_) {
          libraryAuthorized = false;
        }
      }
      if (!ref.mounted || seq != _seq) return;
      final usesExternal =
          !selection.paused &&
          selection.enabled.any(
            (id) =>
                id != LibrarySelection.local && id != LibrarySelection.public,
          );
      final sources = usesExternal
          ? await ref.read(ocSourcesProvider.future)
          : const <OcSource>[];
      if (!ref.mounted || seq != _seq) return;
      final active = selection.active(
        sources.map((s) => s.id),
        botAuthorized: libraryAuthorized,
      );
      final scope = active.isEmpty
          ? LibraryScope.none
          : active.contains(LibrarySelection.public)
          ? LibraryScope.all
          : LibraryScope.local;
      final strictScope =
          preferences.sourceSelection != null || scope == LibraryScope.none;
      var local = const <TagEntry>[];
      if (active.contains(LibrarySelection.local)) {
        try {
          local = (await ref.read(tagLibraryProvider.future)).entries;
        } catch (_) {}
      }
      if (!ref.mounted || seq != _seq) return;
      final (publicArtists, publicOcs) = await (
        _turnCatalog(TagCategory.artist, scope),
        _turnCatalog(TagCategory.character, scope),
      ).wait;
      if (!ref.mounted || seq != _seq) return;
      final blocks = ref.read(publicTagBlocksProvider);
      final artists = AssistantReferences(
        TagCategory.artist,
        local,
        publicArtists,
        blocks[TagCategory.artist] ?? const PublicTagRule(),
        order: active,
        strictScope: strictScope,
      );
      final externalSources = sources
          .where((s) => active.contains(s.id))
          .toList();
      final repository = externalSources.isEmpty
          ? null
          : ref.read(ocRepositoryProvider);
      final turnOcs = <String, TagEntry>{};
      Future<AssistantReferences> ocReferences(
        String? query, {
        bool search = false,
      }) async {
        final externalBlocks = repository == null
            ? const <String, OcBlockRule>{}
            : ref.read(ocBlocksProvider);
        final refs = AssistantReferences(
          TagCategory.character,
          local,
          publicOcs,
          blocks[TagCategory.character] ?? const PublicTagRule(),
          order: active,
          strictScope:
              strictScope ||
              externalSources.any((s) => externalBlocks.containsKey(s.id)),
          external: repository == null
              ? const {}
              : await externalOcReferences(
                  repository,
                  externalSources,
                  query: query,
                  search: search,
                  blocks: externalBlocks,
                ),
        );
        for (final e in refs.entries) {
          turnOcs[e.id] = e;
        }
        return refs;
      }

      final lastDrawing = preceding.reversed
          .map((m) => m.draw)
          .nonNulls
          .firstOrNull;
      final ocs = await ocReferences(
        [
          trimmed,
          if (canvas) ...[
            canvasPositive(g),
            for (final c in _charsForAgent(g)) ...[
              c['name'] ?? '',
              c['positive'] ?? '',
            ],
          ],
          for (final message in preceding) ...[
            ...?message.resources['oc']?.keys,
            ...?message.resources['ocs']?.keys,
          ],
          for (final b in lastDrawing?.blocks ?? const <PromptBlock>[])
            if (!b.negative && b.kind == PromptBlockKind.character) b.name,
        ].join('\n'),
      );
      if (!ref.mounted || seq != _seq) return;
      bool allowed(String kind, String name, String value) => switch (kind) {
        'artist' || 'artists' => artists.allowsResource(name, value),
        'oc' || 'ocs' => ocs.allowsResource(name, value),
        _ => true,
      };
      final resources = <String, Map<String, String>>{
        for (final kind in latestResources(preceding).entries)
          kind.key: {
            for (final e in kind.value.entries)
              if (allowed(kind.key, e.key, e.value)) e.key: e.value,
          },
      };
      // A reply can carry the previous lookup ledger even when its text is
      // ordinary conversation. Only exclude content that replays a disabled
      // reference or its drawing proposal; the transcript itself stays intact.
      bool canReplay(AssistantMsg message) {
        for (final b in message.draw?.blocks ?? const <PromptBlock>[]) {
          if (b.libraryText case final body?) {
            final kind = b.kind == PromptBlockKind.style ? 'artist' : 'oc';
            if (!allowed(kind, b.name, body)) return false;
          }
        }
        final text = message.text.toLowerCase();
        for (final kind in message.resources.entries) {
          for (final entry in kind.value.entries) {
            if (allowed(kind.key, entry.key, entry.value)) continue;
            if (message.draw != null ||
                [entry.key, entry.value].any(
                  (part) =>
                      part.trim().isNotEmpty &&
                      text.contains(part.trim().toLowerCase()),
                )) {
              return false;
            }
          }
        }
        return true;
      }

      final previousDraw = preceding.reversed
          .where(canReplay)
          .map((message) => message.draw)
          .nonNulls
          .firstOrNull;
      final previousPositives = [
        if (canvas) ...[
          canvasPositive(g),
          for (final c in g.characters) c.positive,
          if (previousDraw != null) ...[
            previousDraw.positive,
            for (final c in previousDraw.characters) c.positive,
          ],
        ],
      ];
      final history = _history(
        blocks.isEmpty && !strictScope
            ? preceding
            : preceding.where(canReplay).toList(),
      );
      final tools = <ToolTrace>[];

      // 两条路([endpoint] 在上面取的)吐的是同一串事件、同一个 AgentResult,
      // 下面这段 listen 不用分叉。
      final imageModel = agentImageModel(g.params.model);
      // 规则主体:自定义过就用自定义的。**要 await** —— 和灵感库同一个坑,偏好没读完
      // 同步取到的是 null,会悄悄当成「没自定义」发出去。
      final family = rulesFamilyOf(imageModel);
      List<PresetRule>? custom;
      List<PresetRule> supplement = const [];
      String? presetName;
      try {
        final library = await ref.read(rulesLibraryProvider.future);
        custom = library.customRulesFor(family);
        if (acceptsApiSupplement) {
          supplement = library.supplementFor(family)?.rules ?? const [];
        }
        presetName = library.activeFor(family)?.name;
      } catch (_) {
        custom = null;
      }
      // 模式靠预设里那一段:在用的预设没写就什么都不加 —— 比如 NAI5 的对话里选了漫画,
      // 创作页又换成了 4.5,而 4.5 的预设里没有漫画段。消息上照旧记着用户选的那个。
      // 「无」不用查:走服务端又没自定义规则时,这一查就是白取一份默认规则。
      // 认的是和界面同一份([assistantModesProvider]):按钮上显示成「无」,就什么都不加。
      var effective = picked;
      if (modeNeedsPresetSection(picked)) {
        Set<AssistantMode> supported;
        try {
          supported = await ref.read(assistantModesProvider(family).future);
        } catch (_) {
          supported = const {AssistantMode.normal};
        }
        if (!supported.contains(picked)) effective = AssistantMode.normal;
      }
      final modeKeys = assistantModeKeys(effective);
      final useBlocks = semanticBlocksEnabled(custom, modeKeys);
      trace.settings.addAll({
        ..._modelSnapshot(endpoint),
        'image_model': imageModel,
        'rules': plan
            ? '${family.name} · ${presetName ?? (custom == null ? '默认' : '关闭')}'
            : '${family.name} · ${custom == null ? '默认' : '自定义'}',
        'mode': effective.name,
        'mode_keys': modeKeys,
        'no_draw': noDraw,
        'library_scope': scope.name,
        'library_sources': active,
        'oc_placeholders': preferences.ocPlaceholders,
        'history_turns': assistantSettingsOf(ref).historyTurns,
        'history_entries': history.length,
        'with_canvas': canvas,
        if (images.isNotEmpty) ...{
          'image_count': images.length,
          'image_bytes': images.fold<int>(
            0,
            (sum, image) => sum + image.length,
          ),
          'image_delivery': 'separate_images',
        },
      });
      final settings = assistantSettingsOf(ref);
      final toolsConfig = ToolSettings(
        disabledTools: scope == LibraryScope.none
            ? const {'search_artist', 'search_oc'}
            : const {},
        enabledOptions: settings.ocPlaceholders
            ? const {kOcPlaceholdersOption}
            : const {},
      );
      final channelModel = plan ? '' : ref.read(assistantModelKeyProvider);
      final runtime = agentRuntimeFor(
        endpoint: endpoint,
        backendBase: base,
        sessionId: sid,
        backendModel: channelModel,
        imageModel: imageModel,
        offline: plan ? null : ref.read(offlineTagsProvider),
        online: base.isEmpty
            ? null
            : CompletionOnlineTags(
                ref.read(tagCompletionProvider),
                sessionId: sid,
              ),
      );
      final note = [
        if (settings.allowEditNegative)
          '画师库负面是初始参考。续改时以当前提议或引用画布的负面为准，保留未改动的权重与分块。删除时返回修改后的完整 negative，清空时返回空字符串。',
        if (settings.allowEditNegative && useBlocks)
          '续改负面时，每个块在 negative 中独占一行，blocks.negative 按非空行逐一列出「类别·短名」。只编辑点名的块，保留其它块的名称、顺序、内容和权重。同一画风的正负沿用相同类别和短名，独立新增的排除词另起一行标为「其它·额外排除」。',
        if (!settings.allowEditNegative)
          '画布全局负面提示词已锁定，nai_draw 的顶层 negative 请留空。',
        if (settings.importTo == SectionImport.aiSection ||
            settings.importTo == SectionImport.newSection)
          '绘图时可在 nai_draw 顶层写 section（简短的中文分区名）。续改时输出本轮完整提示词和分块，按用户要求更新 section 和块短名。',
        if (settings.importTo == SectionImport.appendMain)
          '绘图时输出本对话负责部分的完整提示词和分块。续改可变更块短名，手写主体由客户端保留。',
      ].join('\n');
      final canvasBlocks = canvas
          ? assistantCanvasBlockContext(
              sourceState,
              _binding(sourceCanvasId),
              settings.importTo,
            )
          : null;
      final blockSummary = canvasBlocks?.summary ?? '';
      final sourceDraw = canvasBlocks?.source ?? previousDraw;
      // Raw-mode OCs are not kept in the conversation's lookup ledger.
      // A prior fold can still identify an unchanged entry in the active library.
      final previousOcs = {
        if (sourceDraw != null && (canvas || history.isNotEmpty))
          for (final b in sourceDraw.blocks)
            if (!b.negative && b.kind == PromptBlockKind.character)
              if (b.libraryText case final text?)
                if (ocs.containsResource(b.name, text)) b.name: text,
      };
      final request = AgentTurnRequest(
        userText: trimmed,
        importNote: note,
        imageModel: imageModel,
        images: images,
        history: history,
        canvas: canvas
            ? CanvasSnapshot(
                positive: canvasPositive(g),
                negative: canvasNegative(g),
                characters: _charsForAgent(g),
                blockSummary: blockSummary,
              )
            : null,
        customRules: custom,
        apiSupplement: renderRules(supplement, modeKeys, chosen: modeKeys),
        modeKeys: modeKeys,
        tools: toolsConfig,
        artists: artists.wire(includePublic: true),
        ocs: ocs.wire(includePublic: true),
        searchOcLibrary: repository == null
            ? null
            : (query) async => (await ocReferences(
                query,
                search: true,
              )).wire(includePublic: true),
        resources: {
          ...resources,
          if (previousOcs.isNotEmpty)
            'oc': {...previousOcs, ...?resources['oc']},
        },
        think: settings.thinkLevel,
        stream: settings.stream,
        retries: settings.retries,
        retryStripImage: settings.retryStripImage,
        rerolls: settings.rerolls,
        refusalKeywords: settings.refusalKeywords,
      );
      Stream<AgentEvent> legacyBackend() async* {
        final referenceSheet = images.isEmpty
            ? null
            : base64Encode(await prepareAssistantReferenceSheet(images));
        if (!ref.mounted || seq != _seq) return;
        if (images.length > 1) {
          trace.settings['image_delivery'] = 'numbered_reference_sheet';
        }
        // Legacy servers can expand "all" on their side. With an active
        // blocklist, give them the already filtered snapshot as a local library.
        final snapshotOnly =
            strictScope || blocks.isNotEmpty || toolsConfig.ocPlaceholders;
        final wireArtists = artists.wire(includePublic: snapshotOnly);
        final legacyOcs = repository == null ? ocs : await ocReferences(null);
        if (!ref.mounted || seq != _seq) return;
        final wireOcs = legacyOcs.wire(includePublic: snapshotOnly);
        final ctx = ToolContext(
          userText: trimmed,
          settings: toolsConfig,
          texts: await PromptTexts.load(),
          ocs: libOcsOf(legacyOcs.wire(includePublic: true)),
          remembered: request.resources,
        );
        final ocTool = const SearchOcTool();
        final ocBlock = scope == LibraryScope.none
            ? null
            : await ocTool.prefetch(ctx);
        final matches = {
          'artist': {
            for (final (name, prompt) in matchArtists(
              trimmed,
              libArtistsOf(request.artists),
            ))
              name: prompt,
          },
          ...?ocBlock?.resources,
        };
        final tokens = toolsConfig.ocPlaceholders
            ? ctx.ocPlan.tokens
            : const <String, String>{};
        String collapse(String value) => collapseArtistStrings(value, tokens);
        if (!ref.mounted || seq != _seq) return;
        final legacyScope = snapshotOnly && scope != LibraryScope.none
            ? (wireArtists.isEmpty && wireOcs.isEmpty
                  ? LibraryScope.none
                  : LibraryScope.local)
            : scope;
        yield* streamAgentPrompt(
          baseUrl: base,
          sessionId: sid,
          userRequest: [
            collapse(
              images.length > 1
                  ? assistantReferenceSheetPrompt(trimmed, images.length)
                  : trimmed,
            ),
            if (note.isNotEmpty) note,
            if (ocBlock != null) ...[
              await ocTool.systemNote(ctx),
              ocBlock.text,
            ],
            if (blockSummary.isNotEmpty) collapse(blockSummary),
          ].join('\n\n'),
          // 空串 = 用后端的全局默认。用户在顶栏选过才带 key 出去。
          model: channelModel,
          imageModel: imageModel,
          decodeFinal: (wire) =>
              legacyLibraryReply(wire, ctx, matches, useBlocks: useBlocks),
          imageB64: referenceSheet,
          history: [
            for (final h in history)
              {...h, 'content': collapse(h['content'] ?? '')},
          ],
          historyTurns: settings.historyTurns,
          currentPositive: canvas ? collapse(canvasPositive(g)) : '',
          currentNegative: canvas ? collapse(canvasNegative(g)) : '',
          currentCharacters: [
            if (canvas)
              for (final c in _charsForAgent(g))
                {
                  ...c,
                  'positive': collapse(c['positive'] ?? ''),
                  'negative': collapse(c['negative'] ?? ''),
                },
          ],
          webArtists: wireArtists,
          webOcs: [
            for (final oc in wireOcs)
              {
                ...oc,
                if (toolsConfig.ocPlaceholders)
                  'tag_group': ctx.ocPlan.add(oc['zh_name'], oc['tag_group']),
              },
          ],
          // 沿用中的画风 / OC:预匹配逐条消息做,用户这轮没再提「A1」块就不出现,
          // 出处断在那儿。账本由服务端算、客户端存(这条链路没有服务端会话)。
          resources: {
            ...resources,
            if (toolsConfig.ocPlaceholders && resources.containsKey('oc'))
              'oc': {
                for (final e in resources['oc']!.entries)
                  e.key: ctx.ocPlan.add(e.key, e.value),
              },
          },
          libraryScope: libraryScopeWire(legacyScope),
          // 没自定义就不发,服务端用它自己那份(自带工具说明,永远是最新的);
          // 自定义的预设只讲写提示词,挂上 app 的工具层再发 —— 服务端换掉的是
          // 整段规则主体,不挂的话它自己那份工具说明也跟着被换没了
          presetRules: [
            if (custom != null)
              for (final r in withToolLayer(custom, await appToolLayer()))
                r.toJson(),
          ],
          modes: modeKeys,
          onRequest: (body) => trace.request = body,
          onEvent: trace.event,
        );
      }

      final turnAbort = GenAbort();
      Stream<AgentEvent> backendStream() async* {
        if (!_legacyAgentServers.contains(base)) {
          var received = false;
          try {
            await for (final event in runtime.run(
              request,
              trace: trace,
              abort: turnAbort,
            )) {
              received = true;
              yield event;
            }
            return;
          } on AgentChannelUnavailable {
            if (received) rethrow;
            _legacyAgentServers.add(base);
          }
        }
        if (ref.mounted && seq == _seq) yield* legacyBackend();
      }

      final stream = endpoint == null
          ? backendStream()
          : runtime.run(request, trace: trace, abort: turnAbort);
      // 上面几处 await(读规则、灵感库,慢的时候十几秒)期间可能已经点了停止,
      // 或者又发了一条:这一轮作废。两个流都是 listen 才发请求,在这儿拦住就不花钱,
      // 也不会把新一轮刚挂上的订阅掐掉。
      if (seq != _seq) return;
      _cancelTurn();
      await _sub?.cancel();
      if (seq != _seq) return;
      _turnAbort = turnAbort;
      _sub = stream.listen(
        (ev) {
          if (seq != _seq) return;
          switch (ev) {
            case AgentToolCall(:final name, :final args):
              // 参数里的「查什么」当场留下 —— tool_result 只回计数,过了这一刻
              // 就再也拿不到「查的是普拉娜」这件事了。
              tools.add(ToolTrace(name: name, subject: toolSubject(args)));
              _set(
                state.copyWith(liveTools: List.of(tools), stage: '查资料中'),
                persist: false,
              );
            case AgentToolResult(:final name, :final summary):
              final i = tools.lastIndexWhere((t) => t.name == name && !t.done);
              if (i >= 0) {
                tools[i] = tools[i].copyWith(summary: summary);
              } else {
                tools.add(ToolTrace(name: name, summary: summary));
              }
              _set(
                // 结果回来之后模型接着想:可能再查一轮,可能出图,也可能只是回答个问题
                // (「芙兰是谁」查完就答,没有提示词可写)—— 所以不报「写提示词」
                state.copyWith(liveTools: List.of(tools), stage: '思考中'),
                persist: false,
              );
            case AgentDelta(:final text, :final reasoning):
              // 整块替换,不往后拼(见 AgentDelta 的说明)。这一段不落盘 ——
              // 半截话没有存的价值,真存了下次启动还得当完整回复显示。
              _set(
                state.copyWith(liveText: text, liveReasoning: reasoning),
                persist: false,
              );
            case AgentDegraded():
              tools.add(
                const ToolTrace(name: kDegradedTool, summary: '已降级到安全模式'),
              );
              _set(state.copyWith(liveTools: List.of(tools)), persist: false);
            case AgentDone(:final result):
              _finish(
                result,
                tools,
                canvas,
                picked,
                noDraw,
                sourceCanvasId,
                scope,
                artists.entries,
                ocEntries: turnOcs.values,
                publicOcs: publicOcs,
                previousPositives: previousPositives,
                previousDraw: sourceDraw,
                useBlocks: useBlocks,
              );
          }
        },
        onError: (Object e) {
          if (seq != _seq) return;
          if (sid.isEmpty &&
              endpoint == null &&
              e is BackendException &&
              (e.status == 401 || e.status == 403)) {
            ref.invalidate(agentModelsProvider);
          }
          final msg = e is BackendException ? e.message : '$e';
          _pushError(endpoint?.redactSecrets(msg) ?? msg, _kindOf(e));
        },
        onDone: () {
          if (seq != _seq) return;
          // final 已经把 running 收掉了;还开着说明流是空落地的。
          if (state.running) {
            _pushError('AI 这轮没跑完就断了,再试一次', AssistErrorKind.network);
          }
        },
        cancelOnError: true,
      );
    } catch (error) {
      // 校验/附件准备失败时原会话尚未被替换；开始后的失败保留提问供重试。
      if (ref.mounted && seq == _seq) {
        _pushError(
          error is BackendException ? error.message : '$error',
          _kindOf(error),
        );
      }
    } finally {
      if (seq == _seq) {
        _preparing = false;
        _preparingQueueId = null;
      }
    }
  }

  Future<void> _imageTurn(
    String key,
    String prompt,
    List<Uint8List> images,
    int seq, {
    AssistantMsg? redo,
  }) async {
    final client = http.Client();
    _imageClients.add(client);
    _activeImage = client;
    CustomEndpoint? endpoint;
    try {
      if (prompt.isEmpty) throw AgentFailure(l10nNow.imagePromptEmpty);
      final target = ref.read(gallerySaveTargetProvider);
      final backendBase = ref.read(backendBaseProvider).value ?? '';
      final sid = (await ref.read(botSessionProvider.future))?.sessionId ?? '';
      if (!ref.mounted || !_imageClients.contains(client)) return;
      PlanaImageChannels? channels;
      if (key.startsWith(kPlanaImagePrefix)) {
        channels = await ref
            .read(planaImageChannelsProvider.future)
            .timeout(const Duration(seconds: 5));
      }
      if (!ref.mounted || !_imageClients.contains(client)) return;
      final endpoints = key.startsWith(kPlanaImagePrefix)
          ? const <CustomEndpoint>[]
          : await ref.read(customEndpointsProvider.future);
      final choice = imageModelOf(imageModelChoices(channels, endpoints), key);
      if (choice == null) throw AgentFailure(l10nNow.imageGenNoModel);
      endpoint = choice.endpoint;
      final settings = assistantSettingsOf(ref);
      final spec =
          redo?.imageGen ??
          ImageGenSpec(
            prompt: prompt,
            attached: images.isNotEmpty,
            size: choice.sizes.contains(settings.imageSize)
                ? settings.imageSize
                : '',
            aspect: choice.aspects.contains(settings.imageAspect)
                ? settings.imageAspect
                : '',
            count: settings.imageCount,
          );
      final input = (
        prompt: spec.prompt,
        images: [for (final image in images) await prepareLlmImage(image)],
        size: spec.size,
        aspect: spec.aspect,
      );
      if (!ref.mounted || !_imageClients.contains(client)) return;
      final gen = imageGenClientFor(
        choice,
        backendBase: backendBase,
        sessionId: sid,
      );
      final (ids, error) = await drawBatch(spec.count, () async {
        final png = await ensurePng(await gen.generate(input, client: client));
        if (!ref.mounted || !_imageClients.contains(client)) return null;
        final (w, h) = imageSizeOf(png) ?? await decodeImageSize(png);
        if (!ref.mounted || !_imageClients.contains(client)) return null;
        final result = await ref
            .read(galleryProvider.notifier)
            .addResultToGallery(
              bytes: png,
              width: w,
              height: h,
              seed: 0,
              target: target,
              canSelect: () => ref.mounted && seq == _seq,
            );
        return result.id;
      });
      if (!ref.mounted || seq != _seq) return;
      if (ids.isEmpty) throw error ?? AgentFailure(l10nNow.imageGenNoImage);
      final detail = error == null
          ? ''
          : endpoint?.redactSecrets('$error') ?? '$error';
      final messages = [...state.msgs];
      if (redo == null) {
        messages.add(
          AssistantMsg(
            id: _newId(),
            role: MsgRole.ai,
            text: detail,
            at: _now,
            imageIds: ids,
            imageBatch: ids.length,
            imageGen: spec,
            imageModel: key,
          ),
        );
      } else {
        final i = messages.indexWhere((m) => m.id == redo.id);
        if (i >= 0) {
          messages[i] = messages[i].copyWith(
            text: detail,
            imageIds: [...messages[i].imageIds, ...ids],
            imageBatch: ids.length,
          );
        }
      }
      _runningAsk = null;
      _set(state.copyWith(msgs: messages, running: false, stage: ''));
      unawaited(_drain());
    } catch (e) {
      if (ref.mounted && seq == _seq) {
        _pushError(endpoint?.redactSecrets('$e') ?? '$e', _kindOf(e));
      }
    } finally {
      client.close();
      _imageClients.remove(client);
      if (identical(_activeImage, client)) _activeImage = null;
    }
  }

  AssistErrorKind _kindOf(Object e) {
    if (e is AgentFailure) {
      if (e.status == 401 || e.status == 403) return AssistErrorKind.auth;
      if (e.message.contains('拒绝') || e.message.contains('declined')) {
        return AssistErrorKind.refusal;
      }
      return AssistErrorKind.unknown;
    }
    if (e is! BackendException) return AssistErrorKind.unknown;
    if (e.status == 401 || e.status == 403) return AssistErrorKind.auth;
    if (e.message.contains('没等到回复') ||
        e.message.contains('超时') ||
        e.message.contains('无法连接')) {
      return AssistErrorKind.network;
    }
    if (e.message.contains('拒绝') || e.message.contains('白卷')) {
      return AssistErrorKind.refusal;
    }
    return AssistErrorKind.unknown;
  }

  /// 「用的哪个模型」,调试记录用。自定义接口只记名字、格式、模型和域名,不记密钥。
  Map<String, Object?> _modelSnapshot(CustomEndpoint? e) => e == null
      // 空串 = 后端的全局默认
      ? {'model': ref.read(assistantModelKeyProvider)}
      : {
          'endpoint': {
            'name': e.name,
            'format': e.format.name,
            'model': e.model,
            'host': e.chatUri.host,
          },
        };

  /// 这一轮的调试记录收尾:[error] 为 null 是正常完成。
  void _finishTrace(String? error) {
    _runningAsk = null;
    final t = _liveTrace;
    if (t == null) return;
    _liveTrace = null;
    t
      ..endedAt = _now
      ..error = error;
    final all = [..._traces, t];
    _traces = all.length > AssistantStore.maxTraces
        ? all.sublist(all.length - AssistantStore.maxTraces)
        : all;
    if (!state.temporary) unawaited(_store.saveTraces(_traces));
  }

  void _clearTraces() {
    _liveTrace = null;
    if (_traces.isEmpty) return;
    _traces = const [];
    unawaited(_store.saveTraces(const []));
  }

  /// 当前对话记了几轮。
  int get traceCount => _traces.length;

  /// 助手设置里「导出对话记录」的全文,见 [renderTraceExport]。
  String exportTrace() => renderTraceExport(
    traces: _traces,
    settings: {
      ..._modelSnapshot(ref.read(assistantEndpointProvider)),
      ...assistantSettingsOf(ref).toJson()..remove('introVersion'),
    },
    nextHistory: _history(),
    resources: latestResources(state.msgs),
    messages: [for (final m in state.msgs) m.toJson()],
    now: _now,
    appVersion: kAppVersion,
  );

  void _pushError(String msg, AssistErrorKind kind) {
    _finishTrace(msg);
    _cancelTurn();
    _sub?.cancel();
    _sub = null;
    _set(
      state.copyWith(
        msgs: [
          ...state.msgs,
          AssistantMsg(
            id: _newId(),
            role: MsgRole.error,
            text: msg,
            at: _now,
            errorKind: kind,
          ),
        ],
        running: false,
        liveTools: const [],
        stage: '',
        liveText: '',
        liveReasoning: '',
      ),
    );
  }

  void _finish(
    AgentResult r,
    List<ToolTrace> tools,
    bool canvas,
    AssistantMode mode,
    bool noDraw,
    String sourceCanvasId,
    LibraryScope scope,
    List<TagEntry> artistEntries, {
    required Iterable<TagEntry> ocEntries,
    required List<TagEntry> publicOcs,
    required List<String> previousPositives,
    required DrawProposal? previousDraw,
    required bool useBlocks,
  }) {
    _finishTrace(null);
    // **不写创作页**。AI 的产出先当成一份「提议」挂在这条消息上,用户在结果卡上
    // 点「导入」才落地(或者不导入、直接拿它生成)。
    //
    // 早先是自动写回的,改掉是因为:画布是用户和 AI 共写的,自动覆盖会在用户
    // 眼皮底下吃掉他刚改的东西 —— 而「等待期改过」这类情况又只能靠事后提示补救。
    // 现在卡上实时按当前画面算差异,导入前就看得见会变成什么样。
    // 剥画师串标记:发了 web_artists 的那些轮,服务端会把正向词里认出来的画师串
    // 包成 `<<artist:名字:内容>>` 给 web 渲染芯片。app 不渲染芯片,不剥就把尖括号
    // 原样写进用户的提示词了。分角色那几段同理 —— 包装函数只碰全局正向,
    // 但这儿一并过一道,将来它扩到角色也不用再想起这件事。
    final stripped = r.hasDraw
        ? DrawProposal(
            section: r.section,
            libraryBlocksOnly: !useBlocks,
            positive: stripArtistMarkers(r.positive),
            negative: r.specifiedNegative || r.negative.isNotEmpty
                ? r.negative
                : canvas
                ? ''
                : previousDraw?.negative ?? '',
            clearNegative:
                r.specifiedNegative &&
                r.negative.trim().isEmpty &&
                (previousDraw != null || canvas),
            characters: [
              for (final c in r.characters)
                AgentCharacter(
                  name: c.name,
                  positive: stripArtistMarkers(c.positive),
                  negative: c.negative,
                  position: c.position,
                ),
            ],
          )
        : null;
    final annotated = stripped?.withValidatedBlocks(
      r.blocks,
      // Stripping server artist markup can move offsets in the editor.
      knownResources: useBlocks && stripped.positive != r.positive
          ? r.resources
          : null,
    );
    final draw =
        annotated == null || !assistantSettingsOf(ref).allowEditNegative
        ? annotated
        : proposalWithArtistNegatives(
            annotated,
            scope == LibraryScope.none ? const [] : artistEntries,
            previousPositives: previousPositives,
            previousDraw: previousDraw,
          );
    final text = r.replyText.trim().isNotEmpty
        ? r.replyText.trim()
        : (draw != null ? '改好了喵~' : '这轮没什么可说的喵…');
    final id = _newId();
    _set(
      state.copyWith(
        msgs: [
          ...state.msgs,
          AssistantMsg(
            id: id,
            role: MsgRole.ai,
            text: text,
            at: _now,
            tools: List.of(tools),
            draw: draw,
            characterSources: draw == null || draw.characters.isEmpty
                ? const []
                : proposalCharacterSources(
                    draw,
                    ocEntries,
                    publicPreviewsOf(publicOcs, local: ocEntries),
                    usedOcs: {
                      ...?r.resources['ocs'],
                      ...?r.resources['oc'],
                      ...r.ocLookups,
                    },
                  ),
            resources: r.resources,
            // 结果卡据此定差异基线(见 AssistantMsg.withCanvas)
            withCanvas: canvas,
            mode: mode,
            // 「纯文本格式」这一轮的提议显示成纯文本(见 AssistantMsg.promptAsText)
            noDraw: noDraw,
          ),
        ],
        running: false,
        liveTools: const [],
        stage: '',
        liveText: '',
        liveReasoning: '',
      ),
    );
    // 纯文本那种只给复制:不自动导入、不自动出图
    if (draw != null && !noDraw) _autoAfterDraw(id, sourceCanvasId);
    unawaited(_drain());
  }

  /// Recover a saved text reply on request. Only the chat card changes.
  bool recoverDrawProposal(String id) {
    final message = _msg(id);
    if (_busy || message == null || !message.canRecoverDraw) return false;
    try {
      // No model will receive repair instructions for an archived reply.
      final parsed = parseReply(message.text, const PromptTexts({}));
      final draw = parsed.draw;
      if (draw == null) return false;
      final proposal = DrawProposal.fromJson(
        draw,
      ).withValidatedBlocks(PromptBlock.fromDraw(draw, draw, (line) => line));
      _set(
        state.copyWith(
          msgs: [
            for (final m in state.msgs)
              if (m.id == id)
                m.copyWith(text: parsed.reply, draw: proposal)
              else
                m,
          ],
        ),
      );
      return true;
    } on OutputFailure {
      return false;
    }
  }

  /// 「总是读写创作页」/「出词后自动生成」这两个开关的落点。
  ///
  /// 顺序是**先导入再出图**:两件事各自独立(不导入也能照 AI 那份出图),但
  /// 如果两个开关都开着,先导入能让画布和这张图对得上 —— 出完图回创作页一看
  /// 提示词还是旧的,那才叫见鬼。
  void _autoAfterDraw(String msgId, String canvasId) {
    if (ref.read(canvasWorkspaceProvider).find(canvasId) == null) return;
    final settings = assistantSettingsOf(ref);
    if (settings.autoImport) {
      applyProposal(msgId, canvasId: canvasId, automatic: true);
    }
    if (settings.autoGenerate) {
      unawaited(generateFrom(msgId, canvasId: canvasId, automatic: true));
    }
  }

  /// 拿某条消息的提议出一张图。**这是出图的唯一入口** —— 结果卡上的「生成」和
  /// 自动生成都走它,免得「要不要切页、要不要把图挂回对话」两处各写一遍。
  ///
  /// 显示成纯文本的那种提议([AssistantMsg.promptAsText])不出图。界面上本来就没有
  /// 按钮,这里再挡一道:以后加的入口也都得从这儿过。
  Future<void> generateFrom(
    String msgId, {
    String? canvasId,
    bool automatic = false,
  }) async {
    final msg = _msg(msgId);
    if (msg?.imageGen case final spec?) {
      if (_busy || msg!.imageModel == null) return;
      final seq = ++_seq;
      _set(
        state.copyWith(running: true, stage: l10nNow.drawingImage),
        persist: false,
      );
      final images = <Uint8List>[];
      try {
        final user = state.msgs
            .takeWhile((m) => m.id != msgId)
            .where((m) => m.role == MsgRole.user)
            .lastOrNull;
        if (spec.attached && user != null) {
          for (final hash in user.imageHashes) {
            final data = await _store.image(hash);
            if (data == null) throw StateError('无法读取原有附件');
            images.add(data);
          }
        }
        if (ref.mounted && seq == _seq) {
          await _imageTurn(
            msg.imageModel!,
            spec.prompt,
            images,
            seq,
            redo: msg,
          );
        }
      } catch (e) {
        if (ref.mounted && seq == _seq) _pushError('$e', _kindOf(e));
      }
      return;
    }
    if (msg?.promptAsText ?? false) return;
    ref.read(editorSessionsProvider).flushPending();
    final sent = previewSendState(msgId, canvasId: canvasId);
    if (sent == null) return;
    final inline = assistantSettingsOf(ref).inlineImage;
    if (!_generating.add(msgId)) return;
    final sourceSession = state.currentSession?.id;
    var resultIds = const <String>[];
    try {
      final GenOutcome ok;
      final history = SessionHistory.current;
      final targetId = canvasId ?? ref.read(canvasWorkspaceProvider).activeId;
      final op = history?.beginAssistant('assistant-generate', automatic, {
        ..._referenceState(targetId),
        'sent': generationReferenceCounts(sent),
      });
      var outcome = 'error';
      try {
        ok = await GenerationTrace.fromAssistant(
          op,
          () => ref
              .read(generationProvider.notifier)
              .generate(
                using: sent,
                stay:
                    inline ||
                    (canvasId != null &&
                        canvasId != ref.read(canvasWorkspaceProvider).activeId),
                // 只有内联显示才跟单:不然页面已经切去图库看进度了,
                // 对话里再画一条进度条是重复。
                onResults: (ids) => resultIds = ids,
                onJob: inline ? (jobId) => _trackJob(msgId, jobId) : null,
              ),
        );
        outcome = ok.name;
      } finally {
        if (op != null && ref.mounted) {
          history!.finishAssistant(
            op,
            'assistant-generate',
            outcome,
            _referenceState(targetId),
          );
        }
        _trackJob(msgId, null);
      }
      if (!ref.mounted || !inline || ok != GenOutcome.ok) return;
      if (resultIds.isEmpty) return;
      // A reply can finish while another conversation is visible. Only amend
      // the actual originating message, without reopening a deleted session.
      final current = state.currentSession?.id == sourceSession;
      final archived = current
          ? -1
          : state.sessions.indexWhere((s) => s.id == sourceSession);
      if (!current && archived < 0) return;
      final msgs = [...(current ? state.msgs : state.sessions[archived].msgs)];
      final i = msgs.indexWhere((m) => m.id == msgId);
      if (i < 0) return;
      msgs[i] = msgs[i].copyWith(imageIds: [...msgs[i].imageIds, ...resultIds]);
      if (current) {
        _set(state.copyWith(msgs: msgs));
      } else {
        final sessions = [...state.sessions];
        sessions[archived] = sessions[archived].meta.withMessages(msgs);
        _set(state.copyWith(sessions: sessions));
      }
    } finally {
      _generating.remove(msgId);
    }
  }

  /// 记 / 清「这条消息正在出哪一单」。
  void _trackJob(String msgId, String? jobId) {
    if (!ref.mounted) return;
    final next = {...state.jobs};
    if (jobId == null) {
      if (next.remove(msgId) == null) return;
    } else {
      next[msgId] = jobId;
    }
    _set(state.copyWith(jobs: next), persist: false);
  }

  /// 停:掐掉这一轮。服务端那次 LLM 已经在跑,掐不掉,但用户不用再干等。
  QueuedAsk? stopAndRestore() {
    final ask = _runningAsk;
    final remove =
        state.running && ask != null && state.msgs.lastOrNull?.id == ask.id;
    stop();
    if (!remove) return null;
    _set(state.copyWith(msgs: state.msgs.take(state.msgs.length - 1).toList()));
    return ask;
  }

  void stop({bool keepImages = false}) {
    final image = _activeImage;
    if (image != null) {
      _activeImage = null;
      if (!keepImages) {
        _imageClients.remove(image);
        image.close();
      }
    }
    if (!_busy) return;
    _finishTrace('手动停止');
    _seq++;
    _preparing = false;
    _preparingQueueId = null;
    _cancelTurn();
    _sub?.cancel();
    _sub = null;
    _set(
      state.copyWith(
        running: false,
        liveTools: const [],
        stage: '',
        liveText: '',
        liveReasoning: '',
      ),
      persist: false,
    );
  }

  // ---- 写回 / 撤销 ----

  PromptImportBinding _binding(String canvasId) =>
      state.currentMeta?.bindings[canvasId] ?? const PromptImportBinding();

  ConversationMeta _saveBinding(String canvasId, PromptImportBinding binding) {
    final meta =
        state.currentMeta ??
        state.currentSession?.meta ??
        ConversationMeta(id: DateTime.now().microsecondsSinceEpoch, at: _now);
    return meta.copyWith(bindings: {...meta.bindings, canvasId: binding});
  }

  PromptSnapshot _snapshot() {
    ref.read(editorSessionsProvider).flushPending();
    return PromptSnapshot.of(ref.read(generateProvider));
  }

  PromptSnapshot? _snapshotOf(String? canvasId) {
    final workspace = ref.read(canvasWorkspaceProvider);
    if (canvasId == null || canvasId == workspace.activeId) return _snapshot();
    final prompts = workspace.find(canvasId)?.prompts;
    return prompts == null
        ? null
        : PromptSnapshot.of(prompts.applyTo(ref.read(generateProvider)));
  }

  /// 这条提议**如果拿去生成**会发出什么 —— 不改任何状态。
  ///
  /// 供结果卡的「不导入直接生成」与费用估算用。角色走 [buildAgentCharacters]
  /// 那一份共用规则,所以「直接生成」和「导入后再生成」出的是同一张图。
  ///
  /// 尺寸 / 采样 / Vibe / LoRA 全部沿用创作页现在的设置,AI 只负责画面内容。
  GenerateState? previewSendState(String msgId, {String? canvasId}) {
    final workspace = ref.read(canvasWorkspaceProvider);
    final target = canvasId == null ? null : workspace.find(canvasId);
    if (canvasId != null && target == null) return null;
    final current = ref.read(generateProvider);
    final base = target == null ? current : target.prompts.applyTo(current);
    final msg = state.msgs.where((m) => m.id == msgId).firstOrNull;
    final r = msg?.draw;
    if (r == null) return null;
    final settings = assistantSettingsOf(ref);
    final targetId = canvasId ?? workspace.activeId;
    final change = msg!.change;
    final alreadyApplied =
        change != null &&
        !change.undone &&
        (change.canvasId ?? workspace.activeId) == targetId &&
        PromptSnapshot.of(base).sameAs(change.after);
    var seq = 0;
    final sent = alreadyApplied
        ? base.copyWith(inpaint: null)
        : proposalSendState(
            base,
            r,
            settings.importTo,
            characterSources: msg.characterSources,
            foldLibraryImports: ref
                .read(themeSettingsProvider)
                .foldLibraryImports,
            binding: _binding(targetId),
            allowEditNegative: settings.allowEditNegative,
            disablePreviousSection: settings.disablePreviousSection,
            newId: () => 'preview${seq++}',
          );
    final mods =
        ref.read(genModulesProvider).value ?? const GenModuleSettings();
    return stripHiddenModules(sent, mods);
  }

  ({int cap, int dropped}) proposalCharTruncation(String msgId) {
    final msg = state.msgs.where((m) => m.id == msgId).firstOrNull;
    final count = msg?.draw?.characters.length ?? 0;
    final model = ref.read(generateProvider).params.model;
    return agentCharacterTruncation(count, model);
  }

  Map<String, Object> _referenceState(String targetId) {
    final workspace = ref.read(canvasWorkspaceProvider);
    final target = workspace.find(targetId);
    if (target == null) return {'canvas': 'closed'};
    final current = ref.read(generateProvider);
    final active = workspace.activeId == targetId;
    final modules =
        ref.read(genModulesProvider).value ?? const GenModuleSettings();
    return {
      'canvas': active ? 'active' : 'background',
      ...generationReferenceCounts(
        active ? current : target.prompts.applyTo(current),
      ),
      'referenceModule': modules.isEnabled(GenModule.charRef),
      'img2imgModule': modules.isEnabled(GenModule.img2img),
    };
  }

  /// 手动和自动导入共用此入口。已经导入且未撤销时直接返回 true。
  /// 仅替换提示词和角色，保留共享参考资源，撤销时恢复原画布。
  bool applyProposal(String msgId, {String? canvasId, bool automatic = false}) {
    final history = SessionHistory.current;
    if (history == null) return _applyProposal(msgId, canvasId: canvasId);
    final target = canvasId ?? ref.read(canvasWorkspaceProvider).activeId;
    final op = history.beginAssistant('assistant-import', automatic, {
      'destination': assistantSettingsOf(ref).importTo.name,
      ..._referenceState(target),
    });
    var result = 'error';
    try {
      final applied = _applyProposal(msgId, canvasId: canvasId);
      result = applied ? 'applied' : 'skipped';
      return applied;
    } finally {
      history.finishAssistant(
        op,
        'assistant-import',
        result,
        _referenceState(target),
      );
    }
  }

  bool _applyProposal(String msgId, {String? canvasId}) {
    final i = state.msgs.indexWhere((m) => m.id == msgId);
    if (i < 0) return false;
    final msg = state.msgs[i];
    final r = msg.draw;
    // 纯文本那种只给复制,不导入(同 [generateFrom] 那道)
    if (r == null || msg.promptAsText) return false;

    final workspace = ref.read(canvasWorkspaceProvider);
    final targetId = canvasId ?? workspace.activeId;
    final target = workspace.find(targetId);
    if (target == null) return false;
    if (msg.change != null && !msg.change!.undone) {
      return (msg.change!.canvasId ?? targetId) == targetId;
    }
    final before = _snapshotOf(targetId)!;
    final gen = ref.read(generateProvider.notifier);
    // Flushing the active editor may have updated the workspace draft.
    final base = ref
        .read(canvasWorkspaceProvider)
        .find(targetId)!
        .prompts
        .applyTo(ref.read(generateProvider));
    final settings = assistantSettingsOf(ref);
    final binding = _binding(targetId);
    var nextBinding = binding;
    final proposed = proposalSendState(
      base,
      r,
      settings.importTo,
      characterSources: msg.characterSources,
      foldLibraryImports: ref.read(themeSettingsProvider).foldLibraryImports,
      allowEditNegative: settings.allowEditNegative,
      disablePreviousSection: settings.disablePreviousSection,
      binding: binding,
      onBinding: (value) => nextBinding = value,
      newId: gen.allocateItemId,
    );
    ref
        .read(canvasWorkspaceProvider.notifier)
        .updatePrompts(targetId, (_) => CanvasPrompts.of(proposed));
    if (targetId == ref.read(canvasWorkspaceProvider).activeId &&
        proposed.characters.isNotEmpty) {
      gen.openPanel(Panel.characters);
    }
    final msgs = [...state.msgs];
    msgs[i] = msg.copyWith(
      // 撤销过再导入:非空的 change 直接覆盖掉那条 undone 的记录。
      change: AssistantChange(
        before: before,
        bindingBefore: binding,
        writeOrder:
            1 + msgs.fold<int>(0, (n, m) => max(n, m.change?.writeOrder ?? 0)),
        after: _snapshotOf(targetId)!,
        canvasId: targetId,
      ),
    );
    _set(
      state.copyWith(
        msgs: msgs,
        currentMeta: _saveBinding(targetId, nextBinding),
        changedUnseen: true,
      ),
    );
    return true;
  }

  /// 当前画面与那一轮写回时是否还一致。false = 用户之后自己又改过。
  bool inSyncWith(AssistantChange c) =>
      _snapshotOf(c.canvasId)?.sameAs(c.after) ?? true;

  /// 撤销一条 AI 消息的写回:把 [AssistantChange.before] 整份恢复回去。
  ///
  /// 回滚的是**整份快照**(正负向 + 分区 + 角色 + 站位开关),不是逐条 —— AI 那一轮是
  /// 整体重写的,逐条回滚拼不出原状。尺寸/采样/Vibe 一概不碰:撤销只该回滚 AI
  /// 干过的事。
  ///
  /// 返回 false = **没有回滚**,因为用户在写回之后自己又改过提示词,直接恢复会
  /// 把他那些改动一起吃掉。调用方要先问一句,再带 `force: true` 来第二次。
  bool undo(String msgId, {bool force = false}) {
    final i = state.msgs.indexWhere((m) => m.id == msgId);
    if (i < 0) return true;
    final c = state.msgs[i].change;
    if (c == null || c.undone) return true;
    if (!force && !inSyncWith(c)) return false;

    final targetId = c.canvasId ?? ref.read(canvasWorkspaceProvider).activeId;
    ref
        .read(canvasWorkspaceProvider.notifier)
        .updatePrompts(targetId, c.before.restoreTo);

    // Restoring a previous canvas snapshot also rolls back subsequent imports
    // made into that canvas, even if their cards appear earlier in the chat.
    final msgs = [...state.msgs];
    for (final (index, msg) in state.msgs.indexed) {
      final change = msg.change;
      if (change == null || change.undone) continue;
      final later =
          c.writeOrder > 0 &&
          change.writeOrder > c.writeOrder &&
          change.canvasId == targetId;
      if (index == i || later) {
        msgs[index] = msg.copyWith(change: change.copyWith(undone: true));
      }
    }
    _set(
      state.copyWith(
        msgs: msgs,
        currentMeta: c.bindingBefore == null
            ? state.currentMeta
            : _saveBinding(targetId, c.bindingBefore!),
      ),
    );
    return true;
  }

  /// 用户切去创作页看过了,角标熄灭。
  void markSeen() {
    if (!state.changedUnseen) return;
    _set(state.copyWith(changedUnseen: false), persist: false);
  }

  // ---- 消息级操作 ----

  /// 「从这里重新开始」:丢掉这条及之后的全部消息,返回它的原文供输入框回填。
  String? truncateFrom(String msgId) {
    if (state.running || _preparing) return null;
    final i = state.msgs.indexWhere((m) => m.id == msgId);
    if (i < 0) return null;
    final text = state.msgs[i].text;
    _set(state.copyWith(msgs: state.msgs.take(i).toList()));
    return text;
  }

  /// 保存 AI 回复正文，保留提议、附件和之后的对话。
  bool editReply(String msgId, String text) {
    if (state.running || _preparing || text.trim().isEmpty) return false;
    final i = state.msgs.indexWhere(
      (m) => m.id == msgId && m.role == MsgRole.ai,
    );
    if (i < 0) return false;
    final msgs = [...state.msgs];
    msgs[i] = msgs[i].copyWith(text: text.trim());
    _set(state.copyWith(msgs: msgs));
    return true;
  }

  /// 原提问（或确认后的新正文）与附件准备好后，再原子替换这轮及后续对话。
  Future<void> retryFrom(String userMsgId, {String? text}) async {
    if (state.running || _preparing) return;
    final i = state.msgs.indexWhere(
      (m) => m.id == userMsgId && m.role == MsgRole.user,
    );
    if (i < 0) return;
    final m = state.msgs[i];
    final images = <Uint8List>[];
    for (final hash in m.imageHashes) {
      final image = await _store.image(hash);
      if (!ref.mounted || state.running || _preparing || _msg(m.id) != m) {
        return;
      }
      if (image == null) {
        _pushError('这条消息的图片附件无法读取，原对话已保留。', AssistErrorKind.unknown);
        return;
      }
      images.add(image);
    }
    if (!ref.mounted || state.running || _preparing || _msg(m.id) != m) {
      return;
    }
    // 重来一次得连「引没引创作页」一起重来,否则同一句话换了上下文,
    // 用户看到的是「重试之后 AI 答得完全不一样」。模式用按钮上现在选着的(见 [send])。
    await _send(
      text ?? m.text,
      images: images,
      withCanvas: m.withCanvas,
      replacing: m,
    );
  }

  /// 「这轮重新生成」:回到最后一次提问之前,把原话再发一次。
  Future<void> retryLast() async {
    for (var i = state.msgs.length - 1; i >= 0; i--) {
      if (state.msgs[i].role == MsgRole.user) {
        return retryFrom(state.msgs[i].id);
      }
    }
  }

  /// 某条 AI 回复 / 报错回的是哪一句:往前找最近的那条提问。
  AssistantMsg? askOf(String msgId) {
    final i = state.msgs.indexWhere((m) => m.id == msgId);
    for (var j = i - 1; j >= 0; j--) {
      if (state.msgs[j].role == MsgRole.user) return state.msgs[j];
    }
    return null;
  }

  /// 这一句提问之后还有没有别的提问。有的话从它重来会把后面那几轮一起丢掉。
  bool hasLaterAsks(String userMsgId) {
    final i = state.msgs.indexWhere((m) => m.id == userMsgId);
    return i >= 0 && state.msgs.skip(i + 1).any((m) => m.role == MsgRole.user);
  }

  // ---- 会话 ----

  int _eventAt() {
    var at = _now;
    for (final session in state.history) {
      if (session.meta.orderAt >= at) at = session.meta.orderAt + 1;
    }
    return at;
  }

  ConversationMeta? _acceptedTurnMeta() {
    if (state.temporary) return null;
    final existing = state.currentSession?.meta ?? state.currentMeta;
    if (existing != null) return existing.copyWith(at: _eventAt());
    var id = DateTime.now().microsecondsSinceEpoch;
    while (state.sessions.any((s) => s.id == id)) {
      id++;
    }
    return ConversationMeta(id: id, at: _eventAt());
  }

  /// Only a blank conversation can opt in; a temporary conversation never turns
  /// into a saved one after the user has started talking.
  void setTemporary(bool value) {
    if (_busy || !state.canChooseTemporary || state.temporary == value) return;
    _clearTraces();
    _store.clearTemporaryImages();
    _set(state.copyWith(temporary: value, clearCurrentMeta: true));
  }

  List<ArchivedSession> _limitedHistory(Iterable<ArchivedSession> sessions) {
    final sorted = sortedConversations(sessions);
    // Keep pinned conversations even when the ordinary history limit is reached.
    return [
      for (var i = 0; i < sorted.length; i++)
        if (i < AssistantStore.maxSessions || sorted[i].meta.pinned) sorted[i],
    ];
  }

  /// 「新对话」:当前这段存进历史,清空。返回是否真的归档了(空对话不入库)。
  /// 模式回到「无」 —— 模式跟着对话走,新对话从「无」开始。
  bool archiveCurrent() {
    stop(keepImages: true);
    _clearTraces();
    final current = state.currentSession;
    _store.clearTemporaryImages();
    _set(
      state.copyWith(
        msgs: const [],
        clearCurrentMeta: true,
        temporary: false,
        mode: AssistantMode.normal,
        queue: const [],
        sessions: _limitedHistory([?current, ...state.sessions]),
      ),
    );
    return current != null;
  }

  /// 打开一段历史:它变成当前对话;当前那段(非空)顺手归档,不丢。
  /// 模式回到那段对话最后用的那个。
  void openSession(int id) {
    if (state.currentSession?.id == id) return;
    final i = state.sessions.indexWhere((s) => s.id == id);
    if (i < 0) return;
    final target = state.sessions[i];
    stop(keepImages: true);
    _clearTraces();
    final rest = [...state.sessions]..removeAt(i);
    final current = state.currentSession;
    if (current != null) rest.add(current);
    _store.clearTemporaryImages();
    _set(
      state.copyWith(
        msgs: target.msgs,
        currentMeta: target.meta,
        temporary: false,
        sessions: sortedConversations(rest),
        mode: conversationMode(target.msgs),
        queue: const [],
      ),
    );
  }

  void _changeSession(
    int id,
    ConversationMeta Function(ConversationMeta) edit,
  ) {
    final current = state.currentSession;
    if (current?.id == id) {
      _set(state.copyWith(currentMeta: edit(current!.meta)));
    } else {
      _set(
        state.copyWith(
          sessions: sortedConversations([
            for (final session in state.sessions)
              if (session.id == id)
                edit(session.meta).withMessages(session.msgs)
              else
                session,
          ]),
        ),
      );
    }
  }

  void renameSession(int id, String title) {
    final cleaned = title.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.isEmpty) return;
    _changeSession(id, (meta) => meta.copyWith(customTitle: cleaned));
  }

  void toggleSessionPin(int id) => _changeSession(
    id,
    (meta) => meta.copyWith(pinnedAt: meta.pinned ? 0 : _eventAt()),
  );

  void deleteSession(int id) {
    if (state.currentSession?.id == id) {
      stop();
      _clearTraces();
      _set(
        state.copyWith(
          msgs: const [],
          clearCurrentMeta: true,
          temporary: false,
          mode: AssistantMode.normal,
          queue: const [],
        ),
      );
    } else {
      _set(
        state.copyWith(
          sessions: [
            for (final s in state.sessions)
              if (s.id != id) s,
          ],
        ),
      );
    }
  }

  void clearSessions() => _set(state.copyWith(sessions: const []));
}
