import 'dart:async';
import 'package:flutter/material.dart';
import 'idea_workspace.dart';
import 'workshop_select.dart';
import 'draw_setting_controls.dart' show settingSurface;
import 'material_drill_menu.dart';
import '../assistant/widgets/desktop_settings_dropdown.dart'
    show DesktopSettingsMenuBounds;
import 'material_labels.dart';
import 'rule_summary.dart';

Future<List<IdeaRow>?> chooseSupplements(
  BuildContext context,
  List<IdeaRow> suggestions,
  List<IdeaRow> saved,
) {
  final selected = {for (final r in saved) r['id']: r};
  var filter = '';
  var onlySelected = false;
  return showDialog<List<IdeaRow>>(
    context: context,
    builder: (dialog) => StatefulBuilder(
      builder: (context, update) {
        final rows = suggestions
            .where((r) => !onlySelected || selected.containsKey(r['id']))
            .where(
              (r) => [
                r['label'],
                workshopLabel(r['label']),
                r['tag'],
                r['categoryName'],
              ].join(' ').toLowerCase().contains(filter),
            )
            .toList();
        return AlertDialog(
          insetPadding: const EdgeInsets.all(16),
          title: const Text('素材联想'),
          content: SizedBox(
            width: 490,
            height: 390,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('联想会加进委托，不占名额，重抽也会保留。'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          labelText: '筛选联想',
                          prefixIcon: Icon(Icons.search),
                          isDense: true,
                        ),
                        onChanged: (v) =>
                            update(() => filter = v.trim().toLowerCase()),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: Text('已选 ${selected.length}'),
                      showCheckmark: false,
                      selected: onlySelected,
                      onSelected: (v) => update(() => onlySelected = v),
                    ),
                  ],
                ),
                Expanded(
                  child: rows.isEmpty
                      ? Center(
                          child: Text(
                            onlySelected && selected.isEmpty
                                ? '尚未选择联想'
                                : '当前没有匹配的联想',
                          ),
                        )
                      : ListView.builder(
                          itemCount: rows.length,
                          itemBuilder: (c, i) {
                            final r = rows[i];
                            return CheckboxListTile(
                              value: selected.containsKey(r['id']),
                              title: Text(workshopLabel(r['label'])),
                              subtitle: Text(
                                [r['tag'], r['categoryName']]
                                    .where((x) => x != null && x != '')
                                    .join(' · '),
                              ),
                              onChanged: (v) => update(() {
                                if (v == true) {
                                  selected[r['id']] = r;
                                } else {
                                  selected.remove(r['id']);
                                }
                              }),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, selected.values.toList()),
              child: Text('保留 ${selected.length} 项'),
            ),
          ],
        );
      },
    ),
  );
}

class ManualMaterialPicker extends StatefulWidget {
  const ManualMaterialPicker({
    super.key,
    required this.api,
    required this.revision,
    required this.categories,
    required this.card,
    required this.categoryMode,
    required this.hasBatch,
    this.settings = const {},
  });
  final IdeaWorkspace api;
  final int revision;
  final List<IdeaRow> categories;
  final IdeaRow? card;
  final IdeaRow settings;
  final bool categoryMode, hasBatch;
  @override
  State<ManualMaterialPicker> createState() => _ManualMaterialPickerState();
}

class _ManualMaterialPickerState extends State<ManualMaterialPicker> {
  String query = '', category = '', replace = '', error = '';
  MaterialScope filter = const MaterialScope(active: true);
  IdeaRow availableCounts = {};
  late final filters = widget.categories
      .where((c) => c['randomizable'] != false)
      .toList();
  final queryController = TextEditingController();

  void filterText(String value) {
    timer?.cancel();
    serial++;
    setState(() {
      query = value;
      offset = 0;
      select(null);
      all = false;
      loading = true;
    });
    timer = Timer(const Duration(milliseconds: 230), search);
  }

  int offset = 0, total = 0, serial = 0;
  bool loading = true, all = false;
  List<IdeaRow> rows = [];
  IdeaRow? selected;
  Timer? timer;
  final scroll = ScrollController();
  double get rowHeight => 28 + MediaQuery.textScalerOf(context).scale(32);
  @override
  void initState() {
    super.initState();
    search();
  }

  @override
  void dispose() {
    timer?.cancel();
    scroll.dispose();
    queryController.dispose();
    super.dispose();
  }

  void select(IdeaRow? row) {
    selected = row;
    category = row == null ? '' : categoriesFor(row).first['id'];
    replace = '';
  }

  Future<void> search({bool random = false}) async {
    timer?.cancel();
    final ticket = ++serial;
    final skip = selected?['id'];
    setState(() {
      loading = true;
      error = '';
      select(null);
    });
    try {
      final res = await widget.api.request(
        'manual/find',
        body: {
          'revision': widget.revision,
          ...workshopSearch(query),
          'offset': offset,
          if (widget.card != null) 'id': widget.card!['id'],
          ...filter.request,
          if (random) ...{'random': true, 'skip': skip},
        },
      );
      if (mounted && ticket == serial) {
        setState(() {
          rows = ideaRows(res['rows']);
          if (res['available'] case final IdeaRow counts) {
            availableCounts = counts;
          }
          total = res['total'];
          offset = res['offset'] ?? offset;
          if (res['picked'] != null) {
            select(rows.firstWhere((r) => r['id'] == res['picked']));
          }
          loading = false;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!scroll.hasClients || ticket != serial) return;
          final y = selected == null
              ? 0.0
              : rows.indexOf(selected!) * rowHeight;
          scroll.jumpTo(y.clamp(0.0, scroll.position.maxScrollExtent));
        });
      }
    } catch (e) {
      if (mounted && ticket == serial) {
        setState(() {
          error = '$e';
          loading = false;
        });
      }
    }
  }

  List<IdeaRow> categoriesFor(IdeaRow row) => widget.categories.where((c) {
    final ids = materialLimit(
      widget.settings['categories']?[c['id']],
      widget.settings['materialScope'],
    );
    return c['randomizable'] != false &&
        filter.accepts(c) &&
        (row['categoryIds'] as List).contains(c['id']) &&
        (ids == null || ids.contains(row['id']));
  }).toList();

  String categoryText(IdeaRow c) =>
      "${c['group'] == 'theme' ? '内容' : '画面'} · ${c['family'] == null || c['family'] == c['name'] ? '' : "${c['family']} › "}${c['name']}";

  @override
  Widget build(BuildContext context) {
    final sel = selected;
    final cats = sel == null ? <IdeaRow>[] : categoriesFor(sel);
    final chosen = cats.where((c) => c['id'] == category).firstOrNull;
    final group = chosen?['group'];
    final tokens = widget.card == null
        ? <IdeaRow>[]
        : ideaRows(widget.card!['tokens']);
    final existing = tokens.any((t) => t['id'] == sel?['id']);
    final rule = widget.settings['categories']?[category];
    final sameCategory =
        widget.categoryMode ||
        (widget.settings['distinctCategories'] == true &&
            tokens.any((t) => t['categoryId'] == category));
    final slots = tokens.where(
      (t) => sameCategory ? t['categoryId'] == category : t['group'] == group,
    );
    final available = slots.where((t) => t['locked'] != true);
    final int? quota = widget.categoryMode
        ? (rule?['enabled'] == true ? rule['count'] ?? 1 : null)
        : sameCategory
        ? 1
        : widget.settings['${group}Count'];
    final full = quota != null && slots.length >= quota;
    final mustReplace = !all && !existing && full;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final surface = settingSurface(theme);
    final narrow = MediaQuery.sizeOf(context).width < 520;
    final border = BorderSide(color: cs.outlineVariant.withValues(alpha: .8));
    final pad = narrow ? 10.0 : 18.0;
    return Dialog(
      insetPadding: const EdgeInsets.all(12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: border,
      ),
      backgroundColor: cs.surface,
      child: DesktopSettingsMenuBounds(
        child: SizedBox(
          width: 620,
          height: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(pad, 12, 10, 12),
                child: Row(
                  children: [
                    if (!narrow) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.layers_outlined,
                          color: cs.onPrimaryContainer,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '选入素材',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 17,
                            ),
                          ),
                          if (!narrow)
                            Text(
                              '按「大组 › 小类」筛选，选中后锁定到卡片',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: .07),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: cs.primary.withValues(alpha: .3),
                        ),
                      ),
                      child: Text(
                        widget.settings['materialScope'] == 'reviewed'
                            ? '全部已审核'
                            : '常用精选',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: '关闭',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, size: 18),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ColoredBox(
                  color: cs.surfaceContainer,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: pad, vertical: 9),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: queryController,
                          autofocus: true,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search, size: 19),
                            hintText: narrow
                                ? '搜索素材或别名'
                                : '搜索素材或别名（如 书本 / 海边 / watercolor）',
                            isDense: true,
                            filled: true,
                            fillColor: surface,
                            suffixIcon: query.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: '清空搜索',
                                    onPressed: () {
                                      queryController.clear();
                                      filterText('');
                                    },
                                    icon: const Icon(Icons.close, size: 17),
                                  ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: border,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: border,
                            ),
                          ),
                          onChanged: filterText,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: MaterialDrillMenu(
                                scope: filter,
                                categories: filters,
                                available: availableCounts,
                                onChanged: (value) {
                                  filter = value;
                                  all = false;
                                  offset = 0;
                                  search();
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                visualDensity: VisualDensity.standard,
                                minimumSize: const Size(0, 40),
                                padding: EdgeInsets.symmetric(
                                  horizontal: narrow ? 10 : 16,
                                ),
                              ),
                              onPressed:
                                  loading ||
                                      total == 0 ||
                                      (total == 1 && sel != null) ||
                                      error.isNotEmpty
                                  ? null
                                  : () => search(random: true),
                              icon: const Icon(Icons.casino_outlined, size: 18),
                              label: Text(sel == null ? '随机一项' : '换一项'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, bounds) => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: Material(
                                    color: surface,
                                    clipBehavior: Clip.antiAlias,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(13),
                                      side: border,
                                    ),
                                    child: Column(
                                      children: [
                                        Expanded(
                                          child: loading
                                              ? const Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                )
                                              : error.isNotEmpty
                                              ? Center(child: Text(error))
                                              : rows.isEmpty
                                              ? Center(
                                                  child: Text(
                                                    filter.category?['id'] ==
                                                                'restricted' &&
                                                            widget.settings['materialScope'] !=
                                                                'reviewed'
                                                        ? '限制题材请在抽取设置中选择「全部已审核」'
                                                        : '没有匹配的素材，试试其他分类或关键词',
                                                  ),
                                                )
                                              : ListView.builder(
                                                  controller: scroll,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 5,
                                                      ),
                                                  itemExtent: rowHeight,
                                                  itemCount: rows.length,
                                                  itemBuilder: (c, i) {
                                                    final r = rows[i];
                                                    final options =
                                                        categoriesFor(r);
                                                    final active =
                                                        sel?['id'] == r['id'];
                                                    return ListTile(
                                                      dense: true,
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                      ),
                                                      selected: active,
                                                      selectedTileColor: cs
                                                          .primary
                                                          .withValues(
                                                            alpha: .08,
                                                          ),
                                                      contentPadding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 10,
                                                          ),
                                                      title: Tooltip(
                                                        message: r['label'],
                                                        child: Text(
                                                          workshopLabel(
                                                            r['label'],
                                                          ),
                                                          style: theme
                                                              .textTheme
                                                              .titleSmall
                                                              ?.copyWith(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                              ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                      subtitle: Text(
                                                        options.isEmpty
                                                            ? '没有可选分类'
                                                            : [
                                                                options
                                                                    .map(
                                                                      categoryText,
                                                                    )
                                                                    .join('、'),
                                                                if ((r['aliases']
                                                                            as List? ??
                                                                        [])
                                                                    .isNotEmpty)
                                                                  (r['aliases']
                                                                          as List)
                                                                      .join(
                                                                        '、',
                                                                      ),
                                                              ].join(' · '),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      trailing: active
                                                          ? const Icon(
                                                              Icons.check,
                                                              size: 18,
                                                            )
                                                          : null,
                                                      enabled:
                                                          options.isNotEmpty,
                                                      onTap: () => setState(
                                                        () => select(r),
                                                      ),
                                                    );
                                                  },
                                                ),
                                        ),
                                        const Divider(height: 1),
                                        Container(
                                          color: cs.primary.withValues(
                                            alpha: .04,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          constraints: const BoxConstraints(
                                            minHeight: 32,
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  loading
                                                      ? '查找中…'
                                                      : sel == null
                                                      ? '共 $total 项'
                                                      : '已选 · ${workshopLabel(sel['label'])}',
                                                  style:
                                                      theme.textTheme.bodySmall,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              if (!loading && total > 0)
                                                Text(
                                                  '${offset + 1}–${(offset + 40).clamp(0, total)} / $total',
                                                  style: theme
                                                      .textTheme
                                                      .labelMedium,
                                                ),
                                              if (!loading && total > 40) ...[
                                                IconButton(
                                                  tooltip: '上一页',
                                                  onPressed: offset > 0
                                                      ? () {
                                                          offset -= 40;
                                                          search();
                                                        }
                                                      : null,
                                                  icon: const Icon(
                                                    Icons.chevron_left,
                                                  ),
                                                ),
                                                IconButton(
                                                  tooltip: '下一页',
                                                  onPressed: offset + 40 < total
                                                      ? () {
                                                          offset += 40;
                                                          search();
                                                        }
                                                      : null,
                                                  icon: const Icon(
                                                    Icons.chevron_right,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (sel != null) ...[
                                  const SizedBox(height: 7),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: surface,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.fromBorderSide(border),
                                    ),
                                    constraints: BoxConstraints(
                                      maxHeight: bounds.maxHeight * .52,
                                    ),
                                    child: Material(
                                      type: MaterialType.transparency,
                                      child: SingleChildScrollView(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            if (cats.length > 1)
                                              WorkshopSelect<String>(
                                                id: 'material-selected-category',
                                                value: category,
                                                choices: {
                                                  for (final c in cats)
                                                    c['id'] as String:
                                                        categoryText(c),
                                                },
                                                onChanged: (v) => setState(() {
                                                  category = v;
                                                  replace = '';
                                                }),
                                              ),
                                            if (widget.hasBatch)
                                              CheckboxListTile(
                                                dense: true,
                                                contentPadding: EdgeInsets.zero,
                                                controlAffinity:
                                                    ListTileControlAffinity
                                                        .leading,
                                                value: all,
                                                title: const Text('同步到本批所有卡'),
                                                onChanged: (v) => setState(
                                                  () => all = v == true,
                                                ),
                                              ),
                                            if (all)
                                              const Text(
                                                '每张卡会锁定已有的同款素材，或替换一项未锁定素材。',
                                              )
                                            else if (existing)
                                              const Text('本张已有该素材，选入后将锁定。')
                                            else if (full && available.isEmpty)
                                              Text(
                                                quota == 0
                                                    ? '该类没有抽取名额，请先调整规则。'
                                                    : '可替换的素材均已锁定，请先解锁。',
                                                style: TextStyle(
                                                  color:
                                                      theme.colorScheme.error,
                                                ),
                                              )
                                            else if (widget.card == null)
                                              const Text('新建一张卡，锁定所选素材并抽取其余内容。')
                                            else
                                              WorkshopSelect<String>(
                                                id: 'material-replace',
                                                hint: '名额已满，请选择要替换的素材',
                                                value: full && replace.isEmpty
                                                    ? null
                                                    : replace,
                                                preferAbove: true,
                                                choices: {
                                                  if (!full) '': '添加到空余名额',
                                                  for (final t in available)
                                                    t['id'] as String:
                                                        '替换${t['categoryName']} · ${workshopLabel(t['label'])}',
                                                },
                                                onChanged: (v) =>
                                                    setState(() => replace = v),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: pad, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('取消'),
                    ),
                    FilledButton(
                      onPressed: sel == null || (mustReplace && replace.isEmpty)
                          ? null
                          : () => Navigator.pop(context, {
                              'material': {
                                'id': sel['id'],
                                'categoryId': category,
                              },
                              'target': all
                                  ? 'all'
                                  : widget.card == null
                                  ? 'new'
                                  : 'card',
                              'replace': replace,
                            }),
                      child: const Text('选入并锁定'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
