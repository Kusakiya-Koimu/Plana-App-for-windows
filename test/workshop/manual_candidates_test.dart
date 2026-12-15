import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plana_app/features/workshop/idea_workspace.dart';
import 'package:plana_app/features/workshop/manual_candidates.dart';

const _categories = <IdeaRow>[
  {'id': 'actions', 'group': 'theme', 'family': '人物', 'name': '动作'},
  {'id': 'lighting', 'group': 'visual', 'family': '表现', 'name': '照明'},
];

class _Api extends IdeaWorkspace {
  final requests = <IdeaRow>[];
  @override
  Future<dynamic> request(
    String path, {
    IdeaRow? body,
    Map<String, String>? query,
  }) async {
    expect(path, 'manual/candidates');
    final call = body!;
    requests.add(call);
    final category = call['category'];
    final cfg = call['settings']['categories'][category];
    final limits =
        cfg['expandReviewed'] == true &&
            call['settings']['materialScope'] == 'reviewed'
        ? null
        : cfg['materialIds'] as List?;
    final items =
        <IdeaRow>[
              {'id': 'shared', 'label': '共用素材'},
              if (category == 'lighting')
                {'id': 'light', 'label': '集中照亮人物的聚光光束'}
              else ...[
                {'id': 'pose', 'label': '伸懒腰'},
                for (var i = 0; i < 42; i++) {'id': '$i', 'label': '动作$i'},
              ],
            ]
            .where(
              (m) =>
                  (limits == null || limits.contains(m['id'])) &&
                  (m['label'].contains(call['q']) ||
                      m['label'] == call['alsoMatch']),
            )
            .toList();
    return {
      'rows': items.skip(call['offset']).take(40).toList(),
      'total': items.length,
    };
  }
}

void main() {
  Future<_Api> open(
    WidgetTester t, {
    bool editable = false,
    bool limited = true,
    List<String>? preselected,
    bool expand = false,
    String? purpose,
  }) async {
    final api = _Api();
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CandidateBrowser(
            api: api,
            revision: 7,
            editable: editable,
            categories: editable ? [_categories.first] : _categories,
            settings: <String, dynamic>{
              'materialScope': 'reviewed',
              'categories': <String, dynamic>{
                'actions': <String, dynamic>{
                  'enabled': true,
                  if (preselected != null || limited)
                    'materialIds': preselected ?? ['pose', 'shared'],
                  if (expand) 'expandReviewed': true,
                  'purpose': ?purpose,
                },
                'lighting': <String, dynamic>{
                  'enabled': true,
                  'materialIds': ['shared', 'light'],
                },
              },
            },
            limits: const {
              'actions': ['伸懒腰', '共用素材'],
            },
            available: {
              'actions': {'count': limited && !expand ? 2 : 44},
              'lighting': {'count': 2},
            },
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    return api;
  }

  Finder tile(String id) => find.byKey(ValueKey('candidate-$id'));
  bool checked(WidgetTester t, String id) => t
      .widget<Checkbox>(
        find.descendant(of: tile(id), matching: find.byType(Checkbox)),
      )
      .value!;

  Color? tileColor(WidgetTester t, String label) {
    final text = find.descendant(
      of: find.byType(GridView),
      matching: find.text(label),
    );
    return t
        .widget<Material>(
          find.ancestor(of: text, matching: find.byType(Material)).first,
        )
        .color;
  }

  testWidgets(
    'reviewed shows the expanded pool and keeps fixed categories limited',
    (t) async {
      await open(t, expand: true);
      expect(find.text('全部已审核 · 已放开精选限定 · 可抽 44 项'), findsOneWidget);
      expect(find.text('动作0'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('candidate-category')));
      await t.pumpAndSettle();
      await t.tap(find.textContaining('照明').last);
      await t.pumpAndSettle();
      expect(find.text('全部已审核 · 规则限定 2 项'), findsOneWidget);
    },
  );

  testWidgets(
    'limited previews remain neutral across categories, including shared IDs',
    (t) async {
      final api = await open(t);
      final colors = Theme.of(
        t.element(find.byType(CandidateBrowser)),
      ).colorScheme;
      expect(find.byType(Checkbox), findsNothing);
      expect(find.text('全部已审核 · 规则限定 2 项'), findsOneWidget);
      expect(tileColor(t, '伸懒腰'), colors.surfaceContainerLowest);
      await t.enterText(find.byType(TextField), '伸');
      await t.tap(find.byKey(const ValueKey('candidate-category')));
      await t.pumpAndSettle();
      await t.tap(find.textContaining('照明').last);
      await t.pumpAndSettle();
      expect(api.requests.last['category'], 'lighting');
      expect(api.requests.last['q'], '');
      expect(
        api.requests.last['settings']['categories']['lighting']['materialIds'],
        ['shared', 'light'],
      );
      expect(tileColor(t, '人物聚光'), colors.surfaceContainerLowest);
      expect(tileColor(t, '共用素材'), colors.surfaceContainerLowest);
      expect(find.text('伸懒腰'), findsNothing);
      expect(find.byTooltip('集中照亮人物的聚光光束'), findsNothing);
      for (final term in ['人物聚光', '照亮人物']) {
        await t.enterText(find.byType(TextField), term);
        await t.pump(const Duration(milliseconds: 250));
        await t.pumpAndSettle();
        expect(api.requests.last['q'], term);
        expect(tileColor(t, '人物聚光'), colors.surfaceContainerLowest);
        expect(find.text('共用素材'), findsNothing);
      }
    },
  );

  testWidgets('a purpose is visible in preview and removable while editing', (
    t,
  ) async {
    final preview = await open(t, limited: false, purpose: '随拍');
    expect(
      preview.requests.single['settings']['categories']['actions']['purpose'],
      '随拍',
    );
    expect(find.textContaining('用途 · 随拍'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
    final editor = await open(t, editable: true, limited: false, purpose: '随拍');
    expect(
      editor.requests.single['settings']['categories']['actions']['purpose'],
      isNull,
    );
    expect(find.textContaining('当前按「随拍」筛选'), findsOneWidget);
    expect(find.text('解除用途筛选'), findsOneWidget);
    await t.tap(find.text('伸懒腰'));
    await t.pumpAndSettle();
    expect(find.text('限定 1 项'), findsOneWidget);
  });

  testWidgets(
    'editing keeps the original checks and lets other items be checked',
    (t) async {
      final api = await open(t, editable: true);
      final colors = Theme.of(
        t.element(find.byType(CandidateBrowser)),
      ).colorScheme;
      final cats = api.requests.single['settings']['categories'];
      expect(cats['actions']['materialIds'], isNull);
      expect(cats['lighting']['materialIds'], ['shared', 'light']);
      expect(tileColor(t, '伸懒腰'), colors.surfaceContainerLowest);
      expect(checked(t, 'pose'), isTrue);
      expect(tileColor(t, '动作0'), colors.surfaceContainerLowest);
      await t.tap(find.text('动作0'));
      await t.pumpAndSettle();
      expect(tileColor(t, '动作0'), colors.surfaceContainerLowest);
      expect(checked(t, '0'), isTrue);
      expect(find.text('限定 3 项'), findsOneWidget);
      await t.tap(find.text('清空'));
      await t.pumpAndSettle();
      expect(checked(t, 'pose'), isFalse);
      expect(tileColor(t, '伸懒腰'), colors.surfaceContainerLowest);
    },
  );

  Future<void> sweep(WidgetTester t, String start, String end) async {
    final drag = await t.startGesture(
      t.getCenter(tile(start)),
      kind: PointerDeviceKind.mouse,
    );
    await drag.moveTo(t.getCenter(tile(end)));
    await t.pump();
    await drag.up();
    await t.pumpAndSettle();
  }

  testWidgets(
    'drag across both columns, reverse and deselect without moving the grid',
    (t) async {
      await open(t, editable: true, limited: false);
      final origin = t.getCenter(tile('shared'));
      expect(
        find.descendant(
          of: find.byType(GridView),
          matching: find.byType(Tooltip),
        ),
        findsNothing,
      );
      final drag = await t.startGesture(origin, kind: PointerDeviceKind.mouse);
      await drag.moveTo(t.getCenter(tile('1')));
      await t.pump();
      expect(find.text('限定 4 项'), findsOneWidget);
      expect(t.getCenter(tile('shared')), origin);
      await drag.moveTo(t.getCenter(tile('pose')));
      await t.pump();
      expect(find.text('限定 2 项'), findsOneWidget);
      await drag.up();
      await t.pumpAndSettle();
      await sweep(t, 'pose', 'shared');
      expect(find.text('不限素材'), findsOneWidget);
      expect(t.getCenter(tile('shared')), origin);
      await t.tap(
        find.descendant(of: tile('pose'), matching: find.byType(Checkbox)),
      );
      await t.pumpAndSettle();
      expect(find.text('限定 1 项'), findsOneWidget);
    },
  );

  testWidgets(
    'drag keeps off-page items, respects 100 and allows removal at the limit',
    (t) async {
      await open(
        t,
        editable: true,
        preselected: [for (var i = 0; i < 98; i++) 'before-$i'],
      );
      await sweep(t, 'shared', '1');
      expect(find.text('限定 100 项'), findsOneWidget);
      final colors = Theme.of(
        t.element(find.byType(CandidateBrowser)),
      ).colorScheme;
      expect(checked(t, 'pose'), isTrue);
      expect(checked(t, '0'), isFalse);
      expect(tileColor(t, '动作0'), colors.surfaceContainerLowest);
      await sweep(t, 'shared', 'pose');
      expect(find.text('限定 98 项'), findsOneWidget);
      await t.tap(tile('pose'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('下一页'));
      await t.pumpAndSettle();
      await sweep(t, '38', '41');
      expect(find.text('限定 100 项'), findsOneWidget);
      expect(checked(t, '38'), isTrue);
      await t.enterText(find.byType(TextField), '伸懒');
      await t.pump(const Duration(milliseconds: 250));
      await t.pumpAndSettle();
      expect(checked(t, 'pose'), isTrue);
      expect(find.text('限定 100 项'), findsOneWidget);
    },
  );

  testWidgets('the edge scrolls while dragging but previews remain read-only', (
    t,
  ) async {
    await open(t, editable: true, limited: false);
    final grid = find.byType(GridView);
    final scroll = t.widget<GridView>(grid).controller!;
    final drag = await t.startGesture(
      t.getCenter(tile('shared')),
      kind: PointerDeviceKind.mouse,
    );
    await drag.moveTo(t.getBottomRight(grid) - const Offset(65, 3));
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(scroll.offset, greaterThan(30));
    await drag.up();
    await t.pumpAndSettle();
    final offset = scroll.offset;
    await t.pump(const Duration(milliseconds: 200));
    expect(scroll.offset, offset);
    await t.pumpWidget(const SizedBox());
    await open(t, limited: false);
    await sweep(t, 'shared', '1');
    expect(find.byType(Checkbox), findsNothing);
    expect(find.byType(InputChip), findsNothing);
  });

  testWidgets('new query hides stale pagination and starts on the first page', (
    t,
  ) async {
    final api = await open(t, limited: false);
    await t.tap(find.byTooltip('下一页'));
    await t.pumpAndSettle();
    expect(api.requests.last['offset'], 40);
    await t.enterText(find.byType(TextField), '伸懒');
    await t.pump();
    expect(find.byTooltip('上一页'), findsNothing);
    await t.pump(const Duration(milliseconds: 250));
    await t.pumpAndSettle();
    expect(api.requests.last['offset'], 0);
    expect(find.text('伸懒腰'), findsOneWidget);
    expect(find.text('全部已审核 · 匹配 1 项'), findsOneWidget);
  });
}
