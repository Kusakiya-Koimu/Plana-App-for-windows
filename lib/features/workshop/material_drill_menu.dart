import 'package:flutter/material.dart';

import '../assistant/widgets/desktop_settings_dropdown.dart';
import 'idea_workspace.dart';
import 'rule_summary.dart' show groupLabel;

typedef MaterialFamily = ({String group, String name});

MaterialFamily? _family(IdeaRow row) {
  final name = row['family'] as String?;
  if (name == null || name.isEmpty) return null;
  return (group: row['group'] as String, name: name);
}

String materialCategoryPath(IdeaRow c) =>
    '${groupLabel(c['group'])} › ${c['family'] ?? '其他'} › ${c['name']}';

class MaterialScope {
  const MaterialScope({this.active = false, this.family, this.category});
  final bool active;
  final MaterialFamily? family;
  final IdeaRow? category;

  Map<String, String> get categoryQuery => {
    if (category != null)
      'category': category!['id']
    else if (family != null) ...{
      'family': family!.name,
      'group': family!.group,
    },
  };

  IdeaRow get request => {if (active) 'activeOnly': true, ...categoryQuery};

  bool accepts(IdeaRow c) =>
      (category == null || category!['id'] == c['id']) &&
      (family == null || family == _family(c));

  String get label {
    if (active) return '当前规则';
    if (category != null) {
      final parent = _family(category!)?.name ?? groupLabel(category!['group']);
      return '$parent › ${category!['name']}';
    }
    if (family != null) {
      return '全部 › ${groupLabel(family!.group)} · ${family!.name}';
    }
    return '全部分类';
  }
}

class MaterialDrillMenu extends StatelessWidget {
  const MaterialDrillMenu({
    super.key,
    required this.scope,
    required this.categories,
    this.available = const {},
    this.library = false,
    required ValueChanged<MaterialScope> this.onChanged,
  }) : selectedIds = const [],
       onConfirm = null;

  const MaterialDrillMenu.multiple({
    super.key,
    required this.categories,
    required this.selectedIds,
    required ValueChanged<List<String>> this.onConfirm,
  }) : scope = const MaterialScope(),
       available = const {},
       library = true,
       onChanged = null;

  final MaterialScope scope;
  final List<IdeaRow> categories;
  final IdeaRow available;
  final bool library;
  final ValueChanged<MaterialScope>? onChanged;
  final List<String> selectedIds;
  final ValueChanged<List<String>>? onConfirm;
  bool get multiple => onConfirm != null;

  @override
  Widget build(BuildContext context) => DesktopSettingsMenu(
    id: multiple ? 'material-edit-categories' : 'material-category',
    label: '素材分类',
    // IconButton tooltips use the nearest overlay (the desktop tab or dialog).
    // Painting the menu in the root overlay would obscure them.
    useRootOverlay: false,
    prominent: library && !multiple,
    maxMenuHeight: library ? 430 : 280,
    leading: const Icon(Icons.layers_outlined, size: 18),
    summary: !multiple
        ? scope.label
        : selectedIds.isEmpty
        ? '选择素材分类'
        : '素材分类 · ${selectedIds.length}',
    menu: (height) => [
      SizedBox(
        height: height,
        child: TooltipTheme(
          data: TooltipTheme.of(context).copyWith(preferBelow: false),
          child: _DrillPanel(this, height),
        ),
      ),
    ],
  );
}

class _DrillPanel extends StatefulWidget {
  const _DrillPanel(this.menu, this.height);
  final MaterialDrillMenu menu;
  final double height;
  @override
  State<_DrillPanel> createState() => _DrillPanelState();
}

class _DrillPanelState extends State<_DrillPanel> {
  static const limit = 30;
  MaterialDrillMenu get menu => widget.menu;
  late final chosen = menu.selectedIds.toSet();
  final search = TextEditingController();
  late MaterialFamily? cursor = menu.scope.category == null
      ? menu.scope.family
      : _family(menu.scope.category!);

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void close() => MenuController.maybeOf(context)?.close();

  void toggle(String id) {
    if (!chosen.contains(id) && chosen.length >= limit) return;
    setState(() {
      if (!chosen.remove(id)) chosen.add(id);
    });
  }

  Widget option(
    String title,
    MaterialScope value, {
    String detail = '',
    IconData? icon,
    MaterialFamily? drill,
  }) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final id = value.category?['id'] as String?;
    final current = menu.multiple
        ? chosen.contains(id)
        : menu.scope.active == value.active &&
              menu.scope.family == value.family &&
              menu.scope.category?['id'] == id;
    final disabled =
        menu.multiple && id != null && !current && chosen.length >= limit;
    void enter() => setState(() {
      search.clear();
      cursor = drill;
    });
    void select() {
      if (!menu.multiple) {
        close();
        if (!current) menu.onChanged!(value);
      } else if (id != null) {
        toggle(id);
      } else {
        enter();
      }
    }

    return Material(
      color: current ? cs.primary.withValues(alpha: .08) : Colors.transparent,
      child: InkWell(
        onTap: disabled ? null : select,
        child: Row(
          children: [
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 16, color: cs.primary),
                      const SizedBox(width: 8),
                    ],
                    Expanded(child: Text(title)),
                    if (detail.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Text(
                        detail,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (menu.multiple && id != null)
                      Checkbox(
                        key: ValueKey('material-check-$id'),
                        value: current,
                        visualDensity: VisualDensity.compact,
                        onChanged: disabled ? null : (_) => select(),
                      )
                    else if (current) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.check, size: 18, color: cs.primary),
                    ],
                  ],
                ),
              ),
            ),
            if (drill != null)
              IconButton(
                key: ValueKey('material-enter-${drill.group}-${drill.name}'),
                tooltip: '查看${drill.name}的小类',
                style: IconButton.styleFrom(hoverColor: Colors.transparent),
                onPressed: enter,
                icon: const Icon(Icons.chevron_right, size: 19),
              ),
          ],
        ),
      ),
    );
  }

  Widget leaf(IdeaRow c, {bool fullPath = false}) {
    final info = menu.available[c['id']];
    return option(
      fullPath
          ? materialCategoryPath(c)
          : _family(c) == null
          ? '${groupLabel(c['group'])} · ${c['name']}'
          : c['name'],
      MaterialScope(category: c),
      detail: [
        if (menu.library && c['randomizable'] == false) '仅供查阅',
        if (info?['active'] == true) '已启用',
        if (info?['count'] != null) '${info['count']} 项',
      ].join(' · '),
    );
  }

  String groupCount(List<IdeaRow> items) {
    final count = items.where((c) => chosen.contains(c['id'])).length;
    return count > 0 ? '已选 $count / ${items.length}' : '${items.length} 类';
  }

  List<Widget> options(MaterialFamily? at) {
    final keyword = search.text.trim().toLowerCase();
    if (keyword.isNotEmpty) {
      final matches = menu.categories.where(
        (c) =>
            (at == null || _family(c) == at) &&
            materialCategoryPath(c).toLowerCase().contains(keyword),
      );
      return [
        if (matches.isEmpty)
          const Padding(padding: EdgeInsets.all(14), child: Text('没有匹配的分类')),
        for (final c in matches) leaf(c, fullPath: at == null),
      ];
    }
    if (at != null) {
      return [
        if (!menu.multiple) option('全部「${at.name}」', MaterialScope(family: at)),
        for (final c in menu.categories.where((c) => _family(c) == at)) leaf(c),
      ];
    }
    final groups = <MaterialFamily, List<IdeaRow>>{};
    for (final c in menu.categories) {
      final f = _family(c);
      if (f != null) (groups[f] ??= []).add(c);
    }
    return [
      if (!menu.library)
        option('当前规则（仅启用分类）', const MaterialScope(active: true)),
      if (!menu.multiple) option('全部分类', const MaterialScope()),
      if (menu.categories.isEmpty)
        const Padding(padding: EdgeInsets.all(14), child: Text('请先导入含分类的素材库')),
      for (final group in ['theme', 'visual'])
        if (menu.categories.any((c) => c['group'] == group)) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
            child: Text(
              '${groupLabel(group)}大组',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          for (final entry in groups.entries.where((e) => e.key.group == group))
            option(
              entry.key.name,
              MaterialScope(family: entry.key),
              detail: groupCount(entry.value),
              drill: entry.key,
              icon: group == 'theme'
                  ? Icons.category_outlined
                  : Icons.palette_outlined,
            ),
          for (final c in menu.categories.where(
            (c) => c['group'] == group && _family(c) == null,
          ))
            leaf(c),
        ],
    ];
  }

  Widget searchField() => Padding(
    padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
    child: TextField(
      controller: search,
      decoration: InputDecoration(
        hintText: '搜索大类或小类',
        isDense: true,
        prefixIcon: const Icon(Icons.search, size: 18),
        prefixIconConstraints: const BoxConstraints(minWidth: 34),
        suffixIcon: search.text.isEmpty
            ? null
            : IconButton(
                tooltip: '清除搜索',
                icon: const Icon(Icons.clear, size: 16),
                onPressed: () => setState(search.clear),
              ),
        suffixIconConstraints: const BoxConstraints(maxHeight: 36),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 10,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onChanged: (_) => setState(() {}),
    ),
  );

  Widget actions() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    child: Row(
      children: [
        Expanded(child: Text('已选 ${chosen.length} / $limit')),
        TextButton(onPressed: close, child: const Text('取消')),
        FilledButton(
          onPressed: chosen.isEmpty
              ? null
              : () {
                  close();
                  menu.onConfirm!(chosen.toList());
                },
          child: const Text('确定'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final at = cursor;
    final fixedSearch = menu.library && widget.height >= 230;
    void back() => setState(() {
      search.clear();
      cursor = null;
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (at != null)
              IconButton(
                tooltip: '返回上一级',
                onPressed: back,
                icon: const Icon(Icons.chevron_left, size: 18),
              ),
            TextButton(
              key: const ValueKey('material-root'),
              onPressed: at == null ? null : back,
              child: const Text('全部分类'),
            ),
            if (at != null) ...[
              const Icon(Icons.chevron_right, size: 15),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  at.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ] else
              const Spacer(),
            IconButton(
              tooltip: '关闭分类',
              onPressed: close,
              icon: const Icon(Icons.close, size: 17),
            ),
          ],
        ),
        const Divider(height: 1),
        if (fixedSearch) searchField(),
        Expanded(
          child: SingleChildScrollView(
            key: ValueKey((at, fixedSearch ? search.text : '')),
            primary: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (menu.library && !fixedSearch) searchField(),
                ...options(at),
              ],
            ),
          ),
        ),
        if (menu.multiple) ...[const Divider(height: 1), actions()],
      ],
    );
  }
}
