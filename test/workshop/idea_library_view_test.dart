import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plana_app/features/workshop/idea_library_view.dart';
import 'package:plana_app/features/workshop/idea_options.dart';
import 'package:plana_app/features/workshop/idea_workspace.dart';

class _Library extends IdeaWorkspace {
  final posts = <String, IdeaRow>{};
  final calls = <({Map<String, String> params, Completer<IdeaRow> reply})>[];
  @override
  Future<dynamic> request(
    String path, {
    IdeaRow? body,
    Map<String, String>? query,
  }) {
    if (body != null) {
      posts[path] = body;
      return Future.value({'revision': 6});
    }
    expect(path, 'ideas/search');
    final reply = Completer<IdeaRow>();
    calls.add((params: query!, reply: reply));
    return reply.future;
  }

  void respond(String? label, int total) => calls.last.reply.complete({
    'total': total,
    'rows': <IdeaRow>[
      if (label != null)
        {'label': label, 'status': 'common', 'categoryIds': <String>[]},
    ],
  });
}

void main() {
  const cats = <IdeaRow>[
    {'id': 'a', 'name': '表情', 'group': 'theme', 'family': '人物'},
    {'id': 'b', 'name': '光影', 'group': 'visual', 'family': '气氛'},
    {
      'id': 'format',
      'name': '规格',
      'group': 'visual',
      'family': '格式',
      'randomizable': false,
    },
  ];
  const rules = <IdeaRow>[
    {
      'id': 'r',
      'name': '人物 · 雨后',
      'settings': <String, dynamic>{
        'mode': 'category',
        'themeCount': 9,
        'visualCount': 7,
        'batchCount': 4,
        'categories': <String, dynamic>{
          'a': <String, dynamic>{'enabled': true, 'count': 2},
        },
      },
    },
    {
      'id': 's',
      'name': '风景 · 远山',
      'settings': <String, dynamic>{'themeCount': 1, 'visualCount': 3},
    },
  ];
  testWidgets(
    'empty library can create a category without changing existing rules',
    (tester) async {
      final api = _Library();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: IdeaLibraryView(
              tab: 1,
              api: api,
              catalog: {'categories': const <IdeaRow>[], 'revision': 5},
              reload: () async {},
              useRule: (_) {},
            ),
          ),
        ),
      );
      api.respond(null, 0);
      await tester.pumpAndSettle();
      await tester.tap(find.text('新建素材分类'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('画面'));
      await tester.enterText(find.widgetWithText(TextField, '大类'), '氛围');
      await tester.enterText(find.widgetWithText(TextField, '小类名称'), '雨天');
      await tester.pumpAndSettle();
      await tester.tap(find.text('创建'));
      await tester.pumpAndSettle();
      expect(api.posts['ideas/category-save']?['category'], {
        'name': '雨天',
        'family': '氛围',
        'group': 'visual',
        'defaultEnabled': false,
      });
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('material editor shows and updates an exact cast size', (
    tester,
  ) async {
    final api = _Library();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: IdeaLibraryView(
            tab: 1,
            api: api,
            catalog: {'categories': cats, 'revision': 5},
            reload: () async {},
            useRule: (_) {},
          ),
        ),
      ),
    );
    api.calls.last.reply.complete({
      'total': 1,
      'rows': <IdeaRow>[
        {
          'id': 'pair',
          'label': '隔窗对望',
          'categoryIds': ['a'],
          'minPeople': 2,
          'exactPeople': true,
          'status': 'common',
        },
      ],
    });
    await tester.pumpAndSettle();
    expect(find.textContaining('仅限 2 人'), findsOneWidget);
    await tester.tap(find.byTooltip('编辑'));
    await tester.pumpAndSettle();
    expect(find.text('固定人数'), findsOneWidget);
    await tester.ensureVisible(find.text('仅限该人数'));
    await tester.tap(find.text('仅限该人数'));
    await tester.pumpAndSettle();
    expect(find.text('最低人数'), findsOneWidget);
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    final saved = api.posts['ideas/material-save']!['material'];
    expect(saved['minPeople'], 2);
    expect(saved['exactPeople'], isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('new rule stores the categories offered by default', (
    tester,
  ) async {
    final api = _Library();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: IdeaLibraryView(
            tab: 2,
            api: api,
            catalog: {'categories': cats, 'rulePresets': rules, 'revision': 5},
            reload: () async {},
            useRule: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.text('添加规则'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, '名称'), '测试 · 日常');
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    final settings = api.posts['ideas/rule-preset-save']!['preset']['settings'];
    expect(settings['distinctCategories'], isFalse);
    final cfg = settings['categories'];
    expect(cfg['a']['enabled'], isTrue);
    expect(cfg['b']['enabled'], isTrue);
    expect(cfg['format']['enabled'], isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editing an existing rule preserves its cast policy and limits', (
    tester,
  ) async {
    final api = _Library();
    final settings = <String, dynamic>{
      ...rules[1]['settings'] as IdeaRow,
      'mode': 'mixed',
      'distinctCategories': true,
    };
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: IdeaLibraryView(
            tab: 2,
            api: api,
            catalog: {
              'categories': cats,
              'rulePresets': <IdeaRow>[
                {...rules[1], 'settings': settings},
              ],
              'revision': 5,
            },
            reload: () async {},
            useRule: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('编辑'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    final saved = api.posts['ideas/rule-preset-save']!['preset']['settings'];
    expect(saved['distinctCategories'], isTrue);
    expect(saved.containsKey('count'), isFalse);
    expect(saved.containsKey('useOC'), isFalse);
  });

  testWidgets(
    'category totals and rule search follow the active categories, with two independent destinations',
    (tester) async {
      String manual = '', ai = '';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: IdeaLibraryView(
              tab: 2,
              api: _Library(),
              catalog: {'categories': cats, 'rulePresets': rules},
              reload: () async {},
              useRule: (v) => ai = v,
              onUseManual: (v) => manual = v,
            ),
          ),
        ),
      );
      expect(find.textContaining('内容 2 · 画面 0'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '表情');
      await tester.pumpAndSettle();
      expect(find.text('人物 · 雨后'), findsOneWidget);
      expect(find.text('风景 · 远山'), findsNothing);
      await tester.tap(find.text('手动抽取'));
      expect(manual, 'r');
      expect(ai, '');
      await tester.tap(find.text('星座牌'));
      expect(ai, 'r');
      await tester.tap(find.byTooltip('清除筛选'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('全部分组'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('风景'));
      await tester.pumpAndSettle();
      expect(find.text('人物 · 雨后'), findsNothing);
      expect(find.text('风景 · 远山'), findsNothing);
      expect(find.text('远山'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'library shows random eligibility and category path, editing does not discard extra categories',
    (tester) async {
      tester.view.physicalSize = const Size(430, 660);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = _Library();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: IdeaLibraryView(
              tab: 1,
              api: api,
              catalog: {'categories': cats, 'revision': 5},
              reload: () async {},
              useRule: (_) {},
            ),
          ),
        ),
      );
      api.calls.last.reply.complete({
        'total': 2,
        'rows': <IdeaRow>[
          {
            'label': '余晖',
            'categoryIds': ['a', 'b'],
            'status': 'reviewed',
          },
          {
            'label': '横图',
            'categoryIds': ['format'],
            'status': 'common',
          },
        ],
      });
      await tester.pumpAndSettle();
      expect(find.textContaining('仅「全部已审核」可抽'), findsOneWidget);
      expect(find.textContaining('仅供查阅'), findsOneWidget);
      expect(find.textContaining('画面 › 气氛 › 光影'), findsOneWidget);
      await tester.tap(find.text('余晖'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('素材分类 · 2'));
      await tester.pumpAndSettle();
      expect(find.textContaining('已选 2 / 30'), findsOneWidget);
      await tester.tap(find.text('画面 › 气氛 › 光影'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('确定'));
      await tester.pumpAndSettle();
      expect(find.text('素材分类 · 1'), findsOneWidget);
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('全部分类'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, '搜索大类或小类'), '气氛');
      await tester.pumpAndSettle();
      await tester.tap(find.text('画面 › 气氛 › 光影'));
      await tester.pump();
      api.respond('余晖', 1);
      await tester.pumpAndSettle();
      expect(api.calls.last.params['category'], 'b');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'AI settings distinguish fixed roles, automatic rules, no cast and the two models',
    (tester) async {
      tester.view.physicalSize = const Size(420, 660);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      IdeaRow? result;
      const defaults = <String, dynamic>{
        'cast': <String>[],
        'scope': '',
        'preset': 'r',
        'noCast': false,
        'planner': '',
        'writer': '',
        'note': '',
      };
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await chooseIdeaOptions(
                    context,
                    result ?? defaults,
                    rules,
                    const [
                      {'id': 'a', 'displayName': '初夏'},
                      {'id': 'b', 'displayName': '雨装'},
                    ],
                    const [
                      {'id': 'model', 'name': '模型一'},
                    ],
                    cats,
                  );
                },
                child: const Text('打开'),
              ),
            ),
          ),
        ),
      );
      Future<void> tap(String label) async {
        await tester.ensureVisible(find.text(label).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text(label).first);
        await tester.pumpAndSettle();
      }

      await tap('打开');
      expect(find.textContaining('内容 2 · 画面 0'), findsOneWidget);
      expect(find.textContaining('4 张'), findsNothing);
      await tap('全部已审核');
      await tap('指定 OC');
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, '应用'))
            .onPressed,
        isNull,
      );
      await tap('雨装');
      await tap('初夏');
      await tap('模型与回复');
      await tap('抽卡使用流式回复');
      await tap('应用');
      expect(result!['cast'], ['b', 'a']);
      expect(result!['scope'], 'reviewed');
      expect(result!['plannerStream'], isTrue);
      await tap('打开');
      await tap('不使用 OC');
      await tap('应用');
      expect(result!['cast'], isEmpty);
      expect(result!['noCast'], isTrue);
      await tap('打开');
      await tap('按规则');
      await tap('应用');
      expect(result!['noCast'], isFalse);
      expect(result!['cast'], isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'narrow presets distinguishes an empty list from an empty search',
    (tester) async {
      tester.view.physicalSize = const Size(390, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = _Library();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: IdeaLibraryView(
              tab: 2,
              api: api,
              catalog: {'rulePresets': <IdeaRow>[]},
              reload: () async {},
              useRule: (_) {},
            ),
          ),
        ),
      );
      expect(find.text('还没有抽取规则'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '雨伞');
      await tester.pump();
      expect(find.text('没有匹配条目'), findsOneWidget);
      await tester.tap(find.text('清除筛选'));
      await tester.pump();
      expect(find.text('还没有抽取规则'), findsOneWidget);
      expect(api.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'search never presents stale rows, offers retry and clears empty filters',
    (tester) async {
      final api = _Library();
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: IdeaLibraryView(
              tab: 1,
              api: api,
              catalog: {'categories': <IdeaRow>[]},
              reload: () async {},
              useRule: (_) {},
            ),
          ),
        ),
      );
      api.respond('雨伞', 48);
      await tester.pump();
      expect(find.text('雨伞'), findsOneWidget);
      await tester.tap(find.byTooltip('下一页'));
      await tester.pump();
      expect(api.calls.last.params['page'], '1');
      final previous = api.calls.last.reply;
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();
      expect(find.text('雨伞'), findsNothing);
      expect(find.byTooltip('下一页'), findsNothing);
      await tester.pump(const Duration(milliseconds: 201));
      expect(api.calls.last.params, {
        'q': 'abc',
        'page': '0',
        'category': '',
        'status': '',
      });
      api.calls.last.reply.completeError(StateError('离线'));
      await tester.pump();
      expect(find.text('素材读取失败'), findsOneWidget);
      expect(find.text('没有匹配条目'), findsNothing);
      previous.complete({'total': 48, 'rows': <IdeaRow>[]});
      await tester.pump();
      expect(find.text('素材读取失败'), findsOneWidget);
      await tester.tap(find.text('重试'));
      api.respond(null, 0);
      await tester.pump();
      expect(find.text('没有匹配条目'), findsOneWidget);
      await tester.tap(find.text('清除筛选'));
      expect(api.calls.last.params['q'], '');
      api.respond('雨伞', 48);
      await tester.pump();
      expect(find.text('雨伞'), findsOneWidget);
      await tester.tap(find.byTooltip('下一页'));
      api.respond(null, 40);
      await tester.pump();
      expect(api.calls.last.params['page'], '0');
      api.respond('雨伞', 40);
      await tester.pump();
      expect(find.textContaining('1 / 1'), findsOneWidget);
    },
  );
}
