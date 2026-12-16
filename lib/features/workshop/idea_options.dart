import 'package:flutter/material.dart';
import 'draw_setting_controls.dart';
import 'idea_cast_controls.dart';
import 'idea_workspace.dart';
import 'star_cast_picker.dart';
import 'workshop_select.dart';
import 'rule_picker.dart';
import 'rule_summary.dart';

Future<IdeaRow?> chooseIdeaOptions(
  BuildContext context,
  IdeaRow current,
  List<IdeaRow> rules,
  List<IdeaRow> roles, [
  List<IdeaRow> models = const [],
  List<IdeaRow> categories = const [],
  IdeaRow materialNames = const {},
]) {
  final result = {...current};
  final roster = {for (final role in roles) role['id'] as String: role};
  var cast = (current['cast'] as List)
      .cast<String>()
      .where(roster.containsKey)
      .toList();
  var useCast = current['noCast'] == true
      ? 'none'
      : current['randomCast'] == true
      ? 'random'
      : cast.isEmpty
      ? 'rule'
      : 'fixed';
  var randomGirls = current['randomGirls'] == true;
  var randomCount = current['randomCount'] as int? ?? 1;
  var rule = rules.where((r) => r['id'] == current['preset']).firstOrNull;
  return showDialog<IdeaRow>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, update) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final help = theme.textTheme.bodySmall?.copyWith(
          color: colors.onSurfaceVariant,
        );
        final restricted = usesRestricted(rule?['settings']);
        final scope = restricted
            ? 'reviewed'
            : (result['scope'] as String?) ?? '';
        Widget modelField(String label, String key, String hint) {
          final value = result[key] as String? ?? '';
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(label, style: theme.textTheme.labelMedium),
              const SizedBox(height: 5),
              WorkshopSelect<String>(
                id: 'workshop-model-$key',
                value: value,
                choices: {
                  '': '跟随当前助手',
                  if (value.isNotEmpty && !models.any((r) => r['id'] == value))
                    value: '已选模型暂不可用',
                  for (final x in models)
                    x['id'] as String: x['name'] as String,
                },
                onChanged: (v) => update(() => result[key] = v),
              ),
              const SizedBox(height: 3),
              Text(hint, style: help),
            ],
          );
        }

        final count = rule?['settings']?['count'] as int?;
        final designing = rule?['id'] == designRuleId;
        final eligible = roles
            .where((r) => !randomGirls || r['genderHint'] == 'girl')
            .map(castIdentity)
            .toSet()
            .length;
        final needed = count ?? randomCount;
        final duplicate =
            cast.map((id) => castIdentity(roster[id]!)).toSet().length <
            cast.length;
        final invalidCast =
            cast.isEmpty ||
            duplicate ||
            (count != null && cast.length != count) ||
            cast.length > 6;
        Widget group(List<Widget> children) => SettingCard(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ],
        );
        return AlertDialog(
          backgroundColor: settingsBackground(theme),
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          title: const Text('抽牌设置'),
          contentPadding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          content: SizedBox(
            width: 570,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('抽取规则', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 6),
                  SettingCard(
                    children: [
                      ListTile(
                        title: Text(rule?['name'] ?? '自由抽牌'),
                        subtitle: Text(
                          rules.isEmpty
                              ? '请先到「规则与模板」添加一条抽取规则。'
                              : rule == null
                              ? '从多套规则中挑选合适的组合，最多出 3 张牌。'
                              : [
                                  ?ruleCaption(rule!['settings']['direction']),
                                  ruleSummary(
                                    rule!['settings'],
                                    categories,
                                    batch: false,
                                  ),
                                  ...ruleCategories(
                                    rule!['settings'],
                                    categories,
                                    summarize: true,
                                    materialNames: materialNames,
                                  ),
                                ].join(' · '),
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(
                          Icons.unfold_more_rounded,
                          size: 20,
                        ),
                        onTap: rules.isEmpty
                            ? null
                            : () async {
                                final choice = await chooseDrawRule(
                                  context,
                                  rules,
                                  categories,
                                  rule?['id'] ?? '',
                                  ai: true,
                                  materialNames: materialNames,
                                );
                                if (choice != null && context.mounted) {
                                  update(
                                    () => rule = choice['id'] == ''
                                        ? null
                                        : choice,
                                  );
                                }
                              },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text('素材范围', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 6),
                  group([
                    if (restricted)
                      const Text('全部已审核 · 限制题材仅在指定规则时抽取')
                    else
                      SegmentedButton<String>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: '', label: Text('两种都试')),
                          ButtonSegment(value: 'common', label: Text('常用精选')),
                          ButtonSegment(
                            value: 'reviewed',
                            label: Text('全部已审核'),
                          ),
                        ],
                        selected: {scope},
                        onSelectionChanged: (s) =>
                            update(() => result['scope'] = s.first),
                      ),
                    if (!restricted) ...[
                      const SizedBox(height: 6),
                      Text(
                        [
                          switch (scope) {
                            'common' => '只从标为「常用精选」的素材中抽取。',
                            'reviewed' => '包括常用精选和其他已审核素材。',
                            _ => '分别尝试常用精选和全部已审核素材，再比较结果。',
                          },
                          if (rule != null &&
                              expandsReviewed(rule!['settings']))
                            expandedScopeHint
                          else if (rule != null &&
                              hasMaterialLimits(rule!['settings']))
                            '仍按规则限定的素材抽取。',
                        ].join(),
                        style: help,
                      ),
                    ],
                  ]),
                  const SizedBox(height: 14),
                  if (designing)
                    const Text('每张牌都是新角色，不使用已有 OC。')
                  else ...[
                    Text('角色', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 6),
                    group([
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SegmentedButton<String>(
                          key: const ValueKey('star-cast-mode'),
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(value: 'rule', label: Text('按规则')),
                            ButtonSegment(
                              value: 'random',
                              label: Text('随机 OC'),
                            ),
                            ButtonSegment(value: 'fixed', label: Text('指定 OC')),
                            ButtonSegment(value: 'none', label: Text('不使用 OC')),
                          ],
                          selected: {useCast},
                          onSelectionChanged: (s) =>
                              update(() => useCast = s.first),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (useCast == 'random') ...[
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (count == null) ...[
                              const Text('出场人数'),
                              DropdownButton<int>(
                                key: const ValueKey('star-random-count'),
                                value: randomCount,
                                isDense: true,
                                items: [
                                  for (var i = 1; i <= 6; i++)
                                    DropdownMenuItem(
                                      value: i,
                                      child: Text('$i 人'),
                                    ),
                                ],
                                onChanged: (v) =>
                                    update(() => randomCount = v!),
                              ),
                            ] else
                              Text('预设需要 $count 人'),
                            FilterChip(
                              label: const Text('只抽女孩'),
                              selected: randomGirls,
                              onSelected: (v) => update(() => randomGirls = v),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          eligible < needed
                              ? '符合条件的 OC 只有 $eligible 位，当前需要 $needed 位。请调整人数或筛选。'
                              : '可抽 $eligible 位 OC。同一角色的不同形态算一位，同批优先换人。',
                          style: eligible < needed
                              ? help?.copyWith(color: colors.error)
                              : help,
                        ),
                      ] else if (useCast == 'fixed')
                        StarCastPicker(
                          roster: roster,
                          selected: cast,
                          requiredCount: count,
                          duplicate: duplicate,
                          onChanged: (ids) => update(() => cast = ids),
                        )
                      else
                        Text(
                          useCast == 'none'
                              ? '只保留规则中的人数，不从角色库抽取。'
                              : restricted
                              ? '这套规则默认不抽 OC。选择「随机 OC」或「指定 OC」可以更改。'
                              : '使用预设的人数和角色库设置。预设未指定时，沿用手动抽取的设置。',
                          style: help,
                        ),
                    ]),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: result['note'],
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: '创作偏好（可选）',
                      hintText: '例如雨后的街角，想看人物之间的互动',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (v) => result['note'] = v,
                  ),
                  const SizedBox(height: 6),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    shape: const Border(),
                    title: Text('模型与回复', style: theme.textTheme.titleSmall),
                    subtitle: Text(
                      ['planner', 'writer'].every((k) => result[k] == '')
                          ? '抽牌和写词都跟随当前助手'
                          : '已单独选择模型',
                      style: help,
                    ),
                    childrenPadding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      modelField(
                        '抽卡模型',
                        'planner',
                        '通常请求 3 次。算上角色核对、补抽和重试，每批最多请求 7 次。',
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('抽卡使用流式回复'),
                        subtitle: const Text('仅影响抽牌，实际接收方式由接口决定。'),
                        value: result['plannerStream'] == true,
                        onChanged: (v) =>
                            update(() => result['plannerStream'] = v),
                      ),
                      const SizedBox(height: 10),
                      modelField(
                        '写词模型',
                        'writer',
                        '写词填入画布或直接出图时使用。写词模型可能按用量计费。',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed:
                  !designing &&
                      ((useCast == 'fixed' && invalidCast) ||
                          (useCast == 'random' && eligible < needed))
                  ? null
                  : () => Navigator.pop(context, {
                      ...result,
                      'scope': scope,
                      'preset': rule?['id'] ?? '',
                      'noCast': useCast == 'none',
                      'randomCast': useCast == 'random',
                      'randomGirls': randomGirls,
                      'randomCount': randomCount,
                      'cast': useCast == 'fixed' ? cast : <String>[],
                    }),
              child: const Text('应用'),
            ),
          ],
        );
      },
    ),
  );
}
