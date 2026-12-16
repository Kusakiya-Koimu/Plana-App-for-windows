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

// 仅预设标记的精选清单可放宽。手选素材在两个范围内都生效。
List<String>? materialLimit(IdeaRow? rule, String? scope) =>
    scope == 'reviewed' && rule?['expandReviewed'] == true
    ? null
    : (rule?['materialIds'] as List?)?.cast<String>();

bool expandsReviewed(IdeaRow settings) =>
    (settings['categories'] as IdeaRow? ?? {}).values.any(
      (c) => c['enabled'] == true && c['expandReviewed'] == true,
    );

const expandedScopeHint = '全部已审核放开通用分类的精选范围，仍按用途、人数和手选清单筛选。';

bool hasMaterialLimits(IdeaRow settings) =>
    (settings['categories'] as IdeaRow? ?? {}).values.any(
      (c) =>
          c['enabled'] == true &&
          (c['materialIds'] != null || c['purpose'] != null),
    );

// 仅替换内置原文。编辑过的创作思路按用户填写的内容显示。
String? ruleCaption(String? direction) => switch (direction) {
  '' => null,
  '设计一位原创角色。每张牌提出一个新的人，先想性格或生活习惯，让它决定一处远看就认得出的轮廓和一处近看才发现的细节。委托中明确发型发色、面部辨识点、常穿的衣装和主色。画清人，动作自然，让造型显出性格，少铺背景。' =>
    '给新角色设计长相和穿搭。',
  '按指定人数安排人物，画清构思里的动作、视线和位置关系。用抽到的画面表现突出这一幕，有冲突时以构思为准。' => null,
  _ => direction,
};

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
    if (c['purpose'] case final String purpose) yield purpose;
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
      final ids = materialLimit(cfg, settings['materialScope']);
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
    final label = summarize ? cfg['purpose'] ?? c['name'] : c['name'];
    labels.add(fixed && n > 1 ? '$label ×$n' : label);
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
