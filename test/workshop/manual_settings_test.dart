import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plana_app/features/workshop/manual_settings.dart';
import 'package:plana_app/features/workshop/draw_setting_controls.dart';
import 'package:plana_app/features/workshop/idea_workspace.dart';

void main() {
  testWidgets(
    'hold both stepper arrows to accelerate, release or cancel to stop',
    (t) async {
      int value = 6;
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (_, update) => DrawStepper(
                '每批张数',
                value,
                (n) => update(() => value = n),
                min: 1,
                max: 50,
              ),
            ),
          ),
        ),
      );
      final plus = find.byTooltip('增加每批张数'), minus = find.byTooltip('减少每批张数');
      await t.tap(plus);
      await t.pump();
      expect(value, 7);
      final hold = await t.startGesture(t.getCenter(plus));
      await t.pump(const Duration(milliseconds: 510));
      final first = value;
      expect(first, 8);
      await t.pump(const Duration(milliseconds: 500));
      final middle = value;
      await t.pump(const Duration(milliseconds: 500));
      expect(value - middle, greaterThan(middle - first));
      final end = value;
      await hold.up();
      await t.pump(const Duration(seconds: 2));
      expect(value, end);
      final reverse = await t.startGesture(t.getCenter(minus));
      await t.pump(const Duration(seconds: 4));
      expect(value, 1);
      await reverse.up();
      final cancelled = await t.startGesture(t.getCenter(plus));
      await t.pump(const Duration(milliseconds: 670));
      await cancelled.cancel();
      final count = value;
      await t.pump(const Duration(seconds: 2));
      expect(value, count);
    },
  );

  testWidgets(
    'Fixed dropdown placement, category priorities and reset use an isolated draft',
    (t) async {
      t.view.physicalSize = const Size(1080, 780);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final current = <String, dynamic>{
        'batchCount': 8,
        'themeCount': 3,
        'visualCount': 1,
        'mode': 'mixed',
        'materialScope': 'common',
        'sceneMemeMode': 'normal',
        'girlsOnly': false,
        'note': '保留这句',
        'materialLanguage': 'en',
        'presetId': 'brief',
        'selected': ['oc'],
        'count': 1,
        'categories': {
          'indoor': {
            'enabled': true,
            'weight': 7,
            'count': 2,
            'materialIds': ['room'],
          },
          'restricted': {'enabled': false, 'weight': 1, 'count': 1},
        },
      };
      final catalog = <String, dynamic>{
        'categories': [
          {'id': 'indoor', 'group': 'theme', 'family': '场景', 'name': '室内'},
          {'id': 'restricted', 'family': '其他', 'name': '限制题材'},
        ],
        'presets': [
          {'id': 'brief', 'name': '清单'},
          {'id': 'story', 'name': '故事'},
        ],
      };
      IdeaRow? saved;
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  saved = await chooseManualSettings(
                    context,
                    current,
                    catalog,
                    {
                      'indoor': ['房间'],
                    },
                    preview: {
                      'eligible': 30,
                      'available': {
                        'indoor': {
                          'examples': ['油灯'],
                          'count': 12,
                        },
                      },
                    },
                  );
                },
                child: const Text('打开'),
              ),
            ),
          ),
        ),
      );
      Finder key(String k) => find.byKey(ValueKey(k));
      void expectAssistantField(String id) {
        final field = t.widget<OutlinedButton>(key(id));
        final colors = Theme.of(t.element(key(id))).colorScheme;
        expect(
          field.style!.backgroundColor!.resolve({}),
          colors.surfaceContainerLow,
        );
        expect(field.style!.side!.resolve({})!.color, colors.outlineVariant);
      }

      void expectSelectedOption(String id) {
        final option = t.widget<MenuItemButton>(key(id));
        final colors = Theme.of(t.element(key(id))).colorScheme;
        expect(
          option.style!.backgroundColor!.resolve({}),
          colors.primary.withValues(alpha: .08),
        );
        expect(option.style!.minimumSize!.resolve({})!.height, 44);
        expect(
          find.descendant(of: key(id), matching: find.byIcon(Icons.check)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: key(id), matching: find.byType(Text)),
          findsOneWidget,
        );
      }

      Future<void> tap(Finder f) async {
        if (f.hitTestable().evaluate().isEmpty) {
          await t.ensureVisible(f);
          await t.pumpAndSettle();
        }
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap(find.text('打开'));
      final footer = t.getRect(find.text('应用设置'));
      expect(find.text('批次与去重'), findsOneWidget);
      await tap(key('draw-sceneMemeMode'));
      final up = t.getRect(key('draw-sceneMemeMode-option-normal'));
      final bottom = t.getRect(key('draw-sceneMemeMode'));
      expect(bottom.top - up.bottom, inInclusiveRange(4.0, 14.0));
      expect(up.width, closeTo(bottom.width, 2));
      expectAssistantField('draw-sceneMemeMode');
      expectSelectedOption('draw-sceneMemeMode-option-normal');
      expect(find.text('按默认权重参与抽取'), findsNothing);
      await tap(key('draw-sceneMemeMode-option-off'));
      expectAssistantField('draw-materialScope');
      await tap(key('draw-materialScope'));
      expectSelectedOption('draw-materialScope-option-common');
      expect(find.text('从常用精选素材中抽取'), findsNothing);
      await tap(key('draw-materialScope-option-common'));
      expect(t.getRect(find.text('应用设置')), footer);
      await tap(find.text('委托文字'));
      await tap(key('draw-presetId'));
      final top = t.getRect(key('draw-presetId'));
      final down = t.getRect(key('draw-presetId-option-brief'));
      expect(down.top - top.bottom, inInclusiveRange(4.0, 14.0));
      expect(down.left, closeTo(top.left, 2));
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(key('draw-presetId-option-brief'), findsNothing);
      expect(key('draw-presetId'), findsOneWidget);
      await tap(key('draw-presetId'));
      await tap(key('draw-presetId-option-story'));
      await tap(find.text('分类范围'));
      await t.enterText(find.byType(TextField), '油灯');
      await t.pumpAndSettle();
      expect(find.text('室内'), findsOneWidget);
      await tap(key('draw-family-场景'));
      expectSelectedOption('draw-family-场景-option-normal');
      await tap(key('draw-family-场景-option-required'));
      expectAssistantField('draw-family-场景');
      final row = t.getRect(key('draw-row-indoor'));
      expect(
        row.left,
        lessThanOrEqualTo(t.getRect(find.byType(Checkbox).first).left),
      );
      expect(
        row.right,
        greaterThanOrEqualTo(t.getRect(key('draw-category-indoor')).right),
      );
      await tap(key('draw-category-indoor'));
      expectSelectedOption('draw-category-indoor-option-normal');
      await tap(key('draw-category-indoor-option-preferred'));
      expectAssistantField('draw-category-indoor');
      await tap(find.text('应用设置'));
      expect(saved!['categories']['indoor']['preferred'], isTrue);
      expect(saved!['families']['场景']['required'], isTrue);
      expect(saved!['sceneMemeMode'], 'off');
      expect(saved!['presetId'], 'story');
      expect(current['sceneMemeMode'], 'normal');
      expect(current['families'], isNull);

      await tap(find.text('打开'));
      await tap(find.text('恢复默认'));
      await tap(find.text('取消'));
      expect(saved, isNull);
      expect(current['batchCount'], 8);
      await tap(find.text('打开'));
      await tap(find.text('按分类定量'));
      expect(find.textContaining('定量 2 项 · 8 张'), findsWidgets);
      await tap(find.text('去调整分类'));
      await tap(find.text('恢复默认'));
      await tap(find.text('应用设置'));
      expect(saved!['mode'], 'mixed');
      expect(saved!['batchCount'], 6);
      expect(saved!['themeCount'], 2);
      expect(saved!['visualCount'], 1);
      expect(saved!['varyBatch'], isTrue);
      expect(saved!['categories']['indoor']['materialIds'], isNull);
      expect(saved!['categories']['restricted']['enabled'], isFalse);
      expect(saved!['selected'], ['oc']);
      expect(saved!['materialLanguage'], 'en');
      expect(saved!['note'], '保留这句');
      expect(current['categories']['indoor']['materialIds'], ['room']);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'category controls preserve dormant values and cancel discards the edit',
    (t) async {
      t.view.physicalSize = const Size(440, 820);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final current = <String, dynamic>{
        'materialScope': 'common',
        'batchCount': 6,
        'mode': 'mixed',
        'sceneMemeMode': 'rare',
        'families': {
          '场景': {'required': true},
        },
        'categories': {
          'indoor': {
            'enabled': true,
            'required': true,
            'weight': 7,
            'count': 2,
            'materialIds': ['room'],
          },
        },
        'presetId': 'brief',
        'materialLanguage': 'zh',
        'note': '原备注',
      };
      final catalog = <String, dynamic>{
        'categories': [
          {'id': 'indoor', 'name': '室内', 'family': '场景'},
        ],
        'presets': [
          {'id': 'brief', 'name': '清单'},
        ],
      };
      IdeaRow? saved;
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (c) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  saved = await chooseManualSettings(c, current, catalog, {
                    'indoor': ['房间'],
                  });
                },
                child: const Text('打开'),
              ),
            ),
          ),
        ),
      );
      Future<void> tap(Finder target) async {
        await t.ensureVisible(target);
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await tap(find.text('打开'));
      await tap(find.text('分类范围').first);
      await tap(find.text('场景'));
      await tap(find.text('整组停用'));
      await tap(find.text('取消'));
      expect(saved, isNull);
      expect(current['categories']['indoor']['enabled'], true);
      await tap(find.text('打开'));
      await tap(find.text('按分类定量'));
      await tap(find.text('分类范围').first);
      await tap(find.text('场景'));
      await tap(find.text('室内').first);
      await tap(find.byTooltip('增加每张抽几项'));
      await tap(find.text('委托文字').first);
      expect(find.text('原备注'), findsOneWidget);
      await tap(find.text('应用设置'));
      expect(saved!['mode'], 'category');
      expect(saved!['categories']['indoor'], {
        'enabled': true,
        'required': true,
        'weight': 7,
        'count': 3,
        'materialIds': ['room'],
      });
      expect(current['categories']['indoor']['count'], 2);
      expect(t.takeException(), isNull);
    },
  );
}
