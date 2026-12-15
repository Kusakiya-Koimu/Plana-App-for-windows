import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/material.dart';
import '../assistant/widgets/desktop_settings_dropdown.dart'
    show DesktopSettingsMenuBounds;
import 'idea_rule_editor.dart';
import 'draw_setting_controls.dart';
import 'workshop_select.dart';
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
  Future<IdeaRow?>? pending,
  int section = 0,
  String? initialGroup,
}) => showDialog<IdeaRow>(
  context: context,
  barrierColor: Theme.of(context).brightness == Brightness.dark
      ? Colors.black54
      : Theme.of(context).colorScheme.scrim.withValues(alpha: .26),
  builder: (_) => _DrawSettings(
    draft: jsonDecode(jsonEncode(current)) as IdeaRow,
    catalog: catalog,
    limits: limits,
    api: api,
    preview: preview,
    pending: pending,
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
    required this.pending,
    required this.section,
    required this.initialGroup,
  });
  final IdeaRow draft, catalog, limits;
  final IdeaWorkspace? api;
  final IdeaRow? preview;
  final Future<IdeaRow?>? pending;
  final int section;
  final String? initialGroup;
  @override
  State<_DrawSettings> createState() => _DrawSettingsState();
}

class _DrawSettingsState extends State<_DrawSettings>
    with SingleTickerProviderStateMixin {
  late final IdeaRow s = widget.draft;
  late final tabs = TabController(
    length: 3,
    vsync: this,
    initialIndex: widget.section,
  );
  void switchSection(int i) {
    tabs.animateTo(i);
    setState(() => section = i);
  }

  late final categories = ideaRows(widget.catalog['categories']);
  late int section = widget.section;
  late IdeaRow stats = widget.preview ?? {};
  late IdeaRow limits = {...widget.limits};
  Timer? timer;
  int revision = 0;
  bool waiting = false;
  final _stepPointers = <int>{};
  bool _checkOnRelease = false;
  String error = '';
  bool get canCheck =>
      widget.api != null &&
      categories.isNotEmpty &&
      widget.preview?['revision'] != null;

  @override
  void initState() {
    super.initState();
    final pending = widget.pending;
    if (pending == null) return;
    waiting = true;
    pending.then((next) {
      if (!mounted) return;
      if (next == null) {
        Navigator.pop(context);
        return;
      }
      if (revision == 0) {
        setState(() {
          stats = next;
          limits = next['limits'] ?? {};
          waiting = false;
        });
      }
    });
  }

  Future<IdeaRow?> get _preview =>
      widget.pending ?? Future.value(widget.preview);

  @override
  void dispose() {
    timer?.cancel();
    tabs.dispose();
    super.dispose();
  }

  bool _startStep(DrawStepStarted event) {
    if (canCheck && _stepPointers.add(event.pointer) && waiting) {
      // A previous tap may still be debouncing or awaiting a worker reply.
      timer?.cancel();
      revision++;
      _checkOnRelease = true;
    }
    return false;
  }

  void _endStep(PointerEvent event) {
    if (!_stepPointers.remove(event.pointer) || _stepPointers.isNotEmpty) {
      return;
    }
    if (!_checkOnRelease) return;
    _checkOnRelease = false;
    change();
  }

  void change([IdeaRow patch = const {}]) {
    setState(() => s.addAll(patch));
    if (!canCheck) return;
    if (_stepPointers.isNotEmpty) {
      _checkOnRelease = true;
      return;
    }
    waiting = true;
    final ticket = ++revision;
    timer?.cancel();
    timer = Timer(const Duration(milliseconds: 240), () async {
      final preview = await _preview;
      if (!mounted || ticket != revision || preview == null) return;
      final next = await widget.api!
          .request(
            'manual/check',
            body: {'settings': s, 'revision': preview['revision']},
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
        error = '';
        waiting = false;
      });
    });
  }

  Future<void> editCandidates(IdeaRow c) async {
    final preview = await _preview;
    if (!mounted || preview == null) return;
    final selected = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => CandidateBrowser(
        api: widget.api!,
        revision: preview['revision'],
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
    final current = materialLimit(cfg, s['materialScope']) ?? const <String>[];
    if (cfg['purpose'] == null &&
        setEquals(current.toSet(), selected.keys.toSet())) {
      return;
    }
    cfg.remove('purpose');
    cfg.remove('expandReviewed');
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

  void restoreDefaults() {
    // A reset is only a draft. Keep the user's cast, export template and note.
    limits = {};
    change({
      'batchCount': 6,
      'varyBatch': true,
      'mode': 'mixed',
      'themeCount': 2,
      'visualCount': 1,
      'distinctCategories': true,
      'materialScope': 'common',
      'girlsOnly': true,
      'sceneMemeMode': 'off',
      'families': <String, dynamic>{},
      'categories': <String, dynamic>{
        for (final c in categories)
          c['id']: <String, dynamic>{
            'enabled':
                c['randomizable'] != false &&
                c['defaultEnabled'] != false &&
                !const {
                  'clothing',
                  'events',
                  'format',
                  'restricted',
                }.contains(c['id']),
            'count': 1,
            'weight': 1,
            'required': false,
          },
      },
    });
  }

  String get summary => s['mode'] == 'category'
      ? "定量 ${drawTarget(s, categories, 'theme') + drawTarget(s, categories, 'visual')} 项 · ${s['batchCount'] ?? 6} 张"
      : ruleSummary(s, categories);

  Widget heading(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
    child: Text(
      title,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );

  Widget choose(
    String key,
    Map<String, String> choices, {
    bool affectsDraw = true,
  }) => WorkshopSelect<String>(
    id: 'draw-$key',
    value: s[key],
    choices: choices,
    preferAbove: key == 'sceneMemeMode',
    disabled: (v) =>
        key == 'materialScope' && v == 'common' && usesRestricted(s),
    onChanged: (v) {
      if (affectsDraw) {
        change({key: v});
      } else {
        setState(() => s[key] = v);
      }
    },
  );

  Widget toggle(String key, {bool fallback = false}) => Switch(
    key: ValueKey('draw-$key'),
    value: s[key] as bool? ?? fallback,
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    onChanged: (value) => change({key: value}),
  );

  Widget modeSwitch(bool mixed) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: cs.outlineVariant.withValues(alpha: .42),
              ),
            ),
            child: Row(
              children: [
                for (final (value, title) in [
                  ('mixed', '按总数随机'),
                  ('category', '按分类定量'),
                ])
                  Expanded(
                    child: Semantics(
                      selected: (value == 'mixed') == mixed,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: (value == 'mixed') == mixed
                              ? settingSurface(theme)
                              : Colors.transparent,
                          foregroundColor: (value == 'mixed') == mixed
                              ? cs.primary
                              : cs.onSurfaceVariant,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          visualDensity: VisualDensity.standard,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          minimumSize: const Size(0, 31),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 5,
                          ),
                          textStyle: theme.textTheme.titleSmall,
                        ),
                        onPressed: () {
                          if (value != s['mode']) change({'mode': value});
                        },
                        child: Text(title, textAlign: TextAlign.center),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SettingHint(
            mixed ? '先抽必选项，其余按权重随机补位。' : '每个启用的分类都按指定数量抽取，可在「分类范围」逐项调整数量。',
          ),
        ],
      ),
    );
  }

  List<Widget> drawOptions() {
    final mixed = s['mode'] != 'category', cs = Theme.of(context).colorScheme;
    return [
      heading('批次与去重'),
      SettingCard(
        children: [
          SettingRow(
            Icons.style_outlined,
            '每批张数',
            '每次点击「抽取一批」生成的灵感卡片数量',
            DrawStepper(
              '每批张数',
              s['batchCount'] ?? 6,
              (v) => change({'batchCount': v}),
              min: 1,
              max: 50,
            ),
          ),
          SettingRow(
            Icons.shuffle,
            '不同卡片尽量不重复素材',
            '同批卡片优先错开已经抽过的素材',
            toggle('varyBatch'),
          ),
        ],
      ),
      const SizedBox(height: 14),
      heading('每张抽什么'),
      SettingCard(
        children: [
          modeSwitch(mixed),
          if (mixed) ...[
            SettingRow(
              Icons.category_outlined,
              '内容',
              '人物、场景、物品、动作等主题要素',
              DrawStepper(
                '内容',
                s['themeCount'] ?? 2,
                (v) => change({'themeCount': v}),
                max: 30,
              ),
              color: cs.tertiary,
            ),
            SettingRow(
              Icons.palette_outlined,
              '画面',
              '构图、视角、光影、配色与表现技法',
              DrawStepper(
                '画面',
                s['visualCount'] ?? 2,
                (v) => change({'visualCount': v}),
                max: 30,
              ),
            ),
            SettingRow(
              Icons.filter_alt_outlined,
              '同一张内，每个小类最多抽一项',
              '避免同一张卡片抽到多个同类素材',
              toggle('distinctCategories'),
              color: cs.onSurfaceVariant,
            ),
          ] else
            SettingRow(
              Icons.tune,
              '当前定量总计 · $summary',
              '切换到「分类范围」可为每个小类设置抽取项数',
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                  side: BorderSide(color: cs.outlineVariant),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                onPressed: () => switchSection(1),
                child: const Text('去调整分类'),
              ),
            ),
        ],
      ),
      const SizedBox(height: 14),
      heading('素材池与特殊规则'),
      SettingCard(
        children: [
          SettingRow(
            Icons.storage_outlined,
            '素材库范围',
            usesRestricted(s)
                ? '请先在「分类范围」关闭限制题材，才能切换到精选。'
                : expandsReviewed(s)
                ? expandedScopeHint
                : hasMaterialLimits(s)
                ? '切换素材库范围后，仍按用途和手选清单抽取。可在「分类范围」调整。'
                : '全部已审核包含常用精选。',
            choose('materialScope', const {
              'common': '常用精选',
              'reviewed': '全部已审核',
            }),
            field: true,
          ),
          SettingRow(
            Icons.person_outline,
            '随机角色只选标有 girl 的角色',
            s['useOC'] == false ? '开启角色库后生效，不影响手动选定的角色' : '仅筛选随机补位的角色，保留已指定的角色',
            toggle('girlsOnly', fallback: true),
          ),
          SettingRow(
            Icons.auto_awesome_outlined,
            '整场景梗出现频率',
            '调整整场景主题梗参与随机抽取的机会',
            choose('sceneMemeMode', const {
              'off': '不抽取',
              'rare': '偶尔出现',
              'normal': '正常',
            }),
            field: true,
            color: cs.onSurfaceVariant,
          ),
        ],
      ),
    ];
  }

  List<Widget> briefOptions() {
    final theme = Theme.of(context), cs = theme.colorScheme;
    const languageNotes = {
      'zh': '使用中文描述素材',
      'en': '使用英文标签，方便转成提示词',
      'zh-en': '中文名称后附上英文标签',
    };
    final presets = ideaRows(widget.catalog['presets']);
    return [
      const SettingHint('抽到的素材会按模板写成委托。每张卡片都可以单独修改，再复制或发送给助手。'),
      const SizedBox(height: 14),
      heading('模板与输出语言'),
      SettingCard(
        children: [
          SettingRow(
            Icons.description_outlined,
            '委托文字模板',
            '可以在「规则与模板」中管理导出模板',
            choose('presetId', {
              for (final p in presets) p['id'] as String: p['name'] as String,
            }, affectsDraw: false),
            field: true,
          ),
          SettingRow(
            Icons.translate,
            '素材语言',
            languageNotes[s['materialLanguage']] ?? '设置素材名称的输出语言',
            choose('materialLanguage', const {
              'zh': '中文',
              'en': '英文',
              'zh-en': '中文（英文）',
            }, affectsDraw: false),
            field: true,
          ),
        ],
      ),
      const SizedBox(height: 14),
      heading('补充要求'),
      SettingCard(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      color: cs.onSurfaceVariant,
                      size: 17,
                    ),
                    const SizedBox(width: 8),
                    Text('附加创作指令', style: theme.textTheme.titleSmall),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: const ValueKey('draw-note'),
                  initialValue: s['note'],
                  minLines: 3,
                  maxLines: 6,
                  style: theme.textTheme.bodyMedium,
                  decoration: InputDecoration(
                    hintText: '例如，整体保持轻松的插画氛围，简化建筑背景…',
                    filled: true,
                    fillColor: cs.primary.withValues(alpha: .045),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: cs.outlineVariant),
                    ),
                  ),
                  onChanged: (v) => s['note'] = v,
                ),
                const SizedBox(height: 8),
                Text(
                  '只用于之后新抽的卡片，已编辑的委托会保留。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ];
  }

  Widget header(bool narrow) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final details = Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: .055),
        border: Border.all(color: cs.primary.withValues(alpha: .32)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Wrap(
        spacing: 7,
        runSpacing: 3,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            summary,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
          if (!waiting && stats['eligible'] != null && error.isEmpty)
            Text(
              "·  可抽 ${stats['eligible']} 项",
              style: theme.textTheme.bodySmall?.copyWith(color: cs.primary),
            ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(narrow ? 12 : 20, 14, 10, 8),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: cs.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.tune,
                  size: 19,
                  color: cs.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '抽取设置',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '调整数量、分类范围与委托模板',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!narrow && section != 2) ...[
                details,
                const SizedBox(width: 8),
              ],
              IconButton(
                tooltip: '关闭',
                icon: const Icon(Icons.close, size: 19),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        if (narrow && section != 2)
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 4),
            child: details,
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TabBar(
            controller: tabs,
            onTap: switchSection,
            labelColor: cs.primary,
            unselectedLabelColor: cs.onSurfaceVariant,
            labelStyle: theme.textTheme.titleSmall,
            unselectedLabelStyle: theme.textTheme.titleSmall,
            indicatorColor: cs.primary,
            indicatorWeight: 3,
            indicatorSize: TabBarIndicatorSize.label,
            dividerHeight: 0,
            labelPadding: EdgeInsets.zero,
            tabs: [
              for (final title in ['抽取方式', '分类范围', '委托文字'])
                Tab(
                  height: 40,
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(title)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget footer(bool narrow) => Padding(
    padding: EdgeInsets.symmetric(horizontal: narrow ? 8 : 16, vertical: 10),
    child: Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              icon: const Icon(Icons.restart_alt, size: 17),
              label: const Text('恢复默认'),
              onPressed: restoreDefaults,
            ),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        const SizedBox(width: 6),
        FilledButton(
          style: FilledButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: narrow ? 14 : 21),
            minimumSize: const Size(0, 34),
            visualDensity: VisualDensity.standard,
          ),
          onPressed: () => Navigator.pop(context, s),
          child: const Text('应用设置'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Listener(
    // End at the dialog, even when the button becomes disabled at a limit.
    onPointerUp: _endStep,
    onPointerCancel: _endStep,
    child: NotificationListener<DrawStepStarted>(
      onNotification: _startStep,
      child: _dialog(context),
    ),
  );

  Widget _dialog(BuildContext context) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final background = settingsBackground(theme);
    final chrome = dark
        ? cs.surfaceContainerLow
        : Color.alphaBlend(
            cs.primary.withValues(alpha: .018),
            cs.surfaceContainerLowest,
          );
    final problems = List<String>.from(stats['problems'] ?? []);
    // Keep the last result in place until its replacement is ready.
    final hint = error.isNotEmpty ? error : problems.firstOrNull ?? '';
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      backgroundColor: chrome,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: DesktopSettingsMenuBounds(
        child: SizedBox(
          width: 700,
          height: math.min(650, MediaQuery.sizeOf(context).height - 32),
          child: LayoutBuilder(
            builder: (context, box) {
              final narrow =
                  box.maxWidth < MediaQuery.textScalerOf(context).scale(565);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header(narrow),
                  const Divider(height: 1),
                  Expanded(
                    child: ColoredBox(
                      color: background,
                      child: SingleChildScrollView(
                        key: PageStorageKey('draw-settings-$section'),
                        primary: false,
                        padding: EdgeInsets.fromLTRB(
                          narrow ? 10 : 18,
                          14,
                          narrow ? 10 : 18,
                          18,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (hint.isNotEmpty && section != 2) ...[
                              SettingHint(hint, warning: true),
                              const SizedBox(height: 12),
                            ],
                            if (section == 0)
                              ...drawOptions()
                            else if (section == 1)
                              CategoryRules(
                                settings: s,
                                initialGroup: widget.initialGroup,
                                categories: categories,
                                available: stats['available'] ?? {},
                                limits: limits,
                                onChanged: change,
                                onCandidates: canCheck ? editCandidates : null,
                              )
                            else
                              ...briefOptions(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  footer(narrow),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
