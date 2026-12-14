import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'idea_workspace.dart';
import 'material_labels.dart';
import 'manual_picker.dart';
import 'manual_brief_dialog.dart';
import 'manual_settings.dart';
import 'manual_candidates.dart';
import 'rule_picker.dart';
import 'rule_name_fields.dart';
import 'rule_summary.dart';
import 'idea_cast_controls.dart';

part 'manual_result_card.dart';

class ManualDrawView extends StatefulWidget {
  const ManualDrawView({
    super.key,
    required this.api,
    required this.catalog,
    required this.reload,
    this.sendBrief,
    this.initialRule,
  });
  final Future<void> Function(String)? sendBrief;
  final String? initialRule;
  final IdeaWorkspace api;
  final IdeaRow catalog;
  final Future<void> Function() reload;
  @override
  State<ManualDrawView> createState() => _ManualDrawViewState();
}

class _ManualDrawViewState extends State<ManualDrawView> {
  IdeaRow? data;
  bool busy = false;
  String error = '';
  List<IdeaRow> get cards => ideaRows(data!['cards']);
  IdeaRow get cfg => data!['settings'] as IdeaRow;
  @override
  void initState() {
    super.initState();
    load(widget.initialRule);
  }

  Future<void> load([String? rule]) async {
    await run(() async {
      final next = await widget.api.request('manual/state') as IdeaRow;
      if (!mounted) return;
      setState(() => data = next);
      if (rule != null) await apply('rule', {'rule': rule});
    });
  }

  Future<void> run(Future<void> Function() job) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = '';
    });
    try {
      await job();
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<dynamic> request(String action, [IdeaRow args = const {}]) =>
      widget.api.request(
        'manual/$action',
        body: {'revision': data!['revision'], ...args},
      );
  Future<void> apply(String action, [IdeaRow args = const {}]) async {
    final d = await request(action, args) as IdeaRow;
    if (!mounted) return;
    setState(() => data = {...data!, ...d});
    if ((d['message'] ?? '') != '') notice(d['message']);
    await widget.reload();
  }

  void notice(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> settings([int section = 0, String? initialGroup]) async {
    final s = await chooseManualSettings(
      context,
      cfg,
      widget.catalog,
      data!['limits'] as IdeaRow? ?? {},
      api: widget.api,
      preview: data,
      section: section,
      initialGroup: initialGroup,
    );
    if (s != null && mounted) await apply('settings', {'settings': s});
  }

  Future<void> saveRule() async {
    var name = '';
    String? problem;
    final nameValue = await showDialog<String>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (context, update) {
          void save() {
            if (name.isEmpty || name.length > 80) {
              update(
                () => problem = name.isEmpty ? '请输入规则名称' : '名称和分组合计不能超过 80 个字',
              );
              return;
            }
            Navigator.pop(c, name);
          }

          return AlertDialog(
            title: const Text('另存为抽取规则'),
            content: SizedBox(
              width: 410,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(ruleSummary(cfg, categories)),
                    const SizedBox(height: 8),
                    RuleNameFields(
                      rules: rules,
                      onChanged: (v) => name = v,
                      onSubmitted: save,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '一并保存当前角色、素材范围和批次设置。委托文字沿用使用时的设置。',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (problem != null)
                      Text(
                        problem!,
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
                onPressed: () => Navigator.pop(c),
                child: const Text('取消'),
              ),
              FilledButton(onPressed: save, child: const Text('保存')),
            ],
          );
        },
      ),
    );
    if (nameValue == null || !mounted) return;
    final id = 'manual-${DateTime.now().microsecondsSinceEpoch}';
    final r = await widget.api.request(
      'ideas/rule-preset-save',
      body: {
        'revision': data!['revision'],
        'revisionOnly': true,
        'preset': {'id': id, 'name': nameValue, 'settings': cfg},
      },
    );
    data!['revision'] = r['revision'];
    await apply('rule', {'rule': id});
    notice('已保存规则');
  }

  Future<void> pin(IdeaRow? card) async {
    final selection = await showDialog<IdeaRow>(
      context: context,
      builder: (_) => ManualMaterialPicker(
        api: widget.api,
        revision: data!['revision'],
        categories: ideaRows(widget.catalog['categories']),
        card: card,
        settings: cfg,
        categoryMode: cfg['mode'] == 'category',
        hasBatch: cards.isNotEmpty,
      ),
    );
    if (selection != null && mounted) {
      await apply('pin', {...selection, 'id': card?['id']});
    }
  }

  List<IdeaRow> supplements(IdeaRow card) =>
      ideaRows(card['supplements'] ?? card['related'] ?? []);
  Future<void> associations(IdeaRow card) async {
    final rows = ideaRows(await request('related', {'id': card['id']}));
    if (!mounted) return;
    final items = await chooseSupplements(context, rows, supplements(card));
    if (items != null && mounted) {
      await apply('supplements', {'id': card['id'], 'items': items});
    }
  }

  Future<void> export(String mode, [IdeaRow? card]) async {
    String text;
    if (mode == 'preview' && card != null) {
      final template =
          await request('template-text', {'id': card['id']}) as String;
      if (!mounted) return;
      final result = await showDialog<({String action, String text})>(
        context: context,
        builder: (_) => ManualBriefDialog(
          template: template,
          custom: card['customBrief'] as String?,
          canSend: widget.sendBrief != null,
          save: (value) async {
            if (value == card['customBrief']) return;
            final result = await widget.api.request(
              'ideas/card-brief',
              body: {
                'revision': data!['revision'],
                'id': card['id'],
                'brief': value,
                'revisionOnly': true,
              },
            );
            if (!mounted) return;
            setState(() {
              data!['revision'] = result['revision'];
              if (value == null) {
                card.remove('customBrief');
              } else {
                card['customBrief'] = value;
              }
            });
            await widget.reload();
          },
        ),
      );
      if (result == null || !mounted) return;
      mode = result.action;
      text = result.text;
    } else {
      text =
          await request('preview', {if (card != null) 'id': card['id']})
              as String;
      if (!mounted) return;
    }
    if (mode == 'assistant') {
      await widget.sendBrief!(text);
      return;
    }
    if (mode == 'file') {
      final path = await FilePicker.platform.saveFile(
        fileName: '手抽灵感.txt',
        type: FileType.custom,
        allowedExtensions: ['txt'],
      );
      if (path != null) {
        await File(path).writeAsString(text);
        notice('已导出 TXT');
      }
    } else {
      await Clipboard.setData(ClipboardData(text: text));
      notice('已复制委托');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error.isNotEmpty)
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
              TextButton(
                onPressed: busy ? null : load,
                child: const Text('重新读取'),
              ),
            ],
          ),
        if (data == null)
          Expanded(
            child: Center(
              child: busy
                  ? const CircularProgressIndicator()
                  : const SizedBox.shrink(),
            ),
          )
        else
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final wide = box.maxWidth >= 815 && box.maxHeight >= 380;
                final panelWidth = box.maxWidth >= 1120 ? 322.0 : 287.0;
                final twoColumns =
                    wide &&
                    (box.maxWidth - panelWidth - 20) >= 930 &&
                    cards.length > 1;
                final settingsPanel = setup(
                  wide: wide,
                  short: box.maxHeight < 640,
                );
                final content = CustomScrollView(
                  slivers: [
                    if (!wide)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: settingsPanel,
                        ),
                      ),
                    SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 14,
                              runSpacing: 3,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '本批灵感 · ${cards.length}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                if (cards.isNotEmpty)
                                  Text(
                                    '点击素材或角色可锁定，重抽时保留',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            tooltip: '批量操作',
                            enabled: !busy && cards.isNotEmpty,
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'copy', child: Text('复制本批')),
                              PopupMenuItem(
                                value: 'file',
                                child: Text('导出本批 TXT'),
                              ),
                              PopupMenuItem(
                                value: 'unlock',
                                child: Text('解除本批锁定'),
                              ),
                            ],
                            onSelected: (v) => run(() async {
                              if (v == 'unlock') {
                                await apply('unlock');
                              } else {
                                await export(v);
                              }
                            }),
                          ),
                        ],
                      ),
                    ),
                    if (cards.isEmpty)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 36),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.style_outlined, size: 36),
                                SizedBox(height: 10),
                                Text('抽取一批，或先选入一个素材。'),
                                SizedBox(height: 4),
                                Text('手动抽取只使用本地素材，不调用 AI。'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    SliverList.builder(
                      itemCount: twoColumns
                          ? (cards.length + 1) ~/ 2
                          : cards.length,
                      itemBuilder: (c, i) {
                        if (!twoColumns) return sheet(cards[i], i);
                        final start = i * 2;
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: sheet(cards[start], start, paired: true),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: start + 1 < cards.length
                                  ? sheet(
                                      cards[start + 1],
                                      start + 1,
                                      paired: true,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                );
                return wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: panelWidth,
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: settingsPanel,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(child: content),
                        ],
                      )
                    : content;
              },
            ),
          ),
        if (busy && data != null && ModalRoute.isCurrentOf(context) == true)
          const LinearProgressIndicator(minHeight: 2),
      ],
    );
  }

  List<IdeaRow> get categories => ideaRows(widget.catalog['categories']);
  List<IdeaRow> get rules => ideaRows(widget.catalog['rulePresets']);
  IdeaRow get available => data!['available'] ?? <String, dynamic>{};
  List<IdeaRow> get active =>
      categories.where((c) => available[c['id']]?['active'] == true).toList();

  Future<void> pickRule() async {
    final picked = await chooseDrawRule(
      context,
      rules,
      categories,
      cfg['rulePresetId'] ?? '',
      materialNames:
          widget.catalog['ruleMaterials'] ?? const <String, dynamic>{},
    );
    if (!mounted || picked == null) return;
    await apply('rule', {'rule': picked['id']});
  }

  Future<void> seeCandidates([String? group]) async {
    final list = active
        .where(
          (c) =>
              (group == null || c['group'] == group) &&
              available[c['id']]['count'] > 0,
        )
        .toList();
    if (list.isEmpty) return;
    final editGroup = await showDialog<String>(
      context: context,
      builder: (_) => CandidateBrowser(
        api: widget.api,
        revision: data!['revision'],
        settings: cfg,
        categories: list,
        available: available,
      ),
    );
    if (editGroup != null && mounted) await run(() => settings(1, editGroup));
  }

  Widget previewLine(String group, {required bool short}) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final isContent = group == 'theme';
    final n = drawTarget(cfg, categories, group);
    final matched = active
        .where((c) => c['group'] == group && available[c['id']]['count'] > 0)
        .toList();
    final guaranteed = ruleCategories(
      cfg,
      categories,
      group: group,
      summarize: true,
      available: available,
    );
    final labelLimit = isContent ? 5 : 7;
    const shortNames = {'画面照明与明暗': '照明', '局部发光与特效': '光效'};
    final labels = matched.length > (isContent ? 4 : labelLimit)
        ? matched.map((c) => c['family'] as String? ?? '其他').toSet().toList()
        : matched
              .map((c) => shortNames[c['name']] ?? c['name'] as String)
              .toList();
    final summary = guaranteed.isNotEmpty
        ? guaranteed.join(' · ')
        : labels.isEmpty
        ? (n == 0 ? '不抽取' : '暂无可抽分类')
        : "随机 ${labels.take(labelLimit).join('、')}${labels.length > labelLimit ? '等' : ''}";
    final sample = matched
        .where((c) => available[c['id']]['count'] > 1)
        .take(3)
        .map((c) => (available[c['id']]['examples'] as List?)?.firstOrNull)
        .whereType<String>()
        .map(workshopLabel)
        .join('、');
    final tip = matched.isEmpty
        ? '调整分类范围'
        : [
            '查看候选素材',
            for (final c in matched.take(7))
              "${c['name']} · ${available[c['id']]['count']} 项",
          ].join('\n');
    return Tooltip(
      message: tip,
      waitDuration: const Duration(milliseconds: 550),
      child: InkWell(
        onTap: busy
            ? null
            : matched.isEmpty
            ? () => run(() => settings(1, group))
            : () => seeCandidates(group),
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2, right: 8),
                child: Icon(
                  isContent ? Icons.category_outlined : Icons.palette_outlined,
                  size: 18,
                  color: isContent ? cs.tertiary : cs.primary,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${groupLabel(group)} · $n 项',
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        if (matched.isNotEmpty)
                          Text(
                            '${matched.length} 类',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: cs.onSurfaceVariant,
                        ),
                      ],
                    ),
                    Text(
                      summary,
                      maxLines: short ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (!short && sample.isNotEmpty)
                      Text(
                        '例如 $sample',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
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

  Widget setup({required bool wide, required bool short}) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final id = cfg['rulePresetId'];
    final rule = rules.where((r) => r['id'] == id).firstOrNull;
    final saved = rule?['settings'] as IdeaRow?;
    final adjusted =
        saved != null &&
        [
          'mode',
          'themeCount',
          'visualCount',
          'batchCount',
          'count',
          'materialScope',
        ].any((k) => saved.containsKey(k) && saved[k] != cfg[k]);
    final problems = List<String>.from(data!['problems'] ?? []);
    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '下一批',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (data!['eligible'] != null)
              TextButton(
                onPressed: busy || active.isEmpty
                    ? null
                    : () => seeCandidates(),
                child: Text(
                  "${cfg['materialScope'] == 'reviewed' ? '全部已审核' : '常用精选'} · ${data!['eligible']} 项",
                ),
              ),
          ],
        ),
        Material(
          color: cs.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: cs.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const ValueKey('manual-rule-picker'),
            onTap: busy ? null : () => run(pickRule),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '抽取规则 · ${cfg['mode'] == 'category' ? '按分类定量' : '按总数随机'}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          adjusted
                              ? "${rule?['name']} · 已调整"
                              : rule?['name'] ?? '自定义搭配',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (cfg['direction'] case final String cue
                            when cue.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(cue, style: theme.textTheme.bodySmall),
                        ],
                      ],
                    ),
                  ),
                  Icon(Icons.unfold_more, size: 19, color: cs.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
        if (categories.isNotEmpty) ...[
          const SizedBox(height: 6),
          previewLine('theme', short: short),
          previewLine('visual', short: short),
        ],
        Divider(height: short ? 6 : 16),
        IdeaCastControls(
          settings: cfg,
          workspace: widget.api,
          compact: short,
          onChanged: busy
              ? null
              : (patch) => run(() => apply('settings', {'settings': patch})),
        ),
      ],
    );
    final actions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (problems.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: cs.errorContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              problems.first,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onErrorContainer,
              ),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: busy ? null : () => run(settings),
                icon: const Icon(Icons.tune, size: 17),
                label: const Text('抽取设置'),
              ),
            ),
            IconButton(
              tooltip: '另存为抽取规则',
              onPressed: busy ? null : () => run(saveRule),
              icon: const Icon(Icons.bookmark_add_outlined),
            ),
          ],
        ),
        const SizedBox(height: 6),
        FilledButton.icon(
          onPressed: busy || problems.isNotEmpty
              ? null
              : () => run(() => apply('deal')),
          icon: const Icon(Icons.casino_outlined, size: 18),
          label: Text("抽取一批 · ${cfg['batchCount']} 张"),
        ),
        TextButton.icon(
          onPressed: busy ? null : () => run(() => pin(null)),
          icon: const Icon(Icons.add, size: 17),
          label: const Text('选入素材'),
        ),
      ],
    );
    return Material(
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
              Flexible(
                child: SingleChildScrollView(primary: false, child: controls),
              )
            else
              controls,
            SizedBox(height: short ? 2 : 8),
            actions,
          ],
        ),
      ),
    );
  }
}
