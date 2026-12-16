import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plana_app/core/store/app_stores.dart';
import 'package:plana_app/core/store/ui_prefs.dart';
import 'package:plana_app/features/generate/canvas_state.dart';
import 'package:plana_app/features/generate/gen_jobs.dart';
import 'package:plana_app/features/generate/generation_controller.dart';
import 'package:plana_app/features/workshop/workshop_drawing.dart';
import 'package:plana_app/features/workshop/idea_studio_screen.dart';
import 'package:plana_app/features/workshop/idea_draw_monitor.dart';
import 'package:plana_app/features/workshop/idea_workspace.dart';
import 'package:plana_app/features/workshop/tarot_card.dart';
import 'manual_draw_view_test.dart' show ManualWorkspace;

class TestWorkspace extends IdeaWorkspace {
  bool needsLibrary = false;
  final posts = <String>[];
  IdeaRow? last;
  String phase = 'ready';
  String? message;
  List<IdeaRow>? runEvents;
  bool failStyles = false;
  bool failPreview = false;
  final deck = <IdeaRow>[
    for (final (i, name) in ['雾里露出半截袖口', '我在车边等你', '转过来才是我的生日'].indexed)
      {
        'id': 'star-$i',
        'title': name,
        'concept': '隐藏的旧简介',
        'brief': '在雾中以远景描绘树影',
        'cast': ['样例甲'],
        'styleName': '水彩',
        'rule': '光影插画',
        'scope': '常用精选',
        'materials': [
          {'label': '月光'},
        ],
        'locks': ['月光'],
        'supplements': ['流云'],
        'reason': '保留光源',
      },
  ];
  @override
  Future<void> connect() async {}
  @override
  Future<dynamic> request(
    String path, {
    IdeaRow? body,
    Map<String, String>? query,
  }) async {
    if (body != null) {
      posts.add(path);
      last = body;
    }
    if (path == 'constellation/styles' && failStyles) throw StateError('离线');
    if (path.startsWith('constellation/image/')) {
      // A one-pixel PNG stands in for a completed drawing.
      return 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk'
          '+A8AAQUBAScY42YAAAAASUVORK5CYII=';
    }
    if (path == 'constellation/styles') {
      return [
        {'id': 'ink', 'name': '墨线'},
      ];
    }
    if (path == 'constellation/preview-writer') {
      if (failPreview) throw StateError('写词预设读取失败');
      return {
        'reuse': body!['id'] == 'star-0',
        'input': {
          'brief': body['brief'],
          if (body['id'] == 'star-1')
            'characters': [
              {'displayName': '样例甲', 'prompt': 'silver hair,\nblue eyes'},
              {'displayName': '样例乙', 'prompt': 'green ribbon'},
            ],
        },
      };
    }
    if (path == 'constellation/set-ratio') {
      deck.firstWhere((c) => c['id'] == body!['id'])['ratio'] = body!['ratio'];
    }
    if (path == 'constellation/set-style') {
      deck.firstWhere((c) => c['id'] == body!['id']).addAll({
        'style': body!['style'] as String,
        'styleName': body['styleName'] as String,
      });
    }
    if (path == 'constellation/explore' || path == 'constellation/switch') {
      final i = deck.indexWhere((c) => c['id'] == body!['id']);
      final original = deck[i];
      deck[i] = {
        ...original,
        'id': original['previousId'] ?? 'explored',
        'previousId': original['id'],
        'brief': path == 'constellation/explore' ? '新构思' : original['oldBrief'],
        'oldBrief': body!['brief'],
      };
    }
    if (path == 'ideas/builtin') needsLibrary = false;
    if (path == 'ideas/catalog' || path == 'ideas/builtin') {
      if (needsLibrary) return null;
      return {
        'rulePresets': <IdeaRow>[],
        'categories': <IdeaRow>[],
        'favorites': <IdeaRow>[],
        'revision': 1,
      };
    }
    if (path == 'ideas/search') return {'rows': <IdeaRow>[], 'total': 0};
    if (path == 'manual/state') return ManualWorkspace().state;
    if (path == 'constellation/stop-plan') phase = 'ready';
    return {
      'phase': phase,
      'message': ?message,
      'cards': deck,
      'runEvents': ?runEvents,
    };
  }
}

class _Queue extends GenerationNotifier {
  void publish(List<GenJob> jobs) => state = GenPool(jobs: jobs);
}

void main() {
  testWidgets(
    'fresh install can open the bundled library without importing private data',
    (t) async {
      final api = TestWorkspace()..needsLibrary = true;
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            appStoresProvider.overrideWithValue(AppStores.ephemeral()),
          ],
          child: MaterialApp(home: IdeaStudioScreen(workspace: api)),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('导入已有 Idea 库'), findsOneWidget);
      await t.tap(find.text('使用内置素材库'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('manual-rule-picker')), findsOneWidget);
      expect(api.importFrom, isNull);
      expect(api.posts, isEmpty);
    },
  );

  Future<void> openStars(
    WidgetTester tester,
    TestWorkspace api, {
    _Queue? queue,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appStoresProvider.overrideWithValue(AppStores.ephemeral()),
          if (queue != null) generationProvider.overrideWith(() => queue),
        ],
        child: MaterialApp(home: IdeaStudioScreen(workspace: api)),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('星座牌'));
  }

  testWidgets(
    'writer preview shows the draft and OC originals and copies only the user message',
    (tester) async {
      final api = TestWorkspace();
      await openStars(tester, api);
      await tester.pumpAndSettle();
      final open = find.byKey(const ValueKey('star-writer-preview'));
      expect(open, findsNothing);
      await tester.tap(find.byType(TarotCard).at(1));
      await tester.pumpAndSettle();
      final editor = find.byKey(const ValueKey('brief-star-1'));
      await tester.enterText(editor, '  ');
      await tester.pump();
      expect(tester.widget<TextButton>(open).enabled, isFalse);
      const draft = '雾里\n“你好”';
      await tester.enterText(editor, '  $draft  ');
      await tester.pumpAndSettle();
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(api.last, {'id': 'star-1', 'brief': draft});
      expect(find.text(draft), findsOneWidget);
      expect(find.text('OC 原词 · 样例甲'), findsOneWidget);
      expect(find.text('silver hair,\nblue eyes'), findsOneWidget);
      expect(find.text('OC 原词 · 样例乙'), findsOneWidget);
      expect(find.text('green ribbon'), findsOneWidget);
      expect(find.text('系统提示词'), findsNothing);
      expect(find.textContaining('不会再次发送'), findsNothing);
      final user = jsonEncode({
        'brief': draft,
        'characters': [
          {'displayName': '样例甲', 'prompt': 'silver hair,\nblue eyes'},
          {'displayName': '样例乙', 'prompt': 'green ribbon'},
        ],
      });
      await tester.tap(find.text('查看原文'));
      await tester.pumpAndSettle();
      expect(find.text(user), findsOneWidget);
      String? copied;
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = call.arguments['text'];
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await tester.tap(find.text('复制原文'));
      await tester.pumpAndSettle();
      expect(copied, user);
      await tester.tap(find.text('分段查看'));
      await tester.pumpAndSettle();
      expect(find.text('green ribbon'), findsOneWidget);
      await tester.tap(find.text('关闭'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(editor).controller!.text, '  $draft  ');
      expect(api.posts, ['constellation/preview-writer']);
      await tester.tap(find.byKey(const ValueKey('mini-star-0')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(api.last!['id'], 'star-0');
      expect(find.textContaining('不会再次发送'), findsOneWidget);
      expect(find.textContaining('OC 原词'), findsNothing);
      await tester.tap(find.text('查看原文'));
      await tester.pumpAndSettle();
      expect(
        find.text(jsonEncode({'brief': api.deck.first['brief']})),
        findsOneWidget,
      );
      await tester.tap(find.text('关闭'));
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('an immediate preview error is contained in the dialog', (
    tester,
  ) async {
    final api = TestWorkspace()..failPreview = true;
    await openStars(tester, api);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TarotCard).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('star-writer-preview')));
    await tester.pumpAndSettle();
    expect(find.text('写词预设读取失败'), findsOneWidget);
    expect(find.text('复制原文'), findsNothing);
    await tester.tap(find.text('关闭'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'only a revealed card can be explored, switched back or cancelled',
    (tester) async {
      tester.view.physicalSize = const Size(900, 690);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = TestWorkspace();
      final longLabel = '画框边缘的白百合随风轻轻摇动' * 5;
      api.deck[1]['materials'] = [
        {'id': 'moon', 'label': longLabel},
      ];
      await openStars(tester, api);
      await tester.pumpAndSettle();
      expect(find.text('再构思'), findsNothing);
      await tester.tap(find.byType(TarotCard).at(1));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '刚改过的委托');
      await tester.tap(find.text('再构思'));
      await tester.pumpAndSettle();
      for (final title in [
        '保留构思，换个画法',
        '保留画面感觉',
        '保留指定素材',
        '再大胆一点',
        '保留角色重抽',
      ]) {
        expect(find.text(title), findsOneWidget);
      }
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(api.posts, isEmpty);
      await tester.tap(find.text('再构思'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('保留指定素材'));
      await tester.pumpAndSettle();
      final start = find.widgetWithText(FilledButton, '重新构思这张牌');
      expect(tester.widget<FilledButton>(start).enabled, isFalse);
      final item = find.byType(CheckboxListTile);
      expect(
        tester
            .getSize(find.descendant(of: item, matching: find.text(longLabel)))
            .height,
        greaterThan(30),
      );
      await tester.tap(item);
      await tester.pumpAndSettle();
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect(api.posts, ['constellation/explore']);
      expect(api.last, {
        'id': 'star-1',
        'mode': 'keep',
        'keep': ['moon'],
        'brief': '刚改过的委托',
      });
      expect(find.text('新构思'), findsOneWidget);
      await tester.ensureVisible(find.text('切换版本'));
      await tester.tap(find.text('切换版本'));
      await tester.pumpAndSettle();
      expect(api.posts.last, 'constellation/switch');
      expect(api.last?['id'], 'explored');
      expect(find.text('刚改过的委托'), findsOneWidget);
      expect(api.deck, hasLength(3));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('bold uses the edited commission without the old pins', (
    t,
  ) async {
    t.view.physicalSize = const Size(1120, 940);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final api = TestWorkspace();
    api.deck.first['materials'] = [
      {'id': 'moon', 'label': '月光'},
    ];
    await openStars(t, api);
    await t.pumpAndSettle();
    await t.tap(find.byType(TarotCard).first);
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('brief-star-0')), '我的新构思');
    await t.tap(find.text('再构思'));
    await t.pumpAndSettle();
    expect(find.text('保留主题或情感，重新设计动作、场景或画面关系。'), findsOneWidget);
    await t.tap(find.text('保留指定素材'));
    await t.pumpAndSettle();
    await t.tap(find.byType(CheckboxListTile).first);
    await t.pumpAndSettle();
    await t.tap(find.text('再大胆一点'));
    await t.pumpAndSettle();
    await t.tap(find.text('重新构思这张牌'));
    await t.pumpAndSettle();
    expect(api.last, {'mode': 'bold', 'id': 'star-0', 'brief': '我的新构思'});
    expect(api.posts, ['constellation/explore']);
  });

  testWidgets(
    'only a random OC card offers a new cast; cancellation preserves its draft',
    (t) async {
      t.view.physicalSize = const Size(1120, 940);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final api = TestWorkspace();
      api.deck.first['origin'] = {'randomGirls': false};
      await openStars(t, api);
      await t.pumpAndSettle();
      await t.tap(find.byType(TarotCard).first);
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const ValueKey('brief-star-0')), '保留我的主题');
      await t.tap(find.text('再构思'));
      await t.pumpAndSettle();
      expect(find.text('换人重抽'), findsOneWidget);
      await t.tap(find.text('取消'));
      await t.pumpAndSettle();
      expect(api.posts, isEmpty);
      expect(find.text('保留我的主题'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('reroll-star-0')));
      await t.pumpAndSettle();
      await t.tap(find.text('重新构思这张牌'));
      await t.pumpAndSettle();
      expect(api.last, {'mode': 'recast', 'id': 'star-0', 'brief': '保留我的主题'});
      expect(find.byKey(const ValueKey('brief-explored')), findsOneWidget);
      expect(api.deck[1]['id'], 'star-1');
    },
  );

  testWidgets(
    'switching subpages preserves the material search and unsaved brief',
    (t) async {
      t.view.physicalSize = const Size(1200, 890);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final api = TestWorkspace();
      await openStars(t, api);
      await t.pumpAndSettle();
      await t.tap(find.byType(TarotCard).first);
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const ValueKey('brief-star-0')), '未提交的草稿');
      await t.tap(find.text('素材库'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).first, '透视');
      await t.pump(const Duration(milliseconds: 300));
      await t.pumpAndSettle();
      await t.tap(find.text('手动抽取'));
      await t.pumpAndSettle();
      await t.tap(find.text('星座牌'));
      await t.pumpAndSettle();
      expect(find.text('未提交的草稿'), findsOneWidget);
      await t.tap(find.text('素材库'));
      await t.pumpAndSettle();
      expect(find.text('透视'), findsOneWidget);
      expect(api.posts, isEmpty);
    },
  );

  for (final width in [680.0, 1440.0]) {
    testWidgets('live frames follow only the active job and its card at $width', (
      t,
    ) async {
      t.view.physicalSize = Size(width, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final queue = _Queue();
      await openStars(t, TestWorkspace(), queue: queue);
      await t.pumpAndSettle();
      await t.tap(find.byType(TarotCard).first);
      await t.pumpAndSettle();
      final container = ProviderScope.containerOf(
        t.element(find.byType(IdeaStudioScreen)),
        listen: false,
      );
      final run = container.read(workshopRunProvider.notifier);
      container.read(generationProvider);
      final frames = find.byKey(const ValueKey('star-live-preview'));
      final image = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
      );
      GenJob job(String id, int step) => GenJob(
        id: id,
        kind: GenJobKind.normal,
        stage: GenJobStage.running,
        width: 832,
        height: 1216,
        seq: 1,
        preview: image,
        step: step,
        total: 28,
      );
      run.start('star-0', 'stars');
      queue.publish([job('other', 13)]);
      await t.pump();
      expect(frames, findsNothing);
      queue.publish([job('other', 13), job('stars', 2)]);
      await t.pump();
      await t.pump();
      expect(find.text('绘制中 · 2 / 28 步'), findsOneWidget);
      expect(
        find.descendant(of: frames, matching: find.byType(Image)),
        findsOneWidget,
      );
      queue.publish([job('stars', 16)]);
      await t.pump();
      expect(find.text('绘制中 · 16 / 28 步'), findsOneWidget);
      run.start('star-1', 'stars');
      await t.pump();
      expect(frames, findsNothing);
      run.finish('stars');
      // Flush the canvas workspace's 800 ms deferred save in the fake clock.
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('empty deck uses three distinct illustrated covers', (t) async {
    final api = TestWorkspace()..deck.clear();
    await openStars(t, api);
    await t.pumpAndSettle();
    final covers = t.widgetList<StarCoverArt>(find.byType(StarCoverArt));
    expect(covers.map((art) => art.cover).toSet(), hasLength(3));
    for (final art in covers) {
      expect(find.image(AssetImage(art.cover.asset)), findsOneWidget);
    }
    expect(api.posts, isEmpty);
  });

  testWidgets(
    'illustrations, material flip and detail rail follow the saved cards',
    (t) async {
      t.view.physicalSize = const Size(1240, 820);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final api = TestWorkspace();
      const covers = [StarCover.fish, StarCover.dinosaur, StarCover.scales];
      for (final (i, card) in api.deck.indexed) {
        card['coverId'] = covers[i].number;
      }
      await openStars(t, api);
      await t.pumpAndSettle();
      final art = find.image(AssetImage(covers.first.asset));
      final title = find.text(api.deck.first['title']);
      expect(t.widget<Image>(art).fit, BoxFit.contain);
      expect(t.getRect(art).bottom, lessThan(t.getRect(title).top));
      for (final cover in covers) {
        final image = find.image(AssetImage(cover.asset));
        expect(t.getSize(image).aspectRatio, closeTo(cover.aspect, .001));
      }
      await t.tap(find.text('看素材').first);
      await t.pumpAndSettle();
      expect(art, findsNothing);
      expect(find.text('采用素材'), findsOneWidget);
      expect(find.text('月光'), findsOneWidget);
      expect(find.text('流云'), findsOneWidget);
      await t.tap(find.text('看封面'));
      await t.pumpAndSettle();
      expect(art, findsOneWidget);
      await t.tap(art);
      await t.pumpAndSettle();
      for (final (i, cover) in covers.indexed) {
        final mini = find.byKey(ValueKey('mini-star-$i'));
        expect(
          find.descendant(
            of: mini,
            matching: find.image(AssetImage(cover.asset)),
          ),
          findsOneWidget,
        );
      }
      await t.tap(find.text('总览三张牌'));
      await t.pumpAndSettle();
      expect(
        t.widgetList<TarotCard>(find.byType(TarotCard)).map((c) => c.cover),
        covers,
      );
      api.deck.last['image'] = 'star-2';
      await t.tap(art);
      await t.pumpAndSettle();
      final preview = find.descendant(
        of: find.byKey(const ValueKey('mini-star-2')),
        matching: find.byType(Image),
      );
      expect(t.widget<Image>(preview).image, isA<ResizeImage>());
      expect(find.image(AssetImage(covers.last.asset)), findsNothing);
      expect(find.text('已出图'), findsOneWidget);
      await t.tap(find.text('总览三张牌'));
      await t.pumpAndSettle();
      expect(find.image(AssetImage(covers.last.asset)), findsOneWidget);
      expect(api.posts, isEmpty);
      await t.pump(const Duration(seconds: 1));
    },
  );

  for (final longBrief in [false, true]) {
    testWidgets(
      'a short window reveals the selected brief without sending it (long: $longBrief)',
      (tester) async {
        tester.view.physicalSize = const Size(880, 550);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final api = TestWorkspace();
        if (longBrief) api.deck.first['brief'] = '在雾中以远景描绘树影\n' * 20;
        await openStars(tester, api);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(TarotCard).first);
        await tester.pumpAndSettle();
        // Flush the canvas store's debounced write after reading the live resolution.
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('画风 · 水彩').hitTestable(), findsOneWidget);
        expect(find.byType(TextField).hitTestable(), findsOneWidget);
        if (!longBrief) {
          expect(find.text('保存修改').hitTestable(), findsOneWidget);
          expect(find.text('画这张').hitTestable(), findsOneWidget);
        }
        expect(api.posts, isEmpty);
      },
    );
  }

  testWidgets(
    'changing one revealed card style preserves the draft and other cards',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = TestWorkspace();
      await openStars(tester, api);
      await tester.pumpAndSettle();
      api.failStyles = true;
      await tester.tap(find.byType(TarotCard).first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '留着这段未保存修改');
      await tester.pumpAndSettle();
      expect(find.textContaining('画风读取失败'), findsOneWidget);
      expect(api.posts, isEmpty);
      api.failStyles = false;
      await tester.tap(find.text('重试'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('画风 · 水彩'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();
      expect(api.posts, isEmpty);
      await tester.tap(find.text('画风 · 水彩'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('墨线'));
      await tester.pumpAndSettle();
      expect(find.text('画风 · 墨线'), findsOneWidget);
      expect(find.text('留着这段未保存修改'), findsOneWidget);
      expect(api.deck[1]['styleName'], '水彩');
      expect(api.posts, ['constellation/set-style']);
      await tester.tap(find.byKey(const ValueKey('star-ratio')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('star-ratio-option-square')));
      await tester.pumpAndSettle();
      expect(api.deck.first['ratio'], 'square');
      expect(api.deck[1]['ratio'], isNull);
      await tester.tap(find.byKey(const ValueKey('mini-star-1')));
      await tester.pumpAndSettle();
      expect(find.text('留着这段未保存修改'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('mini-star-0')));
      await tester.pumpAndSettle();
      expect(find.text('留着这段未保存修改'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('star-fill')));
      await tester.pumpAndSettle();
      expect(api.posts.last, 'constellation/write');
      expect(api.last!['brief'], '留着这段未保存修改');
      expect(api.last!['newCanvas'], isTrue);
      await tester.tap(find.byKey(const ValueKey('reroll-star-2')));
      await tester.pumpAndSettle();
      expect(find.text('换人重抽'), findsNothing);
      expect(api.posts.last, 'constellation/write');
      await tester.tap(find.text('重新构思这张牌'));
      await tester.pumpAndSettle();
      expect(api.posts.last, 'constellation/explore');
      expect(api.last!['mode'], 'fresh');
      expect(api.last!['id'], 'star-2');
    },
  );
  testWidgets('stop during a pending deal keeps the last completed cards', (
    tester,
  ) async {
    final api = TestWorkspace()..phase = 'planning';
    await openStars(tester, api);
    await tester.pump();
    expect(find.text('停止抽牌'), findsOneWidget);
    await tester.tap(find.text('停止抽牌'));
    await tester.pumpAndSettle();
    expect(api.posts, ['constellation/stop-plan']);
    expect(find.byType(TarotCard), findsNWidgets(3));
    expect(find.text('重新抽牌'), findsOneWidget);
  });
  testWidgets('model requests count separately from candidate groups', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: IdeaDrawMonitor(
            events: [
              {
                'kind': 'draw',
                'round': 1,
                'branch': 0,
                'rule': '动作',
                'scope': 'common',
                'count': 24,
                'unique': 24,
              },
              {'kind': 'model', 'branch': 0, 'stage': '比较首批候选'},
              {'kind': 'model', 'branch': 0, 'stage': '选定素材并写三张牌'},
            ],
          ),
        ),
      ),
    );
    expect(find.text('本批模型请求 2 次 · 未返回用量'), findsOneWidget);
    await tester.tap(find.text('抽牌记录'));
    await tester.pumpAndSettle();
    expect(find.textContaining('纳入 24 组'), findsOneWidget);
    expect(find.text('聊天模型 · 比较首批候选'), findsOneWidget);
  });
  testWidgets(
    'current batch remains accessible with a previous card open after an error',
    (tester) async {
      final api = TestWorkspace()
        ..phase = 'error'
        ..runEvents = [
          {
            'kind': 'model',
            'stage': '筛选',
            'usage': {'inputTokens': 1310, 'outputTokens': 50},
          },
          {
            'kind': 'model',
            'stage': '复核',
            'usage': {'inputTokens': 600, 'outputTokens': 40},
          },
          {
            'kind': 'decision',
            'branch': 0,
            'round': 1,
            'action': 'reject',
            'candidate': 0,
            'focus': '全部组合都在室外。',
          },
          {'kind': 'budget', 'message': '已到本次请求上限。'},
        ];
      await openStars(tester, api);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TarotCard).first);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, 640));
      await tester.pumpAndSettle();
      final monitor = find.text('抽牌记录');
      await tester.ensureVisible(monitor);
      await tester.pumpAndSettle();
      expect(find.text('本批模型请求 2 次 · 2,000 tokens'), findsOneWidget);
      await tester.tap(monitor);
      await tester.pumpAndSettle();
      expect(find.textContaining('候选 0'), findsNothing);
      expect(find.text('第 1 轮 · 淘汰'), findsOneWidget);
      expect(find.text('全部组合都在室外。'), findsOneWidget);
      expect(find.text('已到本次请求上限。'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'no candidates accepted is a normal result and previous cards stay usable',
    (tester) async {
      const message = '本轮没有入选，已保留上一轮的牌。';
      final api = TestWorkspace()
        ..phase = 'empty'
        ..message = message
        ..runEvents = [
          {
            'kind': 'decision',
            'branch': 0,
            'round': 1,
            'action': 'shortlist',
            'focus': '候选里都缺少夜景。',
          },
        ];
      await openStars(tester, api);
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(
        find.byWidgetPredicate((w) => w is SelectableText && w.data == message),
        findsNothing,
      );
      expect(find.text('重新抽牌'), findsOneWidget);
      await tester.tap(find.byType(TarotCard).first);
      await tester.pumpAndSettle();
      expect(find.text('画这张'), findsOneWidget);
      await tester.drag(find.byType(ListView).first, const Offset(0, 640));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('抽牌记录'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('抽牌记录'));
      await tester.pumpAndSettle();
      expect(find.text('第 1 轮 · 初选'), findsOneWidget);
      expect(find.text('候选里都缺少夜景。'), findsOneWidget);
    },
  );

  testWidgets(
    'estimates and missing usage never masquerade as a complete total',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: IdeaDrawMonitor(
                events: [
                  {
                    'kind': 'model',
                    'stage': '筛选',
                    'usage': {
                      'inputTokens': 1100,
                      'outputTokens': 100,
                      'estimated': true,
                    },
                  },
                  {
                    'kind': 'model',
                    'stage': '复核',
                    'usage': {'inputTokens': 210, 'outputTokens': 110},
                  },
                  {'kind': 'model', 'stage': '写牌'},
                  {
                    'kind': 'decision',
                    'branch': 1,
                    'round': 1,
                    'action': 'accept',
                    'candidate': 5,
                    'focus': '镜面倒影表现时间变化。',
                    'rejected': '窗框挡住另一人的脸。',
                  },
                  {
                    'kind': 'decision',
                    'branch': 2,
                    'round': 1,
                    'action': 'redraw',
                    'focus': '地点不符。',
                  },
                  {
                    'kind': 'decision',
                    'branch': 3,
                    'round': 1,
                    'action': 'fresh',
                    'focus': '与前一张太相似。',
                  },
                ],
              ),
            ),
          ),
        ),
      );
      expect(
        find.text('本批模型请求 3 次 · 约 1,520 tokens（已统计 2/3 次）'),
        findsOneWidget,
      );
      await tester.tap(find.text('抽牌记录'));
      await tester.pumpAndSettle();
      expect(find.textContaining('输入 1,100 · 输出 100（估算）'), findsOneWidget);
      expect(find.textContaining('方向 A · 候选 5 · 入选'), findsOneWidget);
      expect(find.text('未入选　窗框挡住另一人的脸。'), findsOneWidget);
      expect(find.textContaining('方向 B · 部分重抽'), findsOneWidget);
      expect(find.textContaining('方向 C · 整组重抽'), findsOneWidget);
      expect(find.textContaining('候选 null'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'old decks open as title-only cards; selection and saving never submit a draw',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = TestWorkspace();
      await openStars(tester, api);
      await tester.pumpAndSettle();
      expect(find.byType(TarotCard), findsNWidgets(3));
      expect(find.text('隐藏的旧简介'), findsNothing);
      expect(find.text('画这张'), findsNothing);
      expect(find.text('我在车边等'), findsNothing);
      await tester.tap(find.text('我在车边等你'));
      await tester.pumpAndSettle();
      expect(find.text('画这张'), findsOneWidget);
      expect(find.text('月光'), findsWidgets);
      expect(find.text('流云'), findsWidgets);
      expect(find.textContaining('旧牌保存的素材'), findsOneWidget);
      expect(find.textContaining('保留光源'), findsNothing);
      await tester.tap(find.text('总览三张牌'));
      await tester.pumpAndSettle();
      expect(find.text('画这张'), findsNothing);
      await tester.tap(find.text('我在车边等你'));
      await tester.pumpAndSettle();
      expect(api.posts, isEmpty);
      await tester.enterText(find.byType(TextField), '改为平视');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('保存修改'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('保存修改'));
      await tester.pumpAndSettle();
      expect(api.posts, ['constellation/edit']);
      expect(api.last, {'id': 'star-1', 'brief': '改为平视'});
      await tester.tap(find.text('素材库'));
      await tester.pumpAndSettle();
      expect(find.text('全部分类'), findsOneWidget);
      await tester.tap(find.text('星座牌'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('画这张'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('画这张'));
      await tester.pumpAndSettle();
      expect(api.posts, ['constellation/edit', 'constellation/draw']);
      expect(api.last?['brief'], '改为平视');
      final container = ProviderScope.containerOf(
        tester.element(find.byType(IdeaStudioScreen)),
        listen: false,
      );
      expect(
        api.last?['canvasId'],
        container.read(canvasWorkspaceProvider).activeId,
      );
      expect(api.last?['newCanvas'], true);
      expect(find.text('覆盖当前画布'), findsNothing);
      container
          .read(uiPrefsProvider.notifier)
          .patch((p) => p.copyWith(workshopNewCanvas: false));
      await tester.pumpAndSettle();
      await tester.tap(find.text('画这张'));
      await tester.pumpAndSettle();
      expect(api.last?['newCanvas'], false);
      expect(container.read(canvasWorkspaceProvider).canvases, hasLength(1));
    },
  );
  testWidgets(
    'draw rounds, lock sets and association queries come from engine receipts',
    (tester) async {
      tester.view.physicalSize = const Size(780, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = TestWorkspace();
      api.deck.first.addAll({
        'sourceBrief': api.deck.first['brief']!,
        'audit': {
          'initial': 3,
          'variant': 2,
          'branch': 1,
          'events': [
            {'kind': 'draw', 'round': 1, 'branch': 0, 'count': 6, 'locks': []},
            {
              'kind': 'draw',
              'round': 2,
              'branch': 1,
              'count': 1,
              'source': 1,
              'target': 2,
              'locks': [],
            },
            {
              'kind': 'related',
              'round': 3,
              'branch': 1,
              'count': 3,
              'target': 2,
            },
          ],
        },
      });
      await openStars(tester, api);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TarotCard).first);
      await tester.pumpAndSettle();
      expect(find.text('选择依据　保留光源'), findsOneWidget);
      final monitor = find.text('抽牌记录');
      await tester.ensureVisible(monitor);
      await tester.pumpAndSettle();
      await tester.tap(monitor);
      await tester.pumpAndSettle();
      expect(find.text('此牌实抽 2 轮 · 2 次抽取 · 联想 1 次'), findsOneWidget);
      expect(find.textContaining('未锁素材'), findsOneWidget);
      expect(find.textContaining('返回 3 项'), findsOneWidget);
      expect(find.textContaining('采用联想：流云'), findsOneWidget);
      expect(api.posts, isEmpty);
    },
  );
}
