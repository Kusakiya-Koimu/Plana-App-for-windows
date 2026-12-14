import '../onboarding/desktop_guide_entry.dart';
import '../../core/net/nai_status.dart';

import '../../core/net/bot_socket.dart';

import 'package:url_launcher/url_launcher.dart';

import 'dart:async';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_mode.dart';
import '../../core/auth/bot_session_store.dart';
import '../../core/auth/nai_credential_login.dart';
import '../../core/auth/token_store.dart';
import '../../core/net/backend_config.dart';
import '../../core/platform/desktop.dart';
import '../../core/store/app_stores.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_settings.dart';
import '../assistant/assistant_page.dart';
import '../assistant/assistant_settings.dart';
import '../assistant/widgets/intro_dialog.dart';
import '../workshop/idea_studio_screen.dart';
import '../../core/store/ui_prefs.dart';
import '../assistant/assistant_state.dart';
import '../desktop/desktop_workspace.dart';
import '../desktop/desktop_gallery_page.dart';
import '../desktop/desktop_profile_page.dart';
import '../desktop/desktop_tools_page.dart';
import '../gallery/gallery_page.dart';
import '../gallery/gallery_state.dart';
import '../gallery/temporary_gallery_actions.dart' show TemporaryRecoveryBanner;
import '../gallery/temporary_gallery_state.dart'
    show temporaryRecoveryScanProvider;
import '../gallery/albums/album_models.dart';
import '../gallery/albums/album_state.dart';
import '../generate/generate_page.dart';
import '../generate/generate_state.dart';
import '../generate/generation_controller.dart';
import '../generate/models.dart' as m;
import '../generate/widgets/common.dart' show hintSnack;
import '../inspiration/inspiration_page.dart';
import '../inpaint/inpaint_overlay.dart' show inpaintSessionProvider;
import '../profile/profile_page.dart';
import '../update/update_service.dart';
import '../update/update_sheet.dart' show showUpdateSheet;
import 'shell_state.dart';
import '../../core/platform/session_history.dart';
import '../../core/platform/windows_diagnostics.dart';
import '../../core/platform/windows_incident_report.dart';
import '../../core/ui/recovery_notice_bar.dart';
import '../profile/widgets/diagnostic_settings.dart'
    show exportDiagnosticSession;
import '../../l10n/l10n.dart';

/// 全局骨架:5 tab 底部导航(AI 那格可藏)+ PageView 切页。
///
/// **横滑翻 tab 已关掉**(physics 恒为 NeverScrollable),切页只认底部导航点按与
/// 程序跳转(生成完跳图库、缺 token 跳我的)。PageView 留着只为那段横向推移动画。
/// 关掉的理由:页内本来就需要横向手势(图库大图翻页、缩放平移),tab 级横滑与它们
/// 长期抢竞技场 —— 以前靠「碰一下图就锁 shell」的补丁压着,页内一有正经翻页需求
/// 就压不住了。整个横向手势层交给页面自己,shell 不再参与。
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late final PageController _pc;

  final _toolsKey = GlobalKey(debugLabel: 'Shared desktop tools');
  final _desktopVisited = <int>{kTabCreate};

  WindowsIncidentReport? _interruptedReport;
  bool _checkingIncident = false;
  Timer? _updateTimer;
  late final ValueNotifier<String?> _saveError;

  @override
  void initState() {
    super.initState();
    _pc = PageController(initialPage: ref.read(shellIndexProvider));
    _saveError = ref.read(appStoresProvider).saveError;
    _saveError.addListener(_showSaveError);
    if (_saveError.value != null) _showSaveError();
    // 预热鉴权/后端配置(懒加载 AsyncNotifier 的 storage 首读在此触发,
    // 否则冷启动后立刻点「生成」会在 loading 态被误判成未授权/没 token)。
    ref.read(tokenProvider);
    ref.read(botSessionProvider);
    ref.read(backendBaseProvider);
    // 账号密码登录的 JWT 临期静默换新(非该来源的令牌自动跳过)。
    ref.read(naiTokenAutoRefreshProvider);
    unawaited(_syncBotSocket());
    ref.listenManual(authModeProvider, (_, _) => _syncBotSocket());
    ref.listenManual(botSessionProvider, (_, _) => _syncBotSocket());
    ref.listenManual(backendBaseProvider, (_, _) => _syncBotSocket());
    _naiStatus = ref.read(naiStatusProvider.notifier)..setForeground(true);
    _life = AppLifecycleListener(
      onResume: () {
        BotSocket.instance.setForeground(true);
        unawaited(_syncBotSocket());
      },
      onShow: () => _naiStatus.setForeground(true),
      onHide: () {
        BotSocket.instance.setForeground(false);
        _naiStatus.setForeground(false);
      },
    );
    _scheduleAutoCheck();
    if (defaultTargetPlatform == TargetPlatform.windows) {
      _checkingIncident = true;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _offerIncidentReport(),
      );
    }
  }

  Future<void> _offerIncidentReport() async {
    if (!mounted) return;
    final service = ref.read(windowsDiagnosticsProvider);
    WindowsIncidentReport? report;
    try {
      report = await service.claimInterruptedSession();
    } on Exception {
      // A missing native channel still allows temporary gallery recovery.
    }
    if (!mounted) return;
    setState(() {
      _checkingIncident = false;
      _interruptedReport = report;
    });
  }

  /// 出图失败提示正在等状态刷新,这期间不弹新事故提示。
  bool _genErrorPending = false;

  bool get _naiModel =>
      !m.isModalModel(ref.read(generateProvider).params.model);

  /// 新出现的图像生成异常弹一次顶部提示;当前是 Anima / Krea 时不弹。
  void _remindNaiStatus() {
    if (!mounted || _genErrorPending || !_naiModel) return;
    final status = ref.read(naiStatusProvider.notifier);
    final alert = status.unseenAlert();
    if (alert == null) return;
    status.markSeen(alert);
    final line = naiStatusLine(context.l10n, alert);
    hintSnack(
      context,
      alert.title == null ? line : '$line\n${alert.title}',
      icon: Icons.warning_amber_rounded,
      actionLabel: context.l10n.naiStatusDetails,
      onAction: () => _openUrl(alert.url),
    );
  }

  /// 出图失败提示;NovelAI 图像生成异常时附上状态和详情入口。
  Future<void> _showGenError(String err) async {
    final status = ref.read(naiStatusProvider.notifier);
    final nai = _naiModel;
    if (nai) {
      _genErrorPending = true;
      try {
        await status
            .refresh(maxAge: const Duration(minutes: 1))
            .timeout(const Duration(seconds: 3));
      } catch (_) {
      } finally {
        _genErrorPending = false;
      }
    }
    if (!mounted) return;
    final alert = nai ? naiStatusAlert(ref.read(naiStatusProvider)) : null;
    if (alert == null) {
      hintSnack(context, err, icon: Icons.error_outline);
      return;
    }
    status.markSeen(alert);
    hintSnack(
      context,
      '$err\n${naiStatusLine(context.l10n, alert)}',
      icon: Icons.error_outline,
      actionLabel: context.l10n.naiStatusDetails,
      onAction: () => _openUrl(alert.url),
    );
  }

  Future<void> _openUrl(String url) async {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      hintSnack(
        context,
        context.l10n.cantOpenBrowserShort,
        icon: Icons.link_off,
      );
    }
  }

  late final AppLifecycleListener _life;
  late final NaiStatusNotifier _naiStatus;

  /// bot 模式下 `/ws/bot` 前台常驻;不是 bot 模式或没会话就停掉。
  Future<void> _syncBotSocket() async {
    try {
      final mode = await ref.read(authModeProvider.future);
      final session = await ref.read(botSessionProvider.future);
      final base = await ref.read(backendBaseProvider.future);
      if (!mounted) return;
      if (mode == AuthMode.bot && session != null && base.isNotEmpty) {
        BotSocket.instance.warm(base, session.sessionId, resident: true);
      } else {
        BotSocket.instance.stop();
      }
    } catch (_) {}
  }

  void _scheduleAutoCheck() {
    final windows = defaultTargetPlatform == TargetPlatform.windows;
    if (!windows && ref.read(desktopModeProvider)) return;
    if (!windows && !shouldAutoCheck(ref.read(prefsStoreProvider))) return;
    _updateTimer = Timer(
      Duration(seconds: windows ? 1 : 3),
      () => _autoCheckUpdate(windows: windows),
    );
  }

  Future<void> _autoCheckUpdate({required bool windows}) async {
    if (!mounted) return;
    try {
      final service = ref.read(updateServiceProvider);
      final check = await service.check();
      if (!windows && check.installed.isKnown) {
        await markUpdateChecked(service.prefs);
      }
      if (!mounted || !check.hasUpdate) return;
      await showUpdateSheet(context, check, service, automatic: true);
    } on Exception {
      // The About page reports errors when a user explicitly requests a check.
    }
  }

  @override
  void dispose() {
    _life.dispose();
    _naiStatus.setForeground(false);
    BotSocket.instance.stop();
    _saveError.removeListener(_showSaveError);
    _updateTimer?.cancel();
    _pc.dispose();
    super.dispose();
  }

  void _showSaveError() {
    final message = _saveError.value;
    if (message == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _saveError.value != message) return;
      _saveError.value = null;
      hintSnack(
        context,
        message,
        icon: Icons.error_outline,
        actionLabel: '重试',
        onAction: () => unawaited(_retrySave()),
      );
    });
    // Disk errors can arrive after the UI has stopped requesting frames.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _retrySave() async {
    // The root-overlay toast can outlive this shell when its route is removed.
    if (!mounted) return;
    final stores = ref.read(appStoresProvider);
    try {
      await stores.flushForExit();
      if (mounted) {
        hintSnack(
          context,
          l10nNow.statusSaved,
          icon: Icons.check_circle_outline,
        );
      }
    } catch (_) {
      if (mounted) stores.reportSaveError('保存仍未完成，请检查磁盘后重试');
    }
  }

  Future<void> _sendWorkshopBrief(String brief) async {
    await showAssistantIntro(context);
    if (!mounted ||
        ref.read(assistantSettingsProvider).value?.introDone != true) {
      return;
    }
    final chat = ref.read(assistantProvider);
    final assistant = ref.read(assistantProvider.notifier);
    if (!assistant.canChangeConversation) {
      hintSnack(context, '助手还有未完成的消息。请等当前对话处理完，再发送这张卡。');
      return;
    }
    final mode = ref.read(uiPrefsProvider).workshopChatMode;
    switch (mode) {
      case WorkshopChatMode.current:
        break;
      case WorkshopChatMode.newChat:
        if (chat.temporary && !chat.isEmpty) {
          final leave = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('结束临时对话并新建对话？'),
              content: const Text('当前临时聊天不会保存。若要保留上下文，可以取消并选择「临时对话」继续发送。'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('取消'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('结束并新建'),
                ),
              ],
            ),
          );
          if (!mounted || leave != true) return;
          if (!identical(chat, ref.read(assistantProvider)) ||
              !assistant.canChangeConversation) {
            hintSnack(context, '助手对话已变化，请重新发送。');
            return;
          }
        }
        assistant.archiveCurrent();
      case WorkshopChatMode.temporary:
        if (!chat.temporary) {
          if (!chat.isEmpty) assistant.archiveCurrent();
          assistant.setTemporary(true);
          if (!ref.read(assistantProvider).temporary) {
            hintSnack(context, '暂时无法开启临时对话，请稍后重试。');
            return;
          }
        }
    }
    ref.read(shellIndexProvider.notifier).select(kTabCreate);
    await assistant.submit(brief);
  }

  /// 切到创作页的一刻:把「AI 页导入过、还没来看」的角标熄掉。
  ///
  /// **不再在这儿弹回执**:导入本身就是用户在结果卡上点的,当场已经弹过一次
  /// 「已写入创作页」,路过再弹一条是重复。撤销的入口长期留在那张卡上。
  void _onEnterCreate() => ref.read(assistantProvider.notifier).markSeen();

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(shellIndexProvider);
    final desktop = ref.watch(desktopModeProvider);
    if (desktop) SessionHistory.current?.observeBuiltTab(shellTabName(index));
    // 导航入口可配置，页面的逻辑下标保持固定：
    // 移动端仍为五页，桌面追加工具箱和灵感工坊，跨页跳转继续使用 kTab*。
    // 只在画底栏和读回点击时做一次映射 —— 把下标也跟着挪的话,
    // 「生成完跳图库」「缺 token 跳我的」这些调用点全得判一遍开关。
    final showAi = ref.watch(
      themeSettingsProvider.select((t) => t.showAssistant),
    );
    final showTools =
        desktop && ref.watch(themeSettingsProvider.select((t) => t.showTools));
    if (desktop) {
      ref.watch(temporaryRecoveryScanProvider);
      _desktopVisited.add(index);
      if (_toolsKey.currentState != null) _desktopVisited.add(kTabTools);
      if (!showTools && index == kTabTools) _desktopVisited.add(kTabProfile);
    }
    final tabs = [
      kTabCreate,
      kTabGallery,
      if (showAi) kTabAssistant,
      kTabInspiration,
      if (desktop) kTabWorkshop,
      if (showTools) kTabTools,
      kTabProfile,
    ];
    // 正停在 AI 页时被关掉(例如从别处恢复的状态):退回创作页,
    // 否则 selectedIndex 会拿到 -1。
    if (!showAi && index == kTabAssistant) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(shellIndexProvider.notifier).select(kTabCreate);
      });
    }
    if (desktop && !showTools && index == kTabTools) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            !ref.read(themeSettingsProvider).showTools &&
            ref.read(shellIndexProvider) == kTabTools) {
          ref.read(shellIndexProvider.notifier).select(kTabProfile);
        }
      });
    }

    // 索引变化(导航点按 / 生成后跳图库)→ 滑到对应页。
    ref.listen<int>(shellIndexProvider, (prev, next) {
      if (desktop) {
        FocusManager.instance.primaryFocus?.unfocus();
        return;
      }
      if (!_pc.hasClients) return;
      // 比精确页码,不比 round 过的:切页动画途中改点别的格,若途经页 round 出来
      // 恰好是新目标,会被当成「已经到了」,页面却继续滑向原目标、底栏对不上。
      // 停稳时 page 就是整数(PagePosition 会把浮点误差吸附掉)。
      final current = _pc.page ?? _pc.initialPage.toDouble();
      if (current != next.toDouble()) {
        // 切页先收焦点。PageView 是保活的,离开时焦点还留在原页的输入框上
        // (灵感页搜索框最容易中招),之后**在任何一页**切页都会把软键盘重新
        // 顶出来一下。放在动画开始前,不是切完再收 —— 否则过渡里照样闪一下。
        FocusManager.instance.primaryFocus?.unfocus();
        _pc.animateToPage(
          next,
          duration: Motion.medium,
          curve: Motion.emphasized,
        );
      }
    });

    // 生成错误全局提示(常驻:切 tab 也不漏)
    ref.listen<GenStatus>(genStatusProvider, (prev, next) {
      final err = next.error;
      if (err == null) return;
      if (next.noToken) {
        hintSnack(
          context,
          context.l10n.setTokenFirst,
          icon: Icons.key_off_outlined,
          actionLabel: context.l10n.goToSettings,
          onAction: () =>
              ref.read(shellIndexProvider.notifier).select(kTabProfile),
        );
      } else {
        unawaited(_showGenError(err));
      }
      ref.read(generationProvider.notifier).clearError();
    });

    ref.listen(naiStatusProvider, (_, _) => _remindNaiStatus());

    // 生成侧非致命提醒(LoRA 超上限被丢弃等):图照常出,但得说一声,
    // 否则用户对着一个根本没生效的 LoRA 查半天。
    ref.listen<String?>(genNoticeProvider, (prev, next) {
      if (next == null || next.isEmpty) return;
      hintSnack(context, next, icon: Icons.info_outline);
      ref.read(genNoticeProvider.notifier).clear();
    });

    ref.listen<GalleryResultPreview?>(gallerySavedNoticeProvider, (_, next) {
      if (next == null) return;
      final name = ref.read(albumsProvider).name(next.target.albumId);
      hintSnack(
        context,
        context.l10n.savedToAlbum(name),
        icon: Icons.photo_library_outlined,
        actionLabel: context.l10n.view,
        onAction: () {
          if (!mounted) return;
          if (ref.read(inpaintSessionProvider) != null) {
            hintSnack(context, context.l10n.viewAfterEditing);
            return;
          }
          if (!ref
              .read(galleryProvider)
              .results
              .any((r) => r.id == next.imageId)) {
            hintSnack(context, context.l10n.imageDeleted);
            return;
          }
          final target = ref.read(albumsProvider).exists(next.target.albumId)
              ? next.target
              : const GallerySaveTarget.all();
          ref.read(generationProvider.notifier).select(null);
          ref
              .read(galleryResultPreviewProvider.notifier)
              .show(next.imageId, target);
          ref
              .read(shellIndexProvider.notifier)
              .select(desktop ? kTabCreate : kTabGallery);
        },
      );
      ref.read(gallerySavedNoticeProvider.notifier).clear();
    });

    final report = _interruptedReport;
    // The recovery index can finish reading before the Windows session check.
    // Keep the slot empty until we know which notice comes first.
    final incidentNotice = report == null
        ? (_checkingIncident ? const SizedBox.shrink() : null)
        : RecoveryNoticeBar(
            key: const ValueKey('interrupted-session-notice'),
            warning: true,
            icon: Icons.error_outline,
            message: context.l10n.interruptedSessionNotice,
            onDismiss: () => setState(() => _interruptedReport = null),
            actions: [
              TextButton(
                onPressed: () {
                  setState(() => _interruptedReport = null);
                  unawaited(
                    exportDiagnosticSession(
                      context,
                      ref,
                      ref.read(windowsDiagnosticsProvider),
                      report,
                    ),
                  );
                },
                child: Text(context.l10n.exportIncidentReport),
              ),
            ],
          );

    if (desktop) {
      // Keep visited panes mounted so the tool navigator can move between the
      // navigation and settings in the same frame, including its detail routes.
      final pages = [
        Column(
          children: [
            DesktopGuideEntry(active: index == kTabCreate),
            Expanded(
              child: DesktopWorkspace(
                incidentNotice: index == kTabCreate
                    ? incidentNotice
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
        const DesktopGalleryPage(),
        const AssistantPage(),
        const InspirationPage(),
        DesktopProfilePage(
          toolsKey: _toolsKey,
          openTools: !showTools && index == kTabTools,
        ),
        showTools
            ? DesktopToolsPage(key: _toolsKey, active: index == kTabTools)
            : const SizedBox.shrink(),
        IdeaStudioScreen(
          active: index == kTabWorkshop,
          sendBrief: showAi ? _sendWorkshopBrief : null,
        ),
      ];
      final labels = [
        context.l10n.tabCreate,
        context.l10n.gallery,
        context.l10n.aiAssistant,
        context.l10n.tabInspiration,
        context.l10n.tabProfile,
        context.l10n.toolbox,
        switch (Localizations.localeOf(context).languageCode) {
          'en' => 'Idea Workshop',
          'ja' => 'アイデア工房',
          _ => '灵感工坊',
        },
      ];
      const icons = [
        Icons.draw_outlined,
        Icons.photo_library_outlined,
        Icons.auto_awesome_outlined,
        Icons.lightbulb_outline,
        Icons.person_outline,
        Icons.handyman_outlined,
        Icons.style_outlined,
      ];
      return Scaffold(
        body: Column(
          children: [
            Material(
              color: context.scheme.surfaceContainerLow,
              child: SizedBox(
                height: 60,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        size: 23,
                        color: context.scheme.primary,
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        'Plana',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          primary: false,
                          child: Row(
                            children: [
                              for (final tab in tabs)
                                Padding(
                                  padding: const EdgeInsets.only(right: 5),
                                  child: Listener(
                                    onPointerDown: (event) {
                                      if (event.buttons == 1) {
                                        SessionHistory.current?.pointerTab(
                                          shellTabName(index),
                                          shellTabName(tab),
                                        );
                                      }
                                    },
                                    child: TextButton.icon(
                                      key: ValueKey('desktop-nav-$tab'),
                                      onPressed: () {
                                        if (tab == kTabGallery) {
                                          openDesktopGallery(ref);
                                        } else {
                                          ref
                                              .read(shellIndexProvider.notifier)
                                              .select(tab);
                                        }
                                        if (tab == kTabCreate) _onEnterCreate();
                                      },
                                      style: TextButton.styleFrom(
                                        minimumSize: const Size(0, 40),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 10,
                                        ),
                                        visualDensity: VisualDensity.standard,
                                        backgroundColor: index == tab
                                            ? context.scheme.primaryContainer
                                            : null,
                                        foregroundColor: index == tab
                                            ? context.scheme.primary
                                            : context.scheme.onSurfaceVariant,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                      icon: Icon(icons[tab], size: 20),
                                      label: Text(
                                        labels[tab],
                                        maxLines: 1,
                                        softWrap: false,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      Text(
                        'Windows',
                        style: TextStyle(
                          fontSize: 11,
                          color: context.scheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            if (index != kTabCreate)
              incidentNotice ?? const TemporaryRecoveryBanner(),
            Expanded(
              child: IndexedStack(
                index: index,
                sizing: StackFit.expand,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    _desktopVisited.contains(i)
                        ? TickerMode(
                            enabled: index == i,
                            child: ExcludeFocus(
                              excluding: index != i,
                              // Keep a tab's overlay portals in the same
                              // accessibility subtree as their anchors when
                              // the IndexedStack hides and restores the tab.
                              child: Overlay.wrap(child: pages[i]),
                            ),
                          )
                        : const SizedBox.shrink(),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (index != kTabGallery && incidentNotice != null) incidentNotice,
            Expanded(
              child: PageView(
                controller: _pc,
                // 只让程序 animateToPage 驱动;用户横滑一律不吃
                physics: const NeverScrollableScrollPhysics(),
                // **不接 onPageChanged**:页面只会跟着索引走,而 animateToPage 途经的
                // 每一页都会上报一次。写回索引的话,创作 → 灵感会在半路把索引拨成 AI 页
                // —— 没做过引导的弹出引导;底栏藏了 AI 的,被上面那段拽回创作页。
                children: [
                  const GeneratePage(),
                  GalleryPage(
                    incidentNotice: index == kTabGallery
                        ? incidentNotice
                        : null,
                  ),
                  const AssistantPage(),
                  const InspirationPage(),
                  const ProfilePage(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabs.indexOf(index).clamp(0, tabs.length - 1),
        // 重绘编辑中也允许点按切页(图库页 keep-alive,回来面板还在);
        // 仅横滑仍锁(防抢涂抹手势)。
        onDestinationSelected: (i) {
          final tab = tabs[i];
          ref.read(shellIndexProvider.notifier).select(tab);
          if (tab == kTabCreate) _onEnterCreate();
        },
        destinations: [
          NavigationDestination(
            // 用户在 AI 页点过「导入」、但还没切过来看时点亮。
            // 独立 tab 没有「改动就在眼皮底下」的同屏感,这颗点是全部的补偿 ——
            // 它只负责说「那边有东西变了」,改了什么去看提示词卡。
            icon: Badge(
              isLabelVisible: ref.watch(
                assistantProvider.select((s) => s.changedUnseen),
              ),
              smallSize: 8,
              child: const Icon(Icons.draw_outlined),
            ),
            selectedIcon: const Icon(Icons.draw),
            label: context.l10n.tabCreate,
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_library_outlined),
            selectedIcon: Icon(Icons.photo_library),
            label: context.l10n.gallery,
          ),
          if (showAi)
            const NavigationDestination(
              icon: Icon(Icons.auto_awesome_outlined),
              selectedIcon: Icon(Icons.auto_awesome),
              label: 'AI',
            ),
          NavigationDestination(
            icon: Icon(Icons.lightbulb_outline),
            selectedIcon: Icon(Icons.lightbulb),
            label: context.l10n.tabInspiration,
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: context.l10n.tabProfile,
          ),
        ],
      ),
    );
  }
}
