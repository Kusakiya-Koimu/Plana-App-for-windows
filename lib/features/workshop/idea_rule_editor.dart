import 'package:flutter/material.dart';
import 'idea_workspace.dart';
import 'workshop_select.dart';
import 'workshop_form.dart';
import 'draw_setting_controls.dart';
import 'idea_cast_controls.dart';
import 'material_labels.dart';
import 'rule_summary.dart';

class DrawCount extends StatelessWidget {
  const DrawCount(
    this.label,
    this.value,
    this.onChanged, {
    super.key,
    this.min = 0,
    required this.max,
    this.compact = false,
  });
  final String label;
  final int value, min, max;
  final bool compact;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) {
    final stepper = DrawStepper(label, value, onChanged, min: min, max: max);
    if (compact) return stepper;
    return Row(
      children: [
        Expanded(child: Text(label)),
        stepper,
      ],
    );
  }
}

class IdeaRuleEditor extends StatefulWidget {
  const IdeaRuleEditor({
    super.key,
    required this.settings,
    required this.categories,
    this.showCastControls = true,
    this.showCategories = true,
    this.onChanged,
  });
  final bool showCastControls, showCategories;
  final IdeaRow settings;
  final List<IdeaRow> categories;
  final VoidCallback? onChanged;
  @override
  State<IdeaRuleEditor> createState() => _IdeaRuleEditorState();
}

class _IdeaRuleEditorState extends State<IdeaRuleEditor> {
  IdeaRow get s => widget.settings;
  void change(IdeaRow patch) {
    setState(() => s.addAll(patch));
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final mixed = s['mode'] != 'category', theme = Theme.of(context);
    final selectable = widget.categories.where(
      (c) => c['randomizable'] != false,
    );
    final active = selectable
        .where((c) => s['categories']?[c['id']]?['enabled'] == true)
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        WorkshopFormCard(
          children: [
            if (widget.showCastControls)
              IdeaCastControls(settings: s, onChanged: change),
            WorkshopSegments(
              value: mixed ? 'mixed' : 'category',
              choices: const {'mixed': '按总数随机', 'category': '按分类定量'},
              onChanged: (v) => change({'mode': v}),
            ),
            Text(
              mixed ? '先抽必选项，其余按权重抽。' : '每个启用的分类都按指定数量抽取。可在下方调整每类项数。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (mixed) ...[
              DrawCount(
                '内容 · 人物、场景、物品等',
                s['themeCount'] ?? 2,
                (v) => change({'themeCount': v}),
                max: 30,
              ),
              DrawCount(
                '画面 · 构图、光影、配色等',
                s['visualCount'] ?? 2,
                (v) => change({'visualCount': v}),
                max: 30,
              ),
              SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                title: const Text('同一张内，每个小类最多抽一项'),
                value: s['distinctCategories'] == true,
                onChanged: (v) => change({'distinctCategories': v}),
              ),
            ] else
              Text(
                ruleSummary(s, widget.categories, batch: false),
                style: theme.textTheme.titleSmall,
              ),
          ],
        ),
        if (widget.showCategories) ...[
          Row(
            children: [
              Expanded(child: Text('分类范围', style: theme.textTheme.titleSmall)),
              Text(
                '已启用 $active / ${selectable.length} 类',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          CategoryRules(
            settings: s,
            categories: widget.categories,
            onChanged: () => change({}),
          ),
        ],
      ],
    );
  }
}

class CategoryRules extends StatefulWidget {
  const CategoryRules({
    super.key,
    required this.settings,
    required this.categories,
    this.available = const {},
    this.limits = const {},
    this.onChanged,
    this.onCandidates,
    this.initialGroup,
  });
  final String? initialGroup;
  final IdeaRow settings, available, limits;
  final List<IdeaRow> categories;
  final VoidCallback? onChanged;
  final ValueChanged<IdeaRow>? onCandidates;
  @override
  State<CategoryRules> createState() => _CategoryRulesState();
}

class _CategoryRulesState extends State<CategoryRules> {
  IdeaRow get s => widget.settings;
  bool get mixed => s['mode'] != 'category';
  IdeaRow get cats => s.putIfAbsent('categories', () => <String, dynamic>{});
  IdeaRow get families => s.putIfAbsent('families', () => <String, dynamic>{});
  IdeaRow config(IdeaRow c) =>
      cats[c['id']] ?? {'enabled': false, 'count': 1, 'weight': 1};
  late bool groupOnly = widget.initialGroup != null;
  late final opened = <String>{
    if (widget.initialGroup != null)
      for (final c in widget.categories)
        if (c['group'] == widget.initialGroup) 'family/${c['family'] ?? '其他'}',
  };
  var query = '', activeOnly = false;
  void change(VoidCallback update) {
    setState(update);
    widget.onChanged?.call();
  }

  void patch(IdeaRow c, IdeaRow values) =>
      cats[c['id']] = <String, dynamic>{...config(c), ...values};
  void enable(IdeaRow c, bool value) {
    final cfg = config(c);
    patch(c, {
      'enabled': value,
      if (!value) 'required': false,
      if (value && !mixed && cfg['count'] == 0) 'count': 1,
      if (value && mixed && cfg['weight'] == 0) 'weight': 1,
    });
    final family = c['family'] ?? '其他';
    if (!value &&
        families[family]?['required'] == true &&
        !widget.categories.any(
          (row) =>
              (row['family'] ?? '其他') == family &&
              config(row)['enabled'] == true,
        )) {
      families[family] = {...families[family] as IdeaRow, 'required': false};
    }
  }

  Widget priority(
    String id,
    IdeaRow cfg,
    ValueChanged<IdeaRow> save, {
    bool parent = false,
  }) {
    final v = cfg['required'] == true
        ? 'required'
        : cfg['preferred'] == true
        ? 'preferred'
        : 'normal';
    return SizedBox(
      width: parent ? 112 : 83,
      child: WorkshopSelect<String>(
        id: 'draw-${parent ? 'family' : 'category'}-$id',
        value: v,
        compact: true,
        choices: {
          'normal': '随机',
          'preferred': '优先',
          'required': parent ? '组内必抽' : '必抽',
        },
        onChanged: (k) => change(
          () => save({
            'required': k == 'required',
            'preferred': k == 'preferred',
          }),
        ),
      ),
    );
  }

  Widget category(IdeaRow c) {
    final id = c['id'] as String, cfg = config(c), on = cfg['enabled'] == true;
    final theme = Theme.of(context), cs = theme.colorScheme;
    final info = widget.available[id], count = info?['count'];
    String names(List? raw) =>
        raw?.cast<String>().map(workshopLabel).join('、') ?? '';
    final examples = names(info?['examples']);
    final limited = materialLimit(cfg, s['materialScope']);
    final expands = cfg['expandReviewed'] == true;
    final labels = names(widget.limits[id]);
    final more = opened.contains(id);
    final weight = cfg['weight'] as num? ?? 1;
    final purpose = cfg['purpose'] as String?;
    final purposes = <String>{
      ...?(c['purposes'] as List?)?.cast<String>(),
      ?purpose,
    };
    final hints = [
      if (purpose != null) '用途 · $purpose',
      if (expands)
        limited == null ? '已放开精选限定' : '精选限定 ${limited.length} 项'
      else if (limited != null)
        '限定 ${limited.length} 项',
      if (count != null && count != limited?.length) '可抽 $count 项',
      if (on && mixed && weight != 1) '权重 $weight',
      if (examples.isNotEmpty) examples,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key: ValueKey('draw-row-$id'),
          onTap: () => !on
              ? change(() => enable(c, true))
              : setState(() => more ? opened.remove(id) : opened.add(id)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(5, 3, 10, 3),
            child: Row(
              children: [
                Checkbox(
                  semanticLabel: '启用${c['name']}',
                  value: on,
                  onChanged: (v) => change(() => enable(c, v!)),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                c['name'],
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: on
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: on
                                      ? cs.onSurface
                                      : cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                            if (on)
                              Icon(
                                more ? Icons.expand_less : Icons.expand_more,
                                size: 16,
                                color: cs.onSurfaceVariant,
                              ),
                          ],
                        ),
                        if (hints.isNotEmpty)
                          Text(
                            hints.join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: count == 0 && on
                                  ? cs.error
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (on && mixed)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: priority(
                      id,
                      cfg,
                      (v) => patch(c, {...v, if (weight == 0) 'weight': 1}),
                    ),
                  ),
                if (on && !mixed)
                  DrawStepper(
                    '每张抽几项',
                    cfg['count'] ?? 1,
                    (v) => change(() => patch(c, {'count': v})),
                    max: 20,
                  ),
                if (widget.onCandidates != null)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: '查看${c['name']}候选',
                    onPressed: () => widget.onCandidates!(c),
                    icon: const Icon(Icons.manage_search, size: 19),
                  ),
              ],
            ),
          ),
        ),
        if (on && more)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (mixed) ...[
                  DrawCount(
                    '相对权重',
                    weight.toInt(),
                    (v) => change(() => patch(c, {'weight': v})),
                    max: 1000,
                  ),
                  Text(
                    '权重越高越容易抽到。优先会将权重乘以 3，必抽会占用一个名额。',
                    style: theme.textTheme.bodySmall,
                  ),
                ] else
                  Text(
                    '每张固定抽取 ${cfg['count'] ?? 1} 项',
                    style: theme.textTheme.bodySmall,
                  ),
                if (purposes.isNotEmpty && cfg['materialIds'] == null)
                  WorkshopSelect<String>(
                    id: 'draw-purpose-$id',
                    label: '素材用途',
                    value: purpose ?? '',
                    choices: {
                      '': '不限用途',
                      for (final name in purposes) name: '用途 · $name',
                    },
                    onChanged: (value) => change(() {
                      if (value.isEmpty) {
                        cats[id].remove('purpose');
                      } else {
                        patch(c, {'purpose': value});
                      }
                    }),
                  ),
                if (limited != null) ...[
                  Text(
                    labels.isNotEmpty
                        ? '仅从以下素材中抽取  $labels'
                        : '已限定 ${limited.length} 项素材，可在「手动抽取 → 抽取设置 → 分类范围」查看和调整。',
                    style: theme.textTheme.bodySmall,
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => change(() {
                        cats[id].remove('materialIds');
                        cats[id].remove('expandReviewed');
                      }),
                      child: const Text('解除限定'),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final groups = <String, List<IdeaRow>>{};
    for (final c in widget.categories.where(
      (c) => c['randomizable'] != false,
    )) {
      groups.putIfAbsent(c['family'] ?? '其他', () => []).add(c);
    }
    bool matches(IdeaRow c) {
      if (groupOnly && c['group'] != widget.initialGroup) return false;
      if (activeOnly && config(c)['enabled'] != true) return false;
      return query.isEmpty ||
          "${c['family']} ${c['name']} ${c['id']} ${config(c)['purpose'] ?? ''} ${widget.available[c['id']]?['examples'] ?? ''} ${widget.limits[c['id']] ?? ''}"
              .toLowerCase()
              .contains(query);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, bounds) {
            final search = TextField(
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(
                isDense: true,
                hintText: '搜索分类、大组或示例素材',
                prefixIcon: const Icon(Icons.search, size: 18),
                filled: true,
                fillColor: settingSurface(theme),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: cs.outlineVariant),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (v) => setState(() => query = v.trim().toLowerCase()),
            );
            Widget filter(
              String label,
              bool selected,
              ValueChanged<bool> toggle, {
              Widget? icon,
            }) => FilterChip(
              label: Text(label),
              avatar: icon,
              backgroundColor: settingSurface(theme),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              showCheckmark: false,
              selected: selected,
              onSelected: toggle,
            );
            final filters = Wrap(
              spacing: 8,
              children: [
                if (widget.initialGroup != null)
                  filter(
                    '只看${groupLabel(widget.initialGroup)}',
                    groupOnly,
                    (v) => setState(() => groupOnly = v),
                  ),
                filter(
                  '仅看已启用',
                  activeOnly,
                  (v) => setState(() => activeOnly = v),
                  icon: const Icon(Icons.filter_list, size: 16),
                ),
              ],
            );
            if (widget.initialGroup != null &&
                bounds.maxWidth < MediaQuery.textScalerOf(context).scale(500)) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [search, filters],
              );
            }
            return Row(
              spacing: 8,
              children: [
                Expanded(child: search),
                filters,
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        SettingCard(
          children: [
            SettingHint(
              mixed
                  ? '随机参与补位，优先提高机会，必抽至少一项。点小类名称可调整权重和素材限定。'
                  : '勾选小类，用右侧加减号调整每张抽取数量。',
            ),
          ],
        ),
        if (!groups.values.any((rows) => rows.any(matches)))
          const Padding(padding: EdgeInsets.all(18), child: Text('没有匹配的分类')),
        for (final entry in groups.entries.where((e) => e.value.any(matches)))
          Builder(
            builder: (context) {
              final group = entry.key,
                  rows = entry.value,
                  family = families[group] as IdeaRow? ?? {};
              final enabled = rows
                  .where((c) => config(c)['enabled'] == true)
                  .length;
              final active = rows
                  .where(
                    (c) =>
                        config(c)['enabled'] == true &&
                        (mixed
                            ? config(c)['required'] == true
                            : config(c)['count'] != 0),
                  )
                  .map((c) => c['name'])
                  .join('、');
              final expanded =
                  query.isNotEmpty || opened.contains('family/$group');
              return Padding(
                padding: const EdgeInsets.only(top: 10),
                child: SettingCard(
                  children: [
                    ListTile(
                      minTileHeight: 50,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 2,
                      ),
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              group,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: cs.primary.withValues(alpha: .08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 3,
                              horizontal: 8,
                            ),
                            child: Text(
                              '${groupLabel(rows.first['group'])} · $enabled/${rows.length}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: cs.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      subtitle:
                          active.isEmpty &&
                              (!mixed ||
                                  family['required'] != true &&
                                      family['preferred'] != true)
                          ? null
                          : Text(
                              [
                                if (mixed && family['required'] == true) '组内必抽',
                                if (mixed && family['preferred'] == true)
                                  '组内优先',
                                if (active.isNotEmpty)
                                  '${mixed ? '必抽' : '定量'} $active',
                              ].join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.primary,
                              ),
                            ),
                      trailing: Icon(
                        expanded ? Icons.expand_less : Icons.expand_more,
                      ),
                      onTap: () => setState(
                        () => expanded
                            ? opened.remove('family/$group')
                            : opened.add('family/$group'),
                      ),
                    ),
                    if (expanded) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Wrap(
                              children: [
                                TextButton(
                                  onPressed: enabled == rows.length
                                      ? null
                                      : () => change(() {
                                          for (final c in rows) {
                                            enable(c, true);
                                          }
                                        }),
                                  child: const Text('整组启用'),
                                ),
                                TextButton(
                                  onPressed:
                                      enabled == 0 && family['required'] != true
                                      ? null
                                      : () => change(() {
                                          for (final c in rows) {
                                            enable(c, false);
                                          }
                                          families[group] = {
                                            ...family,
                                            'required': false,
                                          };
                                        }),
                                  child: const Text('整组停用'),
                                ),
                              ],
                            ),
                            if (mixed && enabled > 0)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '整组',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  priority(
                                    group,
                                    family,
                                    (v) => families[group] = {...family, ...v},
                                    parent: true,
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      for (final c in rows.where(matches)) category(c),
                    ],
                  ],
                ),
              );
            },
          ),
        if (mixed)
          for (final name in families.keys.where(
            (k) =>
                !groups.containsKey(k) &&
                (families[k]['required'] == true ||
                    families[k]['preferred'] == true),
          ))
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('跨组规则 · $name'),
              trailing: priority(
                name,
                families[name],
                (v) => families[name] = {...families[name] as IdeaRow, ...v},
                parent: true,
              ),
            ),
      ],
    );
  }
}
