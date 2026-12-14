import 'dart:async';
import 'package:flutter/material.dart';
import 'idea_workspace.dart';
import 'material_labels.dart';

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
  String filter = '@active';
  late final filters = [
    for (final enabled in [true, false])
      for (final c in widget.categories)
        if (c['randomizable'] != false &&
            (widget.settings['categories']?[c['id']]?['enabled'] == true) ==
                enabled)
          c,
  ];
  int offset = 0, total = 0, serial = 0;
  bool loading = true, all = false;
  List<IdeaRow> rows = [];
  IdeaRow? selected;
  Timer? timer;
  final scroll = ScrollController();
  static const rowHeight = 60.0;
  @override
  void initState() {
    super.initState();
    search();
  }

  @override
  void dispose() {
    timer?.cancel();
    scroll.dispose();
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
          if (filter == '@active') 'activeOnly': true,
          if (filter != '@active' && filter.isNotEmpty) 'category': filter,
          if (random) ...{'random': true, 'skip': skip},
        },
      );
      if (mounted && ticket == serial) {
        setState(() {
          rows = ideaRows(res['rows']);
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
    final ids =
        widget.settings['categories']?[c['id']]?['materialIds'] as List?;
    return c['randomizable'] != false &&
        (filter.isEmpty || filter == '@active' || c['id'] == filter) &&
        (row['categoryIds'] as List).contains(c['id']) &&
        (ids == null || ids.contains(row['id']));
  }).toList();

  String categoryText(IdeaRow c) =>
      "${c['group'] == 'theme' ? '内容' : '画面'} · ${c['name']}";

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
    return AlertDialog(
      insetPadding: const EdgeInsets.all(16),
      titlePadding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 20, 14),
      title: Row(
        children: [
          const Expanded(child: Text('选入素材')),
          Text(
            widget.settings['materialScope'] == 'reviewed' ? '全部已审核' : '常用精选',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 560,
        height: 540,
        child: LayoutBuilder(
          builder: (context, bounds) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: '搜索素材或别名',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (v) {
                  query = v;
                  offset = 0;
                  timer?.cancel();
                  serial++;
                  setState(() {
                    select(null);
                    all = false;
                    loading = true;
                  });
                  timer = Timer(const Duration(milliseconds: 230), search);
                },
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: filter,
                      isExpanded: true,
                      menuMaxHeight: 410,
                      decoration: const InputDecoration(
                        isDense: true,
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: '@active',
                          child: Text('当前规则'),
                        ),
                        const DropdownMenuItem(value: '', child: Text('全部分类')),
                        for (final c in filters)
                          DropdownMenuItem(
                            value: c['id'],
                            child: Text(
                              categoryText(c),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null || value == filter) return;
                        filter = value;
                        all = false;
                        offset = 0;
                        search();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.tonalIcon(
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
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : error.isNotEmpty
                    ? Center(child: Text(error))
                    : rows.isEmpty
                    ? Center(
                        child: Text(
                          filter == 'restricted' &&
                                  widget.settings['materialScope'] != 'reviewed'
                              ? '限制题材请在抽取设置中选择「全部已审核」'
                              : '没有匹配的素材，试试其他分类或关键词',
                        ),
                      )
                    : ListView.builder(
                        controller: scroll,
                        itemExtent: rowHeight,
                        itemCount: rows.length,
                        itemBuilder: (c, i) {
                          final r = rows[i];
                          final options = categoriesFor(r);
                          final active = sel?['id'] == r['id'];
                          return ListTile(
                            dense: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            selected: active,
                            selectedTileColor:
                                theme.colorScheme.secondaryContainer,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                            ),
                            title: Tooltip(
                              message: r['label'],
                              child: Text(
                                workshopLabel(r['label']),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            subtitle: Text(
                              options.isEmpty
                                  ? '没有可选分类'
                                  : options.map(categoryText).join('、'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: active
                                ? const Icon(Icons.check, size: 18)
                                : null,
                            enabled: options.isNotEmpty,
                            onTap: () => setState(() => select(r)),
                          );
                        },
                      ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      loading
                          ? '查找中…'
                          : sel == null
                          ? '共 $total 项'
                          : '已选 · ${workshopLabel(sel['label'])}',
                      style: theme.textTheme.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (!loading && total > 40) ...[
                    Text(
                      '${offset + 1}–${(offset + 40).clamp(0, total)} / $total',
                      style: theme.textTheme.labelMedium,
                    ),
                    IconButton(
                      tooltip: '上一页',
                      onPressed: offset > 0
                          ? () {
                              offset -= 40;
                              search();
                            }
                          : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    IconButton(
                      tooltip: '下一页',
                      onPressed: offset + 40 < total
                          ? () {
                              offset += 40;
                              search();
                            }
                          : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ],
              ),
              if (sel != null)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: bounds.maxHeight * .48,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (cats.length > 1)
                          DropdownButton<String>(
                            isExpanded: true,
                            value: category,
                            items: [
                              for (final c in cats)
                                DropdownMenuItem(
                                  value: c['id'] as String,
                                  child: Text(
                                    categoryText(c),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: (v) => setState(() {
                              category = v!;
                              replace = '';
                            }),
                          ),
                        if (widget.hasBatch)
                          CheckboxListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            value: all,
                            title: const Text('同步到本批所有卡'),
                            onChanged: (v) => setState(() => all = v == true),
                          ),
                        if (all)
                          const Text('每张卡会锁定已有的同款素材，或替换一项未锁定素材。')
                        else if (existing)
                          const Text('本张已有该素材，选入后将锁定。')
                        else if (full && available.isEmpty)
                          Text(
                            quota == 0
                                ? '该类没有抽取名额，请先调整规则。'
                                : '可替换的素材均已锁定，请先解锁。',
                            style: TextStyle(color: theme.colorScheme.error),
                          )
                        else if (widget.card == null)
                          const Text('新建一张卡，锁定所选素材并抽取其余内容。')
                        else
                          DropdownButton<String>(
                            isExpanded: true,
                            hint: const Text('名额已满，请选择要替换的素材'),
                            value: full && replace.isEmpty ? null : replace,
                            items: [
                              if (!full)
                                const DropdownMenuItem(
                                  value: '',
                                  child: Text('添加到空余名额'),
                                ),
                              for (final t in available)
                                DropdownMenuItem(
                                  value: t['id'] as String,
                                  child: Text(
                                    '替换${t['categoryName']} · ${workshopLabel(t['label'])}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: (v) => setState(() => replace = v!),
                          ),
                      ],
                    ),
                  ),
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
          onPressed: sel == null || (mustReplace && replace.isEmpty)
              ? null
              : () => Navigator.pop(context, {
                  'material': {'id': sel['id'], 'categoryId': category},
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
    );
  }
}
