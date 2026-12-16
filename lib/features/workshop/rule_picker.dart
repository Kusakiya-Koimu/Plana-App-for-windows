import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'idea_workspace.dart';
import 'workshop_select.dart';
import 'rule_summary.dart';

Future<IdeaRow?> chooseDrawRule(
  BuildContext context,
  List<IdeaRow> rules,
  List<IdeaRow> categories,
  String selected, {
  bool ai = false,
  GlobalKey? anchor,
  IdeaRow materialNames = const {},
}) {
  final groups = <String, int>{};
  final keywords = <String, String>{};
  final core = <String, String>{};
  for (final r in rules) {
    final group = ruleGroupName(r['name']);
    groups[group] = (groups[group] ?? 0) + 1;
    final cfg = r['settings'] as IdeaRow? ?? {};
    core[r['id']] = ruleCategories(
      cfg,
      categories,
      summarize: true,
    ).join(' ').toLowerCase();
    keywords[r['id']] = [
      r['name'],
      if (cfg['direction'] case final String cue) ...[cue, ?ruleCaption(cue)],
      ...ruleCategories(cfg, categories),
      ...ruleMaterialTerms(cfg, materialNames),
    ].join(' ').toLowerCase();
  }
  var filter = '', query = '';
  final anchored = anchor != null;
  return showDialog<IdeaRow>(
    context: context,
    barrierColor: anchored ? Colors.transparent : null,
    useSafeArea: !anchored,
    builder: (context) => StatefulBuilder(
      builder: (context, update) {
        final theme = Theme.of(context), colors = theme.colorScheme;
        final words = query.toLowerCase().split(RegExp(r'\s+'));
        final exact = <IdeaRow>[],
            mustDraw = <IdeaRow>[],
            optional = <IdeaRow>[];
        for (final r in rules) {
          if (filter.isNotEmpty && ruleGroupName(r['name']) != filter) continue;
          final id = r['id'];
          if (words.every((r['name'] as String).toLowerCase().contains)) {
            exact.add(r);
          } else if (words.every(core[id]!.contains)) {
            mustDraw.add(r);
          } else if (words.every(keywords[id]!.contains)) {
            optional.add(r);
          }
        }
        final shown = [...exact, ...mustDraw, ...optional];
        Widget groupButton(String name, int count) {
          final active = filter == name;
          return ListTile(
            key: ValueKey('rule-group-$name'),
            minTileHeight: 36,
            minVerticalPadding: 7,
            visualDensity: VisualDensity.compact,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            title: Text(
              name.isEmpty ? '全部' : name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: active
                  ? theme.textTheme.titleSmall
                  : theme.textTheme.bodyMedium,
            ),
            horizontalTitleGap: 4,
            trailing: Text('$count', style: theme.textTheme.labelMedium),
            selected: active,
            selectedTileColor: colors.secondaryContainer,
            onTap: () => update(() => filter = name),
          );
        }

        Widget rule(IdeaRow r) {
          final s = r['settings'] as IdeaRow? ?? {};
          final active = r['id'] == selected;
          final required = ruleCategories(
            s,
            categories,
            summarize: true,
            materialNames: materialNames,
          );
          final range = required.isEmpty
              ? ruleCategories(s, categories)
              : const <String>[];
          final details = [
            if (usesRestricted(s)) '仅限「全部已审核」',
            ...required,
            if (range.isNotEmpty)
              "随机范围  ${range.take(5).join('、')}${range.length > 5 ? ' 等 ${range.length} 类' : ''}",
            if (s['categories']?['cosplay']?['enabled'] == true)
              '仅主动选择，使用 OC 时只抽穿搭细节',
            if (s['count'] != null && !anchored) '${s['count']} 人',
            if (s['useOC'] != null && !ai && !anchored)
              s['useOC'] == true ? '使用 OC' : '不使用 OC',
          ];
          return Material(
            color: active
                ? colors.primaryContainer.withValues(alpha: .45)
                : colors.surfaceContainerLowest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
              side: BorderSide(
                color: active ? colors.primary : colors.outlineVariant,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: ValueKey('choose-rule-${r['id']}'),
              onTap: () => Navigator.pop(context, r),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (active)
                          Icon(Icons.check, size: 16, color: colors.primary),
                        Text(
                          ruleTitle(r['name'], filter),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ruleSummary(s, categories, batch: !ai && !anchored),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                    if (ruleCaption(s['direction']) case final cue?) ...[
                      const SizedBox(height: 5),
                      Text(
                        cue,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (details.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        details.join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }

        final content = Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 3),
                  const Icon(Icons.auto_stories_outlined, size: 17),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '选择抽取规则',
                      style: anchored
                          ? theme.textTheme.titleSmall
                          : theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    tooltip: '关闭',
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              TextField(
                autofocus: anchored,
                style: theme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: '搜规则、分类、限定素材或创作思路',
                  prefixIcon: const Icon(Icons.search, size: 17),
                  prefixIconConstraints: const BoxConstraints(minWidth: 36),
                  filled: true,
                  fillColor: colors.surfaceContainerHigh,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  isDense: true,
                ),
                onChanged: (v) => update(() => query = v.trim()),
              ),
              if (ai)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.auto_awesome_outlined),
                  title: const Text('自由抽牌'),
                  subtitle: const Text('从多套规则抽取，再挑选灵感'),
                  selected: selected.isEmpty,
                  onTap: () => Navigator.pop(context, <String, dynamic>{
                    'id': '',
                    'name': '自由抽牌',
                  }),
                ),
              const Divider(height: 16),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final list = shown.isEmpty
                        ? const Center(child: Text('没有匹配的规则，试试其他分类或关键词'))
                        : ListView.separated(
                            key: ValueKey((filter, query)),
                            itemCount: shown.length,
                            itemBuilder: (_, i) => rule(shown[i]),
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 6),
                          );
                    if (box.maxWidth < (anchored ? 420 : 590)) {
                      return Column(
                        children: [
                          WorkshopSelect<String>(
                            id: 'rule-category',
                            value: filter,
                            choices: {
                              '': '全部  ${rules.length}',
                              for (final e in groups.entries)
                                e.key: '${e.key}  ${e.value}',
                            },
                            onChanged: (v) => update(() => filter = v),
                          ),
                          const SizedBox(height: 6),
                          Expanded(child: list),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        SizedBox(
                          width: anchored ? box.maxWidth * .24 : 170,
                          child: Material(
                            color: Colors.transparent,
                            child: ListView(
                              children: [
                                groupButton('', rules.length),
                                for (final e in groups.entries)
                                  groupButton(e.key, e.value),
                              ],
                            ),
                          ),
                        ),
                        const VerticalDivider(width: 20),
                        Expanded(child: list),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
        if (anchor == null) {
          return Dialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 20,
            ),
            child: SizedBox(
              width: 830,
              height: math.min(660, MediaQuery.sizeOf(context).height * .86),
              child: content,
            ),
          );
        }
        return LayoutBuilder(
          builder: (context, bounds) {
            final button =
                anchor.currentContext?.findRenderObject() as RenderBox?;
            final rect = button != null && button.attached && button.hasSize
                ? button.localToGlobal(Offset.zero) & button.size
                : const Rect.fromLTWH(12, 12, 0, 0);
            final width = math.min(576.0, bounds.maxWidth - 20);
            final bottom =
                bounds.maxHeight - MediaQuery.viewInsetsOf(context).bottom - 10;
            final above = rect.top - 16;
            final below = bottom - rect.bottom - 6;
            final up = above > below && below < 505;
            final height = math.min(505.0, math.max(0.0, up ? above : below));
            final top = up ? rect.top - height - 6 : rect.bottom + 6;
            final left = rect.left.clamp(
              10.0,
              math.max(10.0, bounds.maxWidth - width - 10),
            );
            return Stack(
              children: [
                Positioned(
                  left: left.toDouble(),
                  top: top,
                  width: width,
                  height: height,
                  child: Material(
                    key: const ValueKey('manual-rule-popover'),
                    elevation: 10,
                    shadowColor: colors.shadow.withValues(alpha: .35),
                    color: colors.surfaceContainerLowest,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: colors.outlineVariant),
                    ),
                    child: content,
                  ),
                ),
              ],
            );
          },
        );
      },
    ),
  );
}
