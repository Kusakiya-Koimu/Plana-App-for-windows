import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'idea_rule_editor.dart';
import 'idea_workspace.dart';
import 'manual_candidates.dart';
import 'rule_summary.dart';

Future<IdeaRow?> chooseManualSettings(
  BuildContext context,
  IdeaRow current,
  IdeaRow catalog,
  IdeaRow limits, {
  IdeaWorkspace? api,
  IdeaRow? preview,
  int section = 0,
  String? initialGroup,
}) => showDialog<IdeaRow>(
  context: context,
  builder: (_) => _DrawSettings(
    draft: jsonDecode(jsonEncode(current)) as IdeaRow,
    catalog: catalog,
    limits: limits,
    api: api,
    preview: preview,
    section: section,
    initialGroup: initialGroup,
  ),
);

class _DrawSettings extends StatefulWidget {
  const _DrawSettings({
    required this.draft,
    required this.catalog,
    required this.limits,
    required this.api,
    required this.preview,
    required this.section,
    required this.initialGroup,
  });
  final IdeaRow draft, catalog, limits;
  final IdeaWorkspace? api;
  final IdeaRow? preview;
  final int section;
  final String? initialGroup;
  @override
  State<_DrawSettings> createState() => _DrawSettingsState();
}

class _DrawSettingsState extends State<_DrawSettings> {
  IdeaRow get s => widget.draft;
  late final categories = ideaRows(widget.catalog['categories']);
  late int section = widget.section;
  late IdeaRow stats = widget.preview ?? {};
  late IdeaRow limits = {...widget.limits};
  Timer? timer;
  int revision = 0;
  bool waiting = false;
  String error = '';
  bool get canCheck =>
      widget.api != null &&
      categories.isNotEmpty &&
      widget.preview?['revision'] != null;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void change([IdeaRow patch = const {}]) {
    setState(() {
      s.addAll(patch);
      waiting = canCheck;
      error = '';
    });
    if (!canCheck) return;
    final ticket = ++revision;
    timer?.cancel();
    timer = Timer(const Duration(milliseconds: 240), () async {
      final next = await widget.api!
          .request(
            'manual/check',
            body: {'settings': s, 'revision': widget.preview!['revision']},
          )
          .then<IdeaRow?>(
            (v) => v as IdeaRow,
            onError: (Object e) {
              if (mounted && ticket == revision) {
                setState(() {
                  error = '$e';
                  waiting = false;
                });
              }
              return null;
            },
          );
      if (!mounted || ticket != revision || next == null) return;
      setState(() {
        stats = next;
        limits = stats['limits'] ?? {};
        waiting = false;
      });
    });
  }

  Future<void> editCandidates(IdeaRow c) async {
    final selected = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => CandidateBrowser(
        api: widget.api!,
        revision: widget.preview!['revision'],
        settings: s,
        categories: [c],
        available: stats['available'] ?? {},
        limits: limits,
        editable: true,
      ),
    );
    if (selected == null || !mounted) return;
    final id = c['id'];
    final cfg = s['categories'][id] as IdeaRow;
    if (selected.isEmpty) {
      cfg.remove('materialIds');
      limits.remove(id);
    } else {
      cfg['materialIds'] = selected.keys.toList();
      limits[id] = selected.values.toList();
      cfg['enabled'] = true;
      if (cfg['count'] == 0) cfg['count'] = 1;
      if (cfg['weight'] == 0) cfg['weight'] = 1;
    }
    change();
  }

  Widget choose(
    String title,
    String key,
    Map<String, String> choices, {
    bool affectsDraw = true,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: choices.containsKey(s[key]) ? s[key] : null,
      decoration: InputDecoration(
        labelText: title,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      items: [
        for (final e in choices.entries)
          DropdownMenuItem(
            value: e.key,
            enabled:
                key != 'materialScope' ||
                e.key != 'common' ||
                !usesRestricted(s),
            child: Text(e.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) {
        if (affectsDraw) {
          change({key: v});
        } else {
          s[key] = v;
        }
      },
    ),
  );
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final problems = List<String>.from(stats['problems'] ?? []);
    final hint = error.isNotEmpty
        ? error
        : waiting
        ? ''
        : problems.firstOrNull ?? '';
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      titlePadding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      actionsPadding: const EdgeInsets.fromLTRB(16, 6, 18, 12),
      title: Text('抽取设置', style: theme.textTheme.titleLarge),
      content: SizedBox(
        width: 750,
        height: math.min(640, MediaQuery.sizeOf(context).height * .71),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 0, label: Text('抽取方式')),
                ButtonSegment(value: 1, label: Text('分类范围')),
                ButtonSegment(value: 2, label: Text('委托文字')),
              ],
              selected: {section},
              onSelectionChanged: (v) => setState(() => section = v.first),
            ),
            const SizedBox(height: 12),
            if (section != 2)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: hint.isNotEmpty
                      ? cs.errorContainer
                      : cs.secondaryContainer.withValues(alpha: .58),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text(
                          ruleSummary(s, categories),
                          style: theme.textTheme.titleSmall,
                        ),
                        if (waiting)
                          const Text('正在更新候选…')
                        else if (stats['eligible'] != null && error.isEmpty)
                          Text(
                            "可抽 ${stats['eligible']} 项",
                            style: theme.textTheme.labelLarge,
                          ),
                      ],
                    ),
                    if (hint.isNotEmpty)
                      Text(
                        hint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onErrorContainer,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Expanded(
              child: ListView(
                key: PageStorageKey(section),
                padding: const EdgeInsets.fromLTRB(2, 6, 10, 8),
                children: [
                  if (section == 0) ...[
                    DrawCount(
                      '每批张数',
                      s['batchCount'] ?? 6,
                      (v) => change({'batchCount': v}),
                      min: 1,
                      max: 50,
                    ),
                    SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('不同卡片尽量不重复素材'),
                      value: s['varyBatch'] == true,
                      onChanged: (v) => change({'varyBatch': v}),
                    ),
                    const Divider(height: 22),
                    IdeaRuleEditor(
                      settings: s,
                      categories: categories,
                      showCastControls: false,
                      showCategories: false,
                      onChanged: change,
                    ),
                    const Divider(height: 22),
                    choose('素材库范围', 'materialScope', {
                      'common': '常用精选',
                      'reviewed': '全部已审核',
                    }),
                    if (usesRestricted(s))
                      Text(
                        '限制题材仅在「全部已审核」中可用。要切换到精选，请先在分类范围中关闭限制题材。',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      )
                    else if (hasMaterialLimits(s))
                      Text(
                        '切换素材库范围后，仍只抽取规则允许的素材。可在「分类范围」调整或解除限定。',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    if (s['useOC'] == true)
                      SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: const Text('随机角色只选标有 girl 的角色'),
                        value: s['girlsOnly'] == true,
                        onChanged: (v) => change({'girlsOnly': v}),
                      ),
                    choose('整场景梗出现频率', 'sceneMemeMode', {
                      'rare': '偶尔出现',
                      'normal': '正常',
                      'off': '不抽取',
                    }),
                  ] else if (section == 1) ...[
                    CategoryRules(
                      settings: s,
                      categories: categories,
                      available: waiting ? const {} : stats['available'] ?? {},
                      limits: limits,
                      onChanged: change,
                      onCandidates: canCheck ? editCandidates : null,
                      initialGroup: widget.initialGroup,
                    ),
                  ] else ...[
                    const Text('抽到的素材会按模板写成委托。每张卡片都可以单独修改，再复制或发送给助手。'),
                    const SizedBox(height: 12),
                    choose('委托文字模板', 'presetId', {
                      for (final p in ideaRows(widget.catalog['presets']))
                        p['id'] as String: p['name'] as String,
                    }, affectsDraw: false),
                    choose('素材语言', 'materialLanguage', {
                      'zh': '中文',
                      'en': '英文',
                      'zh-en': '中文（英文）',
                    }, affectsDraw: false),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: s['note'],
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: '补充要求',
                        helperText: '用于之后新抽的卡片',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) => s['note'] = v,
                    ),
                  ],
                ],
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
        FilledButton(
          onPressed: () => Navigator.pop(context, s),
          child: const Text('应用设置'),
        ),
      ],
    );
  }
}
