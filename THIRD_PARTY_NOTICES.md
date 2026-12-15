# 第三方组件与许可

Plana 使用了下列第三方组件。相关许可要求在分发时保留版权声明与免责条款,
本文件即为该声明的载体。

> 1.0.6 起本地超分(ncnn-vulkan / Real-ESRGAN / stb / Upscayl 模型)整条下线,
> 相关组件与权重下载链路一并移除,故本文件不再列出它们。

> 分发本应用(APK / 应用商店 / 侧载包)时,请连同本文件一并提供,或在应用内「关于」页
> 提供等效的开源许可入口。

---

## Dart / Flutter 依赖

全部经 pub.dev 分发,许可均为宽松型(无 GPL 系):

| 许可 | 包 |
|---|---|
| BSD | `animations` · `crypto` · `flutter_secure_storage` · `gal` · `http` · `lpinyin` · `path_provider` · `share_plus` · `url_launcher` |
| MIT | `archive` · `file_picker` · `flutter_onnxruntime` · `flutter_riverpod` · `image` · `msgpack_dart` · `unorm_dart` |
| Apache-2.0 | `cryptography` · `material_color_utilities` · `photo_manager` · `photo_manager_image_provider` |

Flutter SDK 及其自带组件遵循 BSD 3-Clause(Copyright 2014 The Flutter Authors)。
完整的依赖许可清单可由 `flutter build` 生成的 `LICENSE` 汇总文件获得,
应用内亦可通过 `showLicensePage()` 展示。

仅构建期使用、不进包的依赖(`flutter_lints`、`flutter_launcher_icons`)不在此列 ——
本文件是随包分发的声明载体,只覆盖真正打进 APK 的东西。

---

## 随包分发的数据文件

`assets/` 下有三份**非本项目创作**的数据,随 APK 一同分发:

| 文件 | 出处 | 许可 |
|---|---|---|
| `danbooru.tsv`（源码）及由其生成的 `danbooru.tagidx`（运行时离线索引） | 标签表、热度、类目与中文译名取自 [zhulinyv/Auto-NovelAI-Refactor](https://github.com/zhulinyv/Auto-NovelAI-Refactor) 的 `assets/danbooru_tags_full_zh.csv`,上游已不收录的少量旧 tag 沿用其早先的 `danbooru_e621_merged_with_zh.csv`;标签体系与别名归 [Danbooru](https://danbooru.donmai.us/) | 上游项目为 **GPL-3.0**,与本项目同许可,再分发合规 |
| `t5_tokenizer.json` | NovelAI 的 T5 分词器词表,字节级原样拷贝 | 版权归 Anlatan;本项目仅为 token 计数而调用,不作他用 |
| `models/censor_n.ort` | 自动打码的检测模型,[deepghs/anime_censor_detection](https://huggingface.co/deepghs/anime_censor_detection) 的 `censor_detect_v1.0_n`。本项目只做了格式转换与量化(静态导出 → 动态 int8 → ORT 格式),**权重未经再训练** | **MIT**(权重仓库)。另见下方关于 YOLOv8 的说明 |

法典图鉴(quicktagcloud)的数据**不随包分发**,运行时只读拉取,故不在此列。

### 关于检测模型的 YOLOv8 血统

该模型是用 [Ultralytics](https://github.com/ultralytics/ultralytics) 的 YOLOv8
训练的,而 Ultralytics 的代码是 **AGPL-3.0**;权重仓库自身标注 MIT。Ultralytics
主张"用其代码训练/导出的模型受 AGPL-3.0 约束",这一主张在业界有争议,本项目
不做法律判断。

就本项目而言这不构成问题:**本应用整体已是 GPL-3.0 且开源**,而 GPL-3.0 明确
允许与 AGPL-3.0 作品结合(GPLv3 §13)。AGPL 特有的"网络交互需提供源码"条款
针对的是通过网络向用户提供服务的场景,本应用的检测**完全在设备本地运行**,
不经任何服务端。

Ultralytics 的代码本身**不随包分发**,仅在离线转换模型时用过一次
(见 `tools/README.md`)。

---

## 随包分发的原生库

| 库 | 出处 | 许可 |
|---|---|---|
| ONNX Runtime(`libonnxruntime.so` / `libonnxruntime4j_jni.so`) | [microsoft/onnxruntime](https://github.com/microsoft/onnxruntime) v1.23.0。**本项目自行编译**的精简构建:只含本应用模型所需的 17 个算子,`.so` 从官方全量包的 19.2MB 降到 2.86MB。构建脚本与完整流程见 `tools/`,产物 AAR 在 `android/ort-local-repo/` | **MIT**(Copyright (c) Microsoft Corporation) |

自编只改变了**包含哪些算子**,未修改任何源码。

Dart 侧的绑定 `flutter_onnxruntime` 为 **MIT**(Copyright (c) 2025 MASIC AI),
已计入上文 Dart 依赖清单。


## Windows 分支与本次来源

原版应用来自 [mc5024/Plana-App](https://github.com/mc5024/Plana-App)，Windows 重构来自 [LiangXia979/Plana-App-for-windows](https://github.com/LiangXia979/Plana-App-for-windows)，后续桌面改进选择性参考 [shenghuo2/Plana-App-Desktop](https://github.com/shenghuo2/Plana-App-Desktop)。windows.58 分批适配原版 v1.2.2（固定提交 `46deaa02fab835df8ef88d5248015a79b0bf9b30`）；各作者及上游历史中的 AI 辅助署名见 README 的贡献者记录。

Windows 包使用 ONNX Runtime 1.22.0 x64，与上方 Android 自编库分别分发；相应许可和第三方说明见包内 `licenses/ONNXRuntime-LICENSE.txt`、`licenses/ONNXRuntime-ThirdPartyNotices.txt`。Microsoft Visual C++、Inno Setup 和 7-Zip 声明见 `licenses/WINDOWS-RUNTIME-NOTICES.txt` 及同目录许可。Flutter／Dart 依赖完整许可随 `data/flutter_assets/NOTICES.Z` 提供；对应源码随 `source-code.zip` 提供。

## Microsoft Edge WebView2

The Windows user manual uses the Microsoft WebView2 SDK 1.0.2903.40. The SDK license and third-party notices are included in windows/runner/third_party/webview2/.

## Aaalice NAI Launcher

本地 OC 管理使用 Aaalice 的角色负面词解析器、立绘动作及构图词。Copyright (c) 2026 NAI Launcher Contributors，MIT License。完整许可随源码的 `lib/features/inspiration/external/AAALICE-LICENSE.txt` 提供。

## 灵感工坊

星座牌的 13 张插画由项目维护者提供，打包在 `assets/workshop/covers/`。牌面字体 Ma Shan Zheng 的 SIL Open Font License 随 `assets/workshop/OFL.txt` 提供。

灵感工坊的素材引擎、抽牌流程及部分界面移植自 Aaalice NAI Launcher。其 MIT 许可如下。

MIT License

Copyright (c) 2026 NAI Launcher Contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

## 内置素材库的数据来源

`windows/workshop/materials.zip` 包含整理后的素材条目、抽取规则、审核状态和卡片联想索引。以下按素材库的来源记录列出参考数据，未随包分发原始词典、维基数据库或图片。

- 「画面构思」「穿搭组合」以及限制题材的新增条目参考了[在线法典](https://novelai.quicktagcloud.com/)收录的所长 NAI v4.5 / v5 常规与限制题材法典、解构原典、渡鸦的构图鉴、更衣人偶、千藤の衣柜、构图风格（场景串）、V5 和 V4.5 社区图包、站长的小仓库、梦神法典及其[外部来源](https://prompt-vault-gallery.pages.dev/)。条目保留改写的中文构思、英文标签或动作关系。可用每条素材的 `sourceIds` 对照包内 `idea-library.json` 的 `sources` 查看原作者或整理者、版本与来源地址。部分条目在备注中标有原条目或图序。
- 「服装参考」中的 123 条中文穿搭描述从库内已有参考条目改写，去除了角色及作品名称。备注保留原素材编号，便于回查来源。
- 上述来源的独立数据许可未在整理记录中确认，供维护者在分发前核对。素材包不包含原始法典文件、社区图包图片或画师词典。
- 标准标签和别名参考 [hlibr 的 Danbooru 标签快照](https://huggingface.co/datasets/hlibr/danbooru-tag-metadata-snapshot)（2026-04-08），词对联想索引使用 [newtextdoc1111 的标签共现数据](https://huggingface.co/datasets/newtextdoc1111/danbooru-tag-csv/tree/2dadc5bfcbcc7f255e68e9003ed543fb1b97904f)。两者的来源记录均标注 MIT。
- 中文对照参考 [ffdkj](https://github.com/ffdkj/ffdkj-Danbooru_Tag-Chinese-English-Translation-Table)、[BooruDatasetTagManager](https://github.com/starik222/BooruDatasetTagManager) 与 [Physton](https://github.com/Physton/sd-webui-prompt-all-in-one)，英文释义参考 [Princeton WordNet](https://wordnet.princeton.edu/)。随原资料保留的许可文本见下。
- 分类与译名也参考了 Jannchie 的[标签树](https://github.com/Jannchie/danbooru-tags-tree)与[标签索引](https://github.com/Jannchie/danbooru-tag-index)，以及 [GALIAIS](https://github.com/GALIAIS/Danbooru-Tag-Database) 的中文词表。资料记录未确认这三项的独立数据许可。译名包含机器翻译和后续校订。

### ffdkj

MIT License

Copyright (c) 2026 ffdkj <2624696826@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

### BooruDatasetTagManager

MIT License

Copyright (c) 2024 starik222

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

### Physton

MIT License

Copyright (c) 2023 Physton

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

### Princeton WordNet

WordNet Release 3.0

This software and database is being provided to you, the LICENSEE, by
Princeton University under the following license.  By obtaining, using
and/or copying this software and database, you agree that you have
read, understood, and will comply with these terms and conditions.:

Permission to use, copy, modify and distribute this software and
database and its documentation for any purpose and without fee or
royalty is hereby granted, provided that you agree to comply with
the following copyright notice and statements, including the disclaimer,
and that the same appear on ALL copies of the software, database and
documentation, including modifications that you make for internal
use or for distribution.

WordNet 3.0 Copyright 2006 by Princeton University.  All rights reserved.

THIS SOFTWARE AND DATABASE IS PROVIDED "AS IS" AND PRINCETON
UNIVERSITY MAKES NO REPRESENTATIONS OR WARRANTIES, EXPRESS OR
IMPLIED.  BY WAY OF EXAMPLE, BUT NOT LIMITATION, PRINCETON
UNIVERSITY MAKES NO REPRESENTATIONS OR WARRANTIES OF MERCHANT-
ABILITY OR FITNESS FOR ANY PARTICULAR PURPOSE OR THAT THE USE
OF THE LICENSED SOFTWARE, DATABASE OR DOCUMENTATION WILL NOT
INFRINGE ANY THIRD PARTY PATENTS, COPYRIGHTS, TRADEMARKS OR
OTHER RIGHTS.

The name of Princeton University or Princeton may not be used in
advertising or publicity pertaining to distribution of the software
and/or database.  Title to copyright in this software, database and
any associated documentation shall at all times remain with
Princeton University and LICENSEE agrees to preserve same.
