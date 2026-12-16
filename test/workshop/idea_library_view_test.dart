import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart' show ZipDecoder;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plana_app/core/platform/desktop.dart';
import 'package:plana_app/core/store/app_stores.dart';
import 'package:plana_app/features/inspiration/public_tags.dart';
import 'package:plana_app/features/inspiration/tag_library.dart';
import 'package:plana_app/features/inspiration/widgets/tag_card.dart';
import 'package:plana_app/l10n/l10n.dart';
import 'package:plana_app/features/workshop/idea_library_view.dart';
import 'package:plana_app/features/workshop/idea_options.dart';
import 'package:plana_app/features/workshop/idea_workspace.dart';
import 'manual_draw_view_test.dart' show SampleRoles;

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
      await tester.enterText(
        find.byKey(const ValueKey('workshop-input-大类')),
        '氛围',
      );
      await tester.enterText(
        find.byKey(const ValueKey('workshop-input-小类名称')),
        '雨天',
      );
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
    await tester.enterText(
      find.byKey(const ValueKey('workshop-input-名称')),
      '测试 · 日常',
    );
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

  Future<_Library> openLibrary(
    WidgetTester t, {
    List<IdeaRow> categories = cats,
    int tab = 1,
  }) async {
    final api = _Library();
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Overlay.wrap(
            child: IdeaLibraryView(
              tab: tab,
              api: api,
              catalog: {
                'categories': categories,
                'revision': 5,
                'rulePresets': rules,
                'presets': const <IdeaRow>[
                  {'id': 'p1', 'name': '日常委托', 'template': '原模板 {themes}'},
                ],
              },
              reload: () async {},
              useRule: (_) {},
            ),
          ),
        ),
      ),
    );
    return api;
  }

  Future<void> tap(WidgetTester t, Finder finder) async {
    if (finder.hitTestable().evaluate().isEmpty) {
      await t.ensureVisible(finder);
      await t.pumpAndSettle();
    }
    await t.tap(finder);
    await t.pumpAndSettle();
  }

  Finder input(String label) => find.byKey(ValueKey('workshop-input-$label'));

  void checkOutline(WidgetTester t, String label) {
    final field = input(label);
    final decoration = t.widget<TextField>(field).decoration!;
    expect(decoration.labelText, isNull);
    expect(decoration.enabledBorder, isA<OutlineInputBorder>());
    final caption = t.getRect(
      find.descendant(of: find.byType(Dialog), matching: find.text(label)),
    );
    expect(caption.bottom, lessThan(t.getTopLeft(field).dy));
    expect(caption.left, closeTo(t.getTopLeft(field).dx, 1));
  }

  testWidgets(
    'category menu hints stay above the desktop tab and search field',
    (t) async {
      final api = await openLibrary(t);
      api.respond('夕阳', 1);
      await t.pumpAndSettle();
      await tap(t, find.byKey(const ValueKey('material-category')));
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      Future<void> hover(String label) async {
        final button = find.byTooltip(label);
        await t.ensureVisible(button);
        await t.pumpAndSettle();
        await mouse.moveTo(t.getCenter(button));
        await t.pump(const Duration(milliseconds: 1100));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(find.text(label), findsOneWidget);
      }

      await hover('查看人物的小类');
      await tap(t, find.byTooltip('查看人物的小类'));
      await hover('返回上一级');
      await hover('关闭分类');
      await t.enterText(find.byType(TextField).last, '表情');
      await t.pumpAndSettle();
      await hover('清除搜索');
      await mouse.removePointer();
      await tap(t, find.byTooltip('关闭分类'));
      expect(find.text('清除搜索'), findsNothing);
    },
  );

  testWidgets('material editor shows and updates an exact cast size', (
    tester,
  ) async {
    final api = await openLibrary(tester);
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
    await tap(tester, find.byTooltip('编辑'));
    await tester.pumpAndSettle();
    expect(find.text('固定人数'), findsOneWidget);
    await tester.ensureVisible(find.text('仅限该人数'));
    await tap(tester, find.text('仅限该人数'));
    await tester.pumpAndSettle();
    expect(find.text('最低人数'), findsOneWidget);
    await tap(tester, find.text('保存'));
    await tester.pumpAndSettle();
    final saved = api.posts['ideas/material-save']!['material'];
    expect(saved['minPeople'], 2);
    expect(saved['exactPeople'], isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'material form keeps the original id and commits edited fields and removable categories',
    (t) async {
      final api = await openLibrary(t);
      api.calls.last.reply.complete({
        'total': 1,
        'rows': <IdeaRow>[
          {
            'id': 'm1',
            'label': '夕阳',
            'categoryIds': ['a', 'b'],
            'status': 'common',
            'minPeople': 2,
            'note': '旧备注',
            'aliases': ['sunset'],
          },
        ],
      });
      await t.pumpAndSettle();
      await tap(t, find.text('夕阳'));
      for (final label in ['名称', '别名（用顿号隔开）', '备注']) {
        checkOutline(t, label);
      }
      final min = find.byKey(const ValueKey('material-minimum-people'));
      final status = find.byKey(const ValueKey('material-review'));
      expect(t.getTopLeft(min).dy, closeTo(t.getTopLeft(status).dy, 1));
      expect(
        t.getTopLeft(find.text('最低人数')).dx,
        closeTo(t.getTopLeft(min).dx, 1),
      );
      expect(
        t.getTopLeft(find.text('审核状态')).dx,
        closeTo(t.getTopLeft(status).dx, 1),
      );
      await tap(t, find.byTooltip('移除表情'));
      await tap(t, min);
      await tap(
        t,
        find.byKey(const ValueKey('material-minimum-people-option-3')),
      );
      await t.enterText(input('别名（用顿号隔开）'), '余晖、sunset');
      await t.enterText(input('素材用途（用顿号隔开）'), ' 落日光 、 暮色');
      await tap(t, find.text('仅在不使用 OC 时抽取'));
      await t.enterText(input('备注'), '日落');
      await tap(t, find.text('保存'));
      expect(api.posts['ideas/material-save']!['material'], {
        'id': 'm1',
        'label': '夕阳',
        'categoryIds': ['b'],
        'status': 'common',
        'minPeople': 3,
        'exactPeople': false,
        'note': '日落',
        'aliases': ['余晖', 'sunset'],
        'uses': ['落日光', '暮色'],
        'freeCastOnly': true,
      });
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('rule fields line up and retain drafts when the layout stacks', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(1040, 790);
    addTearDown(t.view.reset);
    final api = await openLibrary(t, tab: 2);
    await tap(t, find.text('添加规则'));
    for (final label in ['名称', '分组（可选）', '创作思路（可选）']) {
      checkOutline(t, label);
    }
    final name = input('名称'), group = input('分组（可选）');
    expect(t.getRect(name).top, closeTo(t.getRect(group).top, 1));
    expect(t.getRect(name).height, closeTo(t.getRect(group).height, 1));
    await t.enterText(name, '雨后');
    await tap(t, find.byTooltip('选择已有分组'));
    await tap(t, find.byKey(const ValueKey('rule-name-group-option-风景')));
    await t.enterText(input('创作思路（可选）'), '水面倒影');
    t.view.physicalSize = const Size(440, 660);
    await t.pumpAndSettle();
    expect(t.getRect(name).bottom, lessThan(t.getRect(group).top));
    expect(find.text('4/160'), findsOneWidget);
    await tap(t, find.text('保存'));
    final saved = api.posts['ideas/rule-preset-save']!['preset'];
    expect(saved['name'], '风景 · 雨后');
    expect(saved['settings']['direction'], '水面倒影');
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'template insertion uses supported placeholders at the selection and preserves existing templates on cancel',
    (t) async {
      final api = await openLibrary(t, tab: 2);
      await tap(t, find.text('导出模板'));
      await tap(t, find.text('日常委托'));
      final body = input('导出模板');
      checkOutline(t, '模板名称');
      checkOutline(t, '导出模板');
      final controller = t.widget<TextField>(body).controller!;
      controller.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 3,
      );
      await tap(t, find.byKey(const ValueKey('insert-scene')));
      expect(controller.text, '{scene} {themes}');
      await tap(t, find.byKey(const ValueKey('insert-note')));
      expect(controller.text, '{scene}{note} {themes}');
      await tap(t, find.text('取消'));
      expect(api.posts, isEmpty);
      await tap(t, find.text('日常委托'));
      expect(t.widget<TextField>(body).controller!.text, '原模板 {themes}');
      await tap(t, find.byKey(const ValueKey('insert-visuals')));
      await tap(t, find.text('保存'));
      expect(api.posts['ideas/preset-save']!['preset'], {
        'id': 'p1',
        'name': '日常委托',
        'template': '原模板 {themes}{visuals}',
      });
      await tap(t, find.text('添加模板'));
      await t.enterText(input('模板名称'), '新委托');
      await tap(t, find.text('保存'));
      expect(find.text('请填写模板正文'), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('insert-characters')));
      await tap(t, find.text('保存'));
      expect(api.posts['ideas/preset-save']!['preset'], {
        'name': '新委托',
        'template': '{characters}',
      });
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'library drills down or filters by the entire group and resets the page',
    (t) async {
      final api = await openLibrary(t);
      api.respond('雨伞', 61);
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'rain');
      await t.pump(const Duration(milliseconds: 220));
      api.respond('雨伞', 61);
      await t.pumpAndSettle();
      await tap(t, find.text('全部状态'));
      await t.tap(find.text('待审核').last);
      await t.pump(); // MenuItemButton delivers the selection post-frame.
      expect(api.calls.last.params['status'], 'pending');
      api.respond('雨伞', 61);
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('下一页'));
      api.respond('雨伞', 61);
      await t.pumpAndSettle();
      expect(api.calls.last.params['page'], '1');
      final menu = find.byKey(const ValueKey('material-category'));
      final root = find.byKey(const ValueKey('material-root'));
      await tap(t, menu);
      expect(find.text('当前规则（仅启用分类）'), findsNothing);
      expect(t.getSize(menu).width, 360);
      expect(t.getTopLeft(root).dy, greaterThan(t.getBottomLeft(menu).dy));
      await t.ensureVisible(find.text('人物'));
      await t.tap(find.text('人物'));
      expect(api.calls.last.params, {
        'q': 'rain',
        'category': '',
        'family': '人物',
        'group': 'theme',
        'status': 'pending',
        'page': '0',
      });
      api.respond('雨伞', 1);
      await t.pumpAndSettle();
      await tap(t, menu);
      expect(find.text('全部「人物」'), findsOneWidget);
      await tap(t, root);
      await tap(t, find.byKey(const ValueKey('material-enter-visual-气氛')));
      await t.tap(find.text('光影'));
      expect(api.calls.last.params['category'], 'b');
      expect(api.calls.last.params.containsKey('family'), isFalse);
      api.respond('雨伞', 1);
      await t.pumpAndSettle();
      await tap(t, menu);
      await tap(t, root);
      await t.tap(find.text('全部分类').last);
      expect(api.calls.last.params['category'], '');
      expect(api.calls.last.params['status'], 'pending');
      api.respond('雨伞', 1);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'add material preserves multiple groups and cancels unconfirmed changes',
    (t) async {
      final api = await openLibrary(t);
      api.respond('雨伞', 1);
      await t.pumpAndSettle();
      await tap(t, find.text('添加素材'));
      await t.enterText(find.byKey(const ValueKey('workshop-input-名称')), '夕阳');
      final menu = find.byKey(const ValueKey('material-edit-categories'));
      await tap(t, menu);
      expect(
        t
            .widget<FilledButton>(find.widgetWithText(FilledButton, '确定'))
            .onPressed,
        isNull,
      );
      await tap(t, find.text('人物'));
      await tap(t, find.text('表情'));
      await tap(t, find.byKey(const ValueKey('material-root')));
      expect(find.text('已选 1 / 1'), findsOneWidget);
      await t.enterText(find.widgetWithText(TextField, '搜索大类或小类'), '光影');
      await t.pumpAndSettle();
      await tap(t, find.text('画面 › 气氛 › 光影'));
      expect(find.text('已选 2 / 30'), findsOneWidget);
      await tap(t, find.text('确定'));
      await tap(t, menu);
      await tap(t, find.text('人物'));
      await tap(t, find.byKey(const ValueKey('material-check-a')));
      expect(find.text('已选 1 / 30'), findsOneWidget);
      await tap(t, find.byTooltip('关闭分类'));
      expect(find.text('素材分类 · 2'), findsOneWidget);
      await tap(t, find.text('保存'));
      expect(api.posts['ideas/material-save']!['material']['categoryIds'], [
        'a',
        'b',
      ]);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'library shows random eligibility and category path, editing does not discard extra categories',
    (tester) async {
      tester.view.physicalSize = const Size(430, 660);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = await openLibrary(tester);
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
      await tester.ensureVisible(find.text('气氛'));
      await tester.tap(find.text('气氛'));
      await tester.pumpAndSettle();
      expect(find.text('全部「气氛」'), findsNothing);
      await tester.tap(find.text('光影'));
      await tester.pumpAndSettle();
      expect(find.text('已选 1 / 30'), findsOneWidget);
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
      final bundle = ZipDecoder().decodeBytes(
        File('windows/workshop/materials.zip').readAsBytesSync(),
      );
      final library = jsonDecode(
        utf8.decode(bundle.findFile('idea-library.json')!.content),
      );
      final bundled = ideaRows(library['rulePresets']);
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
        ProviderScope(
          overrides: [
            appStoresProvider.overrideWithValue(AppStores.ephemeral()),
            desktopModeProvider.overrideWithValue(true),
            tagLibraryProvider.overrideWith(SampleRoles.new),
            publicTagsProvider.overrideWith((ref, category) async => []),
          ],
          child: MaterialApp(
            locale: const Locale('zh'),
            supportedLocales: kSupportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () async {
                    final change = await chooseIdeaOptions(
                      context,
                      result ?? defaults,
                      [
                        ...rules,
                        {
                          'id': 'one',
                          'name': '人物 · 单人',
                          'settings': {'count': 1},
                        },
                        bundled.firstWhere((r) => r['id'] == designRuleId),
                        bundled.firstWhere(
                          (r) => r['id'] == 'inspiration-scenes',
                        ),
                      ],
                      const [
                        {
                          'id': 'a',
                          'entryId': 'sample-b',
                          'name': '样例乙',
                          'displayName': '样例乙（冬装）',
                        },
                        {
                          'id': 'b',
                          'entryId': 'entry-rain',
                          'name': '样例甲',
                          'displayName': '样例甲（雨装）',
                        },
                        {
                          'id': 'c',
                          'entryId': 'sample-a',
                          'name': '样例甲',
                          'displayName': '样例甲',
                        },
                      ],
                      const [
                        {'id': 'model', 'name': '模型一'},
                      ],
                      cats,
                    );
                    if (change != null) result = change;
                  },
                  child: const Text('打开'),
                ),
              ),
            ),
          ),
        ),
      );
      Finder key(String id) => find.byKey(ValueKey(id));
      Future<void> press(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      Future<void> tap(String label) async {
        await press(find.text(label).first);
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
      expect(find.text('搜索角色或形态'), findsNothing);
      await tap('从快捷灵感库选择');
      expect(find.textContaining('最多 6 人'), findsOneWidget);
      await press(key('entry-rain'));
      await press(key('sample-a'));
      final confirm = key('quick-picker-confirm');
      expect(find.textContaining('只能选择一种形态'), findsOneWidget);
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      await press(key('sample-a'));
      await press(key('sample-b'));
      await press(confirm);
      expect(find.text('1 · 样例甲（雨装）'), findsOneWidget);
      expect(find.text('2 · 样例乙（冬装）'), findsOneWidget);
      expect(find.byType(TagCardPreview), findsNWidgets(2));
      await tap('模型与回复');
      await tap('抽卡使用流式回复');
      await tap('应用');
      expect(result!['cast'], ['b', 'a']);
      expect(result!['scope'], 'reviewed');
      expect(result!['plannerStream'], isTrue);
      await tap('打开');
      await tap('人物 · 雨后');
      await press(key('choose-rule-one'));
      expect(find.text('当前规则需 1 位角色，已选 2 位'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, '应用'))
            .onPressed,
        isNull,
      );
      await tap('更改角色');
      expect(find.textContaining('需选 1 人'), findsOneWidget);
      expect(find.text('确定 · 2/1 人'), findsOneWidget);
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      await press(key('entry-rain'));
      await press(confirm);
      expect(find.text('1 · 样例乙（冬装）'), findsOneWidget);
      await tap('清空');
      expect(find.byType(InputChip), findsNothing);
      await tap('取消');
      expect(result!['cast'], ['b', 'a']);
      await tap('打开');
      await press(find.byTooltip('移除样例甲（雨装）'));
      expect(find.text('1 · 样例乙（冬装）'), findsOneWidget);
      await tap('不使用 OC');
      await tap('应用');
      expect(result!['cast'], isEmpty);
      expect(result!['noCast'], isTrue);
      await tap('打开');
      await tap('按规则');
      await tap('应用');
      expect(result!['noCast'], isFalse);
      expect(result!['cast'], isEmpty);
      await tap('打开');
      await tap('随机 OC');
      expect(find.textContaining('可抽 2 位 OC'), findsOneWidget);
      await tap('只抽女孩');
      expect(find.textContaining('符合条件的 OC 只有 0 位'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, '应用'))
            .enabled,
        isFalse,
      );
      await tap('只抽女孩');
      await tap('应用');
      expect(result!['randomCast'], isTrue);
      expect(result!['randomCount'], 1);
      expect(result!['cast'], isEmpty);
      await tap('打开');
      expect(find.textContaining('可抽 2 位 OC'), findsOneWidget);
      await tap('人物 · 雨后');
      expect(find.text('给新角色设计长相和穿搭。'), findsOneWidget);
      expect(find.text('创意 · 画面构思'), findsOneWidget);
      expect(find.textContaining('想好角色在做什么'), findsNothing);
      expect(find.textContaining('委托中明确'), findsNothing);
      expect(find.textContaining('有冲突时'), findsNothing);
      await press(key('choose-rule-inspiration-scenes'));
      expect(find.text('内容 1 · 画面 1'), findsOneWidget);
      await tap('创意 · 画面构思');
      await press(key('choose-rule-$designRuleId'));
      expect(find.textContaining('给新角色设计长相和穿搭。'), findsOneWidget);
      expect(find.textContaining('不使用已有 OC'), findsOneWidget);
      expect(key('star-cast-mode'), findsNothing);
      await tap('应用');
      expect(result!['preset'], designRuleId);
      await tap('打开');
      await tap('人物 · 原创角色设计');
      await press(key('choose-rule-one'));
      expect(find.text('预设需要 1 人'), findsOneWidget);
      expect(key('star-random-count'), findsNothing);
      await tap('不使用 OC');
      await tap('应用');
      expect(result!['randomCast'], isFalse);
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
