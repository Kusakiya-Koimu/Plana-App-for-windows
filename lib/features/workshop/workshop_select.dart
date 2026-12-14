import 'package:flutter/material.dart';

import '../assistant/widgets/desktop_settings_dropdown.dart';

/// Adapts the workshop's keyed choices and empty values to the same control
/// used for the assistant's import destination.
class WorkshopSelect<T extends Object> extends StatelessWidget {
  const WorkshopSelect({
    super.key,
    required this.id,
    required this.value,
    required this.choices,
    required this.onChanged,
    this.hint = '请选择',
    this.label,
    this.summary,
    this.leading,
    this.fieldBuilder,
    this.disabled,
    this.preferAbove = false,
    this.compact = false,
  });

  final String id, hint;
  final String? label, summary;
  final Widget? leading;
  final Widget Function(Widget suffixIcon)? fieldBuilder;
  final T? value;
  final Map<T, String> choices;
  final bool Function(T)? disabled;
  final ValueChanged<T> onChanged;
  final bool preferAbove, compact;

  @override
  Widget build(BuildContext context) => DesktopSettingsDropdown<T?>(
    id: id,
    label: label ?? '',
    value: value,
    summary: summary,
    leading: leading,
    options: choices.keys.toList(growable: false),
    labelOf: (key) => choices[key] ?? hint,
    enabled: choices.isNotEmpty,
    optionEnabled: (key) => key != null && disabled?.call(key) != true,
    preferAbove: preferAbove,
    compact: compact,
    fieldBuilder: fieldBuilder,
    onChanged: (key) {
      if (key != null) onChanged(key);
    },
  );
}
