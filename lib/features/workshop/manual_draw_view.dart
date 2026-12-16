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
import 'manual_rule_directory.dart';
import 'rule_picker.dart';
import 'rule_name_fields.dart';
import 'rule_summary.dart';
import 'idea_cast_controls.dart';
import 'workshop_panel.dart';

part 'manual_result_card.dart';
part 'manual_draw_rail.dart';

class ManualDrawView extends StatefulWidget {
  const ManualDrawView({
    super.key,
    required this.api,
    required this.catalog,
    required this.reload,
    this.sendBrief,
    this.initialRule,
    this.onRevision,
  });
  final Future<void> Function(String)? sendBrief;
  final String? initialRule;
  final ValueChanged<int>? onRevision;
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
  List<IdeaRow>? _draftCards;
  List<IdeaRow> get cards => _draftCards ?? ideaRows(data!['cards']);
  bool updatingPool = false;
  IdeaRow? _draft;
  IdeaRow get cfg => _draft ?? data!['settings'] as IdeaRow;
  final _changes = <({String action, IdeaRow args})>[];
  bool get editing => _draft != null;
  String? directoryGroup;
  void clearDirectoryGroup() => setState(() => directoryGroup = null);
  final ruleAnchor = GlobalKey();
  bool pickerOpen = false;

  // Keep the controls live while the worker validates and persists the edits.
  // Only the last reply replaces the draft. Intermediate replies advance the
  // revision used by the next request, without reverting any visible controls.
  void changeSettings(IdeaRow patch) {
    if (busy) return;
    final change = {...patch}
      ..remove('rulePresetId')
      ..remove('direction');
    if (_changes.lastOrNull?.action == 'settings') {
      final previous = _changes.removeLast().args['settings'] as IdeaRow;
      patch = {...previous, ...change};
    } else {
      patch = change;
    }
    if (change.containsKey('categories') ||
        change.containsKey('materialScope')) {
      updatingPool = true;
    }
    _enqueue('settings', {'settings': patch}, {...cfg, ...change});
  }

  void changeLock(String id, [String? token]) {
    if (busy) return;
    _draftCards = [
      for (final card in cards)
        if (card['id'] != id)
          card
        else if (token == null)
          {...card, 'castLocked': card['castLocked'] != true}
        else
          {
            ...card,
            'tokens': [
              for (final item in ideaRows(card['tokens']))
                if (item['id'] == token)
                  {...item, 'locked': item['locked'] != true}
                else
                  item,
            ],
          },
    ];
    _enqueue(token == null ? 'cast-lock' : 'lock', {
      'id': id,
      'token': ?token,
    }, cfg);
  }

  void changeRule(String id) {
    if (busy) return;
    final rule = rules.firstWhere((r) => r['id'] == id);
    final saved = rule['settings'] as IdeaRow? ?? {};
    final group = ruleGroupName(rule['name']);
    directoryGroup = group;
    updatingPool = true;
    // Mirror the sparse preset defaults for an immediately editable draft.
    final next = <String, dynamic>{
      ...cfg,
      'mode': 'mixed',
      'themeCount': 2,
      'visualCount': 2,
      'distinctCategories': false,
      'sceneMemeMode': 'rare',
      'direction': '',
      'families': <String, dynamic>{},
      ...saved,
      'rulePresetId': id,
      'categories': <String, dynamic>{
        for (final c in categories)
          c['id']: <String, dynamic>{
            'enabled': false,
            'count': 1,
            'weight': 1,
            'required': false,
            ...?saved['categories']?[c['id']] as IdeaRow?,
            if (c['randomizable'] == false) 'enabled': false,
          },
      },
      if (usesRestricted(saved)) 'materialScope': 'reviewed',
    };
    _enqueue('rule', {'rule': id}, next);
  }

  void _enqueue(String action, IdeaRow args, IdeaRow next) {
    setState(() {
      error = '';
      _draft = next;
      _changes.add((action: action, args: args));
    });
    final api = widget.api;
    api.manualSave ??= _flush(api, widget.onRevision);
  }

  Future<bool> _flush(IdeaWorkspace api, ValueChanged<int>? onRevision) async {
    try {
      while (_changes.isNotEmpty) {
        final change = _changes.removeAt(0);
        final result =
            await api.request(
                  'manual/${change.action}',
                  body: {'revision': data!['revision'], ...change.args},
                )
                as IdeaRow;
        data = {...data!, ...result};
      }
      return true;
    } catch (e) {
      _changes.clear();
      error = '改动未能保存，已恢复上次保存的状态。$e';
      directoryGroup = null;
      return false;
    } finally {
      _draft = null;
      _draftCards = null;
      updatingPool = false;
      api.manualSave = null;
      if (mounted) setState(() {});
      if (data!['revision'] case final int value) onRevision?.call(value);
    }
  }

  Future<IdeaRow?> _settledPreview() async {
    final saving = widget.api.manualSave;
    if (saving != null && !await saving) return null;
    return mounted ? data : null;
  }

  @override
  void initState() {
    super.initState();
    load(widget.initialRule);
  }

  @override
  void didUpdateWidget(ManualDrawView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A rule or material can be edited while the manual page is kept alive.
    final revision = widget.catalog['revision'];
    if (data != null &&
        revision != oldWidget.catalog['revision'] &&
        revision != data!['revision']) {
      load();
    }
  }

  Future<void> load([String? rule]) async {
    await run(() async {
      final next = await widget.api.request('manual/state') as IdeaRow;
      if (!mounted) return;
      final selected = rules
          .where((r) => r['id'] == next['settings']['rulePresetId'])
          .firstOrNull;
      setState(() {
        data = next;
        directoryGroup = selected == null
            ? null
            : ruleGroupName(selected['name']);
      });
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
      final saving = widget.api.manualSave;
      if (saving != null && !await saving && data != null) return;
      if (mounted) await job();
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<dynamic> request(String action, [IdeaRow args = const {}]) =>
      widget.api.request(
        'manual/$action',
        body: {'revision': data!['revision'], 'useOC': cfg['useOC'], ...args},
      );
  Future<void> apply(String action, [IdeaRow args = const {}]) async {
    if (action == 'deal' && (data!['problems'] as List? ?? []).isNotEmpty) {
      return;
    }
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
    if (error.isNotEmpty) setState(() => error = '');
    final s = await chooseManualSettings(
      context,
      cfg,
      widget.catalog,
      data!['limits'] as IdeaRow? ?? {},
      api: widget.api,
      preview: data,
      pending: editing ? _settledPreview() : null,
      section: section,
      initialGroup: initialGroup,
    );
    if (s != null && mounted && error.isEmpty) changeSettings(s);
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
    String? edited;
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
              final saved = cards.firstWhere((c) => c['id'] == card['id']);
              if (value == null) {
                saved.remove('customBrief');
              } else {
                saved['customBrief'] = value;
              }
            });
            await widget.reload();
          },
        ),
      );
      if (result == null || !mounted) return;
      mode = result.action;
      if (mode == 'copy') edited = result.text;
    }
    // The editor saves before closing. Render the saved card for the assistant
    // so direct sends and edited sends follow the same character policy.
    final text =
        edited ??
        await request('preview', {
              if (card != null) 'id': card['id'],
              if (mode == 'assistant') 'assistant': true,
            })
            as String;
    if (!mounted) return;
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
                final panelWidth = (box.maxWidth * .21).clamp(274.0, 304.0);
                final twoColumns =
                    wide &&
                    (box.maxWidth - panelWidth - 20) >= 930 &&
                    cards.length > 1;
                final settingsPanel = setup(wide: wide);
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
                                  style: Theme.of(context).textTheme.titleSmall,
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
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                          ),
                        );
                      },
                    ),
                  ],
                );
                return wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: panelWidth, child: settingsPanel),
                          const SizedBox(width: 20),
                          Expanded(child: content),
                        ],
                      )
                    : content;
              },
            ),
          ),
        SizedBox(
          height: 2,
          child: busy && data != null && ModalRoute.isCurrentOf(context) == true
              ? const LinearProgressIndicator(minHeight: 2)
              : null,
        ),
      ],
    );
  }

  List<IdeaRow> get categories => ideaRows(widget.catalog['categories']);
  List<IdeaRow> get rules => ideaRows(widget.catalog['rulePresets']);
  IdeaRow get available => data!['available'] ?? <String, dynamic>{};
  List<IdeaRow> get active =>
      categories.where((c) => available[c['id']]?['active'] == true).toList();

  Future<void> pickRule() async {
    if (busy || pickerOpen) return;
    setState(() => pickerOpen = true);
    try {
      final picked = await chooseDrawRule(
        context,
        rules,
        categories,
        cfg['rulePresetId'] ?? '',
        anchor: ruleAnchor,
        materialNames:
            widget.catalog['ruleMaterials'] ?? const <String, dynamic>{},
      );
      if (!mounted || picked == null) return;
      changeRule(picked['id']);
    } finally {
      if (mounted) setState(() => pickerOpen = false);
    }
  }

  Future<void> seeCandidates([String? group]) async {
    if (editing && await _settledPreview() == null) return;
    if (!mounted ||
        busy ||
        editing ||
        ModalRoute.isCurrentOf(context) == false) {
      return;
    }
    final list = active
        .where(
          (c) =>
              (group == null || c['group'] == group) &&
              available[c['id']]['count'] > 0,
        )
        .toList();
    if (list.isEmpty) return settings(1, group);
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
    if (editGroup != null && mounted) await settings(1, editGroup);
  }
}
