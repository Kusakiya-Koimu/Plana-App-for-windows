import 'dart:async';
import 'package:plana_app/core/platform/desktop.dart';
import 'package:plana_app/features/inspiration/tag_library.dart';
import 'package:plana_app/features/inspiration/tag_models.dart';
import 'package:plana_app/features/inspiration/public_tags.dart';
import 'package:plana_app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plana_app/core/store/app_stores.dart';
import 'package:plana_app/features/workshop/idea_studio_screen.dart';
import 'package:plana_app/features/workshop/idea_workspace.dart';

class SampleRoles extends TagLibrary {
  @override
  Future<TagLibraryState> build() async => const TagLibraryState(
    entries: [
      TagEntry(
        id: 'sample-a',
        category: TagCategory.character,
        name: '样例甲',
        positive: '1girl',
      ),
      TagEntry(
        id: 'entry-rain',
        category: TagCategory.character,
        name: '样例甲（雨装）',
        positive: '1girl, rain',
      ),
      TagEntry(
        id: 'sample-b',
        category: TagCategory.character,
        name: '样例乙（冬装）',
        positive: '1girl, snow',
      ),
      TagEntry(
        id: 'unavailable',
        category: TagCategory.character,
        name: '空白角色',
        positive: '',
      ),
    ],
  );
  @override
  Future<void> markUsed(TagCategory c, List<String> ids) async {}
}

class ManualWorkspace extends IdeaWorkspace {
  final actions = <String>[];
  final assistantPreviews = <bool>[];
  bool locked = false;
  String? customBrief;
  List<IdeaRow> extras = [];
  final IdeaRow settings = {
    'count': 1,
    'batchCount': 1,
    'themeCount': 1,
    'visualCount': 1,
    'useOC': false,
    'materialScope': 'common',
    'selected': [],
    'mode': 'mixed',
    'note': '',
    'families': <String, dynamic>{},
    'presetId': 'brief',
    'materialLanguage': 'zh',
    'sceneMemeMode': 'rare',
  };
  IdeaRow get state => {
    'revision': 4,
    'settings': settings,
    'favorites': [],
    'eligible': 160,
    'cards': [
      {
        'id': 'one',
        if (customBrief != null) 'customBrief': customBrief,
        'count': 1,
        'characters': [],
        'supplements': extras,
        'tokens': [
          {
            'id': 'moon',
            'group': 'theme',
            'label': '月光',
            'categoryName': '光照',
            'locked': locked,
          },
          {
            'id': 'edge',
            'group': 'visual',
            'label': '轮廓光',
            'categoryName': '表现',
          },
        ],
      },
    ],
  };
  @override
  Future<void> connect() async {}
  @override
  Future<dynamic> request(
    String path, {
    IdeaRow? body,
    Map<String, String>? query,
  }) async {
    if (body != null) actions.add(path);
    switch (path) {
      case 'ideas/catalog':
        return {
          'revision': 4,
          'categories': [],
          'favorites': [],
          'rulePresets': [],
          'presets': [
            {'id': 'brief', 'name': '清单'},
          ],
        };
      case 'constellation/state':
        return {'cards': [], 'phase': 'idle'};
      case 'ideas/ocs':
        return {
          'records': [
            {'id': 'sample-a', 'name': '样例甲', 'displayName': '样例甲'},
            {
              'id': 'sample-a-rain',
              'entryId': 'entry-rain',
              'name': '样例甲',
              'displayName': '样例甲（雨装）',
            },
            {'id': 'sample-b', 'name': '样例乙', 'displayName': '样例乙（冬装）'},
          ],
        };
      case 'manual/settings':
        settings.addAll(body!['settings'] as IdeaRow);
        return state;
      case 'ideas/card-brief':
        customBrief = body!['brief'] as String?;
        return {'revision': 5};
      case 'manual/preview':
        assistantPreviews.add(body?['assistant'] == true);
        return customBrief ?? '本张委托：月光，轮廓光';
      case 'manual/template-text':
        return '本张委托：月光，轮廓光';
      case 'manual/state':
        return state;
      case 'manual/lock':
        locked = !locked;
        return state;
      case 'manual/reroll':
        return state;
      case 'manual/related':
        return [
          {
            'id': 'stars',
            'label': '日出日落附近的金色光照时段',
            'tag': 'golden hour',
            'categoryName': '光照',
          },
        ];
      case 'manual/supplements':
        extras = ideaRows(body!['items']);
        return state;
      default:
        throw StateError('Unexpected call $path');
    }
  }
}

class _DelayedLock extends ManualWorkspace {
  final gate = Completer<void>();
  @override
  Future<dynamic> request(
    String path, {
    IdeaRow? body,
    Map<String, String>? query,
  }) async {
    if (path == 'manual/lock') await gate.future;
    return super.request(path, body: body, query: query);
  }
}

void main() {
  testWidgets(
    'Lock updates immediately and a reroll waits for the lock and later edits',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1100, 800);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      final api = _DelayedLock();
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            appStoresProvider.overrideWithValue(AppStores.ephemeral()),
          ],
          child: MaterialApp(home: IdeaStudioScreen(workspace: api)),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('光照  月光'));
      await t.pumpAndSettle();
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      await t.tap(find.byTooltip('增加画面人数'));
      await t.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      final reroll = find.text('重抽');
      expect(t.getCenter(reroll).dx, lessThan(t.getCenter(find.text('编辑')).dx));
      await t.ensureVisible(reroll);
      await t.tap(reroll);
      await t.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(api.actions, isEmpty);
      api.gate.complete();
      await t.pumpAndSettle();
      expect(api.actions, ['manual/lock', 'manual/settings', 'manual/reroll']);
      expect(api.settings['count'], 2);
      expect(api.locked, isTrue);
    },
  );
  for (final width in [1100.0, 440.0]) {
    testWidgets(
      'Quick cast uses the shared library, maps IDs and fills empty slots randomly at width $width',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 900);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final api = ManualWorkspace();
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
              home: IdeaStudioScreen(workspace: api),
            ),
          ),
        );
        await tester.pumpAndSettle();
        Future<void> tap(Finder target) async {
          if (target.hitTestable().evaluate().isEmpty) {
            await tester.ensureVisible(target);
            await tester.pumpAndSettle();
          }
          await tester.tap(target);
          await tester.pumpAndSettle();
        }

        Finder key(String k) => find.byKey(ValueKey(k));
        final quick = key('manual-quick-cast');
        final confirm = key('quick-picker-confirm');
        final toggle = key('manual-use-cast');
        expect(find.byTooltip('画面人数'), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
        expect(
          tester.getCenter(quick).dy,
          closeTo(tester.getCenter(toggle).dy, 1),
        );
        await tap(find.byTooltip('增加画面人数'));
        await tap(quick);
        expect(find.textContaining('快捷灵感库'), findsOneWidget);
        expect(key('unavailable'), findsNothing);
        await tap(key('sample-b'));
        await tap(key('entry-rain'));
        await tap(confirm);
        expect(api.settings['useOC'], isTrue);
        expect(api.settings['selected'], ['sample-b', 'sample-a-rain']);
        expect(find.text('已选 2/2 人'), findsOneWidget);
        await tap(toggle);
        expect(api.settings['useOC'], isFalse);
        await tap(toggle);
        await tap(quick);
        expect(key('quick-picker-tray'), findsOneWidget);
        await tap(key('entry-rain'));
        await tap(confirm);
        expect(api.settings['selected'], ['sample-b']);
        expect(find.text('已选 1/2 人'), findsOneWidget);
        await tap(find.byTooltip('减少画面人数'));
        expect(api.settings['count'], 1);
        await tap(quick);
        await tap(key('sample-a'));
        await tap(confirm);
        expect(api.settings['selected'], ['sample-a']);
        await tap(quick);
        await tap(key('quick-picker-clear'));
        await tap(find.text('全部随机'));
        expect(api.settings['selected'], isEmpty);
        expect(find.text('角色库 · 随机'), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
        await tap(find.text('抽取设置'));
        final dialog = find.byType(AlertDialog);
        for (final label in ['画面人数', '使用角色库', '指定角色或形态']) {
          expect(
            find.descendant(of: dialog, matching: find.text(label)),
            findsNothing,
          );
        }
        await tap(find.text('应用设置'));
        expect(api.settings['selected'], isEmpty);
        expect(api.actions.toSet(), {'manual/settings'});
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Manual tab resumes, locks and picks associations at width $width',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 850);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final api = ManualWorkspace();
        String? clipboard;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (m) async {
            if (m.method == 'Clipboard.setData') {
              clipboard = m.arguments['text'];
            }
            return null;
          },
        );
        final delivered = <String>[];
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appStoresProvider.overrideWithValue(AppStores.ephemeral()),
            ],
            child: MaterialApp(
              theme: ThemeData.dark(),
              home: IdeaStudioScreen(
                workspace: api,
                sendBrief: (text) async => delivered.add(text),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('抽取一批 · 1 张'), findsOneWidget);
        expect(api.actions, isEmpty);
        Future<void> tap(String label) async {
          final target = find.text(label).hitTestable().evaluate().isNotEmpty
              ? find.text(label).hitTestable().last
              : find.text(label).last;
          await Scrollable.ensureVisible(
            tester.element(target),
            alignment: 0.5,
          );
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pumpAndSettle();
        }

        expect(find.text('收藏'), findsNothing);
        expect(find.byTooltip('收藏这张'), findsNothing);
        await tap('发给助手');
        expect(delivered.single, '本张委托：月光，轮廓光');
        delivered.clear();
        await tap('编辑');
        final field = find.widgetWithText(TextField, '委托正文');
        expect(tester.widget<TextField>(field).controller!.text, '本张委托：月光，轮廓光');
        await tester.enterText(field, '请画湖边的月光。');
        await tap('复制');
        expect(clipboard, '请画湖边的月光。');
        expect(find.text('重抽或换素材会覆盖你改过的委托。'), findsOneWidget);
        await tap('复制');
        expect(clipboard, '请画湖边的月光。');
        await tap('编辑');
        expect(tester.widget<TextField>(field).controller!.text, '请画湖边的月光。');
        await tester.enterText(field, '请画河边的晚霞。');
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('发送给助手'),
          ),
        );
        await tester.pumpAndSettle();
        expect(delivered, ['请画河边的晚霞。']);
        await tap('编辑');
        await tap('恢复模板文字');
        expect(find.text('只保存'), findsNothing);
        await tap('复制');
        expect(clipboard, '本张委托：月光，轮廓光');
        expect(api.customBrief, isNull);
        await tap('光照  月光');
        expect(api.locked, isTrue);
        await tap('重抽');
        await tap('联想');
        await tester.enterText(find.widgetWithText(TextField, '筛选联想'), '金光');
        await tester.pumpAndSettle();
        await tap('日出或日落的金光');
        await tap('已选 1');
        final filter = tester.widget<FilterChip>(
          find.widgetWithText(FilterChip, '已选 1'),
        );
        expect(filter.selected, isTrue);
        expect(filter.showCheckmark, isFalse);
        expect(
          tester
              .widget<CheckboxListTile>(find.byType(CheckboxListTile).first)
              .value,
          isTrue,
        );
        await tap('保留 1 项');
        expect(find.text('光照  日出或日落的金光'), findsOneWidget);
        expect(api.extras.single['label'], '日出日落附近的金色光照时段');
        expect(api.extras.single['id'], 'stars');
        expect(api.assistantPreviews, [true, false, true]);
        expect(api.actions, [
          'manual/preview',
          'manual/template-text',
          'ideas/card-brief',
          'manual/preview',
          'manual/template-text',
          'ideas/card-brief',
          'manual/preview',
          'manual/template-text',
          'ideas/card-brief',
          'manual/lock',
          'manual/reroll',
          'manual/related',
          'manual/supplements',
        ]);
        await tap('抽取设置');
        await tap('取消');
        expect(tester.takeException(), isNull);
      },
    );
  }
}
