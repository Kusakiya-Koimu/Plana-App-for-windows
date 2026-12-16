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
import 'idea_exploration.dart';
import 'rule_summary.dart';
import 'idea_workspace.dart';
import 'package:file_picker/file_picker.dart';
import 'tarot_card.dart';
import 'idea_draw_monitor.dart';
import 'constellation_desk.dart';
import 'workshop_drawing.dart';
import '../shell/shell_state.dart';

class IdeaStudioScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    // Keep list rows, fields and popup routes on the same desktop body style.
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final body = text.bodyMedium!.copyWith(letterSpacing: 0);
    final caption = text.bodySmall!.copyWith(letterSpacing: 0);
    final heading = body.copyWith(fontWeight: FontWeight.w600);
    return Theme(
      data: theme.copyWith(
        textTheme: text.copyWith(
          titleLarge: text.titleLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
          titleMedium: body,
          titleSmall: heading,
          bodyLarge: body,
          bodyMedium: body,
          bodySmall: caption,
          labelLarge: text.labelLarge?.copyWith(letterSpacing: 0),
          labelMedium: text.labelMedium?.copyWith(letterSpacing: 0),
        ),
        listTileTheme: theme.listTileTheme.copyWith(
          titleTextStyle: body,
          subtitleTextStyle: caption.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        dialogTheme: theme.dialogTheme.copyWith(
          titleTextStyle: heading.copyWith(fontSize: 18),
          contentTextStyle: body,
        ),
      ),
      child: _WorkshopPage(
        active: active,
        workspace: workspace,
        sendBrief: sendBrief,
      ),
    );
  }
}

class _WorkshopPage extends ConsumerStatefulWidget {
  const _WorkshopPage({
    required this.active,
    required this.workspace,
    required this.sendBrief,
  });
  final bool active;
  final Future<void> Function(String)? sendBrief;
  final IdeaWorkspace? workspace;
  @override
  ConsumerState<_WorkshopPage> createState() => _IdeaStudioScreenState();
}

class _IdeaStudioScreenState extends ConsumerState<_WorkshopPage> {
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
  int manualRequest = 0;
  final visited = {4};
  void _visit(int value) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      tab = value;
      visited.add(value);
    });
  }

  Future<void> _explore(IdeaRow card, {bool redraw = false}) async {
    final choice = await chooseExploration(context, card, redraw: redraw);
    if (choice == null || !mounted) return;
    final id = card['id'] as String;
    await _action('explore', {
      'id': id,
      'brief': drafts[id]?.text ?? card['brief'],
      ...choice,
    });
  }

  String? manualRule;
  String error = '', selected = '';
  String notice = '';
  bool pending = false;

  final drafts = <String, TextEditingController>{};
  final images = <String, Future<Uint8List>>{};
  bool get busy => state['phase'] == 'planning' || state['phase'] == 'drawing';
  List<IdeaRow> get cards => ideaRows(state['cards']);
  void _select(String id) {
    setState(() {
      selected = selected == id ? '' : id;
      notice = '';
    });
  }

  Future<Uint8List> _image(IdeaRow card) => images.putIfAbsent(
    "${card['id']}-${card['imageRevision'] ?? ''}",
    () => api.image(card['id']),
  );

  void _goToCanvas(IdeaRow card) {
    final id = card['canvasId'] as String?;
    if (id != null && ref.read(canvasWorkspaceProvider).find(id) != null) {
      ref.read(canvasWorkspaceProvider.notifier).select(id);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('原画布已关闭。可以用「写词填入画布」重新创建。')));
      return;
    }
    ref.read(shellIndexProvider.notifier).select(kTabCreate);
  }

  @override
  void initState() {
    super.initState();
    _connect();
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
      final before = cards.indexWhere((c) => c['id'] == selected);
      final replacing =
          state['phase'] == 'planning' && state['active'] == selected;
      state = next;
      error = '';
      final live = cards.map((c) => c['id']).toSet();
      if (!live.contains(selected)) {
        final other = cards
            .where((c) => c['previousId'] == selected)
            .firstOrNull;
        selected =
            other?['id'] ??
            (replacing && before >= 0 && before < cards.length
                ? cards[before]['id']
                : '');
      }
      for (final id
          in drafts.keys.where((key) => !live.contains(key)).toList()) {
        final old = drafts.remove(id)!;
        WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      }
      final keep = {
        for (final c in cards) "${c['id']}-${c['imageRevision'] ?? ''}",
      };
      images.removeWhere((key, _) => !keep.contains(key));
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
      notice = '';
    });
    try {
      if (name == 'plan' && await api.manualSave == false) {
        throw StateError('手动抽取的修改未能保存，请先核对设置。');
      }
      if (!mounted) return;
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
        {...options},
        ideaRows(catalog!['rulePresets']),
        ideaRows(data[1]),
        ideaRows(data[0]),
        ideaRows(catalog!['categories']),
        catalog!['ruleMaterials'] ?? const <String, dynamic>{},
      );
      if (result != null && mounted) {
        final saved = await api.request('constellation/options', body: result);
        if (!mounted) return;
        setState(() => options = saved['options'] as IdeaRow);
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
    final chatMode = ref.watch(
      uiPrefsProvider.select((p) => p.workshopChatMode),
    );
    final newCanvas = ref.watch(
      uiPrefsProvider.select((p) => p.workshopNewCanvas),
    );
    ref.listen(workshopRunProvider, (before, after) {
      if (before != null && after == null && state['phase'] == 'drawing') {
        // Let the worker commit the final image before replacing its preview.
        timer?.cancel();
        timer = Timer(const Duration(milliseconds: 150), _refresh);
      }
    });
    final activeCard = cards.where((c) => c['id'] == selected).firstOrNull;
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
            final inset = box.maxWidth < 660 ? 14.0 : 22.0;
            return Padding(
              padding: EdgeInsets.fromLTRB(inset, 12, inset, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      if (Navigator.canPop(context)) const BackButton(),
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
                                    onPressed: () => _visit(i),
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
                          tab == 4 &&
                          widget.sendBrief != null)
                        SegmentedButton<WorkshopChatMode>(
                          key: const ValueKey('workshop-chat-mode'),
                          style: SegmentedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: EdgeInsets.symmetric(
                              horizontal: box.maxWidth < 550 ? 6 : 12,
                            ),
                          ),
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: WorkshopChatMode.current,
                              label: Text('沿用同一对话'),
                              tooltip: '将委托发到 AI 助手当前打开的对话，保留上下文',
                            ),
                            ButtonSegment(
                              value: WorkshopChatMode.newChat,
                              label: Text('自动创建新对话'),
                              tooltip: '每次发送委托时，自动为这张卡新建对话',
                            ),
                            ButtonSegment(
                              value: WorkshopChatMode.temporary,
                              label: Text('临时对话'),
                              tooltip: '连续发送到同一段临时聊天，不写入对话历史',
                            ),
                          ],
                          selected: {chatMode},
                          onSelectionChanged: (modes) => ref
                              .read(uiPrefsProvider.notifier)
                              .patch(
                                (p) =>
                                    p.copyWith(workshopChatMode: modes.single),
                              ),
                        ),
                      if (catalog != null && tab == 0)
                        SegmentedButton<bool>(
                          key: const ValueKey('workshop-canvas-mode'),
                          style: SegmentedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: EdgeInsets.symmetric(
                              horizontal: box.maxWidth < 550 ? 6 : 12,
                            ),
                          ),
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: false,
                              label: Text('沿用同一画布'),
                              tooltip: '按 AI 助手的导入方式写入当前画布',
                            ),
                            ButtonSegment(
                              value: true,
                              label: Text('新建画布'),
                              tooltip: '每次写词或出图时新建画布，沿用画风和预设',
                            ),
                          ],
                          selected: {newCanvas},
                          onSelectionChanged: pending || busy
                              ? null
                              : (v) => ref
                                    .read(uiPrefsProvider.notifier)
                                    .patch(
                                      (p) => p.copyWith(
                                        workshopNewCanvas: v.single,
                                      ),
                                    ),
                        ),
                      if (catalog != null && tab == 0)
                        Wrap(
                          spacing: 8,
                          runSpacing: 3,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _ruleBadge(),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.tune, size: 18),
                              label: const Text('抽牌设置'),
                              onPressed: pending || busy ? null : _options,
                            ),
                            if (state['phase'] == 'planning')
                              FilledButton.icon(
                                icon: const Icon(Icons.stop, size: 17),
                                label: Text(
                                  state['stopping'] == true ? '正在停止…' : '停止抽牌',
                                ),
                                onPressed: pending || state['stopping'] == true
                                    ? null
                                    : () => _action('stop-plan', {}),
                              )
                            else
                              FilledButton.icon(
                                icon: const Icon(Icons.auto_awesome, size: 17),
                                label: Text(cards.isEmpty ? '开始抽牌' : '重新抽牌'),
                                onPressed: pending || busy
                                    ? null
                                    : () => _action('plan', options),
                              ),
                          ],
                        ),
                    ],
                  ),
                  const Divider(height: 18),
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
                                '内置 48 个分类和 43 套抽取规则，无需角色库。也可以导入已有的素材和抽卡记录。',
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
                  ] else
                    Expanded(
                      child: IndexedStack(
                        sizing: StackFit.expand,
                        index: tab == 4 ? 3 : tab,
                        children: [
                          for (final i in [0, 1, 2, 4])
                            if (!visited.contains(i))
                              const SizedBox.shrink()
                            else
                              TickerMode(
                                enabled: i == tab && widget.active,
                                child: switch (i) {
                                  0 => Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (busy) ...[
                                        const LinearProgressIndicator(
                                          minHeight: 2,
                                        ),
                                        Text(
                                          state['message'] ?? '',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                      if (!busy &&
                                          (noNewCards ||
                                              (state['phase'] == 'ready' &&
                                                  cards.length < 3 &&
                                                  cards.isNotEmpty)))
                                        Text(state['message'] ?? ''),
                                      Expanded(
                                        child: activeCard == null
                                            ? _overview(showRunFirst)
                                            : ConstellationDesk(
                                                cards: cards,
                                                selected: activeCard,
                                                locked: pending || busy,
                                                newCanvas: newCanvas,
                                                api: api,
                                                editor: drafts.putIfAbsent(
                                                  selected,
                                                  () => TextEditingController(
                                                    text: activeCard['brief'],
                                                  ),
                                                ),
                                                onSelect: _select,
                                                onReroll: (card) => _explore(
                                                  card,
                                                  redraw: true,
                                                ),
                                                onExplore: () =>
                                                    _explore(activeCard),
                                                action: _action,
                                                send: widget.sendBrief,
                                                image: _image,
                                                openCanvas: () =>
                                                    _goToCanvas(activeCard),
                                                monitor: _monitor(
                                                  showRunFirst
                                                      ? null
                                                      : activeCard,
                                                ),
                                                notice: notice,
                                              ),
                                      ),
                                    ],
                                  ),
                                  4 => ManualDrawView(
                                    key: ValueKey(manualRequest),
                                    initialRule: manualRule,
                                    sendBrief: widget.sendBrief,
                                    api: api,
                                    catalog: catalog!,
                                    onRevision: (value) {
                                      if (mounted && catalog != null) {
                                        setState(
                                          () => catalog = {
                                            ...catalog!,
                                            'revision': value,
                                          },
                                        );
                                      }
                                    },
                                    reload: _catalog,
                                  ),
                                  _ => IdeaLibraryView(
                                    tab: i,
                                    api: api,
                                    catalog: catalog!,
                                    reload: _catalog,
                                    onUseManual: (id) {
                                      manualRule = id;
                                      manualRequest++;
                                      _visit(4);
                                    },
                                    useRule: (v) {
                                      final rule = ideaRows(
                                        catalog!['rulePresets'],
                                      ).firstWhere((r) => r['id'] == v);
                                      options = {
                                        ...options,
                                        'preset': v,
                                        if (usesRestricted(rule['settings']))
                                          'scope': 'reviewed',
                                      };
                                      _visit(0);
                                    },
                                  ),
                                },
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

  Widget _overview(bool showRunFirst) {
    final cs = Theme.of(context).colorScheme;
    final hand = cards;
    return LayoutBuilder(
      builder: (context, viewport) => ListView(
        children: [
          if (showRunFirst) _monitor(),
          if (hand.isEmpty && !busy)
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: viewport.maxHeight < 450 ? 20 : 60,
              ),
              child: Column(
                children: [
                  const StarCoverFan(),
                  const SizedBox(height: 18),
                  Text(
                    '让 AI 帮你挑灵感',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '对话模型会选出最多 3 张牌。点击封面查看详情，点牌名旁的按钮翻面看素材。点击绘制才会出图。',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: () => _visit(4),
                    icon: const Icon(Icons.casino_outlined, size: 18),
                    label: const Text('只抽本地素材'),
                  ),
                ],
              ),
            ),
          if (hand.isNotEmpty) _deck(hand, viewport),
          if (!showRunFirst && (hand.isNotEmpty || state['runEvents'] != null))
            _monitor(),
        ],
      ),
    );
  }

  Widget _deck(List<IdeaRow> hand, BoxConstraints viewport) {
    final gap = viewport.maxWidth < 600 ? 10.0 : 20.0;
    final margin = viewport.maxHeight < 460 ? 12.0 : 24.0;
    final room = (viewport.maxWidth - (hand.length - 1) * gap) / hand.length;
    final scroll = room < 128;
    // Allow for the caption and its gap before sizing the artwork.
    final heightLimit =
        (viewport.maxHeight - 2 * margin - TarotCard.captionExtent) *
        StarCoverArt.aspect;
    final width = math.min(
      scroll ? 178.0 : room,
      heightLimit.clamp(148.0, 236.0),
    );
    final deck = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, card) in hand.indexed) ...[
          if (i != 0) SizedBox(width: gap),
          SizedBox(
            width: width,
            child: TarotCard(
              key: ValueKey(card['id']),
              cover: StarCover.resolve(card['coverId'], i),
              materials: starMaterials(card),
              title: card['title'],
              onTap: () => _select(card['id'] as String),
            ),
          ),
        ],
      ],
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: margin),
      child: scroll
          ? SingleChildScrollView(scrollDirection: Axis.horizontal, child: deck)
          : Center(child: deck),
    );
  }

  Widget _ruleBadge() {
    final cs = Theme.of(context).colorScheme;
    final scope = switch (options['scope']) {
      'common' => '常用精选',
      'reviewed' => '全部已审核',
      _ => '精选和全部已审核',
    };
    final role = options['preset'] == designRuleId
        ? '新角色'
        : options['noCast'] == true
        ? '不使用 OC'
        : options['randomCast'] == true
        ? '随机 OC'
        : (options['cast'] as List? ?? []).isNotEmpty
        ? '指定 OC'
        : '按规则';
    return Container(
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$role · ${_ruleName()} · $scope',
        style: Theme.of(context).textTheme.bodySmall,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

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
}
