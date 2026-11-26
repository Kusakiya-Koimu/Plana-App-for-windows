import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'cache_sweep.dart';
import 'desktop_output_location.dart';

/// 存储管理的目录扫描:各功能位置的占用与条目数。
/// 纯文件系统视角,不碰业务 provider——扫描不加载任何库。
class StorageCategory {
  const StorageCategory({required this.key, required this.bytes, this.count});

  final String key;
  final int bytes;

  /// 条目数(图库张数/blob 个数/编码条数…);不适用为 null。
  final int? count;
}

class StorageReport {
  const StorageReport({
    required this.totalBytes,
    required this.categories,
    required this.otherBytes,
  });

  /// All scanned files, including the separate works folder.
  final int totalBytes;
  int get appBytes => totalBytes - (this['outputs']?.bytes ?? 0);
  final List<StorageCategory> categories;

  /// 未归类部分(debug 资产解压/系统杂项/零散配置)。
  final int otherBytes;

  StorageCategory? operator [](String key) {
    for (final c in categories) {
      if (c.key == key) return c;
    }
    return null;
  }
}

String _pathKey(String path) {
  final normalized = p.normalize(p.absolute(path));
  return Platform.isWindows ? normalized.toLowerCase() : normalized;
}

bool _within(String root, String path) =>
    root == path || p.isWithin(root, path);

/// One snapshot keeps overlapping roots and categories from counting a file
/// twice. Per-directory traversal retains readable siblings if one child fails.
class _StorageSnapshot {
  final files = <String, int>{};
  final _visited = <String>{};
  final _entries = <String>{};
  final _categorized = <String>{};

  Future<void> read(FileSystemEntity root) async {
    final key = _pathKey(root.path);
    if (!_visited.add(key)) return;
    try {
      // list(followLinks: false) alone does not protect a root that is a link.
      final type = await FileSystemEntity.type(root.path, followLinks: false);
      if (type == FileSystemEntityType.file) {
        files[key] = await File(root.path).length();
        _entries.add(key);
      } else if (type == FileSystemEntityType.directory) {
        _entries.add(key);
        await for (final child in Directory(
          root.path,
        ).list(followLinks: false)) {
          await read(child);
        }
      }
    } on FileSystemException {
      // Missing, locked or removed during the scan: keep the rest of the scan.
    }
  }

  int count(Directory directory, {String? suffix}) {
    final root = _pathKey(directory.path);
    return _entries.where((entry) {
      if (entry == root) return false;
      if (p.dirname(entry) != root) {
        return false;
      }
      return suffix == null ||
          (files.containsKey(entry) && entry.endsWith(suffix));
    }).length;
  }

  int countFiles(Iterable<Directory> directories, {required String suffix}) {
    final roots = directories.map((directory) => _pathKey(directory.path));
    return files.keys
        .where(
          (file) =>
              file.endsWith(suffix) && roots.any((root) => _within(root, file)),
        )
        .length;
  }

  StorageCategory category(
    String key,
    Iterable<FileSystemEntity> roots, {
    int? count,
  }) {
    final paths = roots.map((root) => _pathKey(root.path)).toList();
    var bytes = 0;
    for (final file in files.entries) {
      if (!_categorized.contains(file.key) &&
          paths.any((root) => _within(root, file.key))) {
        _categorized.add(file.key);
        bytes += file.value;
      }
    }
    return StorageCategory(key: key, bytes: bytes, count: count);
  }
}

StorageReport? lastStorageReport;

/// 全量扫描。key 清单:gallery / blobs / vibeLib / vibeEnc / charLib /
/// imgCache / codexCache / tagPrev / models / temp / outputs (Windows)。
///
/// 分类要跟着新目录一起加 —— 漏一个,那块占用就只能沉进 [StorageReport.otherBytes]
/// 里,用户看着「其他」莫名涨几十 MB 又找不到清理入口(法典缓存单部最大 ~11 MB,
/// 就这么隐身过一阵)。
Future<StorageReport> scanStorage({
  bool? windows,
  String? executablePath,
  Iterable<Directory>? desktopOutputRoots,
  Directory? historyDirectory,
}) async {
  final isWindows = windows ?? Platform.isWindows;
  final sup = await getApplicationSupportDirectory();
  final tmp = await getTemporaryDirectory();
  final tempRoots = await temporaryStorageRoots(tmp, windows: isWindows);
  Directory? docs;
  try {
    docs = await getApplicationDocumentsDirectory();
  } catch (_) {}

  Directory sub(String name) => Directory(p.join(sup.path, name));

  final outputs = <Directory>[];
  final documentRoots = <Directory>[];
  if (isWindows) {
    // Only the works leaf is ours: never scan the executable's installation
    // directory. Legacy leaves remain counted until migration succeeds.
    for (final directory
        in desktopOutputRoots ??
            [
              desktopWorksDirectory(executablePath: executablePath),
              legacyExecutableWorksDirectory(executablePath: executablePath),
              ...await readDesktopWorksRoots(sup),
              sub('outputs'),
              if (docs != null) legacyDesktopWorksDirectory(docs),
            ]) {
      if (!isPlainOutputDirectory(directory)) continue;
      outputs.add(directory);
      documentRoots.add(directory);
    }
  } else if (docs != null) {
    // Mobile path_provider documents and temporary roots are app-private.
    documentRoots.add(docs);
  }

  final history = historyDirectory ?? sub('gallery/history');
  final report = await Isolate.run(
    () =>
        _scanRoots(sup, tempRoots, documentRoots, outputs, history, isWindows),
  );
  lastStorageReport = report;
  return report;
}

Future<StorageReport> _scanRoots(
  Directory sup,
  List<FileSystemEntity> tempRoots,
  List<Directory> documentRoots,
  List<Directory> outputs,
  Directory history,
  bool isWindows,
) async {
  Directory sub(String name) => Directory(p.join(sup.path, name));
  final snapshot = _StorageSnapshot();
  for (final root in <FileSystemEntity>[
    sup,
    history,
    ...tempRoots,
    ...documentRoots,
  ]) {
    await snapshot.read(root);
  }

  // 超分模型:支持目录顶层的 .bin/.param。
  // 本地超分已于 2026-08-24 整条下线,这些文件现在是**纯遗留垃圾** —— 但仍然
  // 单独成组、由用户点一下才删:悄悄删掉用户机器上的文件不是我们该做的事。
  final supportKey = _pathKey(sup.path);
  final models = snapshot.files.keys
      .where(
        (file) =>
            p.dirname(file) == supportKey &&
            (file.endsWith('.bin') || file.endsWith('.param')),
      )
      .map(File.new)
      .toList();

  StorageCategory supportCategory(
    String key,
    String directory, {
    String? countDirectory,
    String? suffix,
  }) => snapshot.category(key, [
    sub(directory),
  ], count: snapshot.count(sub(countDirectory ?? directory), suffix: suffix));

  final categories = <StorageCategory>[
    snapshot.category(
      'history',
      [history],
      count:
          snapshot.count(history, suffix: '.png') +
          snapshot.count(history, suffix: '.webp'),
    ),
    supportCategory(
      'gallery',
      'gallery',
      countDirectory: 'gallery/images',
      suffix: '.png',
    ),
    supportCategory('blobs', 'blobs'),
    supportCategory(
      'vibeLib',
      'vibe_library',
      countDirectory: 'vibe_library/files',
    ),
    supportCategory('vibeEnc', 'vibe_encodings', suffix: '.enc'),
    supportCategory(
      'charLib',
      'charref_library',
      countDirectory: 'charref_library/files',
    ),
    supportCategory('imgCache', 'img_cache'),
    supportCategory('codexCache', 'codex_cache', suffix: '.json'),
    supportCategory('tagPrev', 'tag_previews', suffix: '.jpg'),
    snapshot.category('models', models, count: models.length),
    if (isWindows)
      snapshot.category(
        'outputs',
        outputs,
        count: snapshot.countFiles(outputs, suffix: '.png'),
      ),
    snapshot.category(
      'temp',
      tempRoots,
      count: tempRoots.fold<int>(
        0,
        (sum, root) => sum + (root is Directory ? snapshot.count(root) : 1),
      ),
    ),
  ];

  final total = snapshot.files.values.fold<int>(0, (sum, bytes) => sum + bytes);
  var categorized = 0;
  for (final c in categories) {
    categorized += c.bytes;
  }
  return StorageReport(
    totalBytes: total,
    categories: categories,
    otherBytes: (total - categorized).clamp(0, total),
  );
}

/// 删除遗留的角色库缓存 `role_tag_mapping.json`(~6.5MB)。
///
/// 2026-08-25 角色·作品补全全量改走上游、角色识别下线之后,这个文件再也没人
/// 读了,但已经装过旧版的机器上它还躺在支持目录里 —— 而且不在任何一个可清理
/// 分组里,用户自己按不掉。所以随开机维护静默删掉,和选图器缓存清扫同一档:
/// 纯网络缓存、删了不少任何功能,不需要惊动用户(与 [clearUpscaleModels] 那种
/// 「让用户自己按一下」的不同 —— 那些是用户当初主动下载的模型)。
Future<void> clearRetiredRoleLexicon() async {
  try {
    final sup = await getApplicationSupportDirectory();
    final f = File('${sup.path}/role_tag_mapping.json');
    if (await f.exists()) await f.delete();
  } catch (_) {}
}

/// 删除遗留的超分模型文件。本地超分下线后它们已经没有任何用处,删了不会
/// 少任何功能;仍然单独成组是为了让用户自己按一下,而不是替他做主。
///
/// 扫的是支持目录**顶层**的 `.bin`/`.param`,与 [scanStorage] 的 `models`
/// 口径一致。blob 仓在 `blobs/` 子目录里,扫不到,不会被误删。
Future<void> clearUpscaleModels() async {
  try {
    final sup = await getApplicationSupportDirectory();
    await for (final e in sup.list(followLinks: false)) {
      if (e is File && (e.path.endsWith('.bin') || e.path.endsWith('.param'))) {
        try {
          await e.delete();
        } catch (_) {}
      }
    }
  } catch (_) {}
}

/// 人读字节格式(1.2 GB / 34.5 MB / 890 KB / 12 B)。
String fmtBytes(int bytes) {
  if (bytes >= 1 << 30) {
    return '${(bytes / (1 << 30)).toStringAsFixed(2)} GB';
  }
  if (bytes >= 1 << 20) {
    return '${(bytes / (1 << 20)).toStringAsFixed(1)} MB';
  }
  if (bytes >= 1 << 10) {
    return '${(bytes / (1 << 10)).toStringAsFixed(0)} KB';
  }
  return '$bytes B';
}
