import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../desktop/library_controls.dart';
import 'idea_workspace.dart';
import 'workshop_select.dart';
import 'idea_library_forms.dart';
import 'material_drill_menu.dart';
import 'material_labels.dart';
import 'rule_summary.dart';
import 'workshop_panel.dart';

class IdeaLibraryView extends StatefulWidget {
  const IdeaLibraryView({
    super.key,
    required this.tab,
    required this.api,
    required this.catalog,
    required this.reload,
    required this.useRule,
    this.onUseManual,
  });
  final int tab;
  final IdeaWorkspace api;
  final IdeaRow catalog;
  final Future<void> Function() reload;
  final ValueChanged<String> useRule;
  final ValueChanged<String>? onUseManual;
  @override
  State<IdeaLibraryView> createState() => _IdeaLibraryViewState();
}

class _IdeaLibraryViewState extends State<IdeaLibraryView> {
  String query = '', status = '', error = '';
  MaterialScope scope = const MaterialScope();
  static const pageSize = 40;
  int page = 0, serial = 0;
  bool templates = false;
  String ruleGroup = '';
  List<IdeaRow> get categories =>
      ideaRows(widget.catalog['categories'] ?? const <IdeaRow>[]);
  AsyncSnapshot<({int total, List<IdeaRow> rows})> results =
      const AsyncSnapshot.waiting();
  Timer? debounce;
  final search = TextEditingController();
  @override
  void initState() {
    super.initState();
    if (widget.tab == 1) _search();
  }

  @override
  void didUpdateWidget(IdeaLibraryView old) {
    super.didUpdateWidget(old);
    if (old.tab != widget.tab) {
      serial++;
      templates = false;
      ruleGroup = status = '';
      scope = const MaterialScope();
      debounce?.cancel();
      query = '';
      search.clear();
      page = 0;
      error = '';
    }
    if (old.catalog != widget.catalog) {
      if (scope.category != null) {
        scope = MaterialScope(
          category: categories.where(scope.accepts).firstOrNull,
        );
      } else if (scope.family != null && !categories.any(scope.accepts)) {
        scope = const MaterialScope();
      }
    }
    if (widget.tab == 1 &&
        (old.tab != 1 ||
            old.catalog['revision'] != widget.catalog['revision'])) {
      _search();
    }
  }

  @override
  void dispose() {
    debounce?.cancel();
    search.dispose();
    super.dispose();
  }

  void _search({bool waitForTyping = false}) {
    debounce?.cancel();
    final ticket = ++serial;
    setState(() => results = const AsyncSnapshot.waiting());
    Future<void> readPage() async {
      try {
        final data = await widget.api.request(
          'ideas/search',
          query: {
            ...workshopSearch(query),
            'category': '',
            ...scope.categoryQuery,
            'status': status,
            'page': '$page',
          },
        );
        if (!mounted || ticket != serial) return;
        final total = data['total'] as int;
        if (page > 0 && page * pageSize >= total) {
          page = total == 0 ? 0 : (total - 1) ~/ pageSize;
          _search();
          return;
        }
        setState(
          () => results = AsyncSnapshot.withData(ConnectionState.done, (
            total: total,
            rows: ideaRows(data['rows']),
          )),
        );
      } catch (e, stack) {
        if (mounted && ticket == serial) {
          setState(
            () => results = AsyncSnapshot.withError(
              ConnectionState.done,
              e,
              stack,
            ),
          );
        }
      }
    }

    if (waitForTyping) {
      debounce = Timer(const Duration(milliseconds: 200), readPage);
    } else {
      readPage();
    }
  }

  Future<bool> _mutate(String action, IdeaRow body) async {
    try {
      await widget.api.request(
        'ideas/$action',
        body: {
          ...body,
          'revision': widget.catalog['revision'],
          'revisionOnly': true,
        },
      );
      await widget.reload();
      if (mounted && error.isNotEmpty) setState(() => error = '');
      return true;
    } catch (e) {
      if (mounted) setState(() => error = '$e');
      return false;
    }
  }

  Future<void> _addCategory() async {
    final result = await showDialog<IdeaRow>(
      context: context,
      builder: (_) => MaterialCategoryDialog(categories: categories),
    );
    if (!mounted || result == null) return;
    if (await _mutate('category-save', {'category': result}) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('已创建 ${materialCategoryPath(result)}，添加素材时可选择。'),
        ),
      );
    }
  }

  Future<void> _edit(String kind, [IdeaRow? old]) async {
    final content = await showDialog<IdeaRow>(
      context: context,
      builder: (_) => switch (kind) {
        'material' => MaterialEditorDialog(
          categories: categories,
          initial: old,
          initialCategory: scope.category,
        ),
        'rule-preset' => RuleEditorDialog(
          categories: categories,
          rules: ideaRows(widget.catalog['rulePresets']),
          initial: old,
        ),
        'preset' => ExportTemplateDialog(initial: old),
        _ => throw ArgumentError.value(kind),
      },
    );
    if (mounted && content != null) await _mutate('$kind-save', content);
  }

  Future<void> _remove(String kind, IdeaRow row) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认移除？'),
        content: Text(row['label'] ?? row['name'] ?? row['title'] ?? '这条记录'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('移除'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _mutate('$kind-delete', {'id': row['id']});
  }

  Future<void> _transfer(bool export) async {
    try {
      if (export) {
        final path = await FilePicker.platform.saveFile(
          fileName: 'idea-library-backup.json',
          type: FileType.custom,
          allowedExtensions: ['json'],
        );
        if (path == null) return;
        await File(
          path,
        ).writeAsString(jsonEncode(await widget.api.request('ideas/export')));
      } else {
        final picked = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['json'],
        );
        if (picked == null) return;
        final payload = jsonDecode(
          await File(picked.files.single.path!).readAsString(),
        );
        final args = {
          'payload': payload,
          'mode': 'merge',
          'revision': widget.catalog['revision'],
        };
        final preview = await widget.api.request(
          'ideas/import',
          body: {...args, 'dryRun': true},
        );
        if (!mounted) return;
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('合并素材库'),
            content: Text(
              '新增 ${preview['preview']['added']} 项，合并 ${preview['preview']['merged']} 项。合并后共有 ${preview['preview']['categories']} 个分类。',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('合并'),
              ),
            ],
          ),
        );
        if (ok != true) return;
        if (!await _mutate('import', args)) return;
      }
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(export ? 'Idea 库已导出' : '已完成合并')));
      }
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final material = widget.tab == 1, presets = widget.tab == 2;
    final kind = material
        ? 'material'
        : templates
        ? 'preset'
        : 'rule-preset';
    final total = results.data?.total ?? 0;
    final cats = categories;

    final entries = presets
        ? ideaRows(widget.catalog[templates ? 'presets' : 'rulePresets'])
        : const <IdeaRow>[];
    final groups = !templates
        ? entries.map((r) => ruleGroupName(r['name'])).toSet()
        : <String>{};
    final group = groups.contains(ruleGroup) ? ruleGroup : '';
    final IdeaRow materialNames =
        widget.catalog['ruleMaterials'] ?? const <String, dynamic>{};
    final filtered =
        query.isNotEmpty ||
        group.isNotEmpty ||
        (material &&
            (scope.category != null ||
                scope.family != null ||
                status.isNotEmpty));
    void resetFilters() {
      search.clear();
      setState(() {
        query = status = ruleGroup = '';
        scope = const MaterialScope();
        page = 0;
      });
      if (material) _search();
    }

    final keyword = query.trim().toLowerCase();
    final list = material
        ? results.data?.rows ?? const <IdeaRow>[]
        : entries
              .where(
                (r) =>
                    (group.isEmpty || ruleGroupName(r['name']) == group) &&
                    ((r['name'] as String).toLowerCase().contains(keyword) ||
                        (!templates &&
                            [
                              if (r['settings']['direction']
                                  case final String cue) ...[
                                cue,
                                ?ruleCaption(cue),
                              ],
                              ...ruleCategories(r['settings'], cats),
                              ...ruleMaterialTerms(
                                r['settings'],
                                materialNames,
                              ),
                            ].any((c) => c.toLowerCase().contains(keyword)))),
              )
              .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 222,
              child: LibrarySearchField(
                controller: search,
                hint: material
                    ? '搜索名称、别名或用途'
                    : templates
                    ? '搜索模板'
                    : '搜索规则、分类或创作思路',
                onChanged: (v) {
                  setState(() {
                    query = v;
                    page = 0;
                  });
                  if (material) _search(waitForTyping: true);
                },
              ),
            ),
            if (material) ...[
              SizedBox(
                width: 360,
                child: MaterialDrillMenu(
                  library: true,
                  categories: cats,
                  scope: scope,
                  onChanged: (next) {
                    scope = next;
                    page = 0;
                    _search();
                  },
                ),
              ),
              _LibraryFilter(
                label: '审核状态',
                value: status,
                choices: {
                  '': '全部状态',
                  ...materialStatuses,
                  'reviewed': '已审核（非精选）',
                },
                onChanged: (v) {
                  if (!mounted || widget.tab != 1) return;
                  status = v;
                  page = 0;
                  _search();
                },
              ),
            ],
            if (presets)
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('抽取规则')),
                  ButtonSegment(value: true, label: Text('导出模板')),
                ],
                selected: {templates},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() {
                  templates = s.first;
                  query = ruleGroup = '';
                  search.clear();
                }),
              ),
            if (groups.length > 1)
              _LibraryFilter(
                label: '规则分组',
                value: group,
                choices: {'': '全部分组', for (final g in groups) g: g},
                onChanged: (v) => setState(() => ruleGroup = v),
              ),
            if (filtered && list.isNotEmpty)
              IconButton(
                tooltip: '清除筛选',
                icon: const Icon(Icons.filter_alt_off_outlined, size: 19),
                onPressed: resetFilters,
              ),
            OutlinedButton.icon(
              label: Text(
                material
                    ? cats.isEmpty
                          ? '新建素材分类'
                          : '添加素材'
                    : templates
                    ? '添加模板'
                    : '添加规则',
              ),
              icon: const Icon(Icons.add, size: 17),
              onPressed: material && cats.isEmpty
                  ? _addCategory
                  : () => _edit(kind),
            ),
            if (material)
              PopupMenuButton<String>(
                tooltip: '分类与导入导出',
                itemBuilder: (_) => [
                  if (cats.isNotEmpty)
                    const PopupMenuItem(
                      value: 'category',
                      child: Text('新建素材分类'),
                    ),
                  const PopupMenuItem(value: 'import', child: Text('导入并合并素材')),
                  const PopupMenuItem(
                    value: 'export',
                    child: Text('导出完整 Idea 库'),
                  ),
                ],
                onSelected: (v) =>
                    v == 'category' ? _addCategory() : _transfer(v == 'export'),
              ),
          ],
        ),
        if (error.isNotEmpty)
          SelectableText(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),

        const SizedBox(height: 10),
        Expanded(
          child: WorkshopPanel(
            child: material && results.hasError
                ? _LibraryMessage(
                    title: '素材读取失败',
                    description: results.error.toString(),
                    action: TextButton.icon(
                      onPressed: _search,
                      icon: const Icon(Icons.refresh),
                      label: const Text('重试'),
                    ),
                  )
                : material && !results.hasData
                ? const Center(
                    child: CircularProgressIndicator(semanticsLabel: '正在读取素材'),
                  )
                : list.isEmpty
                ? _LibraryMessage(
                    title: filtered
                        ? '没有匹配条目'
                        : material
                        ? '素材库为空'
                        : (templates ? '还没有导出模板' : '还没有抽取规则'),
                    description: filtered
                        ? '可以清除筛选，查看全部条目。'
                        : material
                        ? cats.isEmpty
                              ? '请先新建素材分类，或从已有的 Idea 库导入。'
                              : '添加素材，或从已有的 Idea 库导入。'
                        : '可用上方的添加按钮创建第一条。',
                    action: filtered
                        ? TextButton(
                            onPressed: resetFilters,
                            child: const Text('清除筛选'),
                          )
                        : null,
                  )
                : ListView.separated(
                    key: ValueKey((
                      group,
                      widget.tab,
                      templates,
                      page,
                      query,
                      scope.category?['id'],
                      scope.family,
                      status,
                    )),
                    itemCount: list.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, indent: 14, endIndent: 14),
                    itemBuilder: (context, i) {
                      final r = list[i];
                      final title = material
                          ? workshopLabel(r['label'])
                          : ruleTitle(r['name'], group);
                      final selected = material
                          ? cats
                                .where(
                                  (c) => (r['categoryIds'] as List).contains(
                                    c['id'],
                                  ),
                                )
                                .toList()
                          : const <IdeaRow>[];
                      final subtitle = material
                          ? [
                              if (r['exactPeople'] == true)
                                '仅限 ${r['minPeople']} 人'
                              else if (r['minPeople'] != null &&
                                  r['minPeople'] > 1)
                                '至少 ${r['minPeople']} 人',
                              ...selected.map(materialCategoryPath),
                              if (r['freeCastOnly'] == true) '仅限自由角色',
                              if (r['uses'] case final List uses
                                  when uses.isNotEmpty)
                                '用途 · ${uses.join('、')}',
                            ].join('  /  ')
                          : templates
                          ? r['template'] as String
                          : [
                              ?ruleCaption(r['settings']['direction']),
                              r['settings']['mode'] == 'category'
                                  ? '按分类定量'
                                  : '按总数随机',
                              ruleSummary(r['settings'], cats),
                              ...ruleCategories(
                                r['settings'],
                                cats,
                                summarize: true,
                                materialNames: materialNames,
                              ),
                            ].join(' · ');
                      final canUse = presets && !templates;
                      final colors = Theme.of(context).colorScheme;
                      final compact = MediaQuery.sizeOf(context).width < 620;
                      final available =
                          material &&
                          (r['status'] == 'common' ||
                              r['status'] == 'reviewed') &&
                          selected.any((c) => c['randomizable'] != false);
                      return ListTile(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: compact ? 8 : 14,
                        ),
                        titleTextStyle: Theme.of(context).textTheme.bodyMedium,
                        subtitleTextStyle: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                        title: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          children: [
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (material)
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: available
                                      ? colors.secondaryContainer
                                      : colors.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  child: Text(
                                    '${materialStatuses[r['status']]} · ${materialAvailability(r['status'], selected)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: available
                                              ? colors.onSecondaryContainer
                                              : colors.onSurfaceVariant,
                                        ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        subtitle: subtitle.isEmpty
                            ? null
                            : Tooltip(
                                message: templates ? '编辑模板' : subtitle,
                                child: Text(
                                  subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                        onTap: () => _edit(kind, r),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (canUse) ...[
                              if (widget.onUseManual != null)
                                if (compact)
                                  IconButton(
                                    tooltip: '用于手动抽取',
                                    icon: const Icon(
                                      Icons.casino_outlined,
                                      size: 18,
                                    ),
                                    onPressed: () =>
                                        widget.onUseManual!(r['id']),
                                  )
                                else
                                  TextButton(
                                    onPressed: () =>
                                        widget.onUseManual!(r['id']),
                                    child: const Text('手动抽取'),
                                  ),
                              if (compact)
                                IconButton(
                                  tooltip: '使用这个预设抽牌',
                                  icon: const Icon(
                                    Icons.auto_awesome_outlined,
                                    size: 18,
                                  ),
                                  onPressed: () => widget.useRule(r['id']),
                                )
                              else
                                Tooltip(
                                  message: '使用这个预设抽牌',
                                  child: TextButton(
                                    onPressed: () => widget.useRule(r['id']),
                                    child: const Text('星座牌'),
                                  ),
                                ),
                            ],
                            if (!compact)
                              IconButton(
                                tooltip: '编辑',
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                onPressed: () => _edit(kind, r),
                              ),
                            IconButton(
                              tooltip: '移除',
                              icon: const Icon(
                                Icons.remove_circle_outline,
                                size: 18,
                              ),
                              onPressed: () => _remove(kind, r),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
        if (material && total > 0)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '共 $total 项　 第 ${page + 1} / ${(total / pageSize).ceil()} 页',
                style: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              IconButton(
                tooltip: '上一页',
                icon: const Icon(Icons.chevron_left),
                onPressed: page > 0
                    ? () {
                        page--;
                        _search();
                      }
                    : null,
              ),
              IconButton(
                tooltip: '下一页',
                icon: const Icon(Icons.chevron_right),
                onPressed: (page + 1) * pageSize < total
                    ? () {
                        page++;
                        _search();
                      }
                    : null,
              ),
            ],
          ),
      ],
    );
  }
}

class _LibraryMessage extends StatelessWidget {
  const _LibraryMessage({
    required this.title,
    required this.description,
    this.action,
  });
  final String title, description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              SelectableText(
                description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (action != null) ...[const SizedBox(height: 8), action!],
            ],
          ),
        ),
      ),
    );
  }
}

class _LibraryFilter extends StatelessWidget {
  const _LibraryFilter({
    required this.label,
    required this.value,
    required this.choices,
    required this.onChanged,
  });
  final String label, value;
  final Map<String, String> choices;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 152,
    child: WorkshopSelect<String>(
      id: 'library-$label',
      label: label,
      value: choices.containsKey(value) ? value : '',
      choices: choices,
      onChanged: onChanged,
    ),
  );
}
