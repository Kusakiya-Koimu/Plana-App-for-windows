import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../gallery/widgets/gallery_drag_selection.dart';
import 'idea_workspace.dart';
import 'workshop_select.dart';
import 'material_labels.dart';
import 'rule_summary.dart';

class CandidateBrowser extends StatefulWidget {
  const CandidateBrowser({
    super.key,
    required this.api,
    required this.revision,
    required this.settings,
    required this.categories,
    required this.available,
    this.limits = const {},
    this.editable = false,
  });
  final IdeaWorkspace api;
  final int revision;
  final IdeaRow settings, available, limits;
  final List<IdeaRow> categories;
  final bool editable;
  @override
  State<CandidateBrowser> createState() => _CandidateBrowserState();
}

class _CandidateBrowserState extends State<CandidateBrowser> {
  late IdeaRow category = widget.categories.first;
  static const maxSelected = 100;
  final selected = <String, String>{};
  final gridScroll = ScrollController();
  IdeaRow? get rule => widget.settings['categories']?[category['id']];
  List<String> get limitedIds =>
      materialLimit(rule, widget.settings['materialScope']) ?? const [];
  final search = TextEditingController();
  Timer? timer;
  int offset = 0;
  Future<IdeaRow>? rows;
  @override
  void initState() {
    super.initState();
    if (widget.editable) {
      final names = widget.limits[category['id']] as List? ?? [];
      for (final (i, id) in limitedIds.indexed) {
        selected[id] = i < names.length ? names[i] : id;
      }
    }
    rows = load();
  }

  Future<IdeaRow> load() async {
    final id = category['id'] as String;
    var cfg = widget.settings;
    if (widget.editable) {
      final all = cfg['categories'] as IdeaRow;
      final filter = <String, dynamic>{...?all[id] as IdeaRow?}
        ..remove('materialIds')
        ..remove('expandReviewed')
        ..remove('purpose');
      cfg = {
        ...cfg,
        'categories': {...all, id: filter},
      };
    }
    return await widget.api.request(
          'manual/candidates',
          body: {
            'revision': widget.revision,
            'settings': cfg,
            'category': id,
            ...workshopSearch(search.text.trim()),
            'offset': offset,
          },
        )
        as IdeaRow;
  }

  void refresh([int page = 0]) {
    timer?.cancel();
    setState(() {
      offset = page;
      rows = load();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    gridScroll.dispose();
    search.dispose();
    super.dispose();
  }

  Widget candidateGrid(List<IdeaRow> items) {
    final grid = LayoutBuilder(
      builder: (context, box) => GridView.builder(
        key: ValueKey((category['id'], offset, search.text)),
        controller: gridScroll,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: box.maxWidth >= 500 ? 2 : 1,
          mainAxisExtent: 57,
          crossAxisSpacing: 8,
          mainAxisSpacing: 5,
        ),
        itemCount: items.length,
        itemBuilder: (_, i) => candidateTile(items[i]),
      ),
    );
    if (!widget.editable) return grid;
    final labels = {
      for (final item in items) item['id'] as String: item['label'] as String,
    };
    return GalleryDragSelection(
      enabled: true,
      scrollController: gridScroll,
      order: labels.keys.toList(),
      selected: selected.keys.toSet(),
      maxSelected: maxSelected,
      onChanged: (ids) {
        // Retain labels of items selected on other pages and in other searches.
        final next = {for (final id in ids) id: selected[id] ?? labels[id]!};
        setState(
          () => selected
            ..clear()
            ..addAll(next),
        );
      },
      child: grid,
    );
  }

  Widget candidateTile(IdeaRow item) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final id = item['id'] as String, label = item['label'] as String;
    final tag = item['tag'] as String? ?? '';
    final checked = selected.containsKey(id);
    final canSelect =
        widget.editable && (checked || selected.length < maxSelected);
    void toggle() => setState(() {
      if (selected.containsKey(id)) {
        selected.remove(id);
      } else if (selected.length < maxSelected) {
        selected[id] = label;
      }
    });
    return MetaData(
      key: ValueKey('candidate-$id'),
      metaData: id,
      behavior: HitTestBehavior.opaque,
      child: Material(
        color: cs.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
          side: checked ? BorderSide(color: cs.primary) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: canSelect ? toggle : null,
          child: Row(
            children: [
              if (widget.editable)
                Checkbox(
                  value: checked,
                  onChanged: canSelect ? (_) => toggle() : null,
                )
              else
                const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      workshopLabel(label),
                      semanticsLabel: label,
                      style: theme.textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (tag.isNotEmpty && tag != label)
                      Text(
                        tag,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }

  String categoryLabel(IdeaRow c) {
    final path = [
      groupLabel(c['group']),
      if (c['family'] != c['name']) c['family'] ?? '其他',
      c['name'],
    ];
    return "${path.join(' / ')}  ·  ${widget.available[c['id']]['count']} 项";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final scope = widget.settings['materialScope'] == 'reviewed'
        ? '全部已审核'
        : '常用精选';
    final limit = limitedIds.length;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      child: SizedBox(
        width: 730,
        height: math.min(660, MediaQuery.sizeOf(context).height * .87),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.editable ? '${category['name']} · 限定素材' : '本次可抽素材',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  if (!widget.editable)
                    TextButton.icon(
                      onPressed: () =>
                          Navigator.pop(context, category['group']),
                      icon: const Icon(Icons.tune, size: 18),
                      label: Text('调整${groupLabel(category['group'])}范围'),
                    ),
                  IconButton(
                    tooltip: '关闭',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              if (!widget.editable)
                WorkshopSelect<String>(
                  id: 'candidate-category',
                  value: category['id'],
                  choices: {
                    for (final c in widget.categories)
                      c['id'] as String: categoryLabel(c),
                  },
                  onChanged: (v) {
                    category = widget.categories.firstWhere(
                      (c) => c['id'] == v,
                    );
                    search.clear();
                    refresh();
                  },
                )
              else ...[
                Text(
                  rule?['purpose'] != null
                      ? '当前按「${rule!['purpose']}」筛选。这里显示「$scope」中本类的全部候选。手选 1–$maxSelected 项后，两档均改用手选清单。'
                      : '当前范围为「$scope」。不勾选时不限数量。手选最多 $maxSelected 项，修改后两档均按所选清单抽取。',
                  style: theme.textTheme.bodySmall,
                ),
                // Keep the first row under the pointer when the first chip appears.
                SizedBox(
                  height: 42,
                  child: selected.isEmpty
                      ? Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '按住鼠标拖动多选，从已选项起拖可取消。',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        )
                      : ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (final e in selected.entries)
                              Padding(
                                padding: const EdgeInsets.only(right: 5),
                                child: InputChip(
                                  label: Text(workshopLabel(e.value)),
                                  onDeleted: () =>
                                      setState(() => selected.remove(e.key)),
                                ),
                              ),
                          ],
                        ),
                ),
              ],
              const SizedBox(height: 10),
              TextField(
                controller: search,
                onChanged: (_) {
                  timer?.cancel();
                  setState(() => rows = null);
                  timer = Timer(const Duration(milliseconds: 240), refresh);
                },
                decoration: const InputDecoration(
                  isDense: true,
                  hintText: '在这个分类中查找素材或别名',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: FutureBuilder<IdeaRow>(
                  future: rows,
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snap.hasError) {
                      return Center(child: Text('${snap.error}'));
                    }
                    final list = ideaRows(snap.data!['rows']),
                        total = snap.data!['total'] as int;
                    return Column(
                      children: [
                        Expanded(
                          child: list.isEmpty
                              ? Center(
                                  child: Text(
                                    search.text.trim().isEmpty
                                        ? '当前人数和素材库范围内没有候选'
                                        : '没有匹配的素材',
                                  ),
                                )
                              : candidateGrid(list),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                [
                                  if (!widget.editable) ...[
                                    scope,
                                    if (rule?['purpose']
                                        case final String purpose)
                                      '用途 · $purpose',
                                    if (rule?['expandReviewed'] == true)
                                      limit > 0 ? '精选限定 $limit 项' : '已放开精选限定'
                                    else if (limit > 0)
                                      '规则限定 $limit 项',
                                  ],
                                  if (search.text.trim().isNotEmpty)
                                    '匹配 $total 项'
                                  else if (widget.editable)
                                    '共 $total 项'
                                  else if (limit != total || limit == 0)
                                    '可抽 $total 项',
                                ].join(' · '),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                            if (total > 40) ...[
                              IconButton(
                                tooltip: '上一页',
                                onPressed: offset == 0
                                    ? null
                                    : () => refresh(offset - 40),
                                icon: const Icon(Icons.chevron_left),
                              ),
                              Text(
                                '${offset ~/ 40 + 1} / ${(total / 40).ceil()}',
                              ),
                              IconButton(
                                tooltip: '下一页',
                                onPressed: offset + 40 >= total
                                    ? null
                                    : () => refresh(offset + 40),
                                icon: const Icon(Icons.chevron_right),
                              ),
                            ],
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
              if (widget.editable)
                Row(
                  children: [
                    TextButton(
                      onPressed: selected.isEmpty
                          ? null
                          : () => setState(selected.clear),
                      child: const Text('清空'),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('取消'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, selected),
                      child: Text(
                        selected.isNotEmpty
                            ? '限定 ${selected.length} 项'
                            : rule?['purpose'] != null
                            ? '解除用途筛选'
                            : '不限素材',
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
