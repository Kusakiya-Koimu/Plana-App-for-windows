import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plana_app/core/store/app_stores.dart';
import 'package:plana_app/features/assistant/preset_rules.dart';
import 'package:plana_app/features/assistant/domain/image_model.dart';
import 'package:plana_app/features/generate/generate_state.dart';
import 'package:plana_app/features/workshop/idea_workspace_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'each draw follows the active rules, including switching and disabling',
    () async {
      final c = ProviderContainer(
        overrides: [appStoresProvider.overrideWithValue(AppStores.ephemeral())],
      );
      addTearDown(c.dispose);
      final family = rulesFamilyOf(
        agentImageModel(c.read(generateProvider).params.model),
      );
      final read = c.read(ideaWorkspaceProvider).readWriterPreset!;
      final builtin = await c.read(defaultRulesProvider(family).future);
      final initial = await read();
      expect(initial['name'], builtin.displayName);
      expect(initial['text'], contains(builtin.rules.first.content));
      final library = c.read(rulesLibraryProvider.notifier);
      await library.replace(
        'test',
        name: '切换测试',
        author: '',
        models: {family},
        rules: const [
          PresetRule(name: 'main', content: '原样保留   正文'),
          PresetRule(name: 'off', content: 'disabled', enabled: false),
          PresetRule(name: 'comic', content: 'comic only', when: 'mode:comic'),
        ],
        insertIfMissing: true,
        enableFor: family,
      );
      expect(await read(), {'name': '切换测试', 'text': '原样保留   正文'});
      await library.use(family, null);
      expect(await read(), {'name': '未启用预设', 'text': ''});
    },
  );
}
