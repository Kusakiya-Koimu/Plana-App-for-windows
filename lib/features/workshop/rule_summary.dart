import 'idea_workspace.dart';
import 'material_labels.dart';

String groupLabel(String? group) => group == 'visual' ? '画面' : '内容';

bool usesRestricted(IdeaRow? settings) =>
    settings?['categories']?['restricted']?['enabled'] == true;

int drawTarget(IdeaRow settings, List<IdeaRow> categories, String group) {
  if (settings['mode'] != 'category') return settings['${group}Count'] ?? 2;
  var total = 0;
  for (final c in categories) {
    final cfg = settings['categories']?[c['id']];
    if ((c['group'] ?? 'theme') == group &&
        c['randomizable'] != false &&
        cfg?['enabled'] == true) {
      total += (cfg['count'] ?? 1) as int;
    }
  }
  return total;
}

String ruleSummary(
  IdeaRow settings,
  List<IdeaRow> categories, {
  bool batch = true,
}) => [
  for (final g in ['theme', 'visual'])
    '${groupLabel(g)} ${drawTarget(settings, categories, g)}',
  if (batch && settings['batchCount'] != null) '${settings['batchCount']} 张',
].join(' · ');

bool hasMaterialLimits(IdeaRow settings) =>
    (settings['categories'] as IdeaRow? ?? {}).values.any(
      (c) => c['enabled'] == true && c['materialIds'] != null,
    );

String ruleGroupName(String name) {
  final split = name.indexOf('·');
  return split <= 0 ? '我的规则' : name.substring(0, split).trim();
}

String ruleTitle(String name, String group) {
  final split = name.indexOf('·');
  return group.isNotEmpty && split > 0
      ? name.substring(split + 1).trim()
      : name;
}

Iterable<String> ruleMaterialTerms(IdeaRow settings, IdeaRow names) sync* {
  for (final c in (settings['categories'] as IdeaRow? ?? {}).values) {
    if (c['enabled'] != true) continue;
    for (final id in c['materialIds'] ?? const []) {
      if (names[id] case final String name) {
        yield name;
        yield workshopLabel(name);
      }
    }
  }
}

List<String> ruleCategories(
  IdeaRow settings,
  List<IdeaRow> categories, {
  String? group,
  IdeaRow materialNames = const {},
  IdeaRow available = const {},
  bool summarize = false,
}) {
  final fixed = settings['mode'] == 'category';
  final labels = <String>[];
  final exact = <String>[];
  for (final c in categories) {
    final g = c['group'] ?? 'theme';
    if (group != null && g != group || c['randomizable'] == false) continue;
    final cfg = settings['categories']?[c['id']];
    if (cfg?['enabled'] != true) continue;
    final n = cfg['count'] ?? 1;
    if (fixed ? n == 0 : settings['${g}Count'] == 0) continue;
    if (!fixed && summarize && cfg['required'] != true) continue;
    if (summarize) {
      final info = available[c['id']];
      final ids = cfg['materialIds'] as List?;
      final String? name = info?['active'] == true && info['count'] == 1
          ? (info['examples'] as List?)?.firstOrNull
          : ids?.length == 1
          ? materialNames[ids!.single]
          : null;
      if (name != null) {
        exact.add(workshopLabel(name));
        continue;
      }
    }
    labels.add(fixed && n > 1 ? '${c['name']} ×$n' : c['name']);
  }
  if (!fixed && summarize) {
    for (final entry in (settings['families'] as IdeaRow? ?? {}).entries) {
      if (entry.value['required'] != true) continue;
      if (group == null ||
          categories.any(
            (c) => c['family'] == entry.key && c['group'] == group,
          )) {
        labels.add('${entry.key}任选');
      }
    }
  }
  if (!summarize) return labels;
  return [
    if (exact.isNotEmpty) '固定 ${exact.join('、')}',
    if (labels.isNotEmpty)
      "${fixed ? '固定' : '必抽'} ${labels.take(5).join('、')}${labels.length > 5 ? ' 等 ${labels.length} 类' : ''}",
  ];
}
