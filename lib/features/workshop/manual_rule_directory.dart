import 'package:flutter/material.dart';

import 'idea_workspace.dart';
import 'rule_summary.dart';

/// Browse presets without leaving the current batch. The picker at the top
/// still provides full-text search and the detailed rule descriptions.
class ManualRuleDirectory extends StatefulWidget {
  const ManualRuleDirectory({
    super.key,
    required this.rules,
    required this.selected,
    required this.onChoose,
    required this.compact,
    this.group,
    this.clearGroup,
  });

  final List<IdeaRow> rules;
  final String? selected;
  final ValueChanged<String>? onChoose;
  final bool compact;
  final String? group;
  final VoidCallback? clearGroup;

  @override
  State<ManualRuleDirectory> createState() => _ManualRuleDirectoryState();
}

class _ManualRuleDirectoryState extends State<ManualRuleDirectory> {
  final _scroll = ScrollController();
  final _selectedRow = GlobalKey();
  final _expanded = <String>{};
  late bool _visible = !widget.compact;

  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void didUpdateWidget(ManualRuleDirectory oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.compact != widget.compact) _visible = !widget.compact;
    if (oldWidget.group != widget.group ||
        oldWidget.selected != widget.selected ||
        oldWidget.compact != widget.compact) {
      _reveal();
    }
  }

  void _reveal() {
    if (!_visible || widget.selected == null) return;
    final rule = widget.rules
        .where((r) => r['id'] == widget.selected)
        .firstOrNull;
    if (rule == null) return;
    _expanded.add(ruleGroupName(rule['name']));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _selectedRow.currentContext?.findRenderObject();
      if (!mounted || !_scroll.hasClients || row == null || !row.attached) {
        return;
      }
      // Only scroll the directory, never the outer page or the card grid.
      final position = _scroll.position;
      position.ensureVisible(
        row,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
      position.ensureVisible(
        row,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final groups = <String, List<IdeaRow>>{};
    for (final r in widget.rules) {
      (groups[ruleGroupName(r['name'])] ??= []).add(r);
    }
    final expanded = _expanded.isNotEmpty;
    final group = widget.group;
    final filtered = group == null ? null : groups[group];
    final heading = Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 5, 0),
      child: Row(
        children: [
          Text('规则目录', style: theme.textTheme.titleSmall),
          const SizedBox(width: 7),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: filtered == null
                  ? null
                  : Tooltip(
                      message: '返回全部分组',
                      child: Material(
                        color: cs.secondaryContainer,
                        borderRadius: BorderRadius.circular(15),
                        child: InkWell(
                          key: const ValueKey('manual-clear-group'),
                          borderRadius: BorderRadius.circular(15),
                          onTap: widget.clearGroup,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    group!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: cs.onSecondaryContainer,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 3),
                                Icon(
                                  Icons.close,
                                  size: 12,
                                  color: cs.onSecondaryContainer,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            '${filtered?.length ?? widget.rules.length} 条',
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          if (widget.compact)
            IconButton(
              tooltip: _visible ? '收起规则目录' : '展开规则目录',
              icon: Icon(
                _visible ? Icons.expand_less : Icons.expand_more,
                size: 18,
              ),
              onPressed: () => setState(() {
                _visible = !_visible;
                _reveal();
              }),
            )
          else if (filtered != null)
            const SizedBox(width: 6, height: 40)
          else
            IconButton(
              tooltip: expanded ? '收起全部分组' : '展开全部分组',
              icon: Icon(
                expanded ? Icons.unfold_less : Icons.unfold_more,
                size: 18,
              ),
              onPressed: () => setState(() {
                if (expanded) {
                  _expanded.clear();
                } else {
                  _expanded.addAll(groups.keys);
                }
              }),
            ),
        ],
      ),
    );
    if (!_visible) return heading;
    final body = Scrollbar(
      controller: _scroll,
      child: SingleChildScrollView(
        key: const ValueKey('manual-rule-scroll'),
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(5, 0, 5, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final group in groups.entries.where(
              (g) => filtered == null || g.key == widget.group,
            )) ...[
              if (filtered == null)
                _row(
                  key: ValueKey('manual-group-${group.key}'),
                  text: group.key,
                  icon: _expanded.contains(group.key)
                      ? Icons.expand_more
                      : Icons.chevron_right,
                  count: group.value.length,
                  selected:
                      !_expanded.contains(group.key) &&
                      group.value.any((r) => r['id'] == widget.selected),
                  onTap: () => setState(() {
                    if (!_expanded.remove(group.key)) _expanded.add(group.key);
                  }),
                ),
              if (filtered != null || _expanded.contains(group.key))
                for (final r in group.value)
                  KeyedSubtree(
                    key: r['id'] == widget.selected ? _selectedRow : null,
                    child: _row(
                      key: ValueKey("manual-preset-${r['id']}"),
                      text: ruleTitle(r['name'], group.key),
                      flat: filtered != null,
                      selected: r['id'] == widget.selected,
                      onTap: widget.onChoose == null
                          ? null
                          : () => widget.onChoose!(r['id']),
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
    return Column(
      mainAxisSize: widget.compact ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading,
        if (widget.compact)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 224),
            child: body,
          )
        else
          Expanded(child: body),
      ],
    );
  }

  Widget _row({
    required Key key,
    required String text,
    required bool selected,
    required VoidCallback? onTap,
    IconData? icon,
    int? count,
    bool flat = false,
  }) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final color = selected ? cs.primary : cs.onSurface;
    return Semantics(
      selected: selected,
      expanded: icon == null ? null : _expanded.contains(text),
      child: Material(
        key: key,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        color: selected ? cs.secondaryContainer : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: EdgeInsets.fromLTRB(
              icon == null && !flat ? 35 : 12,
              5,
              11,
              5,
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 16,
                    color: selected ? color : cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 7),
                ],
                Expanded(
                  child: Tooltip(
                    message: text,
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(color: color),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                if (count != null)
                  Text(
                    '$count',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: selected ? color : cs.onSurfaceVariant,
                    ),
                  )
                else if (selected)
                  Icon(Icons.check, size: 16, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
