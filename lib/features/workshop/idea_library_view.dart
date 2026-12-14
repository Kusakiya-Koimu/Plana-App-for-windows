import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../desktop/library_controls.dart';
import 'idea_workspace.dart';
import 'idea_rule_editor.dart';
import 'material_labels.dart';
import 'rule_summary.dart';
import 'rule_name_fields.dart';

const _statuses = {
  'common': '常用精选',
  'reviewed': '已审核',
  'pending': '待审核',
  'archived': '已归档',
};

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
  String query = '', category = '', status = '', error = '';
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
      ruleGroup = category = status = '';
      debounce?.cancel();
      query = '';
      search.clear();
      page = 0;
      error = '';
    }
    if (category.isNotEmpty && !categories.any((c) => c['id'] == category)) {
      category = '';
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
            'category': category,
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
    var group = 'theme', family = '', name = '';
    final result = await showDialog<IdeaRow>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          final families = {
            for (final c in categories)
              if (c['group'] == group) c['family'] as String? ?? '其他',
          };
          return AlertDialog(
            title: const Text('新建素材分类'),
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
            ),
            content: SizedBox(
              width: 430,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'theme', label: Text('内容')),
                        ButtonSegment(value: 'visual', label: Text('画面')),
                      ],
                      selected: {group},
                      onSelectionChanged: (v) => update(() => group = v.first),
                    ),
                    const SizedBox(height: 12),
                    Autocomplete<String>(
                      optionsBuilder: (text) =>
                          families.where((f) => f.contains(text.text.trim())),
                      onSelected: (v) => family = v,
                      fieldViewBuilder: (context, controller, focus, submit) =>
                          TextField(
                            controller: controller,
                            maxLength: 60,
                            focusNode: focus,
                            onSubmitted: (_) => submit(),
                            decoration: const InputDecoration(
                              labelText: '大类',
                              hintText: '选已有大类或输入新名称，留空归入其他',
                            ),
                            onChanged: (v) => family = v.trim(),
                          ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      decoration: const InputDecoration(labelText: '小类名称'),
                      maxLength: 60,
                      onChanged: (v) => update(() => name = v.trim()),
                    ),
                    const Text('新分类默认不参与抽取。添加已审核素材后，在抽取规则中勾选这个小类即可。'),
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
                onPressed: name.isEmpty
                    ? null
                    : () => Navigator.pop(context, <String, dynamic>{
                        'name': name,
                        'group': group,
                        'family': family.isEmpty ? '其他' : family,
                        'defaultEnabled': false,
                      }),
                child: const Text('创建'),
              ),
            ],
          );
        },
      ),
    );
    if (result == null) return;
    if (await _mutate('category-save', {'category': result}) && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('已创建 ${_path(result)}，添加素材时可选择。')));
    }
  }

  Future<void> _edit(String kind, [IdeaRow? old]) async {
    final row = Map<String, dynamic>.from(old ?? {});
    final material = kind == 'material', rule = kind == 'rule-preset';
    final cats = categories;
    final ids = List<String>.from(
      row['categoryIds'] ?? [if (category.isNotEmpty) category],
    );
    var label = (row[material ? 'label' : 'name'] ?? '') as String;
    var aliases = (row['aliases'] as List? ?? []).join('、');
    var review = row['status'] as String? ?? 'pending';
    var people = row['minPeople'] as int? ?? 1;
    var exactPeople = row['exactPeople'] == true;
    var note = row[material ? 'note' : 'template'] as String? ?? '';
    const excluded = {'clothing', 'events', 'format'};
    final settings = old != null && rule
        ? jsonDecode(jsonEncode(row['settings'])) as IdeaRow
        : <String, dynamic>{
            if (rule) ...{
              'mode': 'mixed',
              'themeCount': 2,
              'visualCount': 2,
              'distinctCategories': false,
              'count': 1,
              'useOC': true,
              'categories': <String, dynamic>{
                for (final c in cats)
                  c['id'] as String: <String, dynamic>{
                    'enabled':
                        c['defaultEnabled'] != false &&
                        c['randomizable'] != false &&
                        !excluded.contains(c['id']),
                    'count': 1,
                    'weight': 1,
                  },
              },
            },
          };
    String problem = '';
    final content = await showDialog<IdeaRow>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          final selected = cats.where((c) => ids.contains(c['id'])).toList();
          return AlertDialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
            ),
            title: Text(
              '${old == null ? '添加' : '编辑'}${material
                  ? '素材'
                  : rule
                  ? '抽取规则'
                  : '导出模板'}',
            ),
            content: SizedBox(
              width: rule ? 710 : 530,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (rule)
                      RuleNameFields(
                        initial: row['name'] ?? '',
                        rules: ideaRows(widget.catalog['rulePresets']),
                        onChanged: (v) => label = v,
                      )
                    else
                      TextFormField(
                        initialValue: label,
                        decoration: const InputDecoration(labelText: '名称'),
                        onChanged: (v) => label = v,
                      ),
                    if (material) ...[
                      const SizedBox(height: 10),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          selected.isEmpty
                              ? '选择素材分类'
                              : '素材分类 · ${selected.length}',
                        ),
                        subtitle: Text(
                          selected.isEmpty
                              ? '可同时归入多个分类'
                              : selected.map(_path).join('\n'),
                        ),
                        trailing: const Icon(Icons.unfold_more_rounded),
                        onTap: () async {
                          final next = await _categoriesDialog(
                            context,
                            cats,
                            ids,
                          );
                          if (next != null && context.mounted) {
                            update(
                              () => ids
                                ..clear()
                                ..addAll(next),
                            );
                          }
                        },
                      ),
                      TextFormField(
                        initialValue: aliases,
                        decoration: const InputDecoration(
                          labelText: '别名（用顿号隔开）',
                        ),
                        onChanged: (v) => aliases = v,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              initialValue: people,
                              decoration: InputDecoration(
                                labelText: exactPeople ? '固定人数' : '最低人数',
                              ),
                              items: [
                                for (var i = 1; i <= 6; i++)
                                  DropdownMenuItem(value: i, child: Text('$i')),
                              ],
                              onChanged: (v) => people = v!,
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 150,
                            child: CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              title: const Text('仅限该人数'),
                              value: exactPeople,
                              onChanged: (v) => update(() => exactPeople = v!),
                            ),
                          ),
                        ],
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: review,
                        decoration: const InputDecoration(labelText: '审核状态'),
                        items: [
                          for (final e in _statuses.entries)
                            DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            ),
                        ],
                        onChanged: (v) => update(() => review = v!),
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _availability(review, selected),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (rule) ...[
                      TextFormField(
                        initialValue: settings['direction'] ?? '',
                        minLines: 1,
                        maxLines: 4,
                        maxLength: 160,
                        decoration: const InputDecoration(
                          labelText: '创作思路（可选）',
                          hintText: '一句话说明抽到的素材可以怎样画在一起',
                        ),
                        onChanged: (v) => settings['direction'] = v.trim(),
                      ),
                      IdeaRuleEditor(settings: settings, categories: cats),
                    ] else
                      TextFormField(
                        initialValue: note,
                        minLines: 2,
                        maxLines: 12,
                        decoration: InputDecoration(
                          labelText: material ? '备注' : '导出模板',
                        ),
                        onChanged: (v) => note = v,
                      ),
                    if (problem.isNotEmpty)
                      Text(
                        problem,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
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
                onPressed: () {
                  if (label.trim().isEmpty) {
                    update(() => problem = '请输入名称');
                    return;
                  }
                  if (rule && label.length > 80) {
                    update(() => problem = '名称和分组合计不能超过 80 个字');
                    return;
                  }
                  if (material && ids.isEmpty) {
                    update(() => problem = '请至少选择一个素材分类');
                    return;
                  }
                  if (rule) row['settings'] = settings;
                  if (material) {
                    row.addAll({
                      'label': label.trim(),
                      'categoryIds': ids.toSet().toList(),
                      'minPeople': people,
                      'exactPeople': exactPeople,
                      'aliases': aliases
                          .split('、')
                          .map((s) => s.trim())
                          .where((s) => s.isNotEmpty)
                          .toList(),
                      'note': note,
                    });
                  } else {
                    row['name'] = label.trim();
                    if (!rule) row['template'] = note;
                  }
                  Navigator.pop(
                    context,
                    material
                        ? {'material': row, 'status': review}
                        : {'preset': row},
                  );
                },
                child: const Text('保存'),
              ),
            ],
          );
        },
      ),
    );
    if (content != null) await _mutate('$kind-save', content);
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
    final selectedCat = cats.where((c) => c['id'] == category).firstOrNull;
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
        (material && (category.isNotEmpty || status.isNotEmpty));
    void resetFilters() {
      search.clear();
      setState(() {
        query = category = status = ruleGroup = '';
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
                              r['settings']['direction'] as String? ?? '',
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
                    ? '搜索素材名称或别名'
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
              Tooltip(
                message: selectedCat == null ? '素材分类' : _path(selectedCat),
                child: OutlinedButton.icon(
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_drop_down, size: 18),
                  label: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 176),
                    child: Text(
                      selectedCat == null
                          ? '全部分类'
                          : '${selectedCat['family'] ?? '其他'} · ${selectedCat['name']}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  onPressed: () async {
                    final result = await _categoriesDialog(context, cats, [
                      category,
                    ], filter: true);
                    if (result == null || !mounted) return;
                    category = result.single;
                    page = 0;
                    _search();
                  },
                ),
              ),
              _LibraryFilter(
                label: '审核状态',
                value: status,
                choices: {'': '全部状态', ..._statuses, 'reviewed': '已审核（非精选）'},
                onChanged: (v) {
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
                    category,
                    status,
                  )),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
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
                            ...selected.map(_path),
                          ].join('  /  ')
                        : templates
                        ? r['template'] as String
                        : [
                            if (r['settings']['direction'] case final String cue
                                when cue.isNotEmpty)
                              cue,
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
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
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
                                  '${_statuses[r['status']]} · ${_availability(r['status'], selected)}',
                                  style: Theme.of(context).textTheme.labelSmall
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
                                  onPressed: () => widget.onUseManual!(r['id']),
                                )
                              else
                                TextButton(
                                  onPressed: () => widget.onUseManual!(r['id']),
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

String _path(IdeaRow c) =>
    '${groupLabel(c['group'])} › ${c['family'] ?? '其他'} › ${c['name']}';

String _availability(String status, List<IdeaRow> selected) {
  if (selected.isNotEmpty &&
      selected.every((c) => c['randomizable'] == false)) {
    return '仅供查阅';
  }
  return switch (status) {
    'common' => '两种范围都可抽',
    'reviewed' => '仅「全部已审核」可抽',
    _ => '不参与抽取',
  };
}

Future<List<String>?> _categoriesDialog(
  BuildContext context,
  List<IdeaRow> categories,
  List<String> ids, {
  bool filter = false,
}) {
  final chosen = ids.toSet();
  final sorted = [...categories]..sort((a, b) => _path(a).compareTo(_path(b)));
  var query = '';
  return showDialog<List<String>>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, update) {
        final shown = sorted
            .where((c) => _path(c).toLowerCase().contains(query))
            .toList();
        return AlertDialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          title: Text(filter ? '素材分类' : '素材分类 · 已选 ${chosen.length} / 30'),
          content: SizedBox(
            width: 480,
            height: 430,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: '搜索大类或小类',
                    isDense: true,
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) =>
                      update(() => query = v.trim().toLowerCase()),
                ),
                const SizedBox(height: 6),
                if (filter && query.isEmpty)
                  ListTile(
                    title: const Text('全部分类'),
                    selected: chosen.contains(''),
                    onTap: () => Navigator.pop(context, ['']),
                  ),
                Expanded(
                  child: shown.isEmpty
                      ? Center(
                          child: Text(
                            sorted.isEmpty ? '请先导入含分类的素材库' : '没有匹配的分类',
                          ),
                        )
                      : ListView.builder(
                          key: ValueKey(query),
                          itemCount: shown.length,
                          itemBuilder: (context, index) {
                            final c = shown[index],
                                id = c['id'] as String,
                                selected = chosen.contains(id);
                            final title = Text(_path(c));
                            final subtitle = c['randomizable'] == false
                                ? const Text('仅供查阅')
                                : null;
                            return filter
                                ? ListTile(
                                    dense: true,
                                    title: title,
                                    subtitle: subtitle,
                                    selected: selected,
                                    onTap: () => Navigator.pop(context, [id]),
                                  )
                                : CheckboxListTile(
                                    dense: true,
                                    title: title,
                                    subtitle: subtitle,
                                    value: selected,
                                    onChanged: !selected && chosen.length >= 30
                                        ? null
                                        : (v) => update(
                                            () => v!
                                                ? chosen.add(id)
                                                : chosen.remove(id),
                                          ),
                                  );
                          },
                        ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            if (!filter)
              FilledButton(
                onPressed: chosen.isEmpty
                    ? null
                    : () => Navigator.pop(context, chosen.toList()),
                child: const Text('确定'),
              ),
          ],
        );
      },
    ),
  );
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
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: [
      for (final e in choices.entries)
        MenuItemButton(
          trailingIcon: e.key == value
              ? const Icon(Icons.check, size: 16)
              : null,
          onPressed: () => onChanged(e.key),
          child: Text(e.value),
        ),
    ],
    builder: (context, controller, _) => Tooltip(
      message: label,
      child: OutlinedButton.icon(
        onPressed: controller.isOpen ? controller.close : controller.open,
        iconAlignment: IconAlignment.end,
        icon: const Icon(Icons.arrow_drop_down, size: 18),
        label: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 156),
          child: Text(
            choices[value] ?? choices['']!,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    ),
  );
}
