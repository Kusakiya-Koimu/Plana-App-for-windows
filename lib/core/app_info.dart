/// 应用标识与出处。
///
/// 版本号与 `pubspec.yaml` 手工同步 —— 只为读这一行去引 package_info 插件
/// 不划算;漂移由 `test/app_info_test.dart` 盯着,对不上直接红。
library;

import '../l10n/l10n.dart';

/// 显示名。改这里要连 `android/app/src/main/AndroidManifest.xml` 的
/// `android:label` 一起改 —— 那个是桌面图标下的名字,读不到 Dart 常量。
const kAppName = 'Plana app for windows';
const kAppTagline = 'NovelAI 桌面创作端';
const kAppVersion = '1.2.6-windows.70';
const kAppBuild = '90';

/// 桌面正式版沿用 -windows.N 编号。关于页与更新检查使用相同的发布渠道。
bool isPrereleaseVersion(String version) {
  final tag = version.trim().split('+').first;
  return tag.contains('-') &&
      !RegExp(r'^[vV]?\d+\.\d+\.\d+-windows\.\d+$').hasMatch(tag);
}

bool get kIsPrerelease => isPrereleaseVersion(kAppVersion);

/// 法典图鉴的数据来源。
const kCodexSourceUrl = 'https://novelai.quicktagcloud.com/';

/// 增强补全的中文搜词与译名来源。后端 `/api/tags/search` 是它的代理,
/// 中文名与一句话简介也出自它的建库产物(tags_enhanced.csv)。
const kDanbooruSearchUrl =
    'https://github.com/SuzumiyaAkizuki/DanbooruSearchOnline';

/// 离线补全词库(`assets/danbooru.tsv`,随包分发)的来源:标签表、热度、类目与
/// 中文译名取自其 `danbooru_tags_full_zh.csv`(由 tool/import_tag_dict.dart 导入)。
/// 上游同为 GPL-3.0,再分发合规 —— 详见 THIRD_PARTY_NOTICES.md。
const kOfflineTagSourceUrl =
    'https://github.com/zhulinyv/Auto-NovelAI-Refactor';

/// NovelAI 官网。本应用是第三方客户端,出图能力全部来自它。
const kNovelAiUrl = 'https://novelai.net/';

/// 自动打码的检测模型(`assets/models/censor_n.ort`,随包分发)。
/// deepghs 在二次元数据上训练的 YOLOv8,MIT —— 详见 THIRD_PARTY_NOTICES.md。
const kCensorModelUrl = 'https://huggingface.co/deepghs/anime_censor_detection';

/// QQ 交流群号。关于页那一行点了就是复制它 —— 不做跳转:
/// 一键加群短链会先弹一下浏览器再跳回 QQ,唤起 scheme 又得赌机型与 QQ 版本,
/// 两种都不如「复制群号,自己去搜」来得稳。
const kQqGroupId = '1078261982';

/// GitHub 仓库(`owner/repo`),「检查更新」据此查 Releases,关于页据此显示源码入口。
const kGithubRepo = 'LiangXia979/Plana-App-for-windows';

/// 本项目的许可证。GPL-3.0:分发修改版(含打包成 APK 分发)必须同样开源。
const kLicense = 'GPL-3.0';
const kLicenseUrl = 'https://www.gnu.org/licenses/gpl-3.0.html';

/// 版权与免责,用于 `showLicensePage` 的 legalese 区。
String legalese(AppLocalizations l) =>
    'Copyright (C) 2026 Sora_Light\n\n${l.legaleseBody(kAppName)}';
