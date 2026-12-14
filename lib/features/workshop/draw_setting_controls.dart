import 'dart:async';

import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:flutter/material.dart';

Color settingSurface(ThemeData theme) => theme.brightness == Brightness.dark
    ? theme.colorScheme.surfaceContainerHigh
    : theme.colorScheme.surfaceContainerLowest;

Color settingsBackground(ThemeData theme) {
  final cs = theme.colorScheme;
  return theme.brightness == Brightness.dark
      ? cs.surface
      : Color.alphaBlend(
          cs.primary.withValues(alpha: .06),
          cs.surfaceContainerLowest,
        );
}

class SettingCard extends StatelessWidget {
  const SettingCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    return Material(
      color: settingSurface(theme),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: .72)),
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 15,
                endIndent: 15,
                color: cs.outlineVariant.withValues(alpha: .55),
              ),
            child,
          ],
        ],
      ),
    );
  }
}

class SettingHint extends StatelessWidget {
  const SettingHint(this.text, {super.key, this.warning = false});
  final String text;
  final bool warning;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: warning ? cs.errorContainer : cs.primary.withValues(alpha: .055),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Icon(
            warning ? Icons.error_outline : Icons.info_outline,
            size: 15,
            color: warning ? cs.onErrorContainer : cs.primary,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: warning ? cs.onErrorContainer : cs.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SettingRow extends StatelessWidget {
  const SettingRow(
    this.icon,
    this.title,
    this.detail,
    this.control, {
    super.key,
    this.field = false,
    this.color,
  });
  final IconData icon;
  final String title, detail;
  final Widget control;
  final bool field;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, box) {
        final narrow =
            field && box.maxWidth < MediaQuery.textScalerOf(context).scale(440);
        final info = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (detail.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                detail,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
            if (narrow) ...[const SizedBox(height: 8), control],
          ],
        );
        return Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: EdgeInsets.symmetric(
            horizontal: box.maxWidth < 380 ? 10 : 16,
            vertical: 10,
          ),
          child: Row(
            children: [
              Icon(icon, size: 17, color: color ?? cs.primary),
              const SizedBox(width: 12),
              Expanded(child: info),
              if (!narrow) ...[
                const SizedBox(width: 10),
                if (field) SizedBox(width: 196, child: control) else control,
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Sent on pointer down, before the long-press recognizer starts repeating.
class DrawStepStarted extends Notification {
  const DrawStepStarted(this.pointer);
  final int pointer;
}

class DrawStepper extends StatelessWidget {
  const DrawStepper(
    this.label,
    this.value,
    this.onChanged, {
    super.key,
    this.min = 0,
    required this.max,
  });
  final String label;
  final int value, min, max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    Widget button(int delta) => Tooltip(
      message: '${delta < 0 ? '减少' : '增加'}$label',
      triggerMode: TooltipTriggerMode.manual,
      child: _RepeatStep(
        delta: delta,
        value: value,
        min: min,
        max: max,
        onChanged: onChanged,
        child: IconButton(
          style: IconButton.styleFrom(
            fixedSize: const Size.square(29),
            minimumSize: const Size.square(29),
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.standard,
            backgroundColor: cs.primary.withValues(alpha: .10),
            foregroundColor: cs.onSurface,
            disabledBackgroundColor: cs.onSurface.withValues(alpha: .04),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: value + delta < min || value + delta > max
              ? null
              : () => onChanged(value + delta),
          icon: Icon(delta < 0 ? Icons.remove : Icons.add, size: 16),
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(-1),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 39),
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(fontSize: 15),
          ),
        ),
        button(1),
      ],
    );
  }
}

/// A long press wins the tap gesture, so releasing it never adds another step.
class _RepeatStep extends StatefulWidget {
  const _RepeatStep({
    required this.delta,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.child,
  });
  final int delta, value, min, max;
  final ValueChanged<int> onChanged;
  final Widget child;

  @override
  State<_RepeatStep> createState() => _RepeatStepState();
}

class _RepeatStepState extends State<_RepeatStep> {
  Timer? timer;
  int steps = 0;
  int value = 0;

  void stop() {
    timer?.cancel();
    timer = null;
    steps = 0;
  }

  void repeat() {
    final next = value + widget.delta;
    if (next < widget.min || next > widget.max) return stop();
    value = next;
    widget.onChanged(value);
    steps++;
    final interval = (165 - 12 * steps).clamp(42, 165);
    timer = Timer(Duration(milliseconds: interval), repeat);
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (event) {
      final next = widget.value + widget.delta;
      if (event.buttons == kPrimaryButton &&
          next >= widget.min &&
          next <= widget.max) {
        DrawStepStarted(event.pointer).dispatch(context);
      }
    },
    onPointerCancel: (_) => stop(),
    child: GestureDetector(
      excludeFromSemantics: true,
      onLongPressStart: (_) {
        stop();
        value = widget.value;
        repeat();
      },
      onLongPressMoveUpdate: (details) {
        if (!(Offset.zero & context.size!).contains(details.localPosition)) {
          stop();
        }
      },
      onLongPressEnd: (_) => stop(),
      onLongPressCancel: stop,
      child: widget.child,
    ),
  );
}
