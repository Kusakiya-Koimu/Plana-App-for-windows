import 'dart:async';
import 'dart:io' show ProcessException;
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/store/ui_prefs.dart';
import '../generate/canvas_state.dart';
import 'idea_workspace_provider.dart';
import 'idea_library_view.dart';
import 'manual_draw_view.dart';
import 'idea_options.dart';
import 'rule_summary.dart';
import 'idea_workspace.dart';
import 'package:file_picker/file_picker.dart';
import 'tarot_card.dart';
import 'idea_draw_monitor.dart';

class IdeaStudioScreen extends ConsumerStatefulWidget {
  const IdeaStudioScreen({
    super.key,
    this.active = true,
    this.workspace,
    this.sendBrief,
  });
  final bool active;
  final Future<void> Function(String)? sendBrief;
  final IdeaWorkspace? workspace;
  @override
  ConsumerState<IdeaStudioScreen> createState() => _IdeaStudioScreenState();
}

class _IdeaStudioScreenState extends ConsumerState<IdeaStudioScreen> {
  late final IdeaWorkspace api =
      widget.workspace ?? ref.read(ideaWorkspaceProvider);
  IdeaRow? catalog;
  IdeaRow state = {'phase': 'idle', 'cards': []};
  IdeaRow options = {
    'planner': '',
    'writer': '',
    'preset': '',
    'scope': '',
    'plannerStream': false,
    'cast': <String>[],
    'noCast': false,
    'note': '',
  };
  Timer? timer;
  int tab = 4;
  String? manualRule;
  String error = '', selected = '';
  String notice = '';
  bool pending = false;
  final _detailsKey = GlobalKey();
  final drafts = <String, TextEditingController>{};
  final images = <String, Future<Uint8List>>{};
  bool get busy => state['phase'] == 'planning' || state['phase'] == 'drawing';
  List<IdeaRow> get cards => ideaRows(state['cards']);
  void _select(String id) {
    setState(() {
      selected = selected == id ? '' : id;
      notice = '';
    });
    if (selected.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final details = _detailsKey.currentContext;
      if (details == null) return;
      final viewport = Scrollable.of(details).position.viewportDimension;
      // Reveal ordinary briefs with minimal motion. Start long briefs at the title.
      unawaited(
        Scrollable.ensureVisible(
          details,
          alignmentPolicy: details.size!.height > viewport
              ? ScrollPositionAlignmentPolicy.explicit
              : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          duration: MediaQuery.disableAnimationsOf(details)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        ),
      );
    });
  }

  @override
  void initState() {
    super.initState();
    _connect();
  }

  @override
  void didUpdateWidget(IdeaStudioScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      tab = 4;
      manualRule = null;
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    for (final c in drafts.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _catalog({bool builtin = false}) async {
    final data =
        await api.request(builtin ? 'ideas/builtin' : 'ideas/catalog')
            as IdeaRow?;
    if (mounted) setState(() => catalog = data);
  }

  void _adopt(IdeaRow next) {
    if (!mounted) return;
    setState(() {
      state = next;
      error = '';
      if (!cards.any((r) => r['id'] == selected)) selected = '';
    });
    timer?.cancel();
    if (busy) timer = Timer(const Duration(seconds: 2), _refresh);
  }

  Future<void> _refresh() async {
    try {
      _adopt(await api.request('constellation/state') as IdeaRow);
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    }
  }

  Future<void> _connect({bool builtin = false}) async {
    setState(() {
      pending = true;
      error = '';
    });
    try {
      await api.connect();
      await _catalog(builtin: builtin);
      if (catalog == null) return;
      await _refresh();
      if (mounted && state['options'] != null) {
        setState(() => options = state['options'] as IdeaRow);
      }
    } catch (e) {
      debugPrint('Idea workspace: $e');
      if (mounted) {
        setState(
          () => error = e is ProcessException && e.errorCode == 2
              ? '无法启动灵感工坊。请安装 Python 3.10 或更高版本，将 pythonw.exe 加入 PATH 后重新启动 Plana。'
              : '$e',
        );
      }
    } finally {
      if (mounted) setState(() => pending = false);
    }
  }

  Future<void> _action(String name, IdeaRow body) async {
    if (pending || (busy && name != 'stop-plan')) return;
    setState(() {
      pending = true;
      error = '';
    });
    try {
      final data =
          await api.request('constellation/$name', body: body) as IdeaRow;
      _adopt(data);
      if (name == 'plan' && mounted) setState(() => selected = '');
      if (name == 'edit' && mounted) setState(() => notice = '已保存创作要求');
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => pending = false);
    }
  }

  Future<void> _options() async {
    if (catalog == null || pending) return;
    setState(() => pending = true);
    try {
      final data = await Future.wait<dynamic>([
        api.request('workshop/models'),
        api.request('ideas/ocs').then((v) => ideaRows(v['records'])),
      ]);
      if (!mounted) return;
      final result = await chooseIdeaOptions(
        context,
        options,
        ideaRows(catalog!['rulePresets']),
        ideaRows(data[1]),
        ideaRows(data[0]),
        ideaRows(catalog!['categories']),
        catalog!['ruleMaterials'] ?? const <String, dynamic>{},
      );
      if (result != null && mounted) {
        final saved = await api.request('constellation/options', body: result);
        if (mounted) setState(() => options = saved['options'] as IdeaRow);
      }
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => pending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final newCanvas = ref.watch(
      uiPrefsProvider.select((p) => p.workshopNewCanvas),
    );
    final canvasName = ref.watch(
      canvasWorkspaceProvider.select((w) => w.active.name),
    );
    final noNewCards = state['phase'] == 'empty' || state['message'] == '已停止抽牌';
    final showRunFirst =
        state['runEvents'] != null &&
        (state['phase'] == 'planning' ||
            state['phase'] == 'error' ||
            noNewCards);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final inset = box.maxWidth < 660 ? 14.0 : 30.0;
            return Padding(
              padding: EdgeInsets.fromLTRB(inset, 20, inset, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 24,
                    runSpacing: 8,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (Navigator.canPop(context)) const BackButton(),
                          Text(
                            '灵感工坊',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final (i, label, icon) in [
                              (4, '手动抽取', Icons.casino_outlined),
                              (0, '星座牌', Icons.style_outlined),
                              (1, '素材库', Icons.grid_view),
                              (2, '规则与模板', Icons.tune),
                            ])
                              Padding(
                                padding: const EdgeInsets.only(right: 5),
                                child: Semantics(
                                  selected: tab == i,
                                  child: TextButton.icon(
                                    onPressed: () => setState(() {
                                      manualRule = null;
                                      tab = i;
                                    }),
                                    icon: box.maxWidth < 510
                                        ? null
                                        : Icon(icon, size: 17),
                                    style: TextButton.styleFrom(
                                      backgroundColor: tab == i
                                          ? cs.secondaryContainer
                                          : Colors.transparent,
                                      foregroundColor: tab == i
                                          ? cs.onSecondaryContainer
                                          : cs.onSurfaceVariant,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: box.maxWidth < 510 ? 8 : 15,
                                        vertical: 11,
                                      ),
                                    ),
                                    label: Text(label),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (catalog != null &&
                          (tab == 0 || (tab == 4 && widget.sendBrief != null)))
                        SegmentedButton<bool>(
                          style: SegmentedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          segments: [
                            ButtonSegment(
                              value: true,
                              label: const Text('新建画布'),
                              tooltip: '每次新建一张画布，沿用「$canvasName」的画风和出图参数',
                            ),
                            ButtonSegment(
                              value: false,
                              label: const Text('覆盖当前画布'),
                              tooltip: '将提示词写入「$canvasName」，替换原有内容',
                            ),
                          ],
                          selected: {newCanvas},
                          onSelectionChanged: (values) => ref
                              .read(uiPrefsProvider.notifier)
                              .patch(
                                (p) => p.copyWith(
                                  workshopNewCanvas: values.single,
                                ),
                              ),
                        ),
                    ],
                  ),
                  const Divider(height: 24),
                  if (error.isNotEmpty ||
                      (tab == 0 && state['phase'] == 'error'))
                    Row(
                      children: [
                        Expanded(
                          child: SelectableText(
                            error.isNotEmpty ? error : (state['message'] ?? ''),
                            style: TextStyle(color: cs.error),
                          ),
                        ),
                        TextButton(
                          onPressed: pending ? null : _connect,
                          child: const Text('重新读取'),
                        ),
                      ],
                    ),
                  if (catalog == null) ...[
                    if (pending) const LinearProgressIndicator(),
                    if (!pending)
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '从哪里开始？',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                '内置 47 个分类和 40 套抽取规则，无需角色库。也可以导入已有的素材和抽卡记录。',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 12,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: [
                                  FilledButton(
                                    onPressed: () => _connect(builtin: true),
                                    child: const Text('使用内置素材库'),
                                  ),
                                  OutlinedButton.icon(
                                    icon: const Icon(Icons.folder_open),
                                    label: const Text('导入已有 Idea 库'),
                                    onPressed: () async {
                                      final folder = await FilePicker.platform
                                          .getDirectoryPath();
                                      if (folder != null && mounted) {
                                        api.importFrom = folder;
                                        await _connect();
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                  ] else if (tab == 4)
                    Expanded(
                      child: ManualDrawView(
                        initialRule: manualRule,
                        sendBrief: widget.sendBrief,
                        api: api,
                        catalog: catalog!,
                        reload: _catalog,
                      ),
                    )
                  else if (tab != 0)
                    Expanded(
                      child: IdeaLibraryView(
                        tab: tab,
                        api: api,
                        catalog: catalog!,
                        reload: _catalog,
                        onUseManual: (id) => setState(() {
                          manualRule = id;
                          tab = 4;
                        }),
                        useRule: (v) => setState(() {
                          final rule = ideaRows(
                            catalog!['rulePresets'],
                          ).firstWhere((r) => r['id'] == v);
                          options = {
                            ...options,
                            'preset': v,
                            if (usesRestricted(rule['settings']))
                              'scope': 'reviewed',
                          };
                          tab = 0;
                        }),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView(
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 14,
                            runSpacing: 6,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _ruleName(),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  Text(
                                    [
                                      switch (options['scope']) {
                                        'common' => '常用精选',
                                        'reviewed' => '全部已审核',
                                        _ => '精选和全部已审核',
                                      },
                                      if (options['noCast'] == true)
                                        '不使用 OC'
                                      else if ((options['cast'] as List? ?? [])
                                          .isNotEmpty)
                                        '已指定 ${options['cast'].length} 位角色'
                                      else
                                        '角色跟随规则',
                                    ].join(' · '),
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(color: cs.onSurfaceVariant),
                                  ),
                                ],
                              ),
                              Wrap(
                                spacing: 8,
                                children: [
                                  OutlinedButton.icon(
                                    icon: const Icon(Icons.tune, size: 18),
                                    label: const Text('抽牌设置'),
                                    onPressed: pending || busy
                                        ? null
                                        : _options,
                                  ),
                                  if (state['phase'] == 'planning')
                                    FilledButton.icon(
                                      icon: const Icon(Icons.stop, size: 17),
                                      label: Text(
                                        state['stopping'] == true
                                            ? '正在停止…'
                                            : '停止抽牌',
                                      ),
                                      onPressed:
                                          pending || state['stopping'] == true
                                          ? null
                                          : () => _action('stop-plan', {}),
                                    )
                                  else
                                    FilledButton.icon(
                                      icon: const Icon(
                                        Icons.auto_awesome,
                                        size: 17,
                                      ),
                                      label: Text(
                                        cards.isEmpty ? '开始抽牌' : '重新抽牌',
                                      ),
                                      onPressed: pending || busy
                                          ? null
                                          : () => _action('plan', options),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          if (busy) ...[
                            const SizedBox(height: 12),
                            const LinearProgressIndicator(minHeight: 2),
                            const SizedBox(height: 6),
                            Text(state['message'] ?? ''),
                          ],
                          if (!busy &&
                              (noNewCards ||
                                  (state['phase'] == 'ready' &&
                                      cards.length < 3 &&
                                      cards.isNotEmpty)))
                            Text(state['message'] ?? ''),
                          if (showRunFirst) _monitor(),
                          if (cards.isEmpty && !busy)
                            Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: box.maxHeight < 560 ? 20 : 60,
                              ),
                              child: Column(
                                children: [
                                  ExcludeSemantics(
                                    child: SizedBox(
                                      height: 190,
                                      width: 245,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          for (final i in [-1, 1, 0])
                                            Transform.translate(
                                              offset: Offset(
                                                i * 57,
                                                i == 0 ? -8 : 10,
                                              ),
                                              child: Transform.rotate(
                                                angle: i * .22,
                                                child: Container(
                                                  width: 94,
                                                  height: 156,
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          9,
                                                        ),
                                                    color: TarotCard
                                                        .palettes[i + 1]
                                                        .$1,
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: cs.shadow
                                                            .withValues(
                                                              alpha: .14,
                                                            ),
                                                        blurRadius: 10,
                                                        offset: const Offset(
                                                          0,
                                                          5,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  clipBehavior: Clip.antiAlias,
                                                  child: Image.asset(
                                                    'assets/workshop/tarot-back.png',
                                                    fit: BoxFit.fill,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Text(
                                    '让 AI 帮你挑灵感',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '对话模型会选出最多 3 张牌。翻牌后可以修改创作要求，点击「画这张」才会生成图片。',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: cs.onSurfaceVariant),
                                  ),
                                  const SizedBox(height: 10),
                                  TextButton.icon(
                                    onPressed: () => setState(() {
                                      manualRule = null;
                                      tab = 4;
                                    }),
                                    icon: const Icon(
                                      Icons.casino_outlined,
                                      size: 18,
                                    ),
                                    label: const Text('只抽本地素材'),
                                  ),
                                ],
                              ),
                            ),
                          if (cards.isNotEmpty)
                            LayoutBuilder(
                              builder: (context, space) {
                                final narrow = space.maxWidth < 495;
                                final width = narrow
                                    ? math.min(178.0, space.maxWidth * .68)
                                    : math.min(
                                        236.0,
                                        (space.maxWidth - 50) / 3,
                                      );
                                final deck = Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (final (i, card) in cards.indexed) ...[
                                      if (i != 0)
                                        SizedBox(width: narrow ? 12 : 20),
                                      SizedBox(
                                        width: width,
                                        height: width / TarotCard.aspect,
                                        child: TarotCard(
                                          key: ValueKey(card['id']),
                                          index: i,
                                          materials: _materialNames(card),
                                          title: card['title'],
                                          selected: selected == card['id'],
                                          onTap: () =>
                                              _select(card['id'] as String),
                                        ),
                                      ),
                                    ],
                                  ],
                                );
                                return Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 25,
                                      ),
                                      child: narrow
                                          ? SingleChildScrollView(
                                              scrollDirection: Axis.horizontal,
                                              child: deck,
                                            )
                                          : Center(child: deck),
                                    ),
                                    for (final card in cards.where(
                                      (r) => r['id'] == selected,
                                    ))
                                      _details(card, newCanvas: newCanvas),
                                  ],
                                );
                              },
                            ),
                          if (!showRunFirst &&
                              (cards.isNotEmpty || state['runEvents'] != null))
                            _monitor(
                              cards
                                  .where((c) => c['id'] == selected)
                                  .firstOrNull,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<String> _materialNames(IdeaRow card) => [
    ...ideaRows(card['materials']).map((t) => t['label'] as String),
    ...(card['supplements'] as List).cast<String>(),
  ];

  Widget _monitor([IdeaRow? card]) {
    final audit = card?['audit'] as IdeaRow?;
    final logs = card == null ? state['runEvents'] : audit?['events'];
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: IdeaDrawMonitor(
        events: logs == null ? null : ideaRows(logs),
        audit: audit,
        supplements: (card?['supplements'] as List? ?? []).cast<String>(),
      ),
    );
  }

  String _ruleName() {
    final rule = ideaRows(
      catalog!['rulePresets'],
    ).where((r) => r['id'] == options['preset']).firstOrNull;
    return rule?['name'] as String? ?? '自由抽牌';
  }

  Future<void> _chooseCardStyle(IdeaRow card) async {
    Future<List<IdeaRow>> readStyles() async =>
        ideaRows(await api.request('constellation/styles'));
    Future<List<IdeaRow>>? styles;
    final choice = await showDialog<IdeaRow>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          title: const Text('选择本张牌的画风'),
          content: SizedBox(
            width: 380,
            child: FutureBuilder<List<IdeaRow>>(
              future: styles ??= readStyles(),
              builder: (context, result) {
                if (result.connectionState != ConnectionState.done) {
                  return const LinearProgressIndicator(
                    semanticsLabel: '正在读取画风',
                  );
                }
                if (result.hasError) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SelectableText('画风读取失败\n${result.error}'),
                      TextButton.icon(
                        onPressed: () => update(() => styles = null),
                        icon: const Icon(Icons.refresh),
                        label: const Text('重试'),
                      ),
                    ],
                  );
                }
                final choices = [
                  {'id': '', 'name': '沿用创作页画风'},
                  ...result.requireData,
                ];
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: choices.length,
                  itemBuilder: (context, i) {
                    final row = choices[i];
                    final current = row['id'] == (card['style'] ?? '');
                    return ListTile(
                      selected: current,
                      title: Text(row['name']),
                      trailing: current ? const Icon(Icons.check) : null,
                      onTap: () => Navigator.pop(ctx, row),
                    );
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
          ],
        ),
      ),
    );
    if (choice != null && mounted) {
      await _action('set-style', {
        'id': card['id'],
        'style': choice['id'],
        'styleName': choice['id'] == '' ? '' : choice['name'],
      });
    }
  }

  Widget _details(IdeaRow card, {required bool newCanvas}) {
    final id = card['id'] as String;
    final editor = drafts.putIfAbsent(
      id,
      () => TextEditingController(text: card['brief']),
    );
    final cs = Theme.of(context).colorScheme;
    final locked = busy || pending;
    final done = card['image'] != null;
    return Align(
      key: _detailsKey,
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 930),
        child: Material(
          color: cs.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: cs.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        card['reserve'] == true
                            ? "${card['title']}（备选）"
                            : card['title'],
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    if (notice.isNotEmpty)
                      Text(
                        notice,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                  ],
                ),
                Wrap(
                  spacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if ((card['cast'] as List).isNotEmpty)
                      Text(
                        (card['cast'] as List).join('　·　'),
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
                    if (done)
                      Text(
                        '出图画风 · ${card['drawnStyleName'] ?? card['styleName'] ?? '无画风'}',
                      )
                    else
                      OutlinedButton.icon(
                        icon: const Icon(Icons.palette_outlined, size: 17),
                        label: Text(
                          '画风 · ${(card['styleName'] as String?)?.isNotEmpty == true ? card['styleName'] : '沿用创作页画风'}',
                        ),
                        onPressed: locked ? null : () => _chooseCardStyle(card),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  key: ValueKey(id),
                  controller: editor,
                  readOnly: done || busy,
                  minLines: 3,
                  maxLines: 14,
                  decoration: const InputDecoration(
                    labelText: '创作要求',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                SelectableText(
                  '${card['audit'] == null ? '旧牌保存的素材' : '创作采用的素材'}　${_materialNames(card).join('、')}',
                ),
                if (card['audit'] != null)
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: editor,
                    builder: (context, value, _) => Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: SelectableText(
                        '${value.text == card['sourceBrief'] ? '选择依据' : '原方案的选择依据'}　${card['reason']}',
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                if (done) ...[
                  FutureBuilder<Uint8List>(
                    future: images.putIfAbsent(
                      '$id-${card['imageLabel']}',
                      () => api.image(id),
                    ),
                    builder: (context, result) => result.hasData
                        ? Image.memory(
                            result.requireData,
                            height: 260,
                            fit: BoxFit.contain,
                          )
                        : result.hasError
                        ? Text('${result.error}')
                        : const LinearProgressIndicator(),
                  ),
                  if (card['review'] != null)
                    SelectableText(card['review'].toString()),
                ] else
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: locked
                            ? null
                            : () => _action('edit', {
                                'id': id,
                                'brief': editor.text,
                              }),
                        child: const Text('保存修改'),
                      ),
                      FilledButton.icon(
                        onPressed: locked
                            ? null
                            : () => _action('draw', {
                                'id': id,
                                'brief': editor.text,
                                'canvasId': ref
                                    .read(canvasWorkspaceProvider)
                                    .activeId,
                                'newCanvas': newCanvas,
                              }),
                        icon: const Icon(Icons.brush_outlined, size: 17),
                        label: const Text('画这张'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
