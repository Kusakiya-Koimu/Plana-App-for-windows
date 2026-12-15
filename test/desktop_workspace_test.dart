import 'dart:async';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:plana_app/core/theme/theme_settings.dart';
import 'package:plana_app/features/desktop/desktop_tools_page.dart';
import 'package:plana_app/features/tools/tools_page.dart';
import 'package:plana_app/features/inspiration/tag_library.dart';
import 'package:plana_app/features/inspiration/tag_models.dart';
import 'support/pump_until.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:image/image.dart' as img;
import 'package:plana_app/core/util/png_meta.dart';
import 'package:plana_app/features/import/import_panel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plana_app/core/platform/desktop.dart';
import 'package:plana_app/core/store/app_stores.dart';
import 'package:plana_app/features/desktop/desktop_library_state.dart';
import 'package:plana_app/features/editor/widgets/chip_flow_view.dart';
import 'package:plana_app/features/assistant/agent_model.dart';
import 'package:plana_app/features/assistant/assistant_settings.dart';
import 'package:plana_app/features/assistant/assistant_state.dart';
import 'package:plana_app/features/assistant/custom_endpoint.dart';
import 'package:plana_app/features/gallery/albums/album_state.dart';
import 'package:plana_app/features/gallery/gallery_state.dart';
import 'package:plana_app/features/gallery/save_settings.dart';
import 'package:plana_app/features/tools/metadata_tool_link.dart';
import 'package:plana_app/features/generate/generate_state.dart';
import 'package:plana_app/features/generate/canvas_state.dart';
import 'package:plana_app/features/generate/models.dart';
import 'package:plana_app/features/shell/shell_state.dart';
import 'package:plana_app/features/inpaint/inpaint_overlay.dart';
import 'package:plana_app/main.dart';

class _ChatRecorder extends AssistantNotifier {
  final sent = <String>[];
  @override
  AssistantState build() => const AssistantState();
  @override
  Future<void> send(
    String text, {
    Uint8List? image,
    List<Uint8List> images = const [],
    bool withCanvas = false,
    void Function()? onAccepted,
  }) async {
    sent.add(text);
    onAccepted?.call();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    if (Platform.isWindows) {
      for (final entry in [
        ('Microsoft YaHei', r'C:\Windows\Fonts\msyh.ttc'),
        ('monospace', r'C:\Windows\Fonts\consola.ttf'),
        ('Segoe UI', r'C:\Windows\Fonts\segoeui.ttf'),
        (
          'MaterialIcons',
          r'D:\Android\flutter\bin\cache\artifacts\material_fonts\MaterialIcons-Regular.otf',
        ),
      ]) {
        final file = File(entry.$2);
        if (await file.exists()) {
          await (FontLoader(
            entry.$1,
          )..addFont(file.readAsBytes().then(ByteData.sublistView))).load();
        }
      }
    }
  });
  late AppStores stores;
  late ProviderContainer c;
  var disposed = false;
  final capture = GlobalKey();
  setUp(() async {
    stores = AppStores.ephemeral();
    await stores.prefs.write(
      key: 'editor_settings',
      value: '{"enableCompletion":false}',
    );
    // These workspace interactions start after onboarding; first-use behavior
    // is covered separately in desktop_assistant_intro_test.dart.
    await stores.prefs.write(
      key: 'assistant_settings',
      value: '{"introVersion":$kAssistantIntroVersion}',
    );
    disposed = false;
    for (final key in [
      'hint_grid_longpress',
      'hint_save_longpress',
      'hint_strip_swipe',
    ]) {
      await stores.prefs.write(key: key, value: '1');
    }
    c = ProviderContainer(
      overrides: [
        appStoresProvider.overrideWithValue(stores),
        desktopModeProvider.overrideWithValue(true),
      ],
    );
    c.read(desktopLibraryProvider);
  });
  tearDown(() {
    if (!disposed) c.dispose();
    stores.flushNow();
  });
  Future<void> mount(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: RepaintBoundary(key: capture, child: const PlanaApp()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('collapsed parameters close without editing seed', (
    tester,
  ) async {
    await tester.runAsync(
      () => stores.prefs.write(
        key: 'desktop_generation_settings_expanded',
        value: '0',
      ),
    );
    await mount(tester, const Size(1440, 900));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  Future<void> screenshot(WidgetTester tester, String name) async {
    if (Platform.environment['PLANA_DESKTOP_CAPTURE'] != '1') return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 120)),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary =
          capture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('build/windows-validation/$name.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  Finder key(String value) => find.byKey(ValueKey(value));

  Future<void> resizePane(WidgetTester tester, String side, double dx) async {
    final gesture = await tester.startGesture(
      tester.getCenter(key('desktop-$side-divider')),
      kind: ui.PointerDeviceKind.mouse,
    );
    await gesture.moveBy(Offset(dx, 0));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
  }

  Future<void> drainWrites(WidgetTester tester) async {
    stores.flushNow();
    var done = false;
    unawaited(
      Future.wait([
        stores.gallery.idle,
        stores.albums.idle,
      ]).then((_) => done = true),
    );
    for (var i = 0; i < 100 && !done; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    expect(done, isTrue, reason: 'Pending gallery writes must finish');
    c.dispose();
    disposed = true;
  }

  testWidgets('步数引导摘要定位设置，种子快捷清空，比例仍使用浮窗', (tester) async {
    await tester.runAsync(
      () => stores.prefs.write(
        key: 'desktop_generation_settings_expanded',
        value: '0',
      ),
    );
    final gen = c.read(generateProvider.notifier);
    gen.applyParams(
      c
          .read(generateProvider)
          .params
          .withActiveSteps(27)
          .copyWith(cfg: 5.5, seed: '12345678'),
    );
    await mount(tester, const Size(1440, 900));
    expect(key('desktop-steps'), findsNothing);
    final viewport = find.byKey(
      const PageStorageKey('desktop-controls-scroll'),
    );
    for (final pair in [
      ('steps', 'desktop-steps'),
      ('guidance', 'desktop-guidance'),
    ]) {
      await tester.tap(key('desktop-summary-${pair.$1}'));
      await tester.pumpAndSettle();
      final target = tester.getRect(key(pair.$2));
      final view = tester.getRect(viewport);
      expect(target.top, greaterThanOrEqualTo(view.top));
      expect(target.bottom, lessThanOrEqualTo(view.bottom));
    }
    expect(c.read(generateProvider).params.seed, '12345678');
    final scroll = tester.widget<SingleChildScrollView>(viewport).controller!;
    final beforeClear = scroll.offset;
    await tester.tap(key('desktop-summary-seed'));
    await tester.pumpAndSettle();
    expect(c.read(generateProvider).params.seed, isEmpty);
    expect(
      tester.widget<TextField>(key('desktop-seed')).controller!.text,
      isEmpty,
    );
    expect(scroll.offset, beforeClear);
    expect(
      find.descendant(
        of: key('desktop-summary-seed'),
        matching: find.text('随机'),
      ),
      findsOneWidget,
    );
    await screenshot(tester, 'windows17-generation-summary');
    await tester.tap(key('desktop-summary-resolution'));
    await tester.pumpAndSettle();
    expect(find.text('自定义'), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('自定义'), findsNothing);
    tester.view.physicalSize = const Size(1024, 700);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await drainWrites(tester);
  });

  testWidgets('分隔线支持鼠标调整两侧宽度、边界限制及双击恢复', (tester) async {
    c.dispose();
    c = ProviderContainer(
      overrides: [
        appStoresProvider.overrideWithValue(stores),
        desktopModeProvider.overrideWithValue(true),
        assistantProvider.overrideWith(_ChatRecorder.new),
        assistantEndpointProvider.overrideWithValue(
          const CustomEndpoint(
            id: 'test',
            name: '本地测试接口',
            format: AgentApiFormat.openai,
            baseUrl: 'http://127.0.0.1:1',
            apiKey: 'local-test-only',
            model: 'test',
          ),
        ),
        assistantModelProvider.overrideWithValue(
          const AgentModelChoice(key: 'test', name: '本地测试接口'),
        ),
      ],
    );
    c
        .read(generateProvider.notifier)
        .setPrompts(
          positive:
              'mountain landscape, 1.5::sunrise, golden clouds::, 0.7::mist::',
        );
    await mount(tester, const Size(1440, 900));
    final input = find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.hintText == '想画什么、想改哪里…',
    );
    await tester.enterText(input, '调整宽度时保留的草稿');
    double width(String id) => tester.getSize(key(id)).width;
    final left = width('desktop-controls');
    final right = width('desktop-dock');
    final canvas = width('desktop-canvas');

    await resizePane(tester, 'left', 110);
    expect(width('desktop-controls'), closeTo(left + 110, .01));
    expect(width('desktop-dock'), closeTo(right, .01));
    expect(width('desktop-canvas'), closeTo(canvas - 110, .01));
    await resizePane(tester, 'right', -85);
    expect(width('desktop-dock'), closeTo(right + 85, .01));
    expect(width('desktop-controls'), closeTo(left + 110, .01));
    expect(width('desktop-canvas'), closeTo(canvas - 195, .01));
    expect(tester.widget<TextField>(input).controller!.text, '调整宽度时保留的草稿');
    expect(
      double.parse(stores.prefs.get('desktop_left_pane_width')!),
      closeTo(left + 110, .01),
    );
    expect(
      double.parse(stores.prefs.get('desktop_right_pane_width')!),
      closeTo(right + 85, .01),
    );
    expect(tester.takeException(), isNull);
    await screenshot(tester, 'resizable-sidebars');

    await resizePane(tester, 'left', -2000);
    expect(width('desktop-controls'), closeTo(300, .01));
    await resizePane(tester, 'right', 2000);
    expect(width('desktop-dock'), closeTo(330, .01));
    await resizePane(tester, 'left', 2000);
    expect(width('desktop-canvas'), closeTo(360, .01));
    await resizePane(tester, 'left', -2000);
    await resizePane(tester, 'right', -2000);
    expect(width('desktop-canvas'), closeTo(360, .01));
    expect(tester.takeException(), isNull);

    for (final side in ['left', 'right']) {
      await tester.tap(key('desktop-$side-divider'));
      await tester.pump(const Duration(milliseconds: 80));
      await tester.tap(key('desktop-$side-divider'));
      await tester.pumpAndSettle();
      expect(stores.prefs.get('desktop_${side}_pane_width'), isNull);
    }
    expect(width('desktop-controls'), closeTo(left, .01));
    expect(width('desktop-dock'), closeTo(right, .01));
    expect(width('desktop-canvas'), closeTo(canvas, .01));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await drainWrites(tester);
  });

  testWidgets('侧栏宽度随窗口收缩并在恢复窗口和重新打开后保留', (tester) async {
    await mount(tester, const Size(1440, 900));
    await resizePane(tester, 'left', 120);
    await resizePane(tester, 'right', -100);
    final left = tester.getSize(key('desktop-controls')).width;
    final right = tester.getSize(key('desktop-dock')).width;
    final savedLeft = stores.prefs.get('desktop_left_pane_width');
    final savedRight = stores.prefs.get('desktop_right_pane_width');

    tester.view.physicalSize = const Size(1100, 768);
    await tester.pumpAndSettle();
    expect(
      tester.getSize(key('desktop-controls')).width,
      greaterThanOrEqualTo(300),
    );
    expect(
      tester.getSize(key('desktop-dock')).width,
      greaterThanOrEqualTo(330),
    );
    expect(tester.getSize(key('desktop-canvas')).width, closeTo(360, .01));
    expect(tester.takeException(), isNull);
    tester.view.physicalSize = const Size(880, 640);
    await tester.pumpAndSettle();
    expect(key('desktop-right-divider'), findsNothing);
    expect(
      tester.getSize(key('desktop-canvas')).width,
      greaterThanOrEqualTo(360),
    );
    await tester.tap(key('desktop-ai-tab'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await screenshot(tester, 'resizable-sidebars-compact');
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    expect(tester.getSize(key('desktop-controls')).width, closeTo(left, .01));
    expect(tester.getSize(key('desktop-dock')).width, closeTo(right, .01));
    expect(stores.prefs.get('desktop_left_pane_width'), savedLeft);
    expect(stores.prefs.get('desktop_right_pane_width'), savedRight);

    // A fresh workspace reads the original choice, not the temporarily fitted
    // widths from the smaller window.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await mount(tester, const Size(1440, 900));
    expect(tester.getSize(key('desktop-controls')).width, closeTo(left, .01));
    expect(tester.getSize(key('desktop-dock')).width, closeTo(right, .01));
    tester.view.physicalSize = const Size(880, 640);
    await tester.pumpAndSettle();
    await resizePane(tester, 'left', -40);
    expect(
      tester.getSize(key('desktop-controls')).width,
      closeTo(left - 40, .01),
    );
    expect(
      tester.getSize(key('desktop-canvas')).width,
      greaterThanOrEqualTo(360),
    );
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    expect(
      tester.getSize(key('desktop-controls')).width,
      closeTo(left - 40, .01),
    );
    expect(tester.getSize(key('desktop-dock')).width, closeTo(right, .01));
    expect(
      double.parse(stores.prefs.get('desktop_left_pane_width')!),
      closeTo(left - 40, .01),
    );
    expect(stores.prefs.get('desktop_right_pane_width'), savedRight);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await drainWrites(tester);
  });

  testWidgets('窗口收窄后拖动分隔线时另一侧不跳动', (tester) async {
    await mount(tester, const Size(1440, 900));
    await resizePane(tester, 'left', 120);
    await resizePane(tester, 'right', -100);
    tester.view.physicalSize = const Size(1100, 768);
    await tester.pumpAndSettle();
    final left = tester.getSize(key('desktop-controls')).width;
    final right = tester.getSize(key('desktop-dock')).width;
    await resizePane(tester, 'left', -30);
    expect(
      tester.getSize(key('desktop-controls')).width,
      closeTo(left - 30, .01),
    );
    expect(tester.getSize(key('desktop-dock')).width, closeTo(right, .01));
    expect(tester.getSize(key('desktop-canvas')).width, closeTo(390, .01));
    await resizePane(tester, 'right', 25);
    expect(
      tester.getSize(key('desktop-controls')).width,
      closeTo(left - 30, .01),
    );
    expect(tester.getSize(key('desktop-dock')).width, closeTo(right - 25, .01));
    expect(tester.getSize(key('desktop-canvas')).width, closeTo(415, .01));
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    expect(
      tester.getSize(key('desktop-controls')).width,
      closeTo(left - 30, .01),
    );
    expect(tester.getSize(key('desktop-dock')).width, closeTo(right - 25, .01));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await drainWrites(tester);
  });

  testWidgets('画布到最小宽度后两侧栏可互相挤压并保存', (tester) async {
    await mount(tester, const Size(1440, 900));
    double width(String name) => tester.getSize(key(name)).width;
    await resizePane(tester, 'left', 180);
    final initialLeft = width('desktop-controls');
    final room = width('desktop-canvas') - 360;
    final initialRight = width('desktop-dock');
    await resizePane(tester, 'right', -(room + 90));
    expect(width('desktop-canvas'), closeTo(360, .01));
    expect(width('desktop-controls'), closeTo(initialLeft - 90, .01));
    expect(width('desktop-dock'), closeTo(initialRight + room + 90, .01));
    final right = width('desktop-dock');
    await resizePane(tester, 'left', 100);
    expect(width('desktop-canvas'), closeTo(360, .01));
    expect(width('desktop-controls'), closeTo(initialLeft + 10, .01));
    expect(width('desktop-dock'), closeTo(right - 100, .01));
    final savedLeft = width('desktop-controls');
    final savedRight = width('desktop-dock');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await mount(tester, const Size(1440, 900));
    expect(width('desktop-controls'), closeTo(savedLeft, .01));
    expect(width('desktop-dock'), closeTo(savedRight, .01));
    await resizePane(tester, 'right', -2000);
    expect(width('desktop-controls'), closeTo(300, .01));
    expect(width('desktop-canvas'), closeTo(360, .01));
    await resizePane(tester, 'left', 2000);
    expect(width('desktop-dock'), closeTo(330, .01));
    expect(width('desktop-canvas'), closeTo(360, .01));
    expect(tester.takeException(), isNull);
    await screenshot(tester, 'sidebar-pressure');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await drainWrites(tester);
  });

  testWidgets('AI 侧栏输入与快捷键在窄窗可用，不触发图片生成', (tester) async {
    c.dispose();
    final chat = _ChatRecorder();
    c = ProviderContainer(
      overrides: [
        appStoresProvider.overrideWithValue(stores),
        desktopModeProvider.overrideWithValue(true),
        assistantProvider.overrideWith(() => chat),
        assistantEndpointProvider.overrideWithValue(
          const CustomEndpoint(
            id: 'test',
            name: '本地测试接口',
            format: AgentApiFormat.openai,
            baseUrl: 'http://127.0.0.1:1',
            apiKey: 'local-test-only',
            model: 'test',
          ),
        ),
        assistantModelProvider.overrideWithValue(
          const AgentModelChoice(key: 'test', name: '本地测试接口'),
        ),
      ],
    );
    await mount(tester, const Size(1280, 800));
    final input = find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.hintText == '想画什么、想改哪里…',
    );
    await tester.enterText(input, '帮我整理提示词');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chat.sent, ['帮我整理提示词']);
    await tester.enterText(input, '第一行');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(chat.sent.length, 1);
    expect(tester.widget<TextField>(input).controller!.text, '第一行\n');
    tester.widget<TextField>(input).controller!.value = const TextEditingValue(
      text: '中文候选',
      selection: TextSelection.collapsed(offset: 4),
      composing: TextRange(start: 0, end: 4),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(chat.sent.length, 1, reason: '输入法确认候选不能发送');
    tester.widget<TextField>(input).controller!.clearComposing();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chat.sent, ['帮我整理提示词', '中文候选']);
    expect(find.text('请先在「我的」页设置 NovelAI API Token'), findsNothing);
    tester.view.physicalSize = const Size(880, 640);
    await tester.pumpAndSettle();
    await tester.tap(key('desktop-ai-tab'));
    await tester.pumpAndSettle();
    expect(input, findsOneWidget);
    expect(tester.takeException(), isNull);
    await screenshot(tester, 'assistant');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await drainWrites(tester);
  });

  testWidgets(
    '长提示词的侧栏滚动条按鼠标距离稳定移动',
    (tester) async {
      c
          .read(generateProvider.notifier)
          .setPrompts(
            positive: List.generate(
              180,
              (i) => 'mountain $i, 1.2::golden clouds::',
            ).join(', '),
          );
      await mount(tester, const Size(1440, 900));
      final scrollbar = key('desktop-controls-scrollbar');
      final position = tester.widget<Scrollbar>(scrollbar).controller!.position;
      final extent = position.maxScrollExtent;
      expect(extent, greaterThan(5000));
      final rect = tester.getRect(scrollbar);
      final drag = await tester.startGesture(
        Offset(rect.right - 5, rect.top + 12),
        kind: ui.PointerDeviceKind.mouse,
      );
      await drag.moveBy(const Offset(0, 30));
      await tester.pumpAndSettle();
      final first = position.pixels;
      expect(first, greaterThan(0));
      expect(first / extent, lessThan(.1));
      expect(position.maxScrollExtent, closeTo(extent, .01));
      await drag.moveBy(const Offset(0, 30));
      await tester.pumpAndSettle();
      expect(position.pixels - first, closeTo(first, .1));
      expect(position.maxScrollExtent, closeTo(extent, .01));
      await drag.moveBy(const Offset(0, -30));
      await tester.pumpAndSettle();
      expect(position.pixels, closeTo(first, .1));
      await drag.up();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await drainWrites(tester);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'overwriting image prompts and roles leaves mouse clicks and sidebar scrolling independent',
    (tester) async {
      final gen = c.read(generateProvider.notifier);
      gen.setPrompts(positive: 'original, old, tags');
      gen.addCharacter();
      final prompt = List.generate(
        38,
        (i) => '1.2::sunlight $i::, ocean $i',
      ).join(', ');
      final image = await tester.runAsync(
        () => writeImageMetadataPng(
          Uint8List.fromList(img.encodePng(img.Image(width: 4, height: 4))),
          source: 'NovelAI Diffusion V4.5 4BDE2A90',
          comment: {
            'prompt': prompt,
            'uc': 'rain',
            'v4_prompt': {
              'caption': {
                'char_captions': [
                  {'char_caption': 'silver hair'},
                  {'char_caption': 'green eyes'},
                ],
              },
            },
          },
        ),
      );
      await mount(tester, const Size(1440, 900));
      EditableTextState editor() => tester.state<EditableTextState>(
        find.descendant(
          of: key('desktop-prompt-text'),
          matching: find.byType(EditableText),
        ),
      );
      final initial = editor();
      initial.widget.focusNode.requestFocus();
      initial.widget.controller.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 13,
      );
      await tester.pumpAndSettle();
      unawaited(
        Navigator.of(initial.context).push(
          MaterialPageRoute<void>(
            builder: (_) => ImportImagePanel(
              bytes: image!,
              fileName: 'test.png',
              displayName: 'test',
            ),
          ),
        ),
      );
      await pumpUntil(tester, () => find.text('词 + 角色').evaluate().isNotEmpty);
      await tester.pumpAndSettle();
      await tester.tap(find.text('词 + 角色'), kind: ui.PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      final mode = find.descendant(
        of: key('image-prompt-import-mode'),
        matching: find.text('完全覆盖'),
      );
      await tester.ensureVisible(mode);
      await tester.tap(mode, kind: ui.PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      await tester.tap(
        key('desktop-import-confirm'),
        kind: ui.PointerDeviceKind.mouse,
      );
      await pumpUntil(
        tester,
        () => find.byType(ImportImagePanel).evaluate().isEmpty,
      );
      await tester.pumpAndSettle();
      expect(gen.state.prompt, prompt);
      expect(gen.state.characters.map((c) => c.positive), [
        'silver hair',
        'green eyes',
      ]);
      final ctl = editor().widget.controller;
      final render = editor().renderEditable;
      final bar = key('desktop-controls-scrollbar');
      final bounds = tester.getRect(bar);
      final scroll = tester.widget<Scrollbar>(bar).controller!;
      scroll.jumpTo(0);
      await tester.pumpAndSettle();
      final at = ctl.text.indexOf('ocean 3') + 2;
      final point = render.localToGlobal(
        render.getLocalRectForCaret(TextPosition(offset: at)).center,
      );
      expect(bounds.contains(point), isTrue);
      final click = await tester.startGesture(
        point,
        kind: ui.PointerDeviceKind.mouse,
      );
      await tester.pump();
      await click.up();
      await tester.pumpAndSettle();
      expect(ctl.selection.isCollapsed, isTrue);
      expect(ctl.selection.extentOffset, closeTo(at, 1));
      expect(
        tester.getSize(key('desktop-tag-popover')).height,
        lessThanOrEqualTo(40),
      );
      final mouse = await tester.startGesture(
        Offset(bounds.right - 5, bounds.top + 12),
        kind: ui.PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(0, 85));
      await mouse.up();
      await tester.pumpAndSettle();
      final afterDrag = scroll.offset;
      expect(afterDrag, greaterThan(0));
      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: bounds.center,
          scrollDelta: const Offset(0, 100),
        ),
      );
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(afterDrag));
      expect(ctl.selection.isCollapsed, isTrue);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await drainWrites(tester);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets('透明背景只在支持的模型和展开的生成设置中出现', (tester) async {
    final gen = c.read(generateProvider.notifier);
    gen.setModel('NAI 5.0 Full');
    await mount(tester, const Size(1280, 800));
    final toggle = key('desktop-transparent-background');
    final header = key('desktop-generation-settings');
    await tester.ensureVisible(header);
    await tester.pumpAndSettle();
    final scroll = tester
        .widget<Scrollbar>(key('desktop-controls-scrollbar'))
        .controller!
        .position;
    scroll.jumpTo(scroll.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(c.read(generateProvider).params.transparentBackground, isTrue);
    await screenshot(tester, 'desktop-transparent-background');
    final viewport = tester.getRect(key('desktop-controls-scrollbar'));
    expect(tester.getRect(toggle).top, greaterThanOrEqualTo(viewport.top));
    expect(tester.getRect(toggle).bottom, lessThanOrEqualTo(viewport.bottom));
    await tester.ensureVisible(header);
    await tester.pumpAndSettle();
    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(toggle, findsNothing);
    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
    gen.setModel('NAI 4.5 Full');
    await tester.pumpAndSettle();
    expect(toggle, findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await drainWrites(tester);
  });

  testWidgets('生成设置折叠在滚动离开和重建工作台后保留', (tester) async {
    await mount(tester, const Size(1440, 900));
    final position = tester
        .widget<Scrollbar>(key('desktop-controls-scrollbar'))
        .controller!
        .position;
    await tester.ensureVisible(key('desktop-generation-settings'));
    await tester.pumpAndSettle();
    await tester.tap(key('desktop-generation-settings'));
    await tester.pumpAndSettle();
    expect(key('desktop-rescale'), findsNothing);
    expect(stores.prefs.get('desktop_generation_settings_expanded'), '0');
    position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.ensureVisible(key('desktop-generation-settings'));
    await tester.pumpAndSettle();
    expect(key('desktop-rescale'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await mount(tester, const Size(1440, 900));
    expect(key('desktop-rescale'), findsNothing);
    await tester.ensureVisible(key('desktop-generation-settings'));
    await tester.pumpAndSettle();
    await tester.tap(key('desktop-generation-settings'));
    await tester.pumpAndSettle();
    expect(key('desktop-rescale'), findsOneWidget);
    expect(stores.prefs.get('desktop_generation_settings_expanded'), '1');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await drainWrites(tester);
  });

  testWidgets('标签悬浮面板在调整侧栏和窄窗时跟随选择', (tester) async {
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    c
        .read(generateProvider.notifier)
        .setPrompts(
          positive:
              'sunrise, mist, rain, mountain landscape, golden clouds, soft lighting',
        );
    await mount(tester, const Size(1440, 900));
    await tester.tap(key('desktop-prompt-mode'));
    await tester.pumpAndSettle();
    final flow = tester.state<ChipFlowViewState>(find.byType(ChipFlowView));
    await tester.tapAt(flow.chipAnchor(0)!.center);
    await tester.pumpAndSettle();
    await screenshot(tester, 'floating-single-tag');
    await tester.tapAt(flow.chipAnchor(1)!.center);
    await tester.pumpAndSettle();
    await screenshot(tester, 'floating-multiple-tags');
    tester.view.physicalSize = const Size(880, 640);
    await tester.pumpAndSettle();
    final rect = tester.getRect(key('desktop-tag-popover'));
    expect(rect.left, greaterThanOrEqualTo(8));
    expect(rect.right, lessThanOrEqualTo(872));
    void expectAtSelectedChip(Rect panel) {
      final chip = flow.chipAnchor(1)!;
      expect(panel.height, lessThanOrEqualTo(40));
      expect(
        (panel.bottom - chip.top + 6).abs() < .1 ||
            (panel.top - chip.bottom - 6).abs() < .1,
        isTrue,
      );
    }

    expectAtSelectedChip(rect);
    await screenshot(tester, 'floating-tags-compact');
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    expectAtSelectedChip(tester.getRect(key('desktop-tag-popover')));
    expect(tester.widget<ChipFlowView>(find.byType(ChipFlowView)).selection, {
      0,
      1,
    });
    debugDisableShadows = true;
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await drainWrites(tester);
  });

  testWidgets('桌面宽窄窗口、设置折叠和固定工具栏', (tester) async {
    c
        .read(generateProvider.notifier)
        .setPrompts(
          positive:
              'mountain landscape, 1.2::soft lighting::, 1.6::sunrise::, 2::golden clouds::, 0.7::mist::, 0.3::rain::, 0::city::',
        );
    await mount(tester, const Size(1440, 900));
    expect(key('desktop-controls'), findsOneWidget);
    expect(key('desktop-dock'), findsOneWidget);
    await screenshot(tester, 'creation');
    await tester.ensureVisible(find.byTooltip('添加角色'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('添加角色'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    final character = c.read(generateProvider).characters.single;
    final characterInput = find.descendant(
      of: key('desktop-character-${character.id}-text'),
      matching: find.byType(TextField),
    );
    await tester.ensureVisible(characterInput);
    await tester.enterText(characterInput, 'white hair, blue eyes');
    expect(
      c.read(generateProvider).characters.single.positive,
      'white hair, blue eyes',
    );
    await tester.ensureVisible(find.byTooltip('添加角色'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('添加角色'));
    await tester.pumpAndSettle();
    expect(c.read(generateProvider).characters.length, 2);
    for (final role in c.read(generateProvider).characters) {
      expect(key('character-header-${role.id}'), findsOneWidget);
    }
    expect(find.byTooltip('拖动角色排序'), findsNothing);
    await screenshot(tester, 'character-inline');
    expect(find.byType(Dialog), findsNothing);
    await tester.tap(key('desktop-inspiration-tab'));
    await tester.pumpAndSettle();
    expect(find.text('公共库'), findsOneWidget);
    expect(
      find.descendant(of: key('sidebar-scope-0'), matching: find.text('我的')),
      findsOneWidget,
    );
    await screenshot(tester, 'inspiration');
    for (final size in [
      const Size(1280, 800),
      const Size(1024, 768),
      const Size(880, 640),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$size');
      await tester.tap(key('desktop-ai-tab'));
      await tester.pumpAndSettle();
      await tester.tap(key('desktop-inspiration-tab'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'tools $size');
    }
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      key('desktop-generation-settings'),
      160,
      scrollable: find
          .descendant(
            of: key('desktop-controls'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(key('desktop-generation-settings'));
    await tester.pumpAndSettle();
    expect(key('desktop-rescale'), findsNothing);
    await tester.tap(key('desktop-generation-settings'));
    await tester.pumpAndSettle();
    expect(key('desktop-rescale'), findsOneWidget);
    expect(find.text('高级设置'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await drainWrites(tester);
  });

  testWidgets('多标签拖动显示落点预览与按原顺序排列的浮层', (tester) async {
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    final gen = c.read(generateProvider.notifier);
    gen.setPrompts(
      positive:
          'sunrise, mist, rain, mountain landscape, golden clouds, soft lighting',
    );
    await mount(tester, const Size(1440, 900));
    await tester.tap(key('desktop-prompt-mode'));
    await tester.pumpAndSettle();
    final flow = tester.state<ChipFlowViewState>(find.byType(ChipFlowView));
    for (final i in [1, 0]) {
      await tester.tapAt(flow.chipAnchor(i)!.center);
      await tester.pumpAndSettle();
    }
    final drag = await tester.startGesture(
      flow.chipAnchor(0)!.center,
      kind: ui.PointerDeviceKind.mouse,
    );
    await drag.moveTo(flow.chipAnchor(5)!.center);
    await tester.pump();
    expect(key('desktop-chip-drag-feedback'), findsOneWidget);
    expect(key('desktop-tag-popover'), findsNothing);
    final a = tester.getRect(key('desktop-chip-drop-preview-0'));
    final b = tester.getRect(key('desktop-chip-drop-preview-1'));
    expect(a.top < b.top || a.left < b.left, isTrue);
    await screenshot(tester, 'chip-drag-preview');
    await drag.up();
    await tester.pumpAndSettle();
    expect(
      gen.state.prompt,
      'rain, mountain landscape, golden clouds, soft lighting, sunrise, mist',
    );
    await screenshot(tester, 'chip-drag-result');
    debugDisableShadows = true;
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await drainWrites(tester);
  });

  testWidgets('参考图及图生图在窄侧栏直接显示并可调整', (tester) async {
    final bytes = (await tester.runAsync(
      () => File('assets/app_icon.png').readAsBytes(),
    ))!;
    final n = c.read(generateProvider.notifier);
    n.addVibe(image: bytes, name: '侧栏 Vibe 参考图片');
    await mount(tester, const Size(1280, 800));
    await tester.ensureVisible(key('desktop-module-vibe'));
    await tester.pumpAndSettle();
    expect(find.text('Strength 参考强度'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(tester.takeException(), isNull);
    await screenshot(tester, 'vibe-inline');
    n.addCharRef(image: bytes, name: '侧栏角色参考图片');
    await tester.pumpAndSettle();
    await tester.ensureVisible(key('desktop-module-charRef'));
    await tester.pumpAndSettle();
    expect(find.text('Fidelity 保真度'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.physicalSize = const Size(880, 640);
    await tester.pumpAndSettle();
    await screenshot(tester, 'reference-inline');
    expect(tester.takeException(), isNull);
    n.setImg2ImgImage(image: bytes, width: 832, height: 1216);
    await tester.pumpAndSettle();
    await tester.ensureVisible(key('desktop-module-img2img'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(tester.takeException(), isNull);
    await screenshot(tester, 'img2img-inline');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await drainWrites(tester);
  });

  testWidgets('图库列表、库内图片、大图详情独立浏览且保持创作选择', (tester) async {
    final a = (await tester.runAsync(
      () => c.read(albumsProvider.notifier).create('猫猫图库'),
    ))!;
    final b = (await tester.runAsync(
      () => c.read(albumsProvider.notifier).create('风景图库'),
    ))!;
    c.read(desktopLibraryProvider.notifier).choose(a);
    final bytes = await tester.runAsync(
      () => File('assets/app_icon.png').readAsBytes(),
    );
    final result = await tester.runAsync(
      () => c
          .read(galleryProvider.notifier)
          .addResultToGallery(
            bytes: bytes!,
            width: 256,
            height: 256,
            seed: 123,
            input: c
                .read(generateProvider)
                .copyWith(
                  prompt: '1girl, white hair, blue eyes, soft lighting',
                ),
            target: c.read(gallerySaveTargetProvider),
          ),
    );
    await mount(tester, const Size(1440, 900));
    await tester.tap(key('desktop-nav-1'));
    await tester.pumpAndSettle();
    await tester.tap(key('desktop-library-card-$a'));
    await tester.pumpAndSettle();
    expect(c.read(shellIndexProvider), kTabGallery);
    expect(key('desktop-gallery-grid'), findsOneWidget);
    expect(key('desktop-gallery-back'), findsNothing);
    expect(find.text('分组'), findsOneWidget);
    expect(find.text('模型'), findsOneWidget);
    expect(find.text('多选'), findsNothing);
    expect(key('desktop-library-dialog'), findsNothing);
    await screenshot(tester, 'gallery');
    final selectedBefore = c.read(galleryProvider).selectedId;
    await tester.tap(key('desktop-image-${result!.id}'));
    // The viewer now waits for native decoding before committing the frame.
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 30));
      if (key('desktop-viewer-image').evaluate().isNotEmpty) break;
    }
    await tester.pumpAndSettle();
    expect(key('desktop-image-viewer'), findsOneWidget);
    expect(c.read(shellIndexProvider), kTabGallery);
    expect(c.read(galleryProvider).selectedId, selectedBefore);
    expect(find.text('作品信息'), findsOneWidget);
    expect(find.text('重绘'), findsOneWidget);
    expect(find.text('图生图放大'), findsOneWidget);
    expect(find.text('超分辨率'), findsOneWidget);
    expect(find.text('保存'), findsOneWidget);
    expect(key('desktop-image-import'), findsOneWidget);
    expect(find.text('重新生成'), findsNothing);
    await screenshot(tester, 'image-details');
    tester.view.physicalSize = const Size(880, 640);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(key('desktop-image-close'));
    await tester.pumpAndSettle();
    // 背景工作台仍有重绘会话时，图库详情也能独立打开和关闭。
    c
        .read(inpaintSessionProvider.notifier)
        .open(imageBytes: bytes!, sourceId: result.id);
    await tester.pump();
    // 原生图片解码和异步存档读取需要真实事件循环，不能只推进假时钟。
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 30));
    }
    await tester.pumpAndSettle();
    await tester.tap(key('desktop-image-${result.id}'));
    await tester.pumpAndSettle();
    await tester.tap(key('desktop-image-close'));
    await tester.pumpAndSettle();
    expect(key('desktop-image-viewer'), findsNothing);
    c.read(inpaintSessionProvider.notifier).close();
    await tester.pumpAndSettle();

    expect(key('desktop-gallery-grid'), findsOneWidget);
    await tester.tap(key('desktop-nav-1'));
    await tester.pumpAndSettle();
    expect(key('desktop-gallery-libraries'), findsOneWidget);
    expect(key('desktop-library-card-$a'), findsOneWidget);
    expect(key('desktop-library-card-$b'), findsOneWidget);
    expect(find.text('分组'), findsNothing);
    expect(
      find.descendant(
        of: key('desktop-gallery-libraries'),
        matching: find.text('切换图库'),
      ),
      findsNothing,
    );
    await tester.enterText(key('desktop-gallery-search'), '猫猫');
    await tester.pumpAndSettle();
    expect(key('desktop-library-card-$a'), findsOneWidget);
    expect(key('desktop-library-card-$b'), findsNothing);
    await tester.enterText(key('desktop-gallery-search'), '');
    await tester.pumpAndSettle();
    await screenshot(tester, 'libraries');
    await tester.tap(key('desktop-library-card-$b'));
    await tester.pumpAndSettle();
    expect(c.read(gallerySaveTargetProvider).albumId, b);
    expect(c.read(galleryBrowseAlbumProvider), b);
    expect(c.read(shellIndexProvider), kTabGallery);
    expect(key('desktop-gallery-grid'), findsOneWidget);
    await tester.tap(key('desktop-nav-0'));
    await tester.pumpAndSettle();
    expect(c.read(shellIndexProvider), kTabCreate);
    expect(key('desktop-library-dialog'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await drainWrites(tester);
  });

  testWidgets(
    'V5 Full effort toggle simplifies settings and restores High drafts',
    (tester) async {
      final notifier = c.read(generateProvider.notifier);
      notifier.applyParams(
        const GenParams(
          model: 'NAI 5.0 Full',
          steps: 35,
          sampler: 'Euler',
          cfgRescale: .6,
        ),
      );
      notifier.setPrompts(positive: 'blue sky', negative: 'saved negative');
      await mount(tester, const Size(1280, 900));
      await tester.tap(key('desktop-prompt-negative-tab'));
      await tester.pumpAndSettle();
      expect(key('nai-effort-medium'), findsNothing);
      await tester.tap(key('desktop-model-dropdown'));
      await tester.pumpAndSettle();
      expect(find.text('NAI 5.0 Full Medium'), findsOneWidget);
      await screenshot(tester, 'nai5-model-list');
      await tester.tap(key('nai-effort-medium'));
      await tester.pumpAndSettle();
      expect(find.text('NAI 5.0 Full Medium'), findsOneWidget);
      expect(c.read(generateProvider).params.model, 'NAI 5.0 Full');
      expect(c.read(generateProvider).params.activeSteps, 14);
      expect(key('desktop-steps'), findsNothing);
      expect(key('desktop-rescale'), findsNothing);
      expect(find.text('采样器'), findsNothing);
      expect(key('desktop-guidance'), findsOneWidget);
      expect(key('desktop-seed'), findsOneWidget);
      expect(key('desktop-prompt-negative-tab'), findsNothing);
      expect(c.read(generateProvider).negativePrompt, 'saved negative');
      await screenshot(tester, 'nai5-medium');
      await tester.tap(key('desktop-model-dropdown'));
      await tester.pumpAndSettle();
      await tester.tap(key('nai-effort-high'));
      await tester.pumpAndSettle();
      expect(c.read(generateProvider).params.activeSteps, 35);
      expect(c.read(generateProvider).params.sampler, 'Euler');
      expect(c.read(generateProvider).params.cfgRescale, .6);
      expect(key('desktop-steps'), findsOneWidget);
      expect(key('desktop-rescale'), findsOneWidget);
      await tester.tap(key('desktop-prompt-negative-tab'));
      await tester.pumpAndSettle();
      expect(find.text('saved negative'), findsOneWidget);
      notifier.setModel('NAI 5.0 Curated');
      await tester.pumpAndSettle();
      expect(key('nai-effort-medium'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await drainWrites(tester);
    },
  );

  testWidgets('桌面提示词直接编辑真实生成状态，切页保留', (tester) async {
    await mount(tester, const Size(1280, 800));
    await tester.enterText(
      find.descendant(
        of: key('desktop-prompt-text'),
        matching: find.byType(TextField),
      ),
      '1girl, cat ears, cherry blossoms',
    );
    expect(c.read(generateProvider).prompt, '1girl, cat ears, cherry blossoms');
    await tester.tap(key('desktop-nav-1'));
    await tester.pumpAndSettle();
    await tester.tap(key('desktop-nav-0'));
    await tester.pumpAndSettle();
    expect(find.text('1girl, cat ears, cherry blossoms'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await drainWrites(tester);
  });
  for (final topLevel in [true, false]) {
    testWidgets(
      'gallery metadata link opens the active export template (top navigation $topLevel)',
      (tester) async {
        c
            .read(themeSettingsProvider.notifier)
            .patch((s) => s.copyWith(showTools: topLevel));
        await pumpUntilComplete(
          tester,
          c
              .read(saveSettingsProvider.notifier)
              .patch((s) => s.copyWith(meta: SaveMeta.custom)),
        );
        await mount(tester, const Size(1440, 900));
        Future<void> tap(Finder finder) async {
          await tester.ensureVisible(finder);
          await tester.pumpAndSettle();
          await tester.tap(finder);
          await tester.pumpAndSettle();
        }

        final profile = key('desktop-nav-$kTabProfile');
        final link = find.byType(MetadataToolLink);
        await tap(profile);
        await tap(key('profile-section-generation'));
        await tap(link);
        final prompt = key('metadata-field-prompt');
        expect(prompt, findsOneWidget);
        expect(key('metadata-template-selector'), findsOneWidget);
        await tester.enterText(prompt, 'toolbox draft');
        await tap(find.text('批量处理'));
        await tap(find.text('权重转换'));
        // A previously opened tool detail route may still cover the retained tabs.
        final nav = Navigator.of(tester.element(key('weight-convert-input')));
        unawaited(
          nav.push<void>(
            MaterialPageRoute(
              builder: (_) => const Scaffold(body: Text('tool detail')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tap(profile);
        await tap(key('profile-section-generation'));
        await tap(link);
        expect(find.text('tool detail'), findsNothing);
        expect(key('metadata-template-selector'), findsOneWidget);
        expect(
          tester.widget<TextField>(prompt).controller!.text,
          'toolbox draft',
        );
        expect(c.read(shellIndexProvider), topLevel ? kTabTools : kTabProfile);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
        await drainWrites(tester);
      },
    );
  }

  testWidgets(
    '工具箱默认在我的前面，入口互斥切换保留草稿、结果和工具页签',
    (tester) async {
      await mount(tester, const Size(1440, 900));
      final toolsNav = key('desktop-nav-$kTabTools');
      final profileNav = key('desktop-nav-$kTabProfile');
      expect(toolsNav, findsOneWidget);
      expect(
        tester.getRect(toolsNav).right,
        lessThan(tester.getRect(profileNav).left),
      );
      await tester.tap(profileNav);
      await tester.pumpAndSettle();
      expect(key('profile-section-tools'), findsNothing);
      await tester.tap(toolsNav);
      await tester.pumpAndSettle();
      final pane = tester.state(find.byType(DesktopToolsPage));
      final draft = key('weight-convert-input');
      await tester.enterText(draft, '(cat ears:1.2), solo, <lora:test:1>');
      final modifier = defaultTargetPlatform == TargetPlatform.macOS
          ? LogicalKeyboardKey.metaLeft
          : LogicalKeyboardKey.controlLeft;
      await tester.sendKeyDownEvent(modifier);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(modifier);
      await tester.pumpAndSettle();
      final converted = tester
          .widget<SelectableText>(key('weight-convert-output'))
          .textSpan!
          .toPlainText();
      expect(converted, contains('cat ears'));
      expect(converted, isNot(contains('lora:')));
      await screenshot(
        tester,
        'windows49-toolbox-${defaultTargetPlatform.name}',
      );
      await tester.tap(find.text('图片元数据'));
      await tester.pumpAndSettle();
      final metadataPrompt = key('metadata-field-prompt');
      await tester.enterText(metadataPrompt, '1girl, forest');

      Future<void> toggleInSettings() async {
        await tester.tap(profileNav);
        await tester.pumpAndSettle();
        await tester.ensureVisible(key('profile-section-appearance'));
        await tester.tap(key('profile-section-appearance'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('显示工具箱'));
        await tester.pumpAndSettle();
        // Lazy settings cards can change the scroll extent after first layout.
        await tester.ensureVisible(find.text('显示工具箱'));
        await tester.pumpAndSettle();
        await screenshot(
          tester,
          'windows49-appearance-${defaultTargetPlatform.name}',
        );
        await tester.tap(find.text('显示工具箱'));
        await tester.pumpAndSettle();
        stores.flushNow();
        var saved = false;
        unawaited(stores.prefs.idle.then((_) => saved = true));
        await pumpUntil(
          tester,
          () => saved,
          reason: 'Toolbox navigation preference must finish saving',
        );
      }

      await toggleInSettings();
      expect(toolsNav, findsNothing);
      expect(key('profile-section-tools'), findsOneWidget);
      expect(loadThemeSettings(stores.prefs).showTools, isFalse);
      await tester.ensureVisible(key('profile-section-tools'));
      await tester.tap(key('profile-section-tools'));
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(DesktopToolsPage)), same(pane));
      expect(
        tester.widget<TextField>(metadataPrompt).controller!.text,
        '1girl, forest',
      );
      await tester.tap(find.text('权重转换'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(draft).controller!.text,
        contains('cat ears'),
      );
      expect(
        tester
            .widget<SelectableText>(key('weight-convert-output'))
            .textSpan!
            .toPlainText(),
        converted,
      );
      await toggleInSettings();
      expect(toolsNav, findsOneWidget);
      expect(key('profile-section-tools'), findsNothing);
      expect(loadThemeSettings(stores.prefs).showTools, isTrue);
      await tester.tap(toolsNav);
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(DesktopToolsPage)), same(pane));
      expect(
        tester.widget<TextField>(draft).controller!.text,
        contains('cat ears'),
      );
      expect(find.byType(ToolsPage), findsOneWidget);

      // A restored preference can move the currently open toolbox back to settings.
      c
          .read(themeSettingsProvider.notifier)
          .patch((s) => s.copyWith(showTools: false));
      await tester.pumpAndSettle();
      expect(c.read(shellIndexProvider), kTabProfile);
      expect(
        tester.widget<TextField>(draft).controller!.text,
        contains('cat ears'),
      );
      expect(tester.state(find.byType(DesktopToolsPage)), same(pane));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await drainWrites(tester);
    },
    variant: TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.macOS,
    }),
  );

  for (final scale in [1.0, 1.4]) {
    testWidgets(
      '创作侧栏灵感筛选完整显示并可操作：字号=$scale',
      (tester) async {
        const paths = MethodChannel('plugins.flutter.io/path_provider');
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          paths,
          (_) async => stores.desktopOutput.root.parent.path,
        );
        addTearDown(() {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            paths,
            null,
          );
        });
        await tester.runAsync(() async {
          await c.read(tagLibraryProvider.future);
          await c
              .read(tagLibraryProvider.notifier)
              .upsert(
                const TagEntry(
                  id: 'sidebar-character',
                  category: TagCategory.character,
                  name: '旅行者',
                  createdBy: '123456',
                ),
              );
        });
        c
            .read(themeSettingsProvider.notifier)
            .patch((s) => s.copyWith(textScale: scale));
        await mount(tester, const Size(1440, 900));
        await tester.tap(key('desktop-inspiration-tab'));
        await tester.pumpAndSettle();
        final search = key('tag-search-character');
        final filter = find.descendant(
          of: search,
          matching: find.byTooltip('筛选'),
        );
        final anchor = tester.getRect(filter);
        await tester.tap(filter);
        await tester.pumpAndSettle();
        final panel = tester.getRect(key('desktop-popover'));
        expect(panel.top, closeTo(anchor.bottom + 8, 1));
        expect(panel.bottom, lessThanOrEqualTo(888));
        expect(panel.height, greaterThan(180));
        expect(find.text('123456').hitTestable(), findsOneWidget);
        final input = find.descendant(
          of: key('desktop-popover'),
          matching: find.byType(TextField),
        );
        expect(input.hitTestable(), findsOneWidget);
        await tester.enterText(input, '123');
        await tester.pumpAndSettle();
        await tester.tap(find.text('123456'));
        await tester.pumpAndSettle();
        expect(key('desktop-popover'), findsNothing);
        expect(
          find.descendant(of: search, matching: find.text('123456')),
          findsOneWidget,
        );
        // The active filter pill must also anchor the panel to itself.
        await tester.tap(
          find.descendant(of: search, matching: find.text('123456')),
        );
        await tester.pumpAndSettle();
        expect(find.text('重置').hitTestable(), findsOneWidget);
        await tester.tap(find.text('重置'));
        await tester.pumpAndSettle();
        expect(filter, findsOneWidget);
        await tester.tap(filter);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(key('desktop-popover'), findsNothing);
        await tester.tap(find.text('画风').hitTestable());
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('筛选').hitTestable());
        await tester.pumpAndSettle();
        await tester.tap(find.text('适用模型').hitTestable());
        await tester.pumpAndSettle();
        expect(find.text('NAI 4 / 4.5').hitTestable(), findsOneWidget);
        await tester.tap(find.text('NAI 4 / 4.5'));
        await tester.pumpAndSettle();
        expect(key('desktop-popover'), findsNothing);
        expect(find.text('NAI 4 / 4.5').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await drainWrites(tester);
      },
      variant: TargetPlatformVariant({
        TargetPlatform.windows,
        TargetPlatform.macOS,
      }),
    );
  }
  testWidgets(
    'multi-canvas workspace retains Medium controls at compact and large text sizes',
    (tester) async {
      final gen = c.read(generateProvider.notifier);
      final canvases = c.read(canvasWorkspaceProvider.notifier);
      gen.setModel('NAI 5.0 Full');
      gen.setNaiEffort(NaiEffort.medium);
      gen.setPrompts(positive: 'blue sky, soft light', negative: 'rain');
      for (var i = 1; i <= 7; i++) {
        final id = canvases.create(duplicate: true);
        canvases.rename(id, '合成场景 $i');
      }
      await mount(tester, const Size(1440, 900));
      expect(find.text('NAI 5.0 Full Medium'), findsOneWidget);
      expect(key('desktop-canvas-tabs'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await screenshot(tester, 'windows50-canvas-wide');
      c
          .read(themeSettingsProvider.notifier)
          .patch((s) => s.copyWith(textScale: 1.4));
      tester.view.physicalSize = const Size(900, 760);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(c.read(generateProvider).params.isNaiMedium, isTrue);
      await screenshot(tester, 'windows50-canvas-compact');
      await drainWrites(tester);
    },
  );
}
