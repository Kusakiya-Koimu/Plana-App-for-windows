import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plana_app/features/workshop/idea_workspace.dart';
import 'package:plana_app/features/workshop/manual_draw_view.dart';
import 'manual_draw_view_test.dart' show ManualWorkspace;

const categories = <IdeaRow>[
  {'group': 'theme', 'id': 'actions', 'name': '动作', 'family': '人物'},
  {'group': 'theme', 'id': 'expressions', 'name': '表情', 'family': '人物'},
  {'group': 'visual', 'id': 'viewpoint', 'name': '景别', 'family': '构图'},
  {
    'group': 'visual',
    'id': 'palette',
    'name': '色彩',
    'family': '画法',
    'randomizable': false,
  },
];

class _Api extends ManualWorkspace {
  _Api() {
    settings['categories'] = <String, dynamic>{
      for (final c in categories)
        c['id']: <String, dynamic>{
          'enabled': c['randomizable'] != false,
          'weight': 1,
          'count': 1,
        },
    };
    settings['selected'] = ['sample-b'];
    settings['themeCount'] = 2;
  }
  final checks = <IdeaRow>[];
  String? problem;
  String? savedName;
  IdeaRow get stats => {
    'eligible': 6,
    'problems': [if (problem != null) problem],
    'available': <String, dynamic>{
      for (final c in categories.where((c) => c['randomizable'] != false))
        c['id']: <String, dynamic>{
          'count': 2,
          'examples': ['例子1', '例子2'],
          'active': true,
        },
    },
  };
  @override
  IdeaRow get state => {...super.state, ...stats, 'cards': <IdeaRow>[]};
  final catalog = <String, dynamic>{
    'revision': 4,
    'categories': categories,
    'presets': <IdeaRow>[],
    'rulePresets': <IdeaRow>[
      {
        'id': 'saved',
        'name': '日常 · 赏花',
        'settings': <String, dynamic>{
          'mode': 'mixed',
          'direction': '借水面倒影画花。',
          'themeCount': 2,
          'visualCount': 1,
        },
      },
    ],
  };
  @override
  Future<dynamic> request(
    String path, {
    IdeaRow? body,
    Map<String, String>? query,
  }) async {
    switch (path) {
      case 'manual/check':
        checks.add(body!['settings']);
        return stats;
      case 'manual/candidates':
        return {
          'total': 2,
          'rows': <IdeaRow>[
            {'id': 'a', 'label': '转身', 'tag': 'turning'},
            {'id': 'b', 'label': '挥手', 'tag': 'waving'},
          ],
        };
      case 'ideas/rule-preset-save':
        savedName = body!['preset']['name'];
        return {'revision': 5};
      case 'manual/rule':
        settings['rulePresetId'] = body!['rule'];
        return state;
    }
    return super.request(path, body: body, query: query);
  }
}

void main() {
  Future<_Api> open(
    WidgetTester tester, {
    double width = 1220,
    String? problem,
    bool legacyRule = false,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 820);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final api = _Api()..problem = problem;
    if (legacyRule) {
      api.settings['rulePresetId'] = '@general/angle';
      api.settings['mode'] = 'category';
      api.settings['categories']['actions']['enabled'] = false;
      api.settings['categories']['expressions']['enabled'] = false;
    }
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ManualDrawView(
            api: api,
            catalog: api.catalog,
            reload: () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return api;
  }

  Future<void> tap(WidgetTester t, Finder finder) async {
    await t.ensureVisible(finder);
    await t.tap(finder);
    await t.pumpAndSettle();
  }

  testWidgets('retired shortcuts retain their settings as a custom mix', (
    t,
  ) async {
    final api = await open(t, legacyRule: true);
    expect(find.text('自定义搭配'), findsOneWidget);
    expect(find.text('内容 · 0 项'), findsOneWidget);
    expect(find.text('固定 景别'), findsOneWidget);
    expect(api.settings['selected'], ['sample-b']);
    expect(api.actions, isEmpty);
  });

  for (final width in [440.0, 1240.0]) {
    testWidgets(
      'picker only shows saved rules and searches their cues at $width',
      (t) async {
        final api = await open(t, width: width);
        await tap(t, find.byKey(const ValueKey('manual-rule-picker')));
        expect(find.textContaining('快速补充'), findsNothing);
        await t.enterText(find.byType(TextField), '景别');
        await t.pumpAndSettle();
        expect(find.text('没有匹配的规则，试试其他分类或关键词'), findsOneWidget);
        await t.enterText(find.byType(TextField), '倒影');
        await t.pumpAndSettle();
        expect(find.text('借水面倒影画花。'), findsOneWidget);
        await tap(t, find.text('日常 · 赏花'));
        expect(api.settings['rulePresetId'], 'saved');
        expect(api.settings['selected'], ['sample-b']);
        expect(t.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'grouped rules show short titles, match material aliases and apply in one tap',
    (t) async {
      final api = await open(t, width: 1240);
      api.catalog['ruleMaterials'] = {'a': '有装卸港口的沿海城镇'};
      api.catalog['rulePresets'][0]['settings']['categories'] = {
        'actions': {
          'enabled': true,
          'required': true,
          'materialIds': ['a'],
        },
      };
      await tap(t, find.byKey(const ValueKey('manual-rule-picker')));
      await tap(t, find.byKey(const ValueKey('rule-group-日常')));
      await t.enterText(find.byType(TextField), '港口小镇');
      await t.pumpAndSettle();
      expect(find.text('日常 · 赏花'), findsNothing);
      expect(find.text('赏花'), findsOneWidget);
      expect(find.text('固定 港口小镇'), findsOneWidget);
      expect(find.text('试抽'), findsNothing);
      await tap(t, find.text('赏花'));
      expect(api.settings['rulePresetId'], 'saved');
      expect(api.settings['materialScope'], 'common');
      expect(t.takeException(), isNull);
    },
  );
  for (final width in [440.0, 1240.0]) {
    testWidgets('edit the visual range from the preview at $width', (t) async {
      final api = await open(t, width: width);
      final dialog = find.byType(AlertDialog);
      Finder inside(String label) =>
          find.descendant(of: dialog, matching: find.text(label));
      for (final save in [false, true]) {
        await tap(t, find.text('画面 · 1 项'));
        await tap(t, find.text('调整画面范围'));
        expect(inside('只看画面'), findsOneWidget);
        expect(inside('人物'), findsNothing);
        expect(inside('景别'), findsOneWidget);
        expect(inside('色彩'), findsNothing);
        await tap(t, inside('只看画面'));
        expect(inside('人物'), findsOneWidget);
        await tap(t, inside('只看画面'));
        await tap(t, find.byTooltip('查看景别候选'));
        expect(find.text('调整画面范围'), findsNothing);
        await tap(t, find.text('转身'));
        await tap(t, find.text('限定 1 项'));
        await t.pump(const Duration(milliseconds: 300));
        await t.pumpAndSettle();
        expect(api.settings['categories']['viewpoint']['materialIds'], isNull);
        await tap(t, inside(save ? '应用设置' : '取消'));
      }
      expect(api.settings['categories']['viewpoint']['materialIds'], ['a']);
      expect(api.settings['categories']['actions']['enabled'], isTrue);
      expect(api.settings['selected'], ['sample-b']);
      expect(api.settings['visualCount'], 1);
      expect(api.actions.where((v) => v == 'manual/settings'), hasLength(1));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets(
    'preview reads real candidates and a confirmed limit is still a draft until apply',
    (t) async {
      final api = await open(t);
      await tap(t, find.text('内容 · 2 项'));
      expect(find.text('本次可抽素材'), findsOneWidget);
      expect(find.text('转身'), findsOneWidget);
      await tap(t, find.byTooltip('关闭'));
      for (final save in [false, true]) {
        await tap(t, find.text('抽取设置'));
        await tap(t, find.text('分类范围'));
        await tap(t, find.text('人物'));
        await tap(t, find.byTooltip('查看动作候选'));
        await tap(t, find.text('转身'));
        await tap(t, find.text('限定 1 项'));
        await t.pump(const Duration(milliseconds: 300));
        await t.pumpAndSettle();
        expect(api.checks.last['categories']['actions']['materialIds'], ['a']);
        expect(api.settings['categories']['actions']['materialIds'], isNull);
        await tap(t, find.text(save ? '应用设置' : '取消'));
      }
      expect(api.settings['categories']['actions']['materialIds'], ['a']);
    },
  );
  testWidgets('changing scope retains confirmed material limits', (t) async {
    final api = await open(t);
    api.settings['categories']['actions']['materialIds'] = ['a'];
    await tap(t, find.text('抽取设置'));
    expect(find.textContaining('切换素材库范围后'), findsOneWidget);
    await tap(t, find.text('常用精选').last);
    await tap(t, find.text('全部已审核').last);
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpAndSettle();
    expect(api.checks.last['materialScope'], 'reviewed');
    expect(api.checks.last['categories']['actions']['materialIds'], ['a']);
    await tap(t, find.text('应用设置'));
    expect(api.settings['materialScope'], 'reviewed');
    expect(api.settings['categories']['actions']['materialIds'], ['a']);
  });

  testWidgets('explain a conflict before drawing, keep settings available', (
    t,
  ) async {
    final api = await open(t, problem: '动作没有可用素材，请减少数量');
    expect(find.text('动作没有可用素材，请减少数量'), findsOneWidget);
    await tap(t, find.text('抽取一批 · 1 张'));
    expect(api.actions, isEmpty);
    await tap(t, find.text('抽取设置'));
    expect(find.text('应用设置'), findsOneWidget);
  });
  testWidgets('save a rule under an existing group', (t) async {
    final api = await open(t);
    await tap(t, find.byTooltip('另存为抽取规则'));
    await t.enterText(find.widgetWithText(TextField, '名称'), '午后');
    await tap(t, find.byTooltip('选择已有分组'));
    await tap(t, find.text('日常'));
    await tap(t, find.text('保存'));
    expect(api.savedName, '日常 · 午后');
  });
}
