part of 'manual_draw_view.dart';

extension _ManualDrawRail on _ManualDrawViewState {
  Widget setup({required bool wide}) {
    final problems = editing
        ? <String>[]
        : List<String>.from(data!['problems'] ?? []);
    final header = _rulePreview();
    final presets = rules;
    Widget directory({required bool compact}) => ManualRuleDirectory(
      rules: presets,
      selected: cfg['rulePresetId'],
      compact: compact,
      group: directoryGroup,
      clearGroup: clearDirectoryGroup,
      onChoose: busy ? null : changeRule,
    );
    final cast = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      child: IdeaCastControls(
        settings: cfg,
        workspace: widget.api,
        onChanged: busy ? null : changeSettings,
      ),
    );
    final actions = _actions(problems);
    if (!wide) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          const SizedBox(height: 10),
          WorkshopPanel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (presets.isNotEmpty) ...[
                  directory(compact: true),
                  const Divider(height: 1),
                ],
                cast,
                const Divider(height: 1),
                actions,
              ],
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const SizedBox(height: 10),
        Expanded(
          child: WorkshopPanel(
            child: LayoutBuilder(
              builder: (_, bounds) {
                final pinCast =
                    presets.isNotEmpty &&
                    bounds.maxHeight >= (problems.isEmpty ? 217 : 260);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (pinCast) ...[
                      Expanded(child: directory(compact: false)),
                      const Divider(height: 1),
                      cast,
                    ] else
                      Expanded(
                        child: SingleChildScrollView(
                          primary: false,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (presets.isNotEmpty) ...[
                                directory(compact: true),
                                const Divider(height: 1),
                              ],
                              cast,
                            ],
                          ),
                        ),
                      ),
                    const Divider(height: 1),
                    actions,
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _rulePreview() {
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

    final name = rule?['name'] ?? '选择抽取规则';
    final mode = cfg['mode'] == 'category' ? '按分类定量' : '按总数随机';
    final scope = cfg['materialScope'] == 'reviewed' ? '全部已审核' : '常用精选';
    return WorkshopPanel(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Tooltip(
              message: rule == null ? name : '选择抽取规则 · $name',
              child: Material(
                key: ruleAnchor,
                color: pickerOpen
                    ? cs.secondaryContainer.withValues(alpha: .5)
                    : cs.surfaceContainerHigh,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: pickerOpen
                      ? BorderSide(color: cs.primary.withValues(alpha: .4))
                      : BorderSide.none,
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const ValueKey('manual-rule-picker'),
                  onTap: busy ? null : pickRule,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 36),
                    padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
                    child: Row(
                      children: [
                        Icon(
                          Icons.auto_stories_outlined,
                          size: 16,
                          color: cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          pickerOpen
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          size: 18,
                          color: cs.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    adjusted ? '$mode · 已调整' : mode,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (data!['eligible'] != null)
                  TextButton(
                    onPressed: busy || (!updatingPool && active.isEmpty)
                        ? null
                        : () => seeCandidates(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      textStyle: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      minimumSize: const Size(0, 34),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          updatingPool
                              ? scope
                              : "$scope · ${data!['eligible']} 项",
                        ),
                        const SizedBox(width: 3),
                        const Icon(Icons.open_in_new, size: 13),
                      ],
                    ),
                  ),
              ],
            ),
            if (categories.isNotEmpty)
              Row(
                children: [
                  Expanded(child: previewTile('theme')),
                  const SizedBox(width: 6),
                  Expanded(child: previewTile('visual')),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget previewTile(String group) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final isContent = group == 'theme';
    final n = drawTarget(cfg, categories, group);
    final matched = active
        .where((c) => c['group'] == group && available[c['id']]['count'] > 0)
        .toList();
    final tint = isContent ? cs.tertiary : cs.primary;
    final ready = matched.isNotEmpty || updatingPool;
    return Semantics(
      button: true,
      hint: ready ? '查看候选素材' : '调整分类范围',
      child: Material(
        color: tint.withValues(alpha: .07),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: tint.withValues(alpha: .22)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('preview-$group'),
          onTap: busy
              ? null
              : ready
              ? () => seeCandidates(group)
              : () => settings(1, group),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isContent
                          ? Icons.category_outlined
                          : Icons.palette_outlined,
                      size: 15,
                      color: tint,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${groupLabel(group)} · $n',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 14,
                      color: cs.onSurfaceVariant,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 19),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      updatingPool
                          ? '预览'
                          : ready
                          ? '${matched.length} 类 · 预览'
                          : '调整范围',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _actions(List<String> problems) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final compact = MediaQuery.textScalerOf(context).scale(14) > 16;
    final buttonStyle = TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      minimumSize: const Size(0, 34),
    );
    return Padding(
      key: const ValueKey('manual-actions'),
      padding: const EdgeInsets.fromLTRB(10, 5, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (problems.isNotEmpty)
            Tooltip(
              message: problems.first,
              child: Text(
                problems.first,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: cs.error),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  style: buttonStyle,
                  onPressed: busy ? null : () => settings(),
                  icon: compact ? null : const Icon(Icons.tune, size: 17),
                  label: const Text('抽取设置'),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  style: buttonStyle,
                  onPressed: busy ? null : () => run(() => pin(null)),
                  icon: compact ? null : const Icon(Icons.add, size: 17),
                  label: const Text('选入素材'),
                ),
              ),
              IconButton(
                tooltip: '另存为抽取规则',
                onPressed: busy ? null : () => run(saveRule),
                icon: const Icon(Icons.bookmark_add_outlined, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FilledButton.icon(
            key: const ValueKey('manual-deal'),
            onPressed: busy || problems.isNotEmpty
                ? null
                : () => run(() => apply('deal')),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              visualDensity: VisualDensity.standard,
              textStyle: theme.textTheme.titleSmall,
            ),
            icon: const Icon(Icons.casino_outlined, size: 18),
            label: Text("抽取一批 · ${cfg['batchCount']} 张"),
          ),
        ],
      ),
    );
  }
}
