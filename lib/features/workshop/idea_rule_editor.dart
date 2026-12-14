import 'package:flutter/material.dart';
import 'idea_workspace.dart';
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
    final style = IconButton.styleFrom(
      visualDensity: VisualDensity.compact,
      minimumSize: const Size.square(32),
    );
    return Row(
      mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (!compact) Expanded(child: Text(label)),
        IconButton(
          tooltip: '减少$label',
          style: style,
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove, size: 17),
        ),
        SizedBox(
          width: 30,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        IconButton(
          tooltip: '增加$label',
          style: style,
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add, size: 17),
        ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showCastControls)
          IdeaCastControls(settings: s, onChanged: change),
        Text('每张抽什么', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: 'mixed', label: Text('按总数随机')),
            ButtonSegment(value: 'category', label: Text('按分类定量')),
          ],
          selected: {mixed ? 'mixed' : 'category'},
          onSelectionChanged: (v) => change({'mode': v.first}),
        ),
        const SizedBox(height: 10),
        Text(
          mixed ? '先抽必选项，其余按权重抽。' : '每个启用的分类都按指定数量抽取。去「分类范围」调整每类项数。',
          style: theme.textTheme.bodySmall,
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
            title: const Text('同一张内，每个小类最多抽一项'),
            value: s['distinctCategories'] == true,
            onChanged: (v) => change({'distinctCategories': v}),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              ruleSummary(s, widget.categories, batch: false),
              style: theme.textTheme.titleSmall,
            ),
          ),
        if (widget.showCategories) ...[
          const Divider(),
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
  final IdeaRow settings, available, limits;
  final List<IdeaRow> categories;
  final VoidCallback? onChanged;
  final ValueChanged<IdeaRow>? onCandidates;
  final String? initialGroup;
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
    IdeaRow cfg,
    ValueChanged<IdeaRow> save, {
    bool parent = false,
  }) {
    final v = cfg['required'] == true
        ? 'required'
        : cfg['preferred'] == true
        ? 'preferred'
        : 'normal';
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: v,
        isDense: true,
        borderRadius: BorderRadius.circular(12),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: v == 'normal'
              ? Theme.of(context).colorScheme.onSurfaceVariant
              : Theme.of(context).colorScheme.primary,
        ),
        items: [
          const DropdownMenuItem(value: 'normal', child: Text('随机')),
          const DropdownMenuItem(value: 'preferred', child: Text('优先')),
          DropdownMenuItem(
            value: 'required',
            child: Text(parent ? '组内必抽' : '必抽'),
          ),
        ],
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
    final limited = cfg['materialIds'] as List?;
    final labels = names(widget.limits[id]);
    final more = opened.contains(id);
    final weight = cfg['weight'] as num? ?? 1;
    final hints = [
      if (limited != null) '限定 ${limited.length} 项',
      if (count != null && count != limited?.length) '可抽 $count 项',
      if (on && mixed && weight != 1) '权重 $weight',
      if (examples.isNotEmpty) examples,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: on ? cs.surfaceContainerLowest : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Checkbox(
                  semanticLabel: '启用${c['name']}',
                  value: on,
                  onChanged: (v) => change(() => enable(c, v!)),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => !on
                        ? change(() => enable(c, true))
                        : setState(
                            () => more ? opened.remove(id) : opened.add(id),
                          ),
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
                ),
                if (on && mixed)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: priority(
                      cfg,
                      (v) => patch(c, {...v, if (weight == 0) 'weight': 1}),
                    ),
                  ),
                if (on && !mixed)
                  DrawCount(
                    '每张抽几项',
                    cfg['count'] ?? 1,
                    (v) => change(() => patch(c, {'count': v})),
                    max: 20,
                    compact: true,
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
                          onPressed: () =>
                              change(() => cats[id].remove('materialIds')),
                          child: const Text('解除限定'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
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
          "${c['family']} ${c['name']} ${c['id']}".toLowerCase().contains(
            query,
          );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  isDense: true,
                  hintText: '搜索分类',
                  prefixIcon: Icon(Icons.search, size: 19),
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) =>
                    setState(() => query = v.trim().toLowerCase()),
              ),
            ),
            const SizedBox(width: 8),
            if (widget.initialGroup != null) ...[
              FilterChip(
                label: Text('只看${groupLabel(widget.initialGroup)}'),
                showCheckmark: false,
                selected: groupOnly,
                onSelected: (v) => setState(() => groupOnly = v),
              ),
              const SizedBox(width: 8),
            ],
            FilterChip(
              label: const Text('已启用'),
              showCheckmark: false,
              selected: activeOnly,
              onSelected: (v) => setState(() => activeOnly = v),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          mixed ? '随机参与补位，优先提高机会，必抽至少一项。点小类名可调权重。' : '勾选小类，用加减号调整每张抽取数量。',
          style: theme.textTheme.bodySmall?.copyWith(
            color: cs.onSurfaceVariant,
          ),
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
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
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
                        Text(
                          '${groupLabel(rows.first['group'])} · $enabled/${rows.length}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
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
                              if (mixed && family['preferred'] == true) '组内优先',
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
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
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
                          onPressed: enabled == 0 && family['required'] != true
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
                        if (mixed && enabled > 0) ...[
                          const Text('整组'),
                          priority(
                            family,
                            (v) => families[group] = {...family, ...v},
                            parent: true,
                          ),
                        ],
                      ],
                    ),
                    for (final c in rows.where(matches)) category(c),
                  ],
                  Divider(height: 1, color: cs.outlineVariant),
                ],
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
                families[name],
                (v) => families[name] = {...families[name] as IdeaRow, ...v},
                parent: true,
              ),
            ),
      ],
    );
  }
}
