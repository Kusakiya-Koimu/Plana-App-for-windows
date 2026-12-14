import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Limits menu height to a floating settings panel inside the window.
class DesktopSettingsMenuBounds extends InheritedWidget {
  const DesktopSettingsMenuBounds({super.key, required super.child});

  @override
  bool updateShouldNotify(DesktopSettingsMenuBounds oldWidget) => false;
}

/// A full-width settings menu that can open above a field near the window edge.
class DesktopSettingsDropdown<T> extends StatelessWidget {
  const DesktopSettingsDropdown({
    super.key,
    required this.id,
    required this.label,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
    this.enabled = true,
    this.preferAbove = false,
    this.optionEnabled,
    this.optionNote,
    this.summary,
    this.leading,
    this.compact = false,
    this.fieldBuilder,
  });

  final String id;
  final String label;
  final T value;
  final String? summary;
  final Widget? leading;
  final List<T> options;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;
  final bool enabled;
  final bool preferAbove;
  final bool Function(T)? optionEnabled;
  final String? Function(T)? optionNote;
  final bool compact;
  final Widget Function(Widget suffixIcon)? fieldBuilder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textStyle = Theme.of(
      context,
    ).textTheme.bodyMedium!.copyWith(fontSize: 13, color: scheme.onSurface);
    return DesktopSettingsMenu(
      id: id,
      label: label,
      summary: summary ?? labelOf(value),
      leading: leading,
      enabled: enabled,
      preferAbove: preferAbove,
      compact: compact,
      fieldBuilder: fieldBuilder,
      menu: (_) => [
        for (final option in options)
          MenuItemButton(
            key: ValueKey('$id-option-$option'),
            autofocus: option == value,
            onPressed: (optionEnabled?.call(option) ?? true)
                ? () {
                    if (enabled && option != value) {
                      onChanged(option);
                    }
                  }
                : null,
            style: ButtonStyle(
              minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
              padding: compact
                  ? const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: 8),
                    )
                  : null,
              visualDensity: VisualDensity.standard,
              backgroundColor: option == value
                  ? WidgetStatePropertyAll(
                      scheme.primary.withValues(alpha: .08),
                    )
                  : null,
              textStyle: WidgetStatePropertyAll(textStyle),
            ),
            trailingIcon: option == value
                ? Icon(Icons.check, size: 18, color: scheme.primary)
                : const SizedBox(width: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(labelOf(option)),
                if (optionNote?.call(option) case final String note)
                  Text(note, style: const TextStyle(fontSize: 11)),
              ],
            ),
          ),
      ],
    );
  }
}

class DesktopSettingsMenu extends StatefulWidget {
  const DesktopSettingsMenu({
    super.key,
    required this.id,
    required this.label,
    required this.summary,
    this.leading,
    required this.menu,
    this.enabled = true,
    this.preferAbove = false,
    this.compact = false,
    this.maxMenuHeight = 280,
    this.prominent = false,
    this.useRootOverlay = true,
    this.fieldBuilder,
  });
  final String id, label, summary;
  final Widget? leading;
  final List<Widget> Function(double availableHeight) menu;
  final double maxMenuHeight;
  final bool useRootOverlay;
  final bool prominent;
  final bool enabled;
  final bool preferAbove;
  final bool compact;

  /// A text field may use its suffix to open a menu anchored to the full field.
  final Widget Function(Widget suffixIcon)? fieldBuilder;
  @override
  State<DesktopSettingsMenu> createState() => _DesktopSettingsMenuState();
}

class _DesktopSettingsMenuState extends State<DesktopSettingsMenu> {
  final _menu = MenuController();
  final _focus = FocusNode();
  final _anchor = GlobalKey();
  late double _menuHeight = widget.maxMenuHeight;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _open() {
    if (!widget.enabled) return;
    final box = _anchor.currentContext?.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(
              context,
              rootOverlay: widget.useRootOverlay,
            ).context.findRenderObject()
            as RenderBox?;
    Offset? position;
    if (box != null && box.hasSize && overlay != null && overlay.hasSize) {
      final media = MediaQuery.of(context);
      final top = box.localToGlobal(Offset.zero, ancestor: overlay).dy;
      final bottomEdge =
          overlay.size.height - media.padding.bottom - media.viewInsets.bottom;
      final panel = context
          .getElementForInheritedWidgetOfExactType<DesktopSettingsMenuBounds>()
          ?.findRenderObject();
      var topLimit = media.padding.top + media.viewInsets.top;
      var bottomLimit = bottomEdge;
      if (panel is RenderBox && panel.hasSize) {
        final origin = panel.localToGlobal(Offset.zero, ancestor: overlay);
        topLimit = math.max(topLimit, origin.dy);
        bottomLimit = math.min(bottomLimit, origin.dy + panel.size.height);
      }
      final below = bottomLimit - top - box.size.height - 14;
      final above = top - topLimit - 14;
      final openAbove = widget.preferAbove
          ? above >= 100 || above > below
          : below < 180 && above > below;
      final room = openAbove ? above : below;
      setState(
        () => _menuHeight = room > 8
            ? math.min(widget.maxMenuHeight, room)
            : widget.maxMenuHeight,
      );
      if (openAbove && room > 8) {
        // MenuAnchor flips a menu at the lower edge to the top of its field
        // using its actual laid-out height, including short and scaled menus.
        position = Offset(0, bottomEdge - top);
      }
    }
    _menu.open(position: position);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textStyle = Theme.of(
      context,
    ).textTheme.bodyMedium!.copyWith(fontSize: 13, color: scheme.onSurface);
    final compact = widget.compact;
    void toggle() => _menu.isOpen ? _menu.close() : _open();
    final fieldBuilder = widget.fieldBuilder;
    return LayoutBuilder(
      builder: (context, constraints) => MenuAnchor(
        controller: _menu,
        childFocusNode: _focus,
        useRootOverlay: widget.useRootOverlay,
        consumeOutsideTap: true,
        crossAxisUnconstrained: false,
        alignmentOffset: const Offset(0, 6),
        style: MenuStyle(
          alignment: AlignmentDirectional.bottomStart,
          visualDensity: VisualDensity.standard,
          minimumSize: WidgetStatePropertyAll(Size(constraints.maxWidth, 0)),
          maximumSize: WidgetStatePropertyAll(
            Size(constraints.maxWidth, _menuHeight),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: 4),
          ),
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerLow),
          side: WidgetStatePropertyAll(
            BorderSide(color: scheme.outlineVariant),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        menuChildren: widget.menu(_menuHeight - 8),
        builder: (context, controller, _) => Focus(
          onKeyEvent: (_, event) {
            if (widget.enabled &&
                (_focus.hasFocus || fieldBuilder == null) &&
                event is KeyDownEvent &&
                (event.logicalKey == LogicalKeyboardKey.arrowDown ||
                    widget.preferAbove &&
                        event.logicalKey == LogicalKeyboardKey.arrowUp) &&
                !controller.isOpen) {
              _open();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: SizedBox(
            key: _anchor,
            width: double.infinity,
            child: fieldBuilder != null
                ? fieldBuilder(
                    IconButton(
                      key: ValueKey(widget.id),
                      focusNode: _focus,
                      tooltip: widget.label,
                      icon: Icon(
                        controller.isOpen
                            ? Icons.expand_less
                            : Icons.expand_more,
                      ),
                      onPressed: widget.enabled ? toggle : null,
                    ),
                  )
                : OutlinedButton(
                    key: ValueKey(widget.id),
                    focusNode: _focus,
                    onPressed: widget.enabled ? toggle : null,
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(
                        0,
                        compact
                            ? 34
                            : widget.prominent
                            ? 46
                            : 44,
                      ),
                      padding: compact
                          ? const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            )
                          : const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                      visualDensity: VisualDensity.standard,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      backgroundColor: scheme.surfaceContainerLow,
                      foregroundColor: scheme.onSurface,
                      side: widget.prominent
                          ? BorderSide(color: scheme.primary, width: 1.4)
                          : BorderSide(color: scheme.outlineVariant),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          widget.prominent ? 11 : 8,
                        ),
                      ),
                      textStyle: widget.prominent
                          ? textStyle.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            )
                          : textStyle,
                    ),
                    child: Semantics(
                      label: widget.label,
                      child: Row(
                        children: [
                          if (widget.leading != null) ...[
                            widget.leading!,
                            const SizedBox(width: 7),
                          ],
                          Expanded(
                            child: Text(
                              widget.summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: compact ? 5 : 12),
                          Icon(
                            widget.preferAbove
                                ? Icons.expand_less
                                : Icons.expand_more,
                            size: compact ? 17 : 20,
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
