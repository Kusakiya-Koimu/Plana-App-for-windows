import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:plana_app/features/assistant/assistant_models.dart';
import 'package:plana_app/features/assistant/assistant_settings.dart';
import 'package:plana_app/features/assistant/assistant_state.dart';
import 'manual_draw_view_test.dart' show ManualWorkspace;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plana_app/core/platform/desktop.dart';
import 'package:plana_app/core/store/app_stores.dart';
import 'package:plana_app/core/store/ui_prefs.dart';
import 'package:plana_app/features/generate/canvas_state.dart';
import 'package:plana_app/features/generate/generate_state.dart';
import 'package:plana_app/features/generate/models.dart';
import 'package:plana_app/core/theme/app_theme.dart';
import 'package:plana_app/features/shell/app_shell.dart';
import 'package:plana_app/features/shell/shell_state.dart';
import 'package:plana_app/features/workshop/idea_workspace_provider.dart';
import 'package:plana_app/features/workshop/tarot_card.dart';
import 'idea_studio_screen_test.dart' show TestWorkspace;

void main() {
  for (final mode in WorkshopChatMode.values) {
    for (final temporary in [false, true]) {
      testWidgets(
        'Send two workshop cards using $mode, starts in temporary chat: $temporary',
        (t) async {
          t.view.physicalSize = const Size(1400, 900);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          final stores = AppStores.ephemeral();
          await t.runAsync(
            () => stores.prefs.write(
              key: 'assistant_settings',
              value: '{"introVersion":$kAssistantIntroVersion}',
            ),
          );
          final recorder = _Recorder(temporary: temporary);
          final container = ProviderContainer(
            overrides: [
              appStoresProvider.overrideWithValue(stores),
              desktopModeProvider.overrideWithValue(true),
              ideaWorkspaceProvider.overrideWithValue(ManualWorkspace()),
              assistantProvider.overrideWith(() => recorder),
            ],
          );
          const style = PromptSection(
            id: 's',
            name: '水彩',
            artist: true,
            positive: 'watercolor',
          );
          container
              .read(generateProvider.notifier)
              .applyCanvas(
                const CanvasPrompts(
                  prompt: 'rainy street',
                  promptPresetId: 'previous',
                  sections: [
                    style,
                    PromptSection.main(),
                    PromptSection(id: 'extra', name: '旧背景'),
                  ],
                  characters: [CharacterPrompt(id: 'c', name: '原角色')],
                  vibes: [VibeItem(id: 'v')],
                ),
              );
          final original = container.read(canvasWorkspaceProvider).active;
          await t.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: AppTheme.light(),
                home: const AppShell(),
              ),
            ),
          );
          await t.pumpAndSettle();
          Future<void> tap(Finder target) async {
            await t.ensureVisible(target);
            await t.tap(target);
            await t.pumpAndSettle();
          }

          final workshop = find.byKey(ValueKey('desktop-nav-$kTabWorkshop'));
          await tap(workshop);
          final modes = t.widget<SegmentedButton<WorkshopChatMode>>(
            find.byKey(const ValueKey('workshop-chat-mode')),
          );
          expect(modes.showSelectedIcon, isFalse);
          expect(find.text('新建画布'), findsNothing);
          expect(find.text('覆盖当前画布'), findsNothing);
          final label = switch (mode) {
            WorkshopChatMode.current => '沿用同一对话',
            WorkshopChatMode.newChat => '自动创建新对话',
            WorkshopChatMode.temporary => '临时对话',
          };
          await tap(find.text(label));
          expect(recorder.sent, isEmpty);
          expect(container.read(assistantProvider).msgs.single.text, '上一段聊天');
          if (!temporary && mode == WorkshopChatMode.newChat) {
            recorder.setRunning(true);
            await t.pump();
            await t.tap(find.text('发给助手'));
            await t.pump(const Duration(milliseconds: 400));
            await t.pump(const Duration(milliseconds: 400));
            // Retry while the original three-second notice is fading out.
            await t.pump(const Duration(milliseconds: 2620));
            await t.tap(find.text('发给助手'));
            await t.pump(const Duration(milliseconds: 400));
            await t.pump(const Duration(milliseconds: 400));
            expect(t.takeException(), isNull);
            expect(find.textContaining('助手还有未完成的消息'), findsOneWidget);
            expect(recorder.sent, isEmpty);
            expect(container.read(assistantProvider).msgs.single.text, '上一段聊天');
            recorder.setRunning(false);
            await t.pump(const Duration(seconds: 4));
            await t.pumpAndSettle();
          }
          await tap(find.text('发给助手'));
          if (temporary && mode == WorkshopChatMode.newChat) {
            expect(container.read(shellIndexProvider), kTabWorkshop);
            expect(recorder.sent, isEmpty);
            await tap(find.text('取消'));
            expect(container.read(assistantProvider).msgs.single.text, '上一段聊天');
            await tap(find.text('发给助手'));
            await tap(find.text('结束并新建'));
          }
          expect(container.read(shellIndexProvider), kTabCreate);
          expect(recorder.sent, ['本张委托：月光，轮廓光']);
          final reuse =
              mode == WorkshopChatMode.current ||
              (temporary && mode == WorkshopChatMode.temporary);
          expect(recorder.contexts.single, reuse ? ['上一段聊天'] : isEmpty);
          final temp =
              mode == WorkshopChatMode.temporary ||
              (temporary && mode == WorkshopChatMode.current);
          expect(recorder.modes.single, temp);
          final sessions = container.read(assistantProvider).sessions;
          if (temporary || reuse) {
            expect(sessions, isEmpty);
          } else {
            expect(sessions.single.msgs.single.text, '上一段聊天');
          }
          await tap(workshop);
          await tap(find.text('发给助手'));
          expect(recorder.sent, hasLength(2));
          expect(recorder.modes.last, temp);
          if (mode == WorkshopChatMode.newChat) {
            expect(recorder.contexts.last, isEmpty);
          } else {
            expect(recorder.contexts.last.last, recorder.sent.first);
          }
          expect(
            container.read(canvasWorkspaceProvider).canvases,
            hasLength(1),
          );
          final destination = container.read(canvasWorkspaceProvider).active;
          expect(recorder.target, original.id);
          expect(destination.id, original.id);
          expect(destination.prompts.prompt, 'rainy street');
          expect(destination.prompts.characters.single.name, '原角色');
          expect(destination.prompts.promptPresetId, 'previous');
          expect(destination.prompts.sections.first.positive, 'watercolor');
          expect(destination.prompts.vibes, hasLength(1));
          container.invalidate(uiPrefsProvider);
          expect(container.read(uiPrefsProvider).workshopChatMode, mode);
          expect(container.read(uiPrefsProvider).workshopNewCanvas, isTrue);
          await t.pumpWidget(const SizedBox());
          stores.flushNow();
          await t.pump();
          container.dispose();
        },
      );
    }
  }

  testWidgets(
    'workshop defaults to manual on each visit and keeps the revealed star card',
    (t) async {
      t.view.physicalSize = const Size(1400, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final stores = AppStores.ephemeral();
      await t.runAsync(
        () => stores.prefs.write(
          key: 'assistant_settings',
          value: '{"introVersion":$kAssistantIntroVersion}',
        ),
      );
      final recorder = _Recorder(temporary: false);
      final container = ProviderContainer(
        overrides: [
          appStoresProvider.overrideWithValue(stores),
          desktopModeProvider.overrideWithValue(true),
          ideaWorkspaceProvider.overrideWithValue(TestWorkspace()),
          assistantProvider.overrideWith(() => recorder),
        ],
      );
      await t.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(theme: AppTheme.light(), home: const AppShell()),
        ),
      );
      await t.pumpAndSettle();
      Finder nav(int id) => find.byKey(ValueKey('desktop-nav-$id'));
      expect(
        t.getCenter(nav(kTabInspiration)).dx,
        lessThan(t.getCenter(nav(kTabWorkshop)).dx),
      );
      expect(
        t.getCenter(nav(kTabWorkshop)).dx,
        lessThan(t.getCenter(nav(kTabTools)).dx),
      );
      await t.tap(nav(kTabWorkshop));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('manual-rule-picker')), findsOneWidget);
      expect(
        t.getCenter(find.text('手动抽取')).dx,
        lessThan(t.getCenter(find.text('星座牌')).dx),
      );
      await t.tap(find.text('临时对话'));
      await t.pumpAndSettle();
      await t.tap(find.text('星座牌'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('workshop-chat-mode')), findsNothing);
      expect(find.text('新建画布'), findsOneWidget);
      final modeRect = t.getRect(
        find.byKey(const ValueKey('workshop-canvas-mode')),
      );
      final scopeRect = t.getRect(find.textContaining('自由抽牌 ·'));
      final settingsRect = t.getRect(find.text('抽牌设置'));
      expect(modeRect.right, lessThan(scopeRect.left));
      expect(scopeRect.right, lessThan(settingsRect.left));
      expect(scopeRect.center.dy, closeTo(settingsRect.center.dy, 2));
      await t.tap(find.text('沿用同一画布'));
      await t.pumpAndSettle();
      expect(container.read(uiPrefsProvider).workshopNewCanvas, isFalse);
      expect(
        container.read(uiPrefsProvider).workshopChatMode,
        WorkshopChatMode.temporary,
      );
      expect(container.read(canvasWorkspaceProvider).canvases, hasLength(1));
      expect(find.byType(TarotCard), findsNWidgets(3));
      await t.tap(find.byType(TarotCard).first);
      await t.pumpAndSettle();
      await t.tap(nav(kTabCreate));
      await t.pumpAndSettle();
      await t.tap(nav(kTabWorkshop));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('manual-rule-picker')), findsOneWidget);
      await t.tap(find.text('星座牌'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('brief-star-0')), findsOneWidget);
      expect(find.text('发给 AI 助手'), findsOneWidget);
      await t.enterText(find.byKey(const ValueKey('brief-star-0')), '黄昏的树林');
      await t.pumpAndSettle();
      await t.tap(find.text('发给 AI 助手'));
      await t.pumpAndSettle();
      expect(recorder.sent.single, contains('黄昏的树林'));
      expect(recorder.modes.single, isTrue);
      expect(container.read(shellIndexProvider), kTabCreate);
      expect(container.read(canvasWorkspaceProvider).canvases, hasLength(1));
      await t.pumpWidget(const SizedBox());
      stores.flushNow();
      await t.pump();
      container.dispose();
    },
  );
}

class _Recorder extends AssistantNotifier {
  _Recorder({required this.temporary});
  final bool temporary;
  final sent = <String>[];
  final contexts = <List<String>>[];
  final modes = <bool>[];
  String? target;
  void setRunning(bool value) => state = state.copyWith(running: value);

  @override
  AssistantState build() => AssistantState(
    temporary: temporary,
    msgs: const [
      AssistantMsg(id: 'old', role: MsgRole.user, text: '上一段聊天', at: 1),
    ],
  );
  @override
  Future<void> send(
    String text, {
    Uint8List? image,
    List<Uint8List> images = const [],
    bool withCanvas = false,
    void Function()? onAccepted,
  }) async {
    contexts.add([for (final m in state.msgs) m.text]);
    modes.add(state.temporary);
    expect(withCanvas, isFalse);
    expect(images, isEmpty);
    expect(image, isNull);
    target = ref.read(canvasWorkspaceProvider).activeId;
    sent.add(text);
    state = state.copyWith(
      msgs: [
        ...state.msgs,
        AssistantMsg(
          id: 'turn-${sent.length}',
          role: MsgRole.user,
          text: text,
          at: sent.length + 1,
        ),
      ],
    );
    onAccepted?.call();
  }
}
