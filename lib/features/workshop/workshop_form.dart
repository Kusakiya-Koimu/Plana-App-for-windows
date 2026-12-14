import 'package:flutter/material.dart';

import 'draw_setting_controls.dart';
import 'workshop_select.dart';

/// The title and action bar stay visible while long forms scroll.
class WorkshopFormDialog extends StatelessWidget {
  const WorkshopFormDialog({
    super.key,
    required this.title,
    required this.child,
    required this.onSave,
    this.action = '保存',
    this.error = '',
    this.width = 540,
  });

  final String title, action, error;
  final double width;
  final VoidCallback? onSave;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    void close() => Navigator.pop(context);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      backgroundColor: cs.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(20),
      ),
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 9, 10, 9),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      namesRoute: true,
                      header: true,
                      child: Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '关闭',
                    onPressed: close,
                    icon: const Icon(Icons.close, size: 19),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ColoredBox(
                color: settingsBackground(theme),
                child: SingleChildScrollView(
                  primary: false,
                  padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.sizeOf(context).width < 500
                        ? 10
                        : 18,
                    vertical: 14,
                  ),
                  child: child,
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 9, 18, 11),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        error,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.error,
                        ),
                      ),
                    ),
                  ),
                  TextButton(onPressed: close, child: const Text('取消')),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: onSave, child: Text(action)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WorkshopFormCard extends StatelessWidget {
  const WorkshopFormCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SettingCard(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        child: Column(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    ],
  );
}

/// Keep each field's element and editing state when the window is resized.
class WorkshopPair extends StatelessWidget {
  const WorkshopPair(
    this.first,
    this.second, {
    super.key,
    this.breakpoint = 420,
    this.crossAxisAlignment = WrapCrossAlignment.center,
  });
  final Widget first, second;
  final double breakpoint;
  final WrapCrossAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide =
          box.maxWidth >= MediaQuery.textScalerOf(context).scale(breakpoint);
      final width = wide ? (box.maxWidth - 12) / 2 : box.maxWidth;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: crossAxisAlignment,
        children: [
          SizedBox(width: width, child: first),
          SizedBox(width: width, child: second),
        ],
      );
    },
  );
}

class WorkshopField extends StatelessWidget {
  const WorkshopField(
    this.label, {
    super.key,
    required this.child,
    this.trailing,
  });
  final String label;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (trailing != null)
              DefaultTextStyle(
                style: theme.textTheme.bodySmall!.copyWith(
                  color: cs.onSurfaceVariant,
                  fontSize: 11,
                ),
                child: trailing!,
              ),
          ],
        ),
        child,
      ],
    );
  }
}

class WorkshopInput extends StatelessWidget {
  const WorkshopInput(
    this.label,
    this.controller, {
    super.key,
    required this.hint,
    this.minLines = 1,
    this.maxLines = 1,
    this.maxLength,
    this.count = false,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.focusNode,
    this.options = const {},
    this.menuId,
    this.menuLabel,
  });
  final String label, hint;
  final TextEditingController controller;
  final int minLines, maxLines;
  final int? maxLength;
  final bool count, autofocus;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;
  final FocusNode? focusNode;
  final Set<String> options;
  final String? menuId, menuLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: BorderSide(
        color: Color.lerp(cs.outlineVariant, cs.outline, .45)!,
      ),
    );
    Widget input(Widget? suffix) => Semantics(
      label: label,
      child: TextField(
        key: ValueKey('workshop-input-$label'),
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        minLines: minLines,
        maxLines: maxLines,
        maxLength: maxLength,
        style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13, height: 1.45),
        decoration: InputDecoration(
          isDense: true,
          visualDensity: VisualDensity.standard,
          filled: true,
          fillColor: settingSurface(theme),
          hintText: hint,
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 13,
            color: cs.onSurfaceVariant.withValues(alpha: .78),
          ),
          counterText: '',
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: BorderSide(color: cs.primary, width: 1.5),
          ),
          suffixIcon: suffix,
          suffixIconConstraints: const BoxConstraints(
            minWidth: 38,
            maxHeight: 38,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
        ),
        onChanged: onChanged,
        onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      ),
    );
    return WorkshopField(
      label,
      trailing: maxLength == null && !count
          ? null
          : ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (_, value, _) {
                final n = value.text.characters.length;
                return Text(maxLength == null ? '$n 字' : '$n/$maxLength');
              },
            ),
      child: options.isEmpty
          ? input(null)
          : ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (_, value, _) => WorkshopSelect<String>(
                id: menuId ?? 'workshop-options-$label',
                label: menuLabel,
                value: options.contains(value.text) ? value.text : null,
                choices: {for (final v in options) v: v},
                fieldBuilder: input,
                onChanged: (v) {
                  if (!context.mounted) return;
                  controller.value = TextEditingValue(
                    text: v,
                    selection: TextSelection.collapsed(offset: v.length),
                  );
                  onChanged?.call(v);
                },
              ),
            ),
    );
  }
}

class WorkshopSegments extends StatelessWidget {
  const WorkshopSegments({
    super.key,
    required this.value,
    required this.choices,
    required this.onChanged,
  });
  final String value;
  final Map<String, String> choices;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: .075),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.outlineVariant),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        children: [
          for (final entry in choices.entries)
            Expanded(
              child: Semantics(
                selected: entry.key == value,
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: entry.key == value
                        ? cs.primary
                        : Colors.transparent,
                    foregroundColor: entry.key == value
                        ? cs.onPrimary
                        : cs.onSurfaceVariant,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.standard,
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 5,
                    ),
                    textStyle: theme.textTheme.titleSmall,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  onPressed: () => onChanged(entry.key),
                  child: Text(entry.value, textAlign: TextAlign.center),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
