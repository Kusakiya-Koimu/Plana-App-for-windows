/// 助手设置弹层。版式与编辑器设置同源([SettingSheet] / [SettingRow])——
/// 同一个 app 里两处设置长得不一样,用户会以为自己进错了地方。
///
/// 「自动」那几项都是把默认的手动改成自动,默认一律关着:这套流程的地基是
/// 「AI 碰创作页、花点数出图,两件事都得用户按一下」,打开哪一项都是用户明知
/// 自己在放权,不能替他决定。
library;

import '../refusal_keywords_page.dart';
import '../../../l10n/l10n.dart';

import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/desktop.dart';
import '../../../core/ui/setting_row.dart';
import '../../../core/util/haptics.dart';
import '../../generate/generate_state.dart' show generateProvider;
import '../../generate/prompt_sections.dart' show SectionImport;
import '../../generate/widgets/common.dart' show dropFocusSoon, hintSnack;
import '../agent_model.dart' show assistantBotAuthorizedProvider;
import '../assistant_settings.dart';
import '../assistant_state.dart';
import '../preset_rules.dart';
import '../rules_page.dart';
import 'desktop_settings_dropdown.dart';
import 'library_scope_picker.dart';

Future<void> showAssistantSettings(BuildContext context) async {
  if (ProviderScope.containerOf(
    context,
    listen: false,
  ).read(desktopModeProvider)) {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: context.l10n.desktopCloseAssistantSettings,
      barrierColor: Colors.black.withValues(alpha: .12),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, _, _) => const _DesktopSettingsPanel(),
      transitionBuilder: (_, animation, _, child) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(begin: const Offset(.08, 0), end: Offset.zero)
              .animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
          child: child,
        ),
      ),
    );
    dropFocusSoon();
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // 抓手和圆角由 SettingSheet 自己画(与编辑器设置同一套),
    // 所以这儿把系统那份关掉、底色让给它。
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: .18),
    builder: (_) => const _SettingsSheet(),
  );
  dropFocusSoon();
}

class _DesktopSettingsPanel extends ConsumerWidget {
  const _DesktopSettingsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(assistantSettingsProvider).value;
    final n = ref.read(assistantSettingsProvider.notifier);
    final authorized = ref.watch(assistantBotAuthorizedProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget section(String title, List<Widget> rows) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Material(
            color: scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: .65),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: scheme.outlineVariant.withValues(alpha: .45),
                    ),
                  rows[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
    Widget page(List<Widget> children) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    return SafeArea(
      child: Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            key: const ValueKey('desktop-assistant-settings'),
            width: 440,
            height: 620,
            child: Theme(
              data: theme.copyWith(
                textTheme: theme.textTheme.copyWith(
                  bodyLarge: theme.textTheme.bodyLarge?.copyWith(fontSize: 13),
                  labelLarge: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 12,
                  ),
                  labelSmall: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Material(
                color: scheme.surface,
                elevation: 10,
                shadowColor: Colors.black26,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: DefaultTabController(
                  length: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.tune,
                                color: scheme.onPrimaryContainer,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.l10n.assistantSettings,
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    context
                                        .l10n
                                        .desktopChatAndCreationPreferences,
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip:
                                  context.l10n.desktopCloseAssistantSettings,
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.close, size: 20),
                            ),
                          ],
                        ),
                      ),
                      TabBar(
                        labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                        labelStyle: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        tabs: [
                          Tab(text: context.l10n.settingChat),
                          Tab(text: context.l10n.generate),
                          Tooltip(
                            message: context.l10n.rulesSettingsTabHint,
                            excludeFromSemantics: true,
                            child: Tab(text: context.l10n.rulesSettingsTab),
                          ),
                        ],
                      ),
                      Expanded(
                        child: s == null
                            ? const Center(child: CircularProgressIndicator())
                            : TabBarView(
                                children: [
                                  page([
                                    section(context.l10n.chatReadingUi, [
                                      SettingStepperRow(
                                        icon: Icons.format_size,
                                        title: context.l10n.settingMessageSize,
                                        desc: context.l10n.chatTextSizeHint,
                                        value: s.fontSize,
                                        min: AssistantSettings.fontSizeMin,
                                        max: AssistantSettings.fontSizeMax,
                                        step: AssistantSettings.fontSizeStep,
                                        format: (v) => v.toStringAsFixed(0),
                                        onChanged: (v) => n.patch(
                                          (o) => o.copyWith(fontSize: v),
                                        ),
                                      ),
                                      SettingRow(
                                        icon: Icons.keyboard_outlined,
                                        title: context.l10n.streamOutput,
                                        desc: context.l10n.streamOutputDesc,
                                        value: s.stream,
                                        onChanged: (v) => n.patch(
                                          (o) => o.copyWith(stream: v),
                                        ),
                                      ),
                                      SettingRow(
                                        icon: Icons.image_outlined,
                                        title: context.l10n.inlineImages,
                                        desc: context.l10n.saveInlineHint,
                                        value: s.inlineImage,
                                        onChanged: (v) => n.patch(
                                          (o) => o.copyWith(inlineImage: v),
                                        ),
                                      ),
                                    ]),
                                    section(context.l10n.sidebarImagesUi, [
                                      SettingRow(
                                        icon: Icons.image_outlined,
                                        title: context.l10n.addImages,
                                        desc: context.l10n.sidebarFilesHint,
                                        value: s.showSidebarImagePicker,
                                        onChanged: (v) => n.patch(
                                          (o) => o.copyWith(
                                            showSidebarImagePicker: v,
                                          ),
                                        ),
                                      ),
                                      SettingRow(
                                        icon: Icons.photo_library_outlined,
                                        title: context
                                            .l10n
                                            .desktopChooseFromHistory,
                                        desc: context.l10n.sidebarHistHint,
                                        value: s.showSidebarHistoryPicker,
                                        onChanged: (v) => n.patch(
                                          (o) => o.copyWith(
                                            showSidebarHistoryPicker: v,
                                          ),
                                        ),
                                      ),
                                      SettingRow(
                                        icon: Icons.content_paste,
                                        title: context
                                            .l10n
                                            .desktopPasteFromClipboard,
                                        desc: context.l10n.sidebarPasteHint,
                                        value: s.showSidebarClipboardButton,
                                        onChanged: (v) => n.patch(
                                          (o) => o.copyWith(
                                            showSidebarClipboardButton: v,
                                          ),
                                        ),
                                      ),
                                    ]),
                                    section(context.l10n.ocReferenceUi, [
                                      SettingRow(
                                        icon: Icons.person_outline,
                                        title: context.l10n.ocPlaceholder,
                                        desc: context.l10n.ocPlaceholderDesc,
                                        value: s.ocPlaceholders,
                                        onChanged: (v) => n.patch(
                                          (o) => o.copyWith(ocPlaceholders: v),
                                        ),
                                      ),
                                    ]),
                                    section(context.l10n.chatMemoryUi, [
                                      ..._retrySettings(context, s, n),
                                      SettingStepperRow(
                                        icon: Icons.history,
                                        title: context.l10n.contextTurns,
                                        desc: context.l10n.contextTurnsDesc,
                                        value: s.historyTurns.toDouble(),
                                        min: AssistantSettings.historyTurnsMin
                                            .toDouble(),
                                        max: AssistantSettings.historyTurnsMax
                                            .toDouble(),
                                        step: 1,
                                        format: (v) => v.toStringAsFixed(0),
                                        onChanged: (v) => n.patch(
                                          (o) => o.copyWith(
                                            historyTurns: v.round(),
                                          ),
                                        ),
                                      ),
                                    ]),
                                  ]),
                                  page([
                                    section(context.l10n.promptResultUi, [
                                      SettingRow(
                                        icon: Icons.notes,
                                        title: context.l10n.plainTextFormat,
                                        desc: context.l10n.promptTextOnlyHint,
                                        value: s.noDraw,
                                        onChanged: (v) => n.patch(
                                          (o) => o.copyWith(noDraw: v),
                                        ),
                                      ),
                                      _DesktopImportChoice(
                                        enabled: !s.noDraw,
                                        value: s.importTo,
                                        onChanged: (v) => n.patch(
                                          (o) => o.copyWith(importTo: v),
                                        ),
                                      ),
                                      _negativeSetting(context, s, n),
                                      _previousSectionSetting(context, s, n),
                                    ]),
                                    section(context.l10n.autoActionsUi, [
                                      SettingRow(
                                        icon: Icons.draw_outlined,
                                        title: context.l10n.autoWrite,
                                        desc: context.l10n.autoWriteHint,
                                        enabled: !s.noDraw,
                                        value: s.autoImport,
                                        onChanged: (v) => n.patch(
                                          (o) => o.copyWith(autoImport: v),
                                        ),
                                      ),
                                      SettingRow(
                                        icon: Icons.bolt_outlined,
                                        title: context.l10n.autoDraw,
                                        desc: context.l10n.autoDrawHint,
                                        enabled: !s.noDraw,
                                        value: s.autoGenerate,
                                        onChanged: (v) => n.patch(
                                          (o) => o.copyWith(autoGenerate: v),
                                        ),
                                      ),
                                    ]),
                                    if (s.noDraw)
                                      Text(
                                        context
                                            .l10n
                                            .desktopPlainTextIsOnAutomaticImportAndGeneration,
                                        style: TextStyle(
                                          fontSize: 12,
                                          height: 1.6,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                  ]),
                                  page([
                                    section(context.l10n.referenceDataUi, [
                                      Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              context.l10n.libraryScope,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              context
                                                  .l10n
                                                  .desktopSourcesUsedToLookUpArtistPromptsAnd,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: scheme.onSurfaceVariant,
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            LibraryScopePicker(
                                              selection: s.libraries,
                                              botAuthorized: authorized,
                                              onChanged: (v) => n.patch(
                                                (o) => o.copyWith(
                                                  sourceSelection: v,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ]),
                                    section(context.l10n.creationRulesUi, [
                                      SettingNavRow(
                                        icon: Icons.rule_outlined,
                                        title: context.l10n.rulePresets,
                                        desc: context.l10n.rulePresetsDesc,
                                        value: _rulesValue(context, ref),
                                        onTap: () => Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                const RulesPresetPage(),
                                          ),
                                        ),
                                      ),
                                    ]),
                                    section(context.l10n.recordUi, [
                                      SettingNavRow(
                                        icon: Icons.file_download_outlined,
                                        title: context.l10n.exportChatLog,
                                        desc: context.l10n.saveChatLogHint,
                                        value: '',
                                        onTap: () => _exportTrace(context, ref),
                                      ),
                                    ]),
                                  ]),
                                ],
                              ),
                      ),
                      Divider(
                        height: 1,
                        color: scheme.outlineVariant.withValues(alpha: .5),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          context.l10n.desktopChangesAreSavedAutomatically,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _previousSectionSetting(
  BuildContext context,
  AssistantSettings s,
  AssistantSettingsNotifier n,
) => SettingRow(
  icon: Icons.layers_clear_outlined,
  title: context.l10n.autoDisablePreviousSection,
  desc: context.l10n.autoDisablePreviousSectionHint,
  enabled: !s.noDraw,
  value: s.disablePreviousSection,
  onChanged: (v) => n.patch((o) => o.copyWith(disablePreviousSection: v)),
);

Widget _negativeSetting(
  BuildContext context,
  AssistantSettings s,
  AssistantSettingsNotifier n,
) => SettingRow(
  icon: Icons.block_outlined,
  title: context.l10n.allowAiNegative,
  desc: context.l10n.allowAiNegativeHint,
  enabled: !s.noDraw,
  value: s.allowEditNegative,
  onChanged: (v) => n.patch((o) => o.copyWith(allowEditNegative: v)),
);

/// Give the explanation and the full-width selection field separate space.
class _DesktopImportChoice extends StatelessWidget {
  const _DesktopImportChoice({
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final SectionImport value;
  final bool enabled;
  final ValueChanged<SectionImport> onChanged;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : .42,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.splitscreen_outlined,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: SettingRowTexts(
                    title: context.l10n.importMode,
                    desc: context.l10n.importDestHint,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DesktopSettingsDropdown<SectionImport>(
              id: 'assistant-import-dropdown',
              label: context.l10n.importMode,
              value: value,
              enabled: enabled,
              options: SectionImport.values,
              labelOf: sectionImportLabel,
              onChanged: (mode) {
                Haptics.selection();
                onChanged(mode);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSheet extends ConsumerWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(assistantSettingsProvider).value;
    final n = ref.read(assistantSettingsProvider.notifier);
    final authorized = ref.watch(assistantBotAuthorizedProvider);
    return SettingSheet(
      title: context.l10n.assistantSettings,
      children: [
        if (s == null)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          settingSection(context, context.l10n.settingDisplay),
          SettingStepperRow(
            icon: Icons.format_size,
            title: context.l10n.settingMessageSize,
            desc: context.l10n.settingMessageSizeDesc,
            value: s.fontSize,
            min: AssistantSettings.fontSizeMin,
            max: AssistantSettings.fontSizeMax,
            step: AssistantSettings.fontSizeStep,
            format: (v) => v.toStringAsFixed(0),
            onChanged: (v) => n.patch((o) => o.copyWith(fontSize: v)),
          ),
          SettingRow(
            icon: Icons.keyboard_outlined,
            title: context.l10n.streamOutput,
            desc: context.l10n.streamOutputDesc,
            value: s.stream,
            onChanged: (v) => n.patch((o) => o.copyWith(stream: v)),
          ),
          settingSection(context, context.l10n.settingDraw),
          SettingRow(
            icon: Icons.notes,
            title: context.l10n.plainTextFormat,
            desc: '提示词只显示为文本,不导入也不出图',
            value: s.noDraw,
            onChanged: (v) => n.patch((o) => o.copyWith(noDraw: v)),
          ),
          SettingChoiceRow<SectionImport>(
            icon: Icons.splitscreen_outlined,
            title: context.l10n.importMode,
            desc: context.l10n.importDestHint,
            enabled: !s.noDraw,
            value: s.importTo,
            options: SectionImport.values,
            labelOf: sectionImportLabel,
            onChanged: (v) => n.patch((o) => o.copyWith(importTo: v)),
          ),
          _negativeSetting(context, s, n),
          _previousSectionSetting(context, s, n),
          settingSection(context, context.l10n.aiChoice),
          // 纯文本格式开着时这两项不会发生,淡显
          SettingRow(
            icon: Icons.bolt_outlined,
            title: context.l10n.autoDraw,
            desc: '提示词生成完成后立即开始出图',
            enabled: !s.noDraw,
            value: s.autoGenerate,
            onChanged: (v) => n.patch((o) => o.copyWith(autoGenerate: v)),
          ),
          SettingRow(
            icon: Icons.image_outlined,
            title: context.l10n.inlineImages,
            desc: '生成的图片显示在对话内,同时保存至图库',
            value: s.inlineImage,
            onChanged: (v) => n.patch((o) => o.copyWith(inlineImage: v)),
          ),
          SettingRow(
            icon: Icons.draw_outlined,
            title: context.l10n.autoWrite,
            desc: '生成的提示词自动写回创作页,无需手动导入',
            enabled: !s.noDraw,
            value: s.autoImport,
            onChanged: (v) => n.patch((o) => o.copyWith(autoImport: v)),
          ),
          settingSection(context, context.l10n.settingChat),
          ..._retrySettings(context, s, n),
          SettingStepperRow(
            icon: Icons.history,
            title: context.l10n.contextTurns,
            desc: context.l10n.contextTurnsDesc,
            value: s.historyTurns.toDouble(),
            min: AssistantSettings.historyTurnsMin.toDouble(),
            max: AssistantSettings.historyTurnsMax.toDouble(),
            step: AssistantSettings.historyTurnsStep.toDouble(),
            format: (v) => v.toStringAsFixed(0),
            onChanged: (v) =>
                n.patch((o) => o.copyWith(historyTurns: v.round())),
          ),
          settingSection(context, context.l10n.settingLibrary),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: LibraryScopePicker(
              selection: s.libraries,
              botAuthorized: authorized,
              onChanged: (v) => n.patch((o) => o.copyWith(sourceSelection: v)),
            ),
          ),
          SettingRow(
            icon: Icons.person_outline,
            title: context.l10n.ocPlaceholder,
            desc: context.l10n.ocPlaceholderDesc,
            value: s.ocPlaceholders,
            onChanged: (v) => n.patch((o) => o.copyWith(ocPlaceholders: v)),
          ),
          settingSection(context, context.l10n.settingRules),
          SettingNavRow(
            icon: Icons.rule_outlined,
            title: context.l10n.rulePresets,
            desc: context.l10n.rulePresetsDesc,
            value: _rulesValue(context, ref),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const RulesPresetPage()),
            ),
          ),
          settingSection(context, context.l10n.settingDebug),
          SettingNavRow(
            icon: Icons.bug_report_outlined,
            title: context.l10n.exportChatLog,
            desc: '当前对话每一轮发给 AI 的内容和返回',
            value: switch (ref.read(assistantProvider.notifier).traceCount) {
              0 => '',
              final n => context.l10n.turnsN(n),
            },
            onTap: () => _exportTrace(context, ref),
          ),
        ],
      ],
    );
  }
}

/// 导出成一个文本文件,存到用户选的位置。内容见 `renderTraceExport`。
Future<void> _exportTrace(BuildContext context, WidgetRef ref) async {
  if (ref.read(assistantProvider).msgs.isEmpty) {
    hintSnack(context, context.l10n.chatEmpty, icon: Icons.info_outline);
    return;
  }
  try {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp =
        '${now.year}${two(now.month)}${two(now.day)}-'
        '${two(now.hour)}${two(now.minute)}${two(now.second)}';
    final path = await FilePicker.platform.saveFile(
      fileName: 'plana-assistant-$stamp.txt',
      bytes: utf8.encode(ref.read(assistantProvider.notifier).exportTrace()),
    );
    if (path != null && context.mounted) {
      hintSnack(
        context,
        context.l10n.chatLogExported,
        icon: Icons.check_circle_outline,
      );
    }
  } catch (e) {
    if (context.mounted) {
      hintSnack(context, '导出失败:$e', icon: Icons.error_outline);
    }
  }
}

/// 与助手生成提示词时使用同一个画布模型。
String _rulesValue(BuildContext context, WidgetRef ref) {
  final lib = ref.watch(rulesLibraryProvider).value;
  final model = ref.watch(generateProvider.select((g) => g.params.model));
  if (lib == null) return '';
  return lib.activeFor(rulesFamilyOf(agentImageModel(model)))?.settingsLabel ??
      context.l10n.notEnabled;
}

List<Widget> _retrySettings(
  BuildContext context,
  AssistantSettings s,
  AssistantSettingsNotifier n,
) {
  final l = context.l10n;
  return [
    SettingStepperRow(
      icon: Icons.refresh,
      title: l.failRetries,
      desc: l.failRetriesDesc,
      value: s.retries.toDouble(),
      min: 0,
      max: AssistantSettings.retriesMax.toDouble(),
      step: 1,
      format: (v) => v.toInt().toString(),
      onChanged: (v) => n.patch((old) => old.copyWith(retries: v.toInt())),
    ),
    SettingRow(
      icon: Icons.hide_image_outlined,
      title: l.retryStripImage,
      desc: l.retryStripImageDesc,
      enabled: s.retries > 0,
      value: s.retryStripImage,
      onChanged: (v) => n.patch((old) => old.copyWith(retryStripImage: v)),
    ),
    SettingStepperRow(
      icon: Icons.replay,
      title: l.refusalRetries,
      desc: l.refusalRetriesDesc,
      value: s.rerolls.toDouble(),
      min: 0,
      max: AssistantSettings.retriesMax.toDouble(),
      step: 1,
      format: (v) => v.toInt().toString(),
      onChanged: (v) => n.patch((old) => old.copyWith(rerolls: v.toInt())),
    ),
    SettingNavRow(
      icon: Icons.text_fields,
      title: l.refusalKeywords,
      desc: l.refusalKeywordsDesc,
      value: s.refusalKeywords.length.toString(),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const RefusalKeywordsPage()),
      ),
    ),
  ];
}
