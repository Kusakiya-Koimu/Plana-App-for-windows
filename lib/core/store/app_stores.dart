import 'dart:io';

import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/assistant/session_store.dart';
import '../../features/editor/data/trans_cache_store.dart';
import '../../features/gallery/gallery_store.dart';
import '../../features/gallery/albums/album_store.dart';
import '../../features/generate/workspace_store.dart';
import '../../features/generate/canvas_history.dart';
import '../../features/lora/lora_stacks.dart';
import '../../features/stats/key_ledger.dart';
import '../net/remote_image.dart';
import 'blob_store.dart';
import 'atomic_file.dart';
import 'desktop_output_store.dart';
import 'desktop_output_location.dart';
import 'cache_sweep.dart';
import 'prefs_store.dart';
import 'storage_stats.dart';

/// 应用级持久化门面:main() 启动时 [open](读工作台存档 + 图库索引),
/// 经 [appStoresProvider] 注入;各 Notifier 从这里水合初始状态、
/// 往这里排队落盘。任何一环载入失败都按「首启空档」降级,不 brick 启动。
class AppStores {
  AppStores._(
    this.blobs,
    this.workspace,
    this.gallery,
    this.ledger,
    this.assistant,
    this.prefs,
    this.transCache,
    this.albums,
    this.desktopOutput,
    this.saveError,
    this.history,
    this.loraStacks,
  );

  final CanvasHistoryStore history;
  final LoraStackStore loraStacks;
  final BlobStore blobs;
  final WorkspaceStore workspace;
  final GalleryStore gallery;
  final AlbumStore albums;
  final DesktopOutputStore desktopOutput;
  final KeyLedgerStore ledger;

  /// AI 助手的对话存档,见 [AssistantStore]。
  final AssistantStore assistant;

  /// 非机密设置(主题/生成参数/编辑器…),见 [PrefsStore]。
  final PrefsStore prefs;

  /// 仅本机的译名缓存,不进入公共库或备份上传。
  final TransCacheStore transCache;

  /// A failed debounced write remains in memory and can be retried from the UI.
  final ValueNotifier<String?> saveError;

  void reportSaveError(String message) {
    saveError.value = null;
    saveError.value = message;
  }

  /// 测试用空档:临时目录、不读盘;写入尽力而为。
  factory AppStores.ephemeral() {
    final root = Directory.systemTemp.createTempSync('plana_stores');
    RemoteImageStore.bind(root);
    final blobs = BlobStore(root);
    final saveError = ValueNotifier<String?>(null);
    final workspace = WorkspaceStore(
      blobs,
      root,
      onSaveError: (_) => saveError.value = '工作台保存失败，修改仍在内存，请检查磁盘后重试',
    );
    return AppStores._(
      blobs,
      workspace,
      GalleryStore(blobs, root),
      KeyLedgerStore(root),
      AssistantStore(
        blobs,
        root,
        onSaveError: (_) => saveError.value = '助手会话保存失败，修改仍在内存，请检查磁盘后重试',
      ),
      PrefsStore.emptyForTest(
        root,
        onSaveError: (_) => saveError.value = '设置保存失败，修改仍在内存，请检查磁盘后重试',
      ),
      TransCacheStore(
        root,
        onSaveError: (_) => saveError.value = '译名缓存保存失败，修改仍在内存，请检查磁盘后重试',
      ),
      AlbumStore(root),
      DesktopOutputStore(Directory('${root.path}/outputs')),
      saveError,
      CanvasHistoryStore(
        workspace,
        root,
        onReferencesChanged: blobs.referencesChanged,
        onSaveError: (_) => saveError.value = '画布历史保存或读取失败，未保存内容仍在内存，请检查磁盘后重试',
      ),
      LoraStackStore(
        root,
        onSaveError: (_) =>
            saveError.value = 'LoRA 组合保存或读取失败，未保存内容仍在内存，请检查磁盘后重试',
      ),
    );
  }

  /// [rootOverride]:测试指定根目录(生产走平台 support 目录)。
  static Future<AppStores> open({
    Directory? rootOverride,
    String? executablePath,
  }) async {
    Directory root;
    if (rootOverride != null) {
      root = rootOverride;
    } else {
      try {
        root = await getApplicationSupportDirectory();
      } catch (_) {
        root = Directory.systemTemp; // 拿不到目录的极端兜底:本次会话内存态可用
      }
    }
    // 先恢复，避免把 rename 失败留下的有效图片/设置误判为空档。
    try {
      await recoverPendingWrites(root);
    } on FileSystemException {
      /* 保留恢复文件 */
    }
    // 远端图缓存目录:ImageProvider 拿不到 ref,只能挂静态量,这里是唯一
    // 知道 root 的地方(见 RemoteImageStore)。
    RemoteImageStore.bind(root);
    final blobs = BlobStore(root);
    final saveError = ValueNotifier<String?>(null);
    final workspace = WorkspaceStore(
      blobs,
      root,
      onSaveError: (_) => saveError.value = '工作台保存失败，修改仍在内存，请检查磁盘后重试',
    );
    final gallery = GalleryStore(blobs, root);
    final albums = AlbumStore(root);
    final ledger = KeyLedgerStore(root);
    final assistant = AssistantStore(
      blobs,
      root,
      onSaveError: (_) => saveError.value = '助手会话保存失败，修改仍在内存，请检查磁盘后重试',
    );
    try {
      await blobs.ensureReady();
    } catch (_) {}
    // 设置先于其余项:主题要在首帧前拿到,且它一次读全,后面各模块都走内存
    final prefs = await PrefsStore.open(
      root,
      onSaveError: (_) => saveError.value = '设置保存失败，修改仍在内存，请检查磁盘后重试',
    );
    final transCache = TransCacheStore(
      root,
      onSaveError: (_) => saveError.value = '译名缓存保存失败，修改仍在内存，请检查磁盘后重试',
    );
    await Future.wait([
      workspace.load(),
      gallery.load(),
      ledger.load(),
      assistant.load(),
      transCache.load(),
    ]);
    await albums.load(
      liveImages: {
        for (final r in gallery.initialResults) r.id,
        for (final t in gallery.initialTrash) t.image.id,
      },
    );
    Directory outputRoot = Directory('${root.path}/outputs');
    final legacyOutputRoots = <Directory>[];
    final outputLocationIssues = <String>[];
    if (rootOverride == null && Platform.isWindows) {
      final customPath = prefs.get('desktop_output_directory');
      if (customPath != null && Directory(customPath).isAbsolute) {
        // A user-selected archive receives future exports in place.
        // Keep it out of installation migrations in both directions.
        outputRoot = Directory(customPath);
      } else {
        legacyOutputRoots.add(outputRoot);
        legacyOutputRoots.add(
          legacyExecutableWorksDirectory(executablePath: executablePath),
        );
        outputRoot = desktopWorksDirectory(executablePath: executablePath);
        final locations = await registerDesktopWorksRoot(root, outputRoot);
        legacyOutputRoots.addAll(locations.previous);
        outputLocationIssues.addAll(locations.issues);
        try {
          final documents = await getApplicationDocumentsDirectory();
          legacyOutputRoots.add(legacyDesktopWorksDirectory(documents));
        } catch (_) {
          // The gallery is still in AppData; an unavailable old folder is not an
          // empty gallery and must not redirect new works back to C:.
        }
      }
    }
    return AppStores._(
      blobs,
      workspace,
      gallery,
      ledger,
      assistant,
      prefs,
      transCache,
      albums,
      DesktopOutputStore(
        outputRoot,
        legacyRoots: legacyOutputRoots,
        publicOriginal: gallery.publicOriginal,
        locationIssues: outputLocationIssues,
      ),
      saveError,
      CanvasHistoryStore(
        workspace,
        root,
        onReferencesChanged: blobs.referencesChanged,
        onSaveError: (_) => saveError.value = '画布历史保存或读取失败，未保存内容仍在内存，请检查磁盘后重试',
      ),
      LoraStackStore(
        root,
        onSaveError: (_) =>
            saveError.value = 'LoRA 组合保存或读取失败，未保存内容仍在内存，请检查磁盘后重试',
      ),
    );
  }

  /// 退后台/失焦即刻把防抖窗口里的挂起状态落盘(进程被杀不丢)。
  void flushNow() {
    workspace.flush();
    gallery.flushIndex();
    ledger.flush();
    assistant.flush();
    transCache.flush();
    history.flush();
    loraStacks.flush();
    prefs.flush();
  }

  /// 普通退出和更新退出都等待真正落盘，不能只触发队列后立即结束进程。
  Future<void> flushForExit() async {
    await gallery.pendingChanges;
    flushNow();
    await Future.wait([
      workspace.idle,
      gallery.flushIndex(),
      gallery.idle,
      ledger.idle,
      assistant.idle,
      transCache.idle,
      albums.idle,
      desktopOutput.idle,
      prefs.idle,
      history.idle,
      loraStacks.idle,
    ]);
  }

  /// 启动后台维护(避开首帧,延迟几秒):清选图器缓存垃圾 + 远端图缓存裁剪
  /// + blob GC。
  void postBootMaintenance() {
    final bootTime = DateTime.now();
    final bootCanvases = workspace.initialCanvases;
    Future<void>(() async {
      await Future<void>.delayed(const Duration(seconds: 6));
      // Disk work runs after the first frame, one pair at a time through the
      // output queue so new saves and deletions can interleave safely.
      await desktopOutput.migrateLegacy();
      await sweepPickerCache();
      await RemoteImageStore.trim();
      await clearRetiredRoleLexicon();
      try {
        // Keep all boot-time canvases, including ones deleted this session:
        // deletion can still be undone. Newly written/loaded histories are kept.
        if (bootCanvases != null) {
          await history.removeOrphans({
            for (final c in bootCanvases.canvases) c.id,
          }, bootTime);
        }
        final live = <String>{
          ...await history.liveRefs(),
          ...await workspace.liveRefs(),
          ...await gallery.liveRefs(),
          // 漏了这行 = AI 助手里用户带的图在启动第 6 秒被 GC 掉
          ...await assistant.liveRefs(),
        };
        await blobs.gc(live);
      } catch (_) {}
    });
  }
}

final appStoresProvider = Provider<AppStores>(
  (_) => throw StateError('AppStores 未注入:main() 需 overrideWithValue'),
);

/// 非机密设置的读写出口。**新设置项一律用这个,不要再往 secure storage 塞**
/// —— 那里的 `resetOnError` 默认会在 Keystore 故障时把所有条目一起清空。
/// 见 [PrefsStore]。
final prefsStoreProvider = Provider<PrefsStore>(
  (ref) => ref.read(appStoresProvider).prefs,
);
