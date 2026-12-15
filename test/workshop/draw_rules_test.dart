import 'dart:async';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plana_app/features/workshop/idea_workspace.dart';
import 'package:plana_app/features/workshop/manual_draw_view.dart';
import 'manual_draw_view_test.dart' show ManualWorkspace;

const categories = <IdeaRow>[
  {
    'group': 'theme',
    'id': 'actions',
    'name': '动作',
    'family': '人物',
    'purposes': ['随拍', '动态'],
  },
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
  Completer<IdeaRow>? pendingCheck;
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
        checks.add({...body!['settings'] as IdeaRow});
        if (pendingCheck != null) return pendingCheck!.future;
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

class _Delayed extends _Api {
  final saves = <Completer<void>>[];
  final writes = <String>[];
  final requests = <IdeaRow>[];
  int revision = 4;
  @override
  IdeaRow get state => {
    ...super.state,
    'revision': revision,
    'settings': {...settings},
  };

  @override
  Future<dynamic> request(
    String path, {
    IdeaRow? body,
    Map<String, String>? query,
  }) async {
    if (['manual/rule', 'manual/settings', 'manual/deal'].contains(path)) {
      writes.add(path);
      requests.add(body!);
      if (body['revision'] != revision) throw StateError('stale revision');
      if (path != 'manual/deal') {
        final gate = Completer<void>();
        saves.add(gate);
        await gate.future;
        if (path == 'manual/rule') {
          settings['rulePresetId'] = body['rule'];
        } else {
          settings.addAll(body['settings'] as IdeaRow);
        }
      }
      revision++;
      return state;
    }
    return super.request(path, body: body, query: query);
  }
}

void main() {
  Future<_Api> open(
    WidgetTester tester, {
    double width = 1220,
    double height = 820,
    double scale = 1,
    bool manyRules = false,
    String? problem,
    bool legacyRule = false,
    _Api? workspace,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final api = (workspace ?? _Api())..problem = problem;
    if (manyRules) {
      final rules = api.catalog['rulePresets'] as List<IdeaRow>;
      for (var i = 0; i < 36; i++) {
        rules.add({
          'id': 'rule-$i',
          'name': '人物 · 表情特写 $i',
          'settings': <String, dynamic>{'themeCount': 1, 'visualCount': 2},
        });
      }
    }
    if (legacyRule) {
      api.settings['rulePresetId'] = '@general/angle';
      api.settings['mode'] = 'category';
      api.settings['categories']['actions']['enabled'] = false;
      api.settings['categories']['expressions']['enabled'] = false;
    }
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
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

  testWidgets(
    'Rapid changes stay live and draw waits once for the latest revision',
    (t) async {
      final api = _Delayed();
      await open(t, workspace: api);
      final add = find.byTooltip('增加画面人数');
      final deal = find.byKey(const ValueKey('manual-deal'));
      await tap(t, find.byKey(const ValueKey('manual-rule-picker')));
      await tap(t, find.byKey(const ValueKey('choose-rule-saved')));
      expect(find.text('日常 · 赏花'), findsOneWidget);
      expect(api.saves, hasLength(1));
      await tap(t, add);
      await tap(t, add);
      await tap(t, find.byKey(const ValueKey('manual-use-cast')));
      expect(find.text('已选 1/3 人'), findsOneWidget);
      await tap(t, find.text('抽取设置'));
      await tap(t, find.text('应用设置'));
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(api.writes, ['manual/rule']);
      expect(t.widget<FilledButton>(deal).onPressed, isNotNull);
      await t.tap(deal);
      await t.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(t.widget<FilledButton>(deal).onPressed, isNull);
      await t.tap(deal);
      await t.pump();
      api.saves.first.complete();
      await t.pump();
      expect(api.writes, ['manual/rule', 'manual/settings']);
      expect(api.requests.last['settings']['count'], 3);
      expect(api.requests.last['settings']['useOC'], isTrue);
      expect(find.text('已选 1/3 人'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      api.saves.last.complete();
      await t.pumpAndSettle();
      expect(api.writes, ['manual/rule', 'manual/settings', 'manual/deal']);
      expect(api.requests.map((v) => v['revision']), [4, 5, 6]);
      expect(api.requests.last['useOC'], isTrue);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  for (final fail in [true, false]) {
    testWidgets(
      'Queued draw stops when settings ${fail ? "fail" : "have no candidates"}',
      (t) async {
        final api = _Delayed();
        await open(t, workspace: api);
        await tap(t, find.byTooltip('增加画面人数'));
        expect(find.byType(LinearProgressIndicator), findsNothing);
        await t.tap(find.byKey(const ValueKey('manual-deal')));
        await t.pump();
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        if (fail) {
          api.saves.first.completeError(StateError('保存异常'));
        } else {
          api.problem = '没有候选素材';
          api.saves.first.complete();
        }
        await t.pumpAndSettle();
        expect(api.writes, ['manual/settings']);
        expect(find.textContaining(fail ? '保存异常' : '没有候选素材'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsNothing);
        if (fail) {
          expect(
            t
                .widget<IconButton>(
                  find.widgetWithIcon(IconButton, Icons.remove),
                )
                .onPressed,
            isNull,
          );
          await tap(t, find.byTooltip('增加画面人数'));
          api.saves.last.complete();
          await t.pumpAndSettle();
          expect(api.settings['count'], 2);
        }
      },
    );
  }

  testWidgets(
    'Reopening manual drawing waits for all changes from the previous tab',
    (t) async {
      final api = _Delayed();
      await open(t, workspace: api);
      await tap(t, find.byTooltip('增加画面人数'));
      await tap(t, find.byTooltip('增加画面人数'));
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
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
      await t.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      api.saves.first.complete();
      await t.pump();
      expect(api.saves, hasLength(2));
      api.saves.last.complete();
      await t.pumpAndSettle();
      expect(api.settings['count'], 3);
      expect(api.manualSave, isNull);
      expect(find.text('3'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'directory selection is independent of drawing and its footer stays visible',
    (t) async {
      final api = await open(t, manyRules: true);
      Finder key(String value) => find.byKey(ValueKey(value));
      final deal = key('manual-deal');
      final initial = t.getRect(deal);
      expect(
        initial.top,
        greaterThan(t.getBottomRight(key('manual-use-cast')).dy),
      );
      await tap(t, key('manual-group-人物'));
      await tap(t, key('manual-preset-rule-1'));
      expect(api.settings['rulePresetId'], 'rule-1');
      expect(find.text('人物 · 表情特写 1'), findsOneWidget);
      expect(api.actions, isNot(contains('manual/deal')));
      await t.drag(key('manual-rule-scroll'), const Offset(0, -540));
      await t.pumpAndSettle();
      expect(key('manual-preset-rule-1').hitTestable(), findsNothing);
      expect(t.getRect(deal), initial);
      expect(deal.hitTestable(), findsOneWidget);
      expect(find.text('36 条'), findsOneWidget);
      await tap(t, key('manual-clear-group'));
      expect(find.text('37 条'), findsOneWidget);
      await tap(t, find.byTooltip('收起全部分组'));
      expect(key('manual-preset-rule-1'), findsNothing);
      await tap(t, find.byTooltip('展开全部分组'));
      expect(key('manual-preset-rule-1'), findsOneWidget);
      expect(api.settings['rulePresetId'], 'rule-1');
      expect(t.takeException(), isNull);
    },
  );

  for (final width in [440.0, 1000.0]) {
    testWidgets('compact directory at width $width supports larger text', (
      t,
    ) async {
      final api = await open(
        t,
        width: width,
        height: 495,
        scale: 1.3,
        manyRules: true,
      );
      if (width < 815) {
        await tap(t, find.byTooltip('展开规则目录'));
      }
      await tap(t, find.byKey(const ValueKey('manual-group-日常')));
      await tap(t, find.byKey(const ValueKey('manual-preset-saved')));
      expect(api.settings['rulePresetId'], 'saved');
      if (width < 815) {
        await tap(t, find.byTooltip('收起规则目录'));
      }
      await tap(t, find.byTooltip('增加画面人数'));
      expect(api.settings['count'], 2);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('retired shortcuts retain their settings as a custom mix', (
    t,
  ) async {
    final api = await open(t, legacyRule: true);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('manual-rule-picker')),
        matching: find.text('选择抽取规则'),
      ),
      findsOneWidget,
    );
    expect(find.text('内容 · 0'), findsOneWidget);
    for (final group in ['theme', 'visual']) {
      expect(
        find.ancestor(
          of: find.byKey(ValueKey('preview-$group')),
          matching: find.byType(Tooltip),
        ),
        findsNothing,
      );
    }
    final theme = t.getRect(find.byKey(const ValueKey('preview-theme')));
    final visual = t.getRect(find.byKey(const ValueKey('preview-visual')));
    expect(theme.top, visual.top);
    expect(theme.right, lessThan(visual.left));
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
        expect(find.text('自定义搭配'), findsNothing);
        final anchor = t.getRect(
          find.byKey(const ValueKey('manual-rule-picker')),
        );
        final popup = t.getRect(
          find.byKey(const ValueKey('manual-rule-popover')),
        );
        expect(popup.top, closeTo(anchor.bottom + 6, 1));
        expect(popup.left, closeTo(anchor.left, 1));
        expect(popup.right, lessThanOrEqualTo(width));
        if (width > 600) {
          expect(find.byKey(const ValueKey('rule-group-日常')), findsOneWidget);
        }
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
  testWidgets(
    'preview reads real candidates and a confirmed limit is still a draft until apply',
    (t) async {
      final api = await open(t);
      await tap(t, find.text('内容 · 2'));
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
  for (final width in [440.0, 1240.0]) {
    testWidgets('edit the visual range from the preview at $width', (t) async {
      final api = await open(t, width: width);
      final dialog = find.byType(Dialog);
      Finder inside(String label) =>
          find.descendant(of: dialog, matching: find.text(label));
      for (final save in [false, true]) {
        await tap(t, find.byKey(const ValueKey('preview-visual')));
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
        await t.pump(const Duration(milliseconds: 300));
        await t.pumpAndSettle();
      }
      expect(api.settings['categories']['viewpoint']['materialIds'], ['a']);
      expect(api.settings['categories']['actions']['enabled'], isTrue);
      expect(api.settings['selected'], ['sample-b']);
      expect(api.settings['visualCount'], 1);
      expect(api.actions.where((v) => v == 'manual/settings'), hasLength(1));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('held counts stay put until release, even at either limit', (
    t,
  ) async {
    final api = await open(t, problem: '原来的数量不合适');
    api.settings['visualCount'] = 2;
    await tap(t, find.text('抽取设置'));
    api.problem = '请减少数量';
    final plus = find.byTooltip('增加内容');
    final pos = t.getCenter(plus);
    final hold = await t.startGesture(pos, kind: PointerDeviceKind.mouse);
    await t.pump(const Duration(milliseconds: 510));
    expect(find.text('3'), findsOneWidget);
    await t.pump(const Duration(seconds: 4));
    expect(find.text('30'), findsOneWidget);
    expect(t.getCenter(plus), pos);
    expect(api.checks, isEmpty);
    expect(find.text('请减少数量'), findsNothing);
    await hold.up();
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpAndSettle();
    expect(api.checks.single['themeCount'], 30);
    expect(find.text('请减少数量'), findsOneWidget);

    final minus = find.byTooltip('减少画面');
    final reverse = await t.startGesture(t.getCenter(minus));
    await t.pump(const Duration(seconds: 2));
    expect(find.text('0'), findsOneWidget);
    expect(api.checks, hasLength(1));
    await reverse.cancel();
    await t.pump(const Duration(milliseconds: 300));
    expect(api.checks, hasLength(2));
    expect(api.checks.last['visualCount'], 0);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'press suspends pending checks and ignores stale results until release',
    (t) async {
      final api = await open(t);
      await tap(t, find.text('抽取设置'));
      final stale = api.pendingCheck = Completer<IdeaRow>();
      final plus = find.byTooltip('增加内容');
      await t.tap(plus);
      await t.pump(const Duration(milliseconds: 300));
      expect(api.checks.single['themeCount'], 3);
      final pos = t.getCenter(plus);
      final hold = await t.startGesture(pos);
      api.pendingCheck = null;
      stale.complete({
        ...api.stats,
        'problems': ['迟到的提示'],
      });
      await t.pump(const Duration(milliseconds: 510));
      await hold.moveBy(const Offset(0, -50));
      await t.pump(const Duration(seconds: 1));
      expect(t.getCenter(plus), pos);
      expect(find.text('迟到的提示'), findsNothing);
      expect(api.checks, hasLength(1));
      await hold.up();
      await t.pump(const Duration(milliseconds: 100));
      final next = await t.startGesture(pos);
      await t.pump(const Duration(milliseconds: 510));
      expect(api.checks, hasLength(1));
      await next.up();
      await t.pump(const Duration(seconds: 1));
      expect(api.checks, hasLength(2));
      expect(api.checks.last['themeCount'], 5);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets(
    'switching a purpose or clearing it updates the draft before applying',
    (t) async {
      final api = await open(t, width: 440);
      api.settings['categories']['actions']['purpose'] = '随拍';
      await tap(t, find.text('抽取设置'));
      await tap(t, find.text('分类范围'));
      await tap(t, find.text('人物'));
      await tap(t, find.text('动作'));
      await tap(t, find.text('用途 · 随拍').last);
      await tap(t, find.text('用途 · 动态').last);
      await t.pump(const Duration(milliseconds: 300));
      await t.pumpAndSettle();
      expect(api.checks.last['categories']['actions']['purpose'], '动态');
      expect(api.settings['categories']['actions']['purpose'], '随拍');
      await tap(t, find.byTooltip('查看动作候选'));
      await tap(t, find.text('解除用途筛选'));
      await t.pump(const Duration(milliseconds: 300));
      await t.pumpAndSettle();
      await tap(t, find.text('应用设置'));
      final cfg = api.settings['categories']['actions'];
      expect(cfg['purpose'], isNull);
      expect(cfg['materialIds'], isNull);
      expect(cfg['enabled'], isTrue);
    },
  );

  testWidgets(
    'reviewed manual choices replace the preset shortlist in both scopes',
    (t) async {
      final api = await open(t);
      api.settings['categories']['actions'].addAll({
        'materialIds': ['b'],
        'expandReviewed': true,
      });
      await tap(t, find.text('抽取设置'));
      expect(find.textContaining('全部已审核放开通用分类'), findsOneWidget);
      await tap(t, find.text('常用精选').last);
      await tap(t, find.text('全部已审核').last);
      await t.pump(const Duration(milliseconds: 300));
      await t.pumpAndSettle();
      await tap(t, find.text('分类范围'));
      await tap(t, find.text('人物'));
      expect(find.textContaining('已放开精选限定'), findsOneWidget);
      await tap(t, find.byTooltip('查看动作候选'));
      await tap(t, find.text('转身'));
      await tap(t, find.text('限定 1 项'));
      await t.pump(const Duration(milliseconds: 300));
      await t.pumpAndSettle();
      await tap(t, find.text('应用设置'));
      final cfg = api.settings['categories']['actions'];
      expect(cfg['materialIds'], ['a']);
      expect(cfg['expandReviewed'], isNull);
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
    await t.enterText(find.byKey(const ValueKey('workshop-input-名称')), '午后');
    await tap(t, find.byTooltip('选择已有分组'));
    final field = t.getRect(
      find.byKey(const ValueKey('workshop-input-分组（可选）')),
    );
    final menu = t.getRect(
      find.byKey(const ValueKey('rule-name-group-option-日常')),
    );
    expect(menu.width, closeTo(field.width, 2));
    expect(menu.left, closeTo(field.left, 2));
    expect(menu.overlaps(field), isFalse);
    await tap(t, find.byKey(const ValueKey('rule-name-group-option-日常')));
    await tap(t, find.text('保存'));
    expect(api.savedName, '日常 · 午后');
  });
}
