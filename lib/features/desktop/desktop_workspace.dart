import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/store/app_stores.dart';
import '../../l10n/l10n.dart';
import '../../core/ui/image_drop.dart';
import '../../core/theme/app_theme.dart';
import '../assistant/assistant_page.dart';
import '../assistant/widgets/intro_dialog.dart';
import '../gallery/gallery_page.dart';
import '../generate/gen_modules.dart';
import '../generate/generate_page.dart';
import '../generate/generate_state.dart';
import '../generate/generation_controller.dart';
import '../generate/models.dart';
import '../generate/nai_request.dart' show canRequestTransparentBackground;
import '../generate/widgets/bottom_action_bar.dart';
import '../generate/widgets/common.dart';
import '../generate/widgets/top_bar.dart';
import '../generate/widgets/desktop_canvas_tabs.dart';
import '../generate/widgets/prompt_card.dart';
import '../inspiration/inspiration_page.dart';
import '../inspiration/codex/codex_view.dart';
import '../import/desktop_image_drop.dart';
import '../shell/shell_state.dart';
import 'desktop_gallery_page.dart';
import 'desktop_canvas_state.dart';
import 'desktop_pane_divider.dart';

part 'desktop_controls.dart';
part 'desktop_prompt.dart';
part 'desktop_parameters.dart';

class DesktopWorkspace extends ConsumerStatefulWidget {
  const DesktopWorkspace({super.key, this.incidentNotice});
  final Widget? incidentNotice;
  @override
  ConsumerState<DesktopWorkspace> createState() => _DesktopWorkspaceState();
}

class _DesktopWorkspaceState extends ConsumerState<DesktopWorkspace>
    with AutomaticKeepAliveClientMixin {
  int tool = 0;
  bool compactTool = false;
  bool _codexBuilt = false;
  final toolKey = GlobalKey();
  final assistantDropKey = GlobalKey();
  final shortcutFocus = FocusNode(debugLabel: 'Desktop workspace');
  final _canvasTabs = GlobalKey<DesktopCanvasTabsState>();
  static const _leftWidthKey = 'desktop_left_pane_width';
  static const _rightWidthKey = 'desktop_right_pane_width';
  static const _leftCollapsedKey = 'desktop_left_pane_collapsed';
  static const _rightCollapsedKey = 'desktop_right_pane_collapsed';
  static const _collapsedWidth = 36.0;
  bool _leftCollapsed = false;
  bool _rightCollapsed = false;
  static const _minLeft = 300.0;
  static const _minRight = 330.0;
  static const _minCanvas = 360.0;
  double? _leftWidth;
  double? _rightWidth;

  @override
  void initState() {
    super.initState();
    double? load(String key, double minimum) {
      final value = double.tryParse(
        ref.read(prefsStoreProvider).get(key) ?? '',
      );
      return value != null && value.isFinite && value >= minimum ? value : null;
    }

    _leftWidth = load(_leftWidthKey, _minLeft);
    _rightWidth = load(_rightWidthKey, _minRight);
    final prefs = ref.read(prefsStoreProvider);
    _leftCollapsed = prefs.get(_leftCollapsedKey) == 'true';
    _rightCollapsed = prefs.get(_rightCollapsedKey) == 'true';
  }

  void _saveWidth({required bool left}) {
    unawaited(
      ref
          .read(prefsStoreProvider)
          .write(
            key: left ? _leftWidthKey : _rightWidthKey,
            value: (left ? _leftWidth : _rightWidth)?.toString(),
          ),
    );
  }

  void _beginPaneResize(double left, double right, bool wide) {
    // A manual adjustment starts from the fitted, visible sizes. Otherwise an
    // older, larger preference makes the opposite pane jump during the drag.
    setState(() {
      if (!_leftCollapsed) _leftWidth = left;
      if (wide && !_rightCollapsed) _rightWidth = right;
    });
  }

  void _endPaneResize(bool wide) {
    if (!_leftCollapsed) _saveWidth(left: true);
    if (wide && !_rightCollapsed) _saveWidth(left: false);
  }

  double _paneBudget(double width, bool wide) =>
      width -
      _minCanvas -
      DesktopPaneDivider.extent *
          ((!_leftCollapsed ? 1 : 0) + (wide && !_rightCollapsed ? 1 : 0)) -
      _collapsedWidth * ((_leftCollapsed ? 1 : 0) + (_rightCollapsed ? 1 : 0));

  // Window resizing may temporarily reduce both panes. Keep the user's saved
  // widths so returning to a larger window restores the chosen proportions.
  ({double left, double right}) _paneWidths(double width, bool wide) {
    var left = _leftWidth ?? (width * .24).clamp(_minLeft, 370.0);
    var right = wide
        ? _rightWidth ?? (width * .25).clamp(_minRight, 400.0)
        : 0.0;
    final room = _paneBudget(width, wide);
    final leftOpen = !_leftCollapsed;
    final rightOpen = wide && !_rightCollapsed;
    final cost = (leftOpen ? left : 0) + (rightOpen ? right : 0);
    if (cost > room) {
      final minimum = (leftOpen ? _minLeft : 0) + (rightOpen ? _minRight : 0);
      final extra = cost - minimum;
      final scale = extra > 0 ? math.max(0.0, room - minimum) / extra : 0.0;
      if (leftOpen) left = _minLeft + (left - _minLeft) * scale;
      if (rightOpen) right = _minRight + (right - _minRight) * scale;
    }
    return (left: left, right: right);
  }

  @override
  bool get wantKeepAlive => true;
  @override
  void dispose() {
    shortcutFocus.dispose();
    super.dispose();
  }

  void _tool(int value) {
    shortcutFocus.requestFocus();
    setState(() {
      tool = value;
      compactTool = true;
      if (value == 2) _codexBuilt = true;
      _rightCollapsed = false;
    });
    unawaited(
      ref
          .read(prefsStoreProvider)
          .write(key: _rightCollapsedKey, value: 'false'),
    );
    if (value == 0) unawaited(showAssistantIntro(context));
  }

  Widget _tabs({bool compact = false}) => SizedBox(
    height: 46,
    width: double.infinity,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: {
            ...ScrollConfiguration.of(context).dragDevices,
            PointerDeviceKind.mouse,
          },
          scrollbars: false,
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              if (compact) ...[
                _tab(
                  context.l10n.desktopImagesAndHistory,
                  Icons.image_outlined,
                  !compactTool,
                  () {
                    shortcutFocus.requestFocus();
                    setState(() => compactTool = false);
                  },
                  'desktop-canvas-tab',
                ),
                const SizedBox(width: 5),
              ],
              _tab(
                context.l10n.aiAssistant,
                Icons.auto_awesome_outlined,
                (!compact || compactTool) && tool == 0,
                () => _tool(0),
                'desktop-ai-tab',
              ),
              const SizedBox(width: 5),
              _tab(
                context.l10n.tabInspiration,
                Icons.lightbulb_outline,
                (!compact || compactTool) && tool == 1,
                () => _tool(1),
                'desktop-inspiration-tab',
              ),
              const SizedBox(width: 5),
              _tab(
                context.l10n.sectionCodex,
                Icons.menu_book_outlined,
                (!compact || compactTool) && tool == 2,
                () => _tool(2),
                'desktop-codex-tab',
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _tab(
    String text,
    IconData icon,
    bool selected,
    VoidCallback action,
    String id,
  ) => TextButton.icon(
    key: ValueKey(id),
    onPressed: action,
    style: TextButton.styleFrom(
      backgroundColor: selected ? context.scheme.primaryContainer : null,
      foregroundColor: selected
          ? context.scheme.primary
          : context.scheme.onSurfaceVariant,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    icon: Icon(icon, size: 16),
    label: Text(text, style: const TextStyle(fontSize: 12)),
  );

  Widget _tools() => LayoutBuilder(
    builder: (_, box) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(size: Size(box.maxWidth, box.maxHeight)),
      child: IndexedStack(
        key: toolKey,
        index: tool,
        children: [
          AssistantPage(embedded: true, imageDropKey: assistantDropKey),
          const InspirationPage(embedded: true),
          if (_codexBuilt)
            const CodexView(
              key: ValueKey('desktop-codex-pane'),
              desktop: true,
              embedded: true,
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    ),
  );

  void _togglePane({required bool left}) {
    shortcutFocus.requestFocus();
    setState(() {
      if (left) {
        _leftCollapsed = !_leftCollapsed;
      } else {
        _rightCollapsed = !_rightCollapsed;
      }
    });
    unawaited(
      ref
          .read(prefsStoreProvider)
          .write(
            key: left ? _leftCollapsedKey : _rightCollapsedKey,
            value: (left ? _leftCollapsed : _rightCollapsed).toString(),
          ),
    );
  }

  Widget _collapseButton({required bool left}) {
    final collapsed = left ? _leftCollapsed : _rightCollapsed;
    return SizedBox(
      width: _collapsedWidth,
      height: 44,
      child: IconButton(
        key: ValueKey(
          'desktop-${left ? 'left' : 'right'}-${collapsed ? 'expand' : 'collapse'}',
        ),
        tooltip: left
            ? (collapsed
                  ? context.l10n.desktopExpandLeft
                  : context.l10n.desktopCollapseLeft)
            : (collapsed
                  ? context.l10n.desktopExpandRight
                  : context.l10n.desktopCollapseRight),
        padding: EdgeInsets.zero,
        icon: Icon(
          left == collapsed ? Icons.chevron_right : Icons.chevron_left,
          size: 22,
        ),
        onPressed: () => _togglePane(left: left),
      ),
    );
  }

  Widget _pane({
    required bool left,
    required double width,
    required Widget child,
  }) {
    final collapsed = left ? _leftCollapsed : _rightCollapsed;
    return SizedBox(
      key: ValueKey(left ? 'desktop-controls' : 'desktop-right-pane'),
      width: collapsed ? _collapsedWidth : width,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Offstage(
            offstage: collapsed,
            child: OverflowBox(
              alignment: left ? Alignment.centerLeft : Alignment.centerRight,
              minWidth: width,
              maxWidth: width,
              child: child,
            ),
          ),
          if (collapsed) _collapsedPane(left: left),
        ],
      ),
    );
  }

  Widget _collapsedPane({required bool left}) => Material(
    color: context.scheme.surfaceContainerLow,
    child: InkWell(
      key: ValueKey('desktop-${left ? 'left' : 'right'}-collapsed-rail'),
      onTap: () => _togglePane(left: left),
      child: Column(
        children: [
          _collapseButton(left: left),
          const SizedBox(height: 12),
          RotatedBox(
            quarterTurns: 1,
            child: Text(
              left
                  ? context.l10n.desktopCreationControls
                  : context.l10n.desktopRightPanelTabs,
              style: context.texts.labelMedium,
            ),
          ),
        ],
      ),
    ),
  );

  void _canvasCommand(void Function(DesktopCanvasTabsState tabs) action) {
    final tabs = _canvasTabs.currentState;
    if (tabs != null && ref.read(shellIndexProvider) == kTabCreate) {
      action(tabs);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(
          LogicalKeyboardKey.f2,
          includeRepeats: false,
        ): () =>
            _canvasCommand((tabs) => tabs.renameActiveCanvas()),
        const SingleActivator(
          LogicalKeyboardKey.keyN,
          control: true,
          shift: true,
          includeRepeats: false,
        ): () =>
            _canvasCommand((tabs) => tabs.createCanvas()),
        const SingleActivator(
          LogicalKeyboardKey.keyD,
          control: true,
          includeRepeats: false,
        ): () =>
            _canvasCommand((tabs) => tabs.deleteActiveCanvas()),
        const SingleActivator(LogicalKeyboardKey.keyA, alt: true): () =>
            _tool(0),
        const SingleActivator(LogicalKeyboardKey.keyI, alt: true): () =>
            _tool(1),
        const SingleActivator(LogicalKeyboardKey.enter, control: true): () {
          if (ref.read(shellIndexProvider) == kTabCreate) {
            ref.read(generationProvider.notifier).generate();
          }
        },
      },
      child: Focus(
        focusNode: shortcutFocus,
        autofocus: true,
        child: LayoutBuilder(
          builder: (_, box) {
            final wide = box.maxWidth >= 1100;
            final (:left, :right) = _paneWidths(box.maxWidth, wide);
            final paneBudget = _paneBudget(box.maxWidth, wide);
            final rightOpen = wide && !_rightCollapsed;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _pane(
                  left: true,
                  width: left,
                  child: DesktopImportRegion(
                    child: _DesktopControls(
                      canvasTabsKey: _canvasTabs,
                      collapseButton: _collapseButton(left: true),
                    ),
                  ),
                ),
                if (!_leftCollapsed)
                  DesktopPaneDivider(
                    key: const ValueKey('desktop-left-divider'),
                    label: l10nNow.desktopLeftSidebar,
                    paneWidth: left,
                    onResizeStart: () => _beginPaneResize(left, right, wide),
                    onResize: (value) => setState(() {
                      _leftWidth = value.clamp(
                        _minLeft,
                        math.max(
                          _minLeft,
                          paneBudget - (rightOpen ? _minRight : 0),
                        ),
                      );
                      if (rightOpen) {
                        _rightWidth = math.min(right, paneBudget - _leftWidth!);
                      }
                    }),
                    onResizeEnd: () => _endPaneResize(wide),
                    onReset: () {
                      setState(() => _leftWidth = null);
                      _saveWidth(left: true);
                    },
                  ),
                Expanded(
                  child: Column(
                    children: [
                      if (!wide && !_rightCollapsed)
                        ImagePasteProxy(
                          target: assistantDropKey,
                          enabled: compactTool && tool == 0,
                          child: Row(
                            children: [
                              _collapseButton(left: false),
                              Expanded(child: _tabs(compact: true)),
                            ],
                          ),
                        ),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: IndexedStack(
                                index: !wide && compactTool && !_rightCollapsed
                                    ? 1
                                    : 0,
                                children: [
                                  GalleryPage(
                                    key: const ValueKey('desktop-canvas'),
                                    desktop: true,
                                    libraryControl:
                                        const DesktopLibraryButton(),
                                    incidentNotice: widget.incidentNotice,
                                  ),
                                  if (!wide) _tools(),
                                ],
                              ),
                            ),
                            if (wide) ...[
                              if (!_rightCollapsed)
                                DesktopPaneDivider(
                                  key: const ValueKey('desktop-right-divider'),
                                  label: l10nNow.desktopRightSidebar,
                                  paneWidth: right,
                                  trailingPane: true,
                                  onResizeStart: () =>
                                      _beginPaneResize(left, right, wide),
                                  onResize: (value) => setState(() {
                                    _rightWidth = value.clamp(
                                      _minRight,
                                      math.max(
                                        _minRight,
                                        paneBudget -
                                            (_leftCollapsed ? 0 : _minLeft),
                                      ),
                                    );
                                    if (!_leftCollapsed) {
                                      _leftWidth = math.min(
                                        left,
                                        paneBudget - _rightWidth!,
                                      );
                                    }
                                  }),
                                  onResizeEnd: () => _endPaneResize(wide),
                                  onReset: () {
                                    setState(() => _rightWidth = null);
                                    _saveWidth(left: false);
                                  },
                                ),
                              _pane(
                                left: false,
                                width: right,
                                child: Material(
                                  key: const ValueKey('desktop-dock'),
                                  color: context.scheme.surfaceContainerLow,
                                  child: Column(
                                    children: [
                                      ImagePasteProxy(
                                        target: assistantDropKey,
                                        enabled: tool == 0,
                                        child: Row(
                                          children: [
                                            _collapseButton(left: false),
                                            Expanded(child: _tabs()),
                                          ],
                                        ),
                                      ),
                                      const Divider(height: 1),
                                      Expanded(child: _tools()),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            if (!wide && _rightCollapsed)
                              SizedBox(
                                width: _collapsedWidth,
                                child: _collapsedPane(left: false),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
