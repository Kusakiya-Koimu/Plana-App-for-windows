import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../inspiration/public_tags.dart';
import '../inspiration/tag_library.dart';
import '../inspiration/tag_models.dart';
import '../inspiration/widgets/tag_card.dart';
import 'idea_cast_controls.dart';
import 'idea_workspace.dart';

class StarCastPicker extends ConsumerWidget {
  const StarCastPicker({
    super.key,
    required this.roster,
    required this.selected,
    required this.requiredCount,
    required this.duplicate,
    required this.onChanged,
  });

  final Map<String, IdeaRow> roster;
  final List<String> selected;
  final int? requiredCount;
  final bool duplicate;
  final ValueChanged<List<String>> onChanged;

  Future<void> _choose(BuildContext context) async {
    final ids = await pickWorkshopCast(
      context,
      roster.values.toList(),
      selected: selected,
      min: requiredCount ?? 1,
      max: requiredCount ?? 6,
    );
    if (context.mounted && ids != null) onChanged(ids);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final count = selected.length, limit = requiredCount ?? 6;
    final mismatch = requiredCount != null && count != limit;
    final message = roster.isEmpty
        ? '角色库中还没有可用的 OC，请先在灵感库添加角色。'
        : duplicate
        ? '同一角色只能选择一种形态。'
        : mismatch
        ? '当前规则需 $limit 位角色，已选 $count 位'
        : count == 0
        ? '已选 0 / $limit 位 · 至少选择 1 位'
        : '已选 $count / $limit 位 · 按顺序出场';
    final summary = Text(
      message,
      style: theme.textTheme.bodySmall?.copyWith(
        color: duplicate || (mismatch && count > 0)
            ? cs.error
            : cs.onSurfaceVariant,
      ),
    );
    final controls = Wrap(
      spacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton.tonalIcon(
          key: const ValueKey('star-quick-cast'),
          onPressed: roster.isEmpty ? null : () => _choose(context),
          icon: const Icon(Icons.grid_view_outlined, size: 16),
          label: Text(count == 0 ? '从快捷灵感库选择' : '更改角色'),
        ),
        if (count > 0)
          TextButton(onPressed: () => onChanged([]), child: const Text('清空')),
      ],
    );
    final entries = count == 0
        ? const <TagEntry>[]
        : ref.watch(tagLibraryProvider).value?.of(TagCategory.character) ??
              const <TagEntry>[];
    final byEntry = {for (final entry in entries) entry.id: entry};
    final covers = entries.any((entry) => entry.publicId != null)
        ? ref.watch(tagCoverPreviewsProvider(TagCategory.character))
        : const <String, String>{};
    Widget chip(int index, String id) {
      final role = roster[id]!;
      final name = role['displayName'] as String;
      final entry = byEntry[castEntryId(role)];
      return InputChip(
        key: ValueKey('star-oc-$id'),
        avatar: ClipOval(
          child: TagCardPreview(
            name: name,
            url: entry == null ? null : tagPreviewOf(entry, covers),
            decodeWidth: 32,
            alignment: const Alignment(0, -.55),
          ),
        ),
        label: Text(
          '${index + 1} · $name',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        shape: const StadiumBorder(),
        backgroundColor: cs.primary.withValues(alpha: .06),
        side: BorderSide(color: cs.primary.withValues(alpha: .24)),
        deleteIcon: const Icon(Icons.close, size: 16),
        deleteButtonTooltipMessage: '移除$name',
        onDeleted: () => onChanged([...selected]..removeAt(index)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 410 ||
                MediaQuery.textScalerOf(context).scale(14) > 18) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [summary, const SizedBox(height: 4), controls],
              );
            }
            return Row(
              children: [
                Expanded(child: summary),
                const SizedBox(width: 8),
                controls,
              ],
            );
          },
        ),
        if (count > 0) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final (i, id) in selected.indexed) chip(i, id)],
          ),
        ],
      ],
    );
  }
}
