import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plana_app/features/workshop/idea_workspace.dart';
import 'package:plana_app/features/workshop/manual_picker.dart';

class _PickerWorkspace extends IdeaWorkspace {
  final requests = <IdeaRow>[];

  @override
  Future<dynamic> request(
    String path, {
    IdeaRow? body,
    Map<String, String>? query,
  }) async {
    expect(path, 'manual/find');
    requests.add(body!);
    if (body['category'] == 'light') {
      final random = body['random'] == true;
      final last = random && body['skip'] == null;
      return {
        'total': 41,
        'offset': last ? 40 : 0,
        if (random) 'picked': last ? 'moon' : 'sunset',
        'rows': [
          {
            'id': last ? 'moon' : 'sunset',
            'label': last ? '月光' : '日出日落附近的金色光照时段',
            'categoryIds': ['light'],
          },
        ],
      };
    }
    return {
      'total': 3,
      'rows': [
        {
          'id': 'sunset',
          'label': '夕阳',
          'categoryIds': ['time', 'light'],
        },
        {
          'id': 'wind',
          'label': '微风',
          'categoryIds': ['weather'],
        },
        {
          'id': 'rain',
          'label': '夜雨',
          'categoryIds': ['weather'],
        },
      ],
    };
  }
}

void main() {
  testWidgets('filter and reroll across pages before confirming a new card', (
    tester,
  ) async {
    final api = _PickerWorkspace();
    IdeaRow? outcome;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                outcome = await showDialog<IdeaRow>(
                  context: context,
                  builder: (_) => ManualMaterialPicker(
                    api: api,
                    revision: 1,
                    card: null,
                    categoryMode: false,
                    hasBatch: false,
                    categories: const [
                      {'id': 'time', 'name': '时间', 'group': 'theme'},
                      {
                        'id': 'light',
                        'name': '光线',
                        'group': 'visual',
                        'family': '明暗',
                      },
                    ],
                  ),
                );
              },
              child: const Text('打开'),
            ),
          ),
        ),
      ),
    );
    Future<void> tap(String label) async {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    await tap('打开');
    expect(api.requests.single['activeOnly'], isTrue);
    await tap('当前规则');
    await tap('明暗');
    expect(api.requests.last['family'], '明暗');
    expect(api.requests.last['group'], 'visual');
    await tap('全部 › 画面 · 明暗');
    await tester.tap(find.byKey(const ValueKey('material-root')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('material-enter-visual-明暗')));
    await tester.pumpAndSettle();
    expect(find.text('全部「明暗」'), findsOneWidget);
    await tap('光线');
    expect(find.text('明暗 › 光线'), findsOneWidget);
    expect(api.requests.last['category'], 'light');
    await tester.enterText(find.byType(TextField), '光');
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    await tap('随机一项');
    expect(api.requests.last['q'], '光');
    expect(
      api.requests.last['alsoMatch'].split('\n'),
      contains('日出日落附近的金色光照时段'),
    );
    expect(find.text('41–41 / 41'), findsOneWidget);
    expect(find.text('已选 · 月光'), findsOneWidget);
    expect(find.byTooltip('月光'), findsOneWidget);
    expect(tester.widget<Text>(find.text('已选 · 月光')).maxLines, 2);
    expect(outcome, isNull);
    await tap('换一项');
    expect(api.requests.last['skip'], 'moon');
    expect(find.text('已选 · 日出或日落的金光'), findsOneWidget);
    await tap('选入并锁定');
    expect(outcome, {
      'material': {'id': 'sunset', 'categoryId': 'light'},
      'target': 'new',
      'replace': '',
    });
    expect(tester.takeException(), isNull);
  });

  for (final size in [const Size(1100, 820), const Size(420, 560)]) {
    testWidgets('Full slots require a compatible replacement at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      IdeaRow? selection;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  selection = await showDialog<IdeaRow>(
                    context: context,
                    builder: (_) => ManualMaterialPicker(
                      api: _PickerWorkspace(),
                      revision: 1,
                      categoryMode: false,
                      hasBatch: true,
                      settings: const {
                        'themeCount': 2,
                        'visualCount': 1,
                        'distinctCategories': true,
                        'categories': {
                          'weather': {
                            'materialIds': ['wind'],
                          },
                        },
                      },
                      categories: const [
                        {'id': 'time', 'name': '时间', 'group': 'theme'},
                        {'id': 'weather', 'name': '天气', 'group': 'theme'},
                        {'id': 'light', 'name': '光线', 'group': 'visual'},
                      ],
                      card: const {
                        'tokens': [
                          {
                            'id': 'morning',
                            'label': '早晨',
                            'group': 'theme',
                            'categoryName': '时间',
                            'categoryId': 'time',
                          },
                          {
                            'id': 'lightning',
                            'label': '闪电',
                            'group': 'theme',
                            'categoryName': '天气',
                            'categoryId': 'weather',
                            'locked': true,
                          },
                          {
                            'id': 'soft',
                            'label': '柔光',
                            'group': 'visual',
                            'categoryName': '光线',
                            'categoryId': 'light',
                          },
                        ],
                      },
                    ),
                  );
                },
                child: const Text('打开'),
              ),
            ),
          ),
        ),
      );
      Future<void> tap(String label) async {
        final target = find.text(label).last;
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap('打开');
      expect(find.text('内容 · 时间、画面 · 光线'), findsOneWidget);
      expect(
        tester.widget<ListTile>(find.widgetWithText(ListTile, '夜雨')).enabled,
        isFalse,
      );
      await tap('微风');
      expect(find.text('可替换的素材均已锁定，请先解锁。'), findsOneWidget);
      final ok = find.widgetWithText(FilledButton, '选入并锁定');
      expect(tester.widget<FilledButton>(ok).enabled, isFalse);
      await tap('夕阳');
      expect(tester.widget<FilledButton>(ok).enabled, isFalse);
      final slot = find.byKey(const ValueKey('material-replace'));
      expect(find.text('名额已满，请选择要替换的素材'), findsOneWidget);
      await tester.ensureVisible(slot);
      await tester.tap(slot);
      await tester.pumpAndSettle();
      expect(find.text('替换光线 · 柔光'), findsNothing);
      await tap('替换时间 · 早晨');
      await tap('选入并锁定');
      expect(selection, {
        'target': 'card',
        'replace': 'morning',
        'material': {'id': 'sunset', 'categoryId': 'time'},
      });
      expect(tester.takeException(), isNull);
    });
  }
}
