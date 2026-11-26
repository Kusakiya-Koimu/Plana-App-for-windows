import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A desktop chip row with a separate, draggable track below its controls.
class HorizontalScrollStrip extends StatelessWidget {
  const HorizontalScrollStrip({
    super.key,
    required this.controller,
    required this.child,
    this.showTrack = true,
    this.shiftWheelOnly = false,
  }) : _hasScrollView = false;

  /// Wraps a lazy horizontal scroll view that already owns [controller].
  const HorizontalScrollStrip.scrollable({
    super.key,
    required this.controller,
    required this.child,
    this.showTrack = true,
    this.shiftWheelOnly = false,
  }) : _hasScrollView = true;

  static const dragAreaHeight = 18.0;

  final ScrollController controller;
  final Widget child;
  final bool showTrack;
  final bool shiftWheelOnly;
  final bool _hasScrollView;

  /// Lets a horizontal strip consume a vertical mouse wheel when it can move.
  static void scrollWithWheel(
    PointerSignalEvent event,
    ScrollController controller, {
    bool shiftWheelOnly = false,
  }) {
    if (event is! PointerScrollEvent ||
        event.kind != PointerDeviceKind.mouse ||
        (shiftWheelOnly && !HardwareKeyboard.instance.isShiftPressed) ||
        event.scrollDelta.dx != 0 ||
        event.scrollDelta.dy == 0 ||
        !controller.hasClients) {
      return;
    }
    final position = controller.position;
    final delta = position.axisDirection == AxisDirection.left
        ? -event.scrollDelta.dy
        : event.scrollDelta.dy;
    if ((delta > 0 && position.extentAfter == 0) ||
        (delta < 0 && position.extentBefore == 0)) {
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      position.pointerScroll(delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final behavior = ScrollConfiguration.of(context);
    final theme = ScrollbarTheme.of(context);
    return ScrollConfiguration(
      behavior: behavior.copyWith(
        dragDevices: shiftWheelOnly
            ? (Set.of(behavior.dragDevices)..remove(PointerDeviceKind.mouse))
            : {...behavior.dragDevices, PointerDeviceKind.mouse},
        scrollbars: false,
      ),
      child: Listener(
        onPointerSignal: showTrack
            ? (event) => scrollWithWheel(
                event,
                controller,
                shiftWheelOnly: shiftWheelOnly,
              )
            : null,
        // Flutter uses the painted thumb height for mouse hit testing. Give
        // the reserved gutter its own native drag target and paint a slim
        // Material scrollbar over the same scroll position.
        child: RawScrollbar(
          controller: controller,
          thumbVisibility: showTrack,
          interactive: showTrack,
          thickness: dragAreaHeight,
          thumbColor: Colors.transparent,
          trackVisibility: false,
          minThumbLength: theme.minThumbLength ?? 48,
          mainAxisMargin: theme.mainAxisMargin ?? 0,
          scrollbarOrientation: ScrollbarOrientation.bottom,
          child: Scrollbar(
            controller: controller,
            thumbVisibility: showTrack,
            trackVisibility: showTrack,
            interactive: false,
            thickness: 8,
            radius: const Radius.circular(4),
            scrollbarOrientation: ScrollbarOrientation.bottom,
            child: _hasScrollView
                ? child
                : SingleChildScrollView(
                    controller: controller,
                    primary: false,
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.only(
                      bottom: showTrack ? dragAreaHeight : 0,
                    ),
                    child: child,
                  ),
          ),
        ),
      ),
    );
  }
}
