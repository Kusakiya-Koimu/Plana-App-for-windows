import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'idea_workspace.dart';

final _format = NumberFormat.decimalPattern('zh_CN');

String _requestSummary(List<IdeaRow> requests) {
  final count = requests.length;
  final usage = requests.map((e) => e['usage']).whereType<IdeaRow>().toList();
  final summary = '本批模型请求 $count 次';
  if (usage.isEmpty) return '$summary · 未返回用量';
  final total = usage.fold<int>(
    0,
    (sum, u) => sum + (u['inputTokens'] as int) + (u['outputTokens'] as int),
  );
  final estimate = usage.any((u) => u['estimated'] == true) ? '约 ' : '';
  final partial = usage.length < count ? '（已统计 ${usage.length}/$count 次）' : '';
  return '$summary · $estimate${_format.format(total)} tokens$partial';
}

class IdeaDrawMonitor extends StatelessWidget {
  const IdeaDrawMonitor({
    super.key,
    required this.events,
    this.audit,
    this.supplements = const [],
  });
  final List<IdeaRow>? events;
  final IdeaRow? audit;
  final List<String> supplements;

  @override
  Widget build(BuildContext context) {
    final log = events;
    final draws = log?.where((e) => e['kind'] == 'draw').toList() ?? [];
    final queries = log?.where((e) => e['kind'] == 'related').length ?? 0;
    final rounds = draws.map((e) => e['round']).toSet().length;
    final scope = audit == null ? '本次' : '此牌';
    final requests = log?.where((e) => e['kind'] == 'model').toList() ?? [];
    final summary = log == null
        ? '旧牌没有引擎记录'
        : draws.isEmpty
        ? '尚无抽取回执'
        : '$scope实抽 $rounds 轮 · ${draws.length} 次抽取 · 联想 $queries 次';
    final selection = audit?['approvedRound'] == null
        ? '最终选用首批第 ${audit?['initial']} 组的候选 ${audit?['variant']}'
        : '第 ${audit?['approvedRound']} 轮确认候选 ${audit?['variant']}';
    final related = supplements.isEmpty
        ? '未采用联想素材'
        : '采用联想：${supplements.join('、')}';
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 930),
        child: ExpansionTile(
          key: ValueKey('idea-monitor-${audit?['branch'] ?? 0}'),
          leading: const Icon(Icons.timeline, size: 20),
          title: const Text('抽牌记录'),
          subtitle: Text(
            requests.isEmpty ? summary : _requestSummary(requests),
          ),
          enabled: log != null && log.isNotEmpty,
          childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (requests.isNotEmpty && draws.isNotEmpty)
              Text(summary, style: Theme.of(context).textTheme.bodySmall),
            for (final e in log ?? <IdeaRow>[])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: e['kind'] == 'decision'
                    ? _decision(context, e)
                    : Text(
                        _line(e),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
              ),
            if (audit != null) Text('$selection · $related'),
          ],
        ),
      ),
    );
  }

  String _direction(int branch) => '方向 ${'ABC'[branch - 1]}';

  Widget _decision(BuildContext context, IdeaRow e) {
    final theme = Theme.of(context);
    final status = switch (e['action']) {
      'shortlist' => '初选',
      'accept' => '入选',
      'fresh' => '整组重抽',
      'redraw' => '部分重抽',
      'reject' => '淘汰',
      'skip' => '跳过',
      _ => '结束此方向',
    };
    final heading = [
      if (e['round'] != null) '第 ${e['round']} 轮',
      if (audit == null && (e['branch'] ?? 0) > 0) _direction(e['branch']),
      if ((e['candidate'] ?? 0) > 0) '候选 ${e['candidate']}',
      status,
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        if (e['focus'] case final String reason when reason.isNotEmpty)
          Text(reason),
        if (e['rejected'] case final String why
            when why.isNotEmpty && why != e['focus'])
          Text('未入选　$why', style: theme.textTheme.bodySmall),
      ],
    );
  }

  String _line(IdeaRow e) {
    if (e['kind'] == 'model') {
      final stage = '聊天模型 · ${e['stage']}';
      final usage = e['usage'] as IdeaRow?;
      if (usage == null) return stage;
      return "$stage · 输入 ${_format.format(usage['inputTokens'])} · 输出 ${_format.format(usage['outputTokens'])}"
          "${usage['estimated'] == true ? '（估算）' : ''}";
    }
    if (e['kind'] == 'budget') return e['message'];
    if (e['kind'] == 'unavailable') return '${e['rule']} · ${e['message']}';
    final round = '第 ${e['round']} 轮';
    if (e['branch'] == 0 && e.containsKey('unique')) {
      final scope = e['scope'] == 'common' ? '常用精选' : '全部已审核';
      return '$round · ${e['rule']} · $scope · 抽出 ${e['count']} 组，纳入 ${e['unique']} 组';
    }
    if (e['branch'] == 0) return '$round · 首批抽出 ${e['count']} 组';
    final direction = audit == null ? ' · ${_direction(e['branch'])}' : '';
    final target = e['target'] == null ? '' : '候选 ${e['target']}';
    if (e['kind'] == 'related') {
      return '$round$direction · $target联想查询，返回 ${e['count']} 项';
    }
    final locks = (e['locks'] as List).join('、');
    final cast = (e['cast'] as List? ?? []).join('、');
    if (e.containsKey('mode')) {
      final mode = e['mode'] == 'fresh' ? '整组换新' : '定向补抽';
      return '$round$direction · $mode · 新增 ${e['unique']} 组'
          '${locks.isEmpty ? '' : ' · 锁定 $locks'}${cast.isEmpty ? '' : ' · 保留角色 $cast'}';
    }
    final path = target.isEmpty ? '重抽' : '从候选 ${e['source']} 重抽为$target';
    return '$round$direction · $path · ${locks.isEmpty ? '未锁素材' : '锁定 $locks'}${cast.isEmpty ? '' : ' · 保留角色 $cast'}';
  }
}
