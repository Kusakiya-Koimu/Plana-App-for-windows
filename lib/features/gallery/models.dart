/// 图库数据模型。当前里程碑仅承载 UI 占位,
/// 后续接 NAI 生成链路时补 bytes / 本地缓存路径与生成参数快照。
library;

import '../../l10n/l10n.dart';
import 'dart:typed_data';
import 'dart:ui' show Color;

import '../../core/theme/app_theme.dart' show FixedSemantic;
import '../generate/models.dart' show GenerateState;
import 'image_operation.dart';
export 'image_operation.dart';

/// 结果图的处理标记 —— 决定缩略图角标与画布顶部标签。
// Keep `upscaled` for older 4× records; new fixed 2× results use their own tag.
enum ResultBadge { none, upscaled, inpaint, censored, upscaled2x, director }

extension ResultBadgeX on ResultBadge {
  /// 角标短文案;none 无角标。
  String? get label => switch (this) {
    ResultBadge.upscaled => '4x',
    ResultBadge.upscaled2x => '2x',
    ResultBadge.inpaint => l10nNow.inpaint,
    ResultBadge.censored => '打码',
    ResultBadge.director => '导演',
    ResultBadge.none => null,
  };

  /// 角标底色 —— 压在缩略图上,用固定语义色(见 [FixedSemantic]),
  /// 不跟种子色走,也与全局主色区隔。
  Color get color => switch (this) {
    ResultBadge.upscaled || ResultBadge.upscaled2x => FixedSemantic.ok,
    ResultBadge.inpaint => FixedSemantic.inpaint,
    ResultBadge.censored => FixedSemantic.censor,
    ResultBadge.director => FixedSemantic.inpaint,
    ResultBadge.none => const Color(0x00000000),
  };
}

/// 回收站按本地自然日保留 30 天。
const kTrashKeepDays = 30;

/// 原文件和图库归属不变；相邻 ID 用于恢复独立副本的实际排列顺序。
class TrashedImage {
  const TrashedImage(
    this.image,
    this.deletedAt, {
    this.position = 0,
    this.beforeId,
    this.afterId,
  });
  final ResultImage image;
  final int deletedAt;
  final int position;
  final String? beforeId, afterId;

  TrashedImage withImage(ResultImage value) => TrashedImage(
    value,
    deletedAt,
    position: position,
    beforeId: beforeId,
    afterId: afterId,
  );
}

/// 一张生成结果。bytes/input 只是**内存缓存**——重启水合或 RAM 减负后
/// 为 null,像素与快照按 id 从 GalleryStore 懒读;hasInput 记录盘上
/// 是否有参数快照(操作门禁用,与 input 是否驻留内存无关)。
class ResultImage {
  const ResultImage({
    required this.id,
    required this.width,
    required this.height,
    required this.seed,
    this.badge = ResultBadge.none,
    this.createdAt = 0,
    this.batchIndex = -1,
    this.bytes,
    this.input,
    this.operation,
    this.inpaintFrom,
    this.inpaintHistoryCleared = false,
    this.favorite = false,
    this.savedFromHistory,
    bool? hasInput,
  }) : hasInput = hasInput ?? input != null;

  final String id;
  final int width;
  final int height;
  final int seed;
  final ResultBadge badge;

  /// 重绘产物的**源图**在图库里的 id;非重绘产物为 null。
  ///
  /// 新版比较优先读本图参数快照里的底图与蒙版；此 id 兼容较早的结果。
  final String? inpaintFrom;
  final bool inpaintHistoryCleared;
  final bool favorite;
  final String? savedFromHistory;

  static bool isHistoryId(String id) => id.startsWith('history_');
  bool get isHistoryEntry => isHistoryId(id);

  /// 旧索引没有 inpaintFrom，仍可根据标记懒读已保存的重绘快照。
  bool get hasInpaintComparison =>
      !inpaintHistoryCleared &&
      (input?.inpaint != null ||
          (badge == ResultBadge.inpaint && hasInput) ||
          inpaintFrom != null);

  /// 生成时刻(ms epoch)。0 = 未知(升级前的老索引由文件 mtime 回填,
  /// 回填也失败才会留 0,展开页归入「更早」段)。
  final int createdAt;

  /// 这张在批次里的位置。-1 = 不是批次产物(单张生成 / 老记录)。
  ///
  /// **和 seed、以及参数快照里的 batchCount 三个凑齐才能复现这一张。**
  /// 一批 N 张共用同一个 seed,ComfyUI 按批次布局从同一个生成器切噪声,
  /// 光有 seed 永远只能复现第 0 张;服务端靠 `LatentFromBatch` 按 index 还原。
  /// ⚠ 出图那一刻没存下来的话,那张图**以后永远复现不出来**,事后补不了 ——
  /// 所以哪怕 app 目前还没有「按 index 复现」的入口(服务端也还没把
  /// batch_index 接到 HTTP 层),这个字段也必须从第一天就开始存。
  final int batchIndex;

  /// PNG 字节(内存缓存);null 时按需从盘读,读不到才是真无像素。
  final Uint8List? bytes;

  /// 生成时的输入快照(prompt/角色/参考/参数);供「重新生成」按本图参数复现。
  final GenerateState? input;
  final ImageOperation? operation;

  /// 本图有参数快照可用(内存或盘上)。
  final bool hasInput;

  double get aspect => width / height;

  /// 卸掉内存缓存的副本(字节/快照盘上都有,再用时懒读)。
  ResultImage stripped() => (bytes == null && input == null)
      ? this
      : ResultImage(
          id: id,
          width: width,
          height: height,
          seed: seed,
          badge: badge,
          createdAt: createdAt,
          batchIndex: batchIndex,
          inpaintFrom: inpaintFrom,
          inpaintHistoryCleared: inpaintHistoryCleared,
          favorite: favorite,
          savedFromHistory: savedFromHistory,
          hasInput: hasInput,
          operation: operation,
        );

  /// 回填生成时刻的副本(索引迁移用,其余字段原样)。
  ResultImage withCreatedAt(int t) => ResultImage(
    id: id,
    width: width,
    height: height,
    seed: seed,
    badge: badge,
    createdAt: t,
    operation: operation,
    batchIndex: batchIndex,
    inpaintFrom: inpaintFrom,
    inpaintHistoryCleared: inpaintHistoryCleared,
    favorite: favorite,
    savedFromHistory: savedFromHistory,
    bytes: bytes,
    input: input,
    hasInput: hasInput,
  );

  ResultImage withoutInpaintHistory() => ResultImage(
    id: id,
    width: width,
    height: height,
    seed: seed,
    badge: badge,
    createdAt: createdAt,
    batchIndex: batchIndex,
    bytes: bytes,
    input: input?.copyWith(inpaint: null),
    operation: operation,
    hasInput: hasInput,
    inpaintHistoryCleared: true,
    favorite: favorite,
    savedFromHistory: savedFromHistory,
  );

  ResultImage withFavorite(bool value) => ResultImage(
    id: id,
    width: width,
    height: height,
    seed: seed,
    badge: badge,
    createdAt: createdAt,
    batchIndex: batchIndex,
    bytes: bytes,
    input: input,
    hasInput: hasInput,
    inpaintFrom: inpaintFrom,
    inpaintHistoryCleared: inpaintHistoryCleared,
    favorite: value,
    savedFromHistory: savedFromHistory,
    operation: operation,
  );
}
