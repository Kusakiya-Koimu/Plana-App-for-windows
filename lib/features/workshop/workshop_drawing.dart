import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/net/anlas_provider.dart';
import '../../core/net/backend_client.dart' show AgentCharacter;
import '../../core/store/app_stores.dart';
import '../assistant/assistant_models.dart';
import '../assistant/assistant_settings.dart';
import '../assistant/assistant_state.dart' show proposalSendState;
import '../generate/canvas_state.dart';
import '../generate/cost.dart';
import '../generate/gen_jobs.dart';
import '../generate/generate_state.dart';
import '../generate/generation_controller.dart';
import '../generate/models.dart';
import '../generate/prompt_import_binding.dart';
import '../generate/prompt_sections.dart';
import '../generate/style_recipes.dart';
import '../inspiration/tag_library.dart';
import '../inspiration/tag_models.dart';
import 'idea_workspace.dart';

typedef WorkshopRun = ({String cardId, String jobId});

final workshopRunProvider = NotifierProvider<WorkshopRunNotifier, WorkshopRun?>(
  WorkshopRunNotifier.new,
);

class WorkshopRunNotifier extends Notifier<WorkshopRun?> {
  @override
  WorkshopRun? build() => null;

  void start(String cardId, String jobId) =>
      state = (cardId: cardId, jobId: jobId);

  void finish(String jobId) {
    if (state?.jobId == jobId) state = null;
  }
}

/// Only the selected card's own job may provide its intermediate frames.
final workshopPreviewProvider = Provider.autoDispose.family<GenJob?, String>((
  ref,
  cardId,
) {
  final run = ref.watch(workshopRunProvider);
  if (run == null || run.cardId != cardId) return null;
  return ref.watch(
    generationProvider.select(
      (pool) => pool.jobs.where((job) => job.id == run.jobId).firstOrNull,
    ),
  );
});

/// The workshop uses the same canvas and generation queue as the creation page.
/// The prepared request is single-use. A second click cannot submit it again.
class WorkshopDrawing {
  WorkshopDrawing(this.ref);
  final Ref ref;
  int _sequence = 0;
  ({
    String id,
    String canvasId,
    String? cardId,
    CanvasPrompts original,
    PromptImportBinding binding,
    bool fresh,
    bool fillOnly,
    GenerateState state,
  })?
  _prepared;

  // The workshop owns one AI destination per open canvas, independent of chats.
  static const _bindingKey = 'workshop.promptBindings';
  Map<String, PromptImportBinding> _readBindings() {
    final raw = ref.read(prefsStoreProvider).get(_bindingKey);
    if (raw == null) return {};
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final canvas in ref.read(canvasWorkspaceProvider).canvases)
          if (data[canvas.id] case final Map value)
            canvas.id: PromptImportBinding.fromJson(value),
      };
    } catch (_) {
      return {};
    }
  }

  Future<List<TagEntry>> entries(TagCategory category) async => (await ref.read(
    tagLibraryProvider.future,
  )).entries.where((entry) => entry.category == category).toList();

  Future<List<IdeaRow>> roster() async => [
    for (final role in await entries(TagCategory.character))
      if (role.positive.trim().isNotEmpty)
        {
          'id': role.id,
          'name': role.name,
          'content': role.positive,
          'tags': [
            'OC',
            role.name,
            ...role.aliases,
            if ((role.createdBy ?? '').isNotEmpty) '归属：${role.createdBy}',
          ],
        },
  ];

  Future<IdeaRow> call(IdeaRow request) async {
    if (request['op'] == 'prepare') return _prepare(request);
    final pending = _prepared;
    if (pending == null ||
        request['op'] != (pending.fillOnly ? 'fill' : 'draw') ||
        pending.id != request['id']) {
      throw StateError('请重新选择要绘制的卡片。');
    }
    if (!pending.fresh &&
        !pending.original.sameAs(
          CanvasPrompts.of(ref.read(generateProvider)),
        )) {
      throw StateError('画布内容已经修改，请重新写入。');
    }
    _prepared = null;
    if (pending.canvasId != ref.read(canvasWorkspaceProvider).activeId) {
      throw StateError('画布已经切换，已停止绘制。');
    }
    final canvases = ref.read(canvasWorkspaceProvider.notifier);
    final target = pending.fresh
        ? canvases.create(keepStyle: true)
        : pending.canvasId;
    final prompts = CanvasPrompts.of(pending.state);
    final results = <String>[];
    canvases.updatePrompts(target, (_) => prompts);
    final bindings = _readBindings()..[target] = pending.binding;
    ref
        .read(prefsStoreProvider)
        .writeDebounced(key: _bindingKey, value: jsonEncode(bindings));
    if (pending.fillOnly) return {'canvasId': target};
    String? jobId;
    final GenOutcome outcome;
    try {
      outcome = await ref
          .read(generationProvider.notifier)
          .generate(
            using: composeSections(pending.state),
            stay: true,
            onJob: (id) {
              if (pending.cardId case final cardId?) {
                jobId = id;
                ref.read(workshopRunProvider.notifier).start(cardId, id);
              }
            },
            onResults: results.addAll,
            origin: (canvasId: target, content: prompts),
          );
    } finally {
      if (ref.mounted && jobId != null) {
        ref.read(workshopRunProvider.notifier).finish(jobId!);
      }
    }
    if (outcome != GenOutcome.ok || results.isEmpty) {
      throw StateError(ref.read(generationProvider).error ?? '未获得绘制结果，请先核对图库。');
    }
    final file = ref
        .read(appStoresProvider)
        .gallery
        .imageFileForPreview(results.first);
    return {'image': file.path, 'canvasId': target};
  }

  Future<IdeaRow> _prepare(IdeaRow request) async {
    _prepared = null;
    final requested = request['canvasId'] as String;
    final prompt = (request['prompt'] as String).trim();
    if (prompt.isEmpty) throw StateError('未收到绘图提示词。');
    final roles = ideaRows(request['characters']);
    final people = roles.any((c) => c['formId'] != null)
        ? await entries(TagCategory.character)
        : const <TagEntry>[];
    final cast = <AgentCharacter>[];
    for (final r in roles) {
      final id = r['formId'];
      final role = id == null
          ? null
          : people.where((e) => e.id == id).firstOrNull;
      if (id != null && role == null) throw StateError('角色已变更，请重新抽取。');
      String join(String? base, String? extra) => [
        base,
        extra,
      ].whereType<String>().where((s) => s.trim().isNotEmpty).join(', ');
      final positive = join(role?.positive, r['positive']);
      if (positive.isEmpty) throw StateError('缺少角色描述。');
      cast.add(
        AgentCharacter(
          name: role?.name ?? r['name'] ?? '角色',
          positive: positive,
          negative: join(role?.negative, r['negative']),
        ),
      );
    }
    final styleId = request['styleId'];
    final style = styleId == null
        ? null
        : (await entries(
            TagCategory.artist,
          )).where((s) => s.id == styleId).firstOrNull;
    if (styleId != null && style == null) throw StateError('画风已变更，请重新选择。');
    final settings = await ref.read(assistantSettingsProvider.future);
    if (requested != ref.read(canvasWorkspaceProvider).activeId) {
      throw StateError('写词期间切换了画布，已停止绘制。');
    }
    final current = ref.read(generateProvider);
    if (providerOfModel(current.params.model) != GenProvider.nai) {
      throw StateError('星座牌绘制需要 NAI 模型。');
    }
    final artist = style == null
        ? current.sections.where((s) => s.artist && s.enabled).firstOrNull
        : PromptSection(
            id: 'workshop-style',
            name: style.name,
            artist: true,
            positive: style.positive,
            negative: style.negative,
            sources: [style.id],
          );
    final params = workshopParams(
      current.params,
      style,
      width: request['width'] as int?,
      height: request['height'] as int?,
    );
    final fresh = request['newCanvas'] == true;
    final original = CanvasPrompts.of(current);
    final base = fresh
        ? GenerateState.initial().copyWith(
            params: params,
            promptPresetId: current.promptPresetId,
            sections: [?artist, const PromptSection.main()],
          )
        : current.copyWith(
            params: params,
            img2img: null,
            inpaint: null,
            sections: style == null
                ? current.sections
                : [artist!, ...current.sections.where((s) => !s.artist)],
          );
    var binding =
        (fresh ? null : _readBindings()[requested]) ??
        const PromptImportBinding();
    final id =
        'workshop-${DateTime.now().microsecondsSinceEpoch}-${++_sequence}';
    int next = 0;
    var state = proposalSendState(
      base,
      DrawProposal(
        positive: prompt,
        negative: request['negative'] ?? '',
        characters: cast,
      ),
      settings.importTo,
      allowEditNegative: settings.allowEditNegative,
      disablePreviousSection: settings.disablePreviousSection,
      binding: binding,
      onBinding: (value) => binding = value,
      newId: () => '$id-${++next}',
    );
    // A style chosen on the card is explicit even when clearing old sections.
    if (settings.importTo == SectionImport.clear && style != null) {
      state = state.copyWith(
        sections: [
          artist!,
          if (state.sections.isEmpty) const PromptSection.main(),
          ...state.sections.where((s) => s.id != artist.id),
        ],
      );
    }
    final cost = estimateCost(
      composeSections(state),
      isOpus: ref.read(generationOpusProvider),
      v5Charged: ref.read(v5ChargedProvider),
    );
    _prepared = (
      id: id,
      canvasId: requested,
      fresh: fresh,
      cardId: request['cardId'] as String?,
      original: original,
      binding: binding,
      fillOnly: request['mode'] == 'write',
      state: state,
    );
    return {
      'id': id,
      'estimatedAnlas': cost,
      'style': state.sections
          .where((s) => s.artist && s.enabled)
          .firstOrNull
          ?.name,
      'preview': {
        'width': params.width,
        'height': params.height,
        'characters': [
          for (final c in cast)
            {'name': c.name, 'positive': c.positive, 'negative': c.negative},
        ],
      },
    };
  }
}

GenParams workshopParams(
  GenParams current,
  TagEntry? style, {
  int? width,
  int? height,
}) {
  final params = current.copyWith(
    width: width,
    height: height,
    seed: '',
    batchCount: 1,
    hires: const HiresConfig(),
  );
  final recipe = style?.recipe;
  return recipe != null && recipeFits(recipe, params.model)
      ? withRecipe(params, recipe)
      : params;
}
