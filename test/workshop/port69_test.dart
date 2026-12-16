import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plana_app/core/net/anlas_provider.dart';
import 'package:plana_app/core/platform/desktop.dart';
import 'package:plana_app/core/store/app_stores.dart';
import 'package:plana_app/features/assistant/assistant_settings.dart';
import 'package:plana_app/features/gallery/albums/album_models.dart';
import 'package:plana_app/features/generate/canvas_state.dart';
import 'package:plana_app/features/generate/generation_controller.dart';
import 'package:plana_app/features/generate/models.dart';
import 'package:plana_app/features/generate/prompt_sections.dart';
import 'package:plana_app/features/workshop/workshop_drawing.dart';
import 'package:plana_app/features/inspiration/tag_library.dart';
import 'package:plana_app/features/inspiration/tag_models.dart';
import 'package:plana_app/features/workshop/idea_workspace.dart';
import 'package:plana_app/features/workshop/idea_workspace_provider.dart';

class _Library extends TagLibrary {
  @override
  Future<TagLibraryState> build() async => const TagLibraryState(
    entries: [
      TagEntry(
        id: 'oc1',
        category: TagCategory.character,
        name: 'Tester',
        positive: 'green hair',
      ),
      TagEntry(
        id: 'style1',
        category: TagCategory.artist,
        name: 'Ink',
        positive: 'watercolor',
      ),
    ],
  );
}

class _LocalGenerator extends GenerationNotifier {
  final jobs = <GenerateState>[];
  String? previewCard;
  String? target;
  @override
  Future<GenOutcome> generate({
    GallerySaveTarget? galleryTarget,
    GenerateState? using,
    bool stay = false,
    void Function(String jobId)? onJob,
    void Function(List<String> resultIds)? onResults,
    CanvasOrigin? origin,
  }) async {
    jobs.add(using!);
    onJob?.call('local-draw');
    previewCard = ref.read(workshopRunProvider)?.cardId;
    target = origin?.canvasId;
    final image = ref
        .read(appStoresProvider)
        .gallery
        .imageFileForPreview('gen1');
    await image.parent.create(recursive: true);
    await File('assets/app_icon.png').copy(image.path);
    onResults?.call(['gen1']);
    return GenOutcome.ok;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late AppStores stores;
  late ProviderContainer c;
  late _LocalGenerator generator;
  // A stale Release directory can contain a different engine and materials.zip.
  final worker = File(
    Platform.environment['PLANA_WORKSHOP_TEST_WORKER'] ??
        'windows/workshop/worker.py',
  ).absolute;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('pr2_draw69_');
    stores = await AppStores.open(rootOverride: root);
    generator = _LocalGenerator();
    c = ProviderContainer(
      overrides: [
        appStoresProvider.overrideWithValue(stores),
        desktopModeProvider.overrideWithValue(true),
        generationOpusProvider.overrideWithValue(false),
        v5ChargedProvider.overrideWithValue(false),
        tagLibraryProvider.overrideWith(_Library.new),
        generationProvider.overrideWith(() => generator),
      ],
    );
    addTearDown(() async {
      c.dispose();
      await stores.flushForExit();
      if (root.absolute.parent.path == Directory.systemTemp.absolute.path &&
          root.path
              .split(Platform.pathSeparator)
              .last
              .startsWith('pr2_draw69_')) {
        await root.delete(recursive: true);
      }
    });
  });
  test(
    'manual sampler uses the real worker and no character service when disabled',
    () async {
      stdout.writeln('WORKER ${worker.path}');
      final dir = Directory('${root.path}/workshop');
      final api = IdeaWorkspace(
        worker: worker,
        dataDirectory: dir,
        readOcEntries: () => throw StateError('The roster should be skipped'),
      );
      addTearDown(api.close);
      final catalog = await api.request('ideas/builtin');
      expect(catalog['total'], 85916);
      final state = await api.request('manual/state');
      expect(state['settings']['useOC'], false);
      final result = await api.request(
        'manual/deal',
        body: {'useOC': false, 'revision': state['revision']},
      );
      expect(result['cards'], hasLength(6));
      final first = result['cards'].first;
      final token = first['tokens'].first['id'];
      final lock = await api.request(
        'manual/lock',
        body: {
          'revision': result['revision'],
          'id': first['id'],
          'token': token,
        },
      );
      final reroll = await api.request(
        'manual/reroll',
        body: {'useOC': false, 'revision': lock['revision'], 'id': first['id']},
      );
      expect(
        (reroll['cards'][0]['tokens'] as List).any(
          (t) => t['id'] == token && t['locked'] == true,
        ),
        true,
      );
      await api.close();
      final resumed = IdeaWorkspace(worker: worker, dataDirectory: dir);
      addTearDown(resumed.close);
      expect((await resumed.request('manual/state'))['cards'], reroll['cards']);
      expect(generator.jobs, isEmpty);
    },
  );
  test(
    'manual sends only the OC name through the worker, including saved edits',
    () async {
      final api = IdeaWorkspace(
        worker: worker,
        dataDirectory: Directory('${root.path}/workshop-cast'),
        readOcEntries: c.read(ideaWorkspaceProvider).readOcEntries,
      );
      addTearDown(api.close);
      await api.request('ideas/builtin');
      final initial = await api.request('manual/state');
      final settings = await api.request(
        'manual/settings',
        body: {
          'revision': initial['revision'],
          'settings': {
            'count': 1,
            'batchCount': 1,
            'useOC': true,
            'selected': ['oc1'],
            'note': '请画在窗边',
          },
        },
      );
      final batch = await api.request(
        'manual/deal',
        body: {'revision': settings['revision'], 'useOC': true},
      );
      final id = batch['cards'].single['id'];
      var revision = batch['revision'] as int;
      Future<String> text({bool assistant = false}) async =>
          await api.request(
                'manual/preview',
                body: {
                  'id': id,
                  'revision': revision,
                  if (assistant) 'assistant': true,
                },
              )
              as String;
      final copy = await text();
      expect(copy, contains('green hair'));
      final message = await text(assistant: true);
      expect(message, contains('角色 1：Tester'));
      expect(message, contains('请画在窗边'));
      expect(message, isNot(contains('green hair')));
      final edited = '$copy\n再加一把伞';
      final saved = await api.request(
        'ideas/card-brief',
        body: {
          'revision': revision,
          'id': id,
          'brief': edited,
          'revisionOnly': true,
        },
      );
      revision = saved['revision'] as int;
      expect(await text(assistant: true), '$message\n再加一把伞');
      expect(await text(), edited);
      expect(generator.jobs, isEmpty);
    },
  );
  for (final fresh in [true, false]) {
    test(
      'a revealed star card uses the Windows 69 draw queue once, fresh=$fresh',
      () async {
        final api = c.read(ideaWorkspaceProvider);
        final roster = await api.readOcEntries!();
        expect(roster.single['name'], 'Tester');
        final initial = c.read(canvasWorkspaceProvider).activeId;
        final dir = Directory('${root.path}/stars');
        final initializer = IdeaWorkspace(worker: worker, dataDirectory: dir);
        await initializer.request('ideas/builtin');
        await initializer.close();
        final file = File('${dir.path}/.data-work/constellation-session.json');
        await file.parent.create(recursive: true);
        await file.writeAsString(
          jsonEncode({
            'phase': 'ready',
            'cards': [
              {
                'id': 'c1',
                'title': 'test',
                'brief': 'garden',
                'characters': [
                  {
                    'id': 'oc1',
                    'entryId': 'oc1',
                    'displayName': 'Tester',
                    'prompt': 'green hair',
                  },
                ],
                'style': 'style1',
                'styleName': 'Ink',
                'count': 1,
                'materials': [],
                'supplements': [],
              },
            ],
          }),
        );
        final messages = <String>[];
        final w = IdeaWorkspace(
          worker: worker,
          dataDirectory: dir,
          native: api.native,
          readWriterPreset: () async => {
            'name': 'test',
            'text': 'preset instruction',
          },
          readStyles: api.readStyles,
          completeModel: (frame) async {
            messages.add(workshopUserMessage(frame));
            return jsonEncode({
              'framing': 'square',
              'negative': 'text',
              'prompt': 'garden, afternoon',
              'role_details': {
                'Character 1': {
                  'direction': 'standing',
                  'negative_prompt': 'hat',
                },
              },
            });
          },
        );
        addTearDown(w.close);
        const draft = '雨中的花园，伞上写着 "Green"。';
        final preview = await w.request(
          'constellation/preview-writer',
          body: {'id': 'c1', 'brief': draft},
        );
        expect(preview, {
          'reuse': false,
          'input': {
            'brief': draft,
            'characters': [
              {'displayName': 'Tester', 'prompt': 'green hair'},
            ],
          },
        });
        expect(messages, isEmpty);
        expect(generator.jobs, isEmpty);
        final before = await w.request('constellation/state');
        expect(before['cards'].single['brief'], 'garden');
        await w.request(
          'constellation/draw',
          body: {
            'id': 'c1',
            'brief': draft,
            'canvasId': initial,
            'newCanvas': fresh,
          },
        );
        dynamic state;
        for (var i = 0; i < 80; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          state = await w.request('constellation/state');
          if (state['phase'] != 'drawing') break;
        }
        expect(state['phase'], 'ready', reason: state['message']);
        expect(generator.jobs, hasLength(1));
        expect(messages.single, workshopUserMessage(preview));
        expect(generator.previewCard, 'c1');
        expect(c.read(workshopRunProvider), isNull);
        final s = generator.jobs.single;
        expect(s.prompt, contains('watercolor'));
        expect(s.prompt, contains('garden'));
        expect(s.params.width, 1024);
        expect(s.characters.single.positive, contains('green hair'));
        expect(s.characters.single.positive, contains('standing'));
        final active = c.read(canvasWorkspaceProvider);
        expect(generator.target, active.activeId);
        expect(active.activeId != initial, fresh);
        expect(
          active.active.prompts.sections.map((r) => r.positive),
          contains(contains('garden')),
        );
        expect(
          await w.image('c1'),
          await File('assets/app_icon.png').readAsBytes(),
        );
        await expectLater(
          w.request(
            'constellation/draw',
            body: {'id': 'c1', 'brief': 'garden', 'canvasId': initial},
          ),
          throwsStateError,
        );
        expect(generator.jobs, hasLength(1));
      },
    );
  }
  test(
    'writing caches the scene across canvases and never submits an image job',
    () async {
      final api = c.read(ideaWorkspaceProvider);
      final dir = Directory('${root.path}/stars-write');
      var calls = 0;
      var model = 'model-A';
      var preset = 'preset-A';
      final w = IdeaWorkspace(
        worker: worker,
        dataDirectory: dir,
        native: api.native,
        readStyles: api.readStyles,
        readWriterPreset: () async => {'name': 'test', 'text': preset},
        readAssistantModel: () async => model,
        completeModel: (frame) async {
          calls++;
          return jsonEncode({
            'framing': 'portrait',
            'negative': 'text',
            'prompt': 'garden, afternoon',
            'characters': [],
          });
        },
      );
      addTearDown(w.close);
      final init = IdeaWorkspace(worker: w.worker, dataDirectory: dir);
      await init.request('ideas/builtin');
      await init.close();
      final file = File('${dir.path}/.data-work/constellation-session.json');
      await file.parent.create(recursive: true);
      await file.writeAsString(
        jsonEncode({
          'phase': 'ready',
          'cards': [
            {
              'id': 'a',
              'title': 'Green',
              'brief': 'garden',
              'count': 1,
              'characters': [],
              'materials': [],
              'supplements': [],
            },
          ],
        }),
      );
      Future<dynamic> run(
        String action, {
        bool redraw = false,
        String brief = 'garden',
      }) async {
        var state = await w.request(
          'constellation/$action',
          body: {
            'id': 'a',
            'brief': brief,
            'newCanvas': true,
            'canvasId': c.read(canvasWorkspaceProvider).activeId,
            'redraw': redraw,
          },
        );
        for (var i = 0; i < 80 && state['phase'] == 'drawing'; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          state = await w.request('constellation/state');
        }
        expect(state['phase'], 'ready', reason: state['message']);
        return state['cards'].single;
      }

      await w.request(
        'constellation/set-ratio',
        body: {'id': 'a', 'ratio': 'landscape'},
      );
      Future<void> checkPreview(bool reuse, {String brief = 'garden'}) async {
        final previousCalls = calls;
        final preview = await w.request(
          'constellation/preview-writer',
          body: {'id': 'a', 'brief': brief},
        );
        expect(preview, {
          'input': {'brief': brief},
          'reuse': reuse,
        });
        expect(calls, previousCalls);
      }

      await checkPreview(false);
      final written = await run('write');
      await checkPreview(true);
      await checkPreview(false, brief: 'edited');
      expect(written['written']['width'], 1216);
      expect(written['written']['height'], 832);
      expect(written['written']['prompt'], 'garden, afternoon');
      expect(written['canvasId'], c.read(canvasWorkspaceProvider).activeId);
      expect(
        c
            .read(canvasWorkspaceProvider)
            .active
            .prompts
            .sections
            .map((r) => r.positive),
        contains(contains('garden')),
      );
      expect(generator.jobs, isEmpty);
      c.read(canvasWorkspaceProvider.notifier).create();
      final original = await run('draw');
      expect(calls, 1);
      expect(generator.jobs.single.params.width, 1216);
      await w.request(
        'constellation/set-style',
        body: {'id': 'a', 'style': 'style1', 'styleName': 'Ink'},
      );
      await w.request(
        'constellation/set-ratio',
        body: {'id': 'a', 'ratio': 'square'},
      );
      await checkPreview(true);
      final repeat = await run('draw', redraw: true);
      expect(repeat['imageRevision'], isNot(original['imageRevision']));
      expect(generator.jobs.last.prompt, contains('watercolor'));
      expect(generator.jobs.last.params.width, 1024);
      expect(calls, 1);
      await run('write', brief: 'garden in the rain');
      expect(calls, 2);
      model = 'model-B';
      await checkPreview(false, brief: 'garden in the rain');
      await run('write', brief: 'garden in the rain');
      expect(calls, 3);
      await checkPreview(true, brief: 'garden in the rain');
      preset = 'preset-B';
      await checkPreview(false, brief: 'garden in the rain');
      await run('write', brief: 'garden in the rain');
      expect(calls, 4);
      expect(generator.jobs, hasLength(2));
    },
  );
  for (final mode in SectionImport.values) {
    test('star writes use assistant mode $mode on the same canvas', () async {
      final call = c.read(ideaWorkspaceProvider).native!;
      await c.read(assistantSettingsProvider.future);
      await c
          .read(assistantSettingsProvider.notifier)
          .patch(
            (s) => s.copyWith(importTo: mode, disablePreviousSection: true),
          );
      final canvasId = c.read(canvasWorkspaceProvider).activeId;
      c
          .read(canvasWorkspaceProvider.notifier)
          .updatePrompts(
            canvasId,
            (p) => p.copyWith(
              prompt: 'manual',
              negativePrompt: 'fixed',
              sections: const [
                PromptSection.main(),
                PromptSection(id: 'mine', name: 'AI', positive: 'portrait'),
              ],
            ),
          );
      Future<CanvasPrompts> write(String word) async {
        final request = await call({
          'op': 'prepare',
          'mode': 'write',
          'canvasId': canvasId,
          'prompt': word,
          'negative': 'ai negative',
          'characters': [],
        });
        final result = await call({'op': 'fill', 'id': request['id']});
        expect(result['canvasId'], canvasId);
        return c.read(canvasWorkspaceProvider).active.prompts;
      }

      final a = await write('garden');
      final b = await write('sunset');
      expect(b.negativePrompt, 'fixed');
      expect(
        b.sections.any((r) => r.id == 'mine'),
        mode != SectionImport.clear,
      );
      expect(b.prompt, switch (mode) {
        SectionImport.aiSection || SectionImport.newSection => 'manual',
        SectionImport.appendMain => 'manual, sunset',
        _ => 'sunset',
      });
      if (mode == SectionImport.aiSection) {
        expect(b.sections.last.id, a.sections.last.id);
        expect(b.sections.last.positive, 'sunset');
        expect(b.sections, hasLength(3));
      } else if (mode == SectionImport.newSection) {
        expect(b.sections.last.positive, 'sunset');
        expect(
          b.sections.singleWhere((r) => r.id == a.sections.last.id).enabled,
          isFalse,
        );
      }
      expect(generator.jobs, isEmpty);
    });
  }

  test('switching canvas cancels a prepared draw before submission', () async {
    final call = c.read(ideaWorkspaceProvider).native!;
    final request = await call({
      'op': 'prepare',
      'prompt': 'sunset',
      'canvasId': c.read(canvasWorkspaceProvider).activeId,
      'characters': [],
    });
    c.read(canvasWorkspaceProvider.notifier).create();
    await expectLater(
      call({'op': 'draw', 'id': request['id']}),
      throwsStateError,
    );
    expect(generator.jobs, isEmpty);
  });
}
