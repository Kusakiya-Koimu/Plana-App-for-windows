import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'idea_workspace.dart';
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
  final selected = <String, String>{};
  List<String> get limitedIds =>
      (widget.settings['categories']?[category['id']]?['materialIds']
                  as List? ??
              const [])
          .cast<String>();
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
        ..remove('materialIds');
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

  String categoryLabel(IdeaRow c) {
    final path = [
      groupLabel(c['group']),
      if (c['family'] != c['name']) c['family'] ?? '其他',
      c['name'],
    ];
    return "${path.join(' / ')}  ·  ${widget.available[c['id']]['count']} 项";
  }

  @override
  void dispose() {
    timer?.cancel();
    search.dispose();
    super.dispose();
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
                DropdownButton<String>(
                  isExpanded: true,
                  value: category['id'],
                  items: [
                    for (final c in widget.categories)
                      DropdownMenuItem(
                        value: c['id'] as String,
                        child: Text(
                          categoryLabel(c),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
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
                  '当前范围为「$scope」。不勾选时不限素材，勾选后只从选中项里抽，最多 100 项。',
                  style: theme.textTheme.bodySmall,
                ),
                if (selected.isNotEmpty)
                  SizedBox(
                    height: 46,
                    child: ListView(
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
                              : LayoutBuilder(
                                  builder: (context, box) {
                                    return GridView.builder(
                                      key: ValueKey((
                                        category['id'],
                                        offset,
                                        search.text,
                                      )),
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: box.maxWidth >= 500
                                                ? 2
                                                : 1,
                                            mainAxisExtent: 57,
                                            crossAxisSpacing: 8,
                                            mainAxisSpacing: 5,
                                          ),
                                      itemCount: list.length,
                                      itemBuilder: (context, i) {
                                        final m = list[i],
                                            id = m['id'] as String,
                                            label = m['label'] as String;
                                        final checked = selected.containsKey(
                                          id,
                                        );
                                        void toggle() => setState(() {
                                          if (checked) {
                                            selected.remove(id);
                                          } else {
                                            selected[id] = label;
                                          }
                                        });
                                        final tag = m['tag'] as String? ?? '';
                                        final canSelect =
                                            widget.editable &&
                                            (checked || selected.length < 100);
                                        return Material(
                                          color: checked
                                              ? cs.secondaryContainer
                                              : cs.surfaceContainerLowest,
                                          borderRadius: BorderRadius.circular(
                                            9,
                                          ),
                                          clipBehavior: Clip.antiAlias,
                                          child: InkWell(
                                            onTap: canSelect ? toggle : null,
                                            child: Tooltip(
                                              message: [
                                                label,
                                                if (tag.isNotEmpty &&
                                                    tag != label)
                                                  tag,
                                              ].join('\n'),
                                              child: Row(
                                                children: [
                                                  if (widget.editable)
                                                    Checkbox(
                                                      value: checked,
                                                      onChanged: canSelect
                                                          ? (_) => toggle()
                                                          : null,
                                                    )
                                                  else
                                                    const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text(
                                                          workshopLabel(label),
                                                          style: theme
                                                              .textTheme
                                                              .bodyMedium,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                        if (tag.isNotEmpty &&
                                                            tag != label)
                                                          Text(
                                                            tag,
                                                            style: theme
                                                                .textTheme
                                                                .bodySmall
                                                                ?.copyWith(
                                                                  color: cs
                                                                      .onSurfaceVariant,
                                                                ),
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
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
                                      },
                                    );
                                  },
                                ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                [
                                  if (!widget.editable) ...[
                                    scope,
                                    if (limit > 0) '规则限定 $limit 项',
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
                        selected.isEmpty ? '不限素材' : '限定 ${selected.length} 项',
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
