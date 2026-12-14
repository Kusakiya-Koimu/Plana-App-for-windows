<div align="center">

<img src="assets/app_icon.png" width="96" alt="Plana App for Windows">

# Plana App for Windows

**面向 Windows 的 AI 绘图工作台**

提示词、画布、图库与 AI 助手，在一个桌面窗口中完成。

[![License](https://img.shields.io/badge/license-GPL--3.0-blue.svg)](LICENSE)
[![Windows](https://img.shields.io/badge/Windows-x64-3572A5)](#界面预览)
[![Status](https://img.shields.io/badge/状态-Windows%20x64-6A5ACD)](#项目状态)
[![Flutter](https://img.shields.io/badge/built%20with-Flutter-02569B?logo=flutter&logoColor=white)](https://flutter.dev)

[本次更新](CHANGELOG.md) · [界面预览](#界面预览) · [桌面版亮点](#桌面版亮点) · [贡献者](#贡献者) · [问题反馈](https://github.com/LiangXia979/Plana-App-for-windows/issues) · [上游项目](https://github.com/mc5024/Plana-App)

</div>

## 从源码体验灵感工坊

Windows 版顶部的「灵感工坊」可手动搭配素材，也可让已配置的助手模型筛选星座牌。首次打开选择「使用内置素材库」即可抽取，也可以导入已有的 Idea 库。内置 47 个分类、40 套规则，共 71,231 条已审核素材，其中 5,154 条为常用精选。无需角色库即可抽取。试试「创意 · 画面构思」，每张卡会把一条完整构思与一种画面表现配在一起。[抽取、素材范围和已有库说明](windows/workshop/README.md)。

此功能需要 Python 3.10+ 和 Node.js 18+，请将 `pythonw.exe` 和 `node.exe` 加入 PATH。详见[首次使用、抽取与导入说明](windows/workshop/README.md)。

创作页可切换历史与图库。开启「自动保存到图库」会按生成时选择的图库保存原图，关闭后可在历史中挑选要保存的作品。

## 项目状态

本项目基于 [Plana App](https://github.com/mc5024/Plana-App) 开发 Windows 桌面适配，并选择性同步 [shenghuo2/Plana-App-Desktop](https://github.com/shenghuo2/Plana-App-Desktop) 的桌面功能与修复。
当前版本为 **1.2.6-windows.69（构建 89）**。[下载中文安装包](https://github.com/LiangXia979/Plana-App-for-windows/releases/download/v1.2.6-windows.69/Plana-Windows-1.2.6-windows.69-x64-build89-setup.exe) · [便携版与校验清单](https://github.com/LiangXia979/Plana-App-for-windows/releases/tag/v1.2.6-windows.69) · [更新说明](CHANGELOG.md)

- `main` 与 `Plana-app-for-windows`：Windows 桌面源码；已发布版本对应的源码以 Release 标签为准。
- [`plana-app-gallery-optimization`](https://github.com/LiangXia979/Plana-App-for-windows/tree/plana-app-gallery-optimization)：图库优化分支。
- Android 原版介绍与下载请前往[上游仓库](https://github.com/mc5024/Plana-App)。

## 本次更新 · windows.69

图库支持分组与拖动排序。公共库和外部库可批量打标签或收藏。可在「我的」设置回收站保留时长、紧凑比例预设和导出模板。助手支持切换工作区并查看订阅额度。本批还修复了双参考图闪退、账号额度显示和中文补全等问题。[完整更新说明](CHANGELOG.md)

## windows.66 更新

1. Google 云端硬盘支持合并手机与电脑的灵感、Vibe，以及可选的加密备份和离线恢复。备份与恢复弹窗可按分类查看条数、大小和覆盖范围。
2. 四款 NAI 模型各自记住提示词预设。快捷灵感支持跨分类挑选，提示词可按需自动成块，权重面板可固定到侧栏。
3. 灵感库新增桌面类别管理、按来源屏蔽角色及作者、两种分类栏和扩展主题色。临时图库可分别整批打包或多选处理。
4. 可一键导出当前或最近会话的故障报告，在存储管理中清理历史日志。未完整退出和临时图库提醒按优先级共用一栏。[完整更新说明](CHANGELOG.md)

## windows.65 更新

- 每张画布可以独立切换临时图库，支持整批或多选转入标准图库、按画布打包 ZIP，以及退出时保留最近的图片。
- 全屏三栏工作台支持正负提示词对照、角色站位、块权重、拼音快插和 Ctrl 追加拖选。创作页支持全屏逐项导入图片参数。
- AI 助手导入和自动出图会保留当前参考图与图生图状态。修复了一类在 Windows 从图库切回创作页时的闪退。
- 六步使用引导加入保存与图库设置，离线手册增至 36 篇。「关于 Plana」可查看新版说明、下载并校验安装包。[完整更新说明](CHANGELOG.md)

## windows.64 更新

- 「工具箱 → 图片比对」可以并排查看两张图，分别核对提示词、权重、角色位置和生成参数。
- NAI 5 Full 和 Curated 支持精确参考，可选择角色、风格、角色与风格或服装。精确参考与 Medium 档互斥。
- 外部角色库可从网址或本地 JSON 添加。灵感主页和创作侧栏都支持单击勾选、长按查看提示词、编辑本机标签及另存角色形态。
- 助手可以管理 ChatGPT 订阅工作区、自定义 API 和本地模型。旧版绘图预设原样引用库内画风和角色时保留折叠块与权重，续改负面时也会保留可识别的块及正负关联。
- 大图库切图、缩略图、备份与法典缓存已优化。离线手册增加图片比对、外部库、灵感筛选与订阅账户教程。

## windows.63 更新

- AI 助手内置六份规则。NAI 4.5 和 NAI 5 可各选普通提示词、语义分块或轻量分块。同一对话可以继续修改已写入画布的分区和提示词块，主负面提示词默认锁定。
- 「我的接口」可同时启用多个服务，自选请求路径，对话模型和出图模型分别选择。
- 灵感与法典支持按画风分组、随机抽选和按日期回看历史。法典的三种视图用连续方格切换，刻度旁的卡片可以直接点击。
- 图库支持实时拖动排序和撤销。工具箱可以恢复上次的元数据编辑，提示词预设支持批量导入。
- 在「我的 → 关于 Plana」可打开离线使用手册、编辑本机教程，或在排查问题时开启日志诊断。

## 上一轮更新 · windows.62

- 单击提示词块可查看和修改词条、权重，也可打开大屏编辑。双击拆块，切换文本或标签视图时保留块，并定位到当前分区或角色。
- 法典卡片支持悬停预览、复制和导入。随机灵感按词典、分类和收藏筛选，抽取结果可在创作侧栏和灵感页回看。
- AI 助手增加图像编辑、分段规则预设和自定义接口管理。Plana 模型与个人接口分组显示，分辨率、比例和张数在对应按钮上方选择。
- 灵感库和 Vibe 可备份到 Google 云端硬盘，也可导出到本地并选择条目恢复。构建 82 首次使用云备份时，在「我的 → 备份与导入」点击「使用 Google 账号登录」即可。已有自定义客户端配置可继续使用。
- 图库统一提供 PNG、JPG、WebP，拖动相册时显示封面、名称和作品数。修复了局部重绘的遮罩接缝和预览位置、带 Vibe 的重绘，以及新建空白画布时残留的提示词分区。

## 上一轮更新：windows.61

- 创作工作台：左右侧栏可以折叠并记住宽度；折叠后整列文字和空白处均可点击展开，底部历史栏收起后也支持整行展开。切换图库等独立按钮保留原操作。
- 法典与灵感：创作侧栏新增法典入口，提供词典、搜索、分类和收藏筛选；分类采用锚定面板与面包屑下钻，收藏直接筛选当前列表。修复新增灵感类别不显示，类别栏支持鼠标按住横移。
- AI 助手：两处会话支持重命名、置顶和临时聊天；会话统一进入历史，单纯切换不会改变排序。主页面标题显示会话名；消息居中、回到底部按钮和鱼眼刻度目录方便定位长对话。
- 操作排版：助手导入方式、资料库范围采用下挂面板；增大导入图片的选项字体，对齐类别管理操作，统一主提示词工具按钮。折叠提示词保留权重颜色与完整折叠块。
- 导演工具：新增源图／结果双预览、待处理图片列表和当前相册历史；支持去背景、线稿、草图、上色、表情与清理杂物的云端协议，以及独立的本机像素对齐。历史拖到输入列表保留原图，结果保存至任务提交时的相册。
- Bot 与图库修复：补齐手机端使用的重绘有效强度字段；钱包新增点数余额。修复跨多张历史切回原图的闪白，以及作品文件夹打开过程中切页、再进入相册时卡住的问题。

导演云端操作需要支持相关协议的官方或第三方接口；上游明确不向 Bot 授权账户提供导演接口，OpenAI 绘图格式也不支持这些云端转换。本机像素对齐可独立使用。Bot 强度已修复客户端漏发字段，最终成图效果及导演真实服务仍需按实际服务验证；不将模拟请求等同于真实效果验收。详见 [Windows 使用说明](WINDOWS-README.md)。

## 上一轮更新：windows.60

- 跨应用图片操作：主画布、历史缩略图与 AI 助手成图支持原生拖出；图库和预览的复制按钮也支持按住拖出。复制与拖出共用「图库默认保存」的 PNG／JPG 及原始／清除／自定义元数据设置，原始 PNG 保留原字节。
- 图片提示词导入：可选「完全覆盖／额外添加／替换主体」，默认保留现有分区；额外添加自动建立「图片导入1、2……」。画师串与角色条目重复导入时也建立独立具名分区，保留完整内容。
- 循环与助手：循环生成新增 1–9999 张自定义数量；助手「导入方式」改为原位下拉，保留现有三种导入行为与桌面布局。
- 第三方绘图：新增上游约定的 OpenAI chat 格式中转接入，可与 NovelAI 格式分别配置；它需要支持 NovelAI 绘图参数和 Base64 图片回复的服务，普通聊天接口不适用。
- 重绘与扩图：官方／NAI 兼容接口按所填强度发送；框选重绘区分完整成图与局部请求尺寸，保存蒙版不再把主分辨率改成局部框尺寸。扩图四边直接输入，箭头与滚轮每次增减 64；自定义宽高支持同样操作。
- 图库与预览：修复自建相册生成后画布回到旧图；历史缩略图新增横向滚动条；Vibe、角色参考和底图预览更清晰，图生图／重绘缩略图按实际比例显示。
- 上游共享修复：恢复备份后保留本地预览图；修复第三方非 NAI 5 模型的参数兼容；检查更新失败时显示真实错误。
- 外观与语言：新增五种浮卡配色及对应深色外观，保留原有主题；创作参数可切换中文、English、日本語或跟随系统。

本版选择性适配上游 [v1.2.3](https://github.com/mc5024/Plana-App/releases/tag/v1.2.3)，固定参考 [`2e05c07`](https://github.com/mc5024/Plana-App/commit/2e05c0764776ad365fe2931454d8b5d408135678)，并汇总 windows.59 之后的桌面改进。继续保留现有重绘编辑器、Medium／High、分区、快捷键、加密凭据和安装身份。

windows.60 发布时的 Bot 强度问题已在 windows.61 更正为客户端漏发有效字段，并补齐发送；实际成图继续复测。OpenAI 格式中转当前不提供逐步预览、超分或新 Vibe 编码；接收外部图片的软件若自行压缩，也可能清除元数据。详细行为见 [Windows 使用说明](WINDOWS-README.md)。

## 上一轮更新：windows.59

- 网络与代理：新增独立设置页，支持 Clash 或其他软件的 HTTP / Mixed 代理、连接测试和具体路线显示；原“代理访问 NovelAI”明确为 Cloudflare 云端转发，与本机代理分开设置。
- 代理设置更方便：截图可从剪贴板粘贴、Ctrl+V、拖入或选图，本机 OCR 提取地址，支持系统代理截图及全角点号；多个地址可选择，不上传截图。卡片可折叠，开关立即生效，地址、软件名称与局域网直连选项单独保存。
- 本机与局域网直连：访问本机、`.local` 和私有 IP 时绕过应用内代理，其他请求交给代理软件；不改动 Clash 的规则或 Windows 系统代理。

- 提示词与输入：显示实际成图尺寸，修正权重组移动、免费模型标记、助手分区导入与画师负面补齐；翻译避开尚未输入完成的内容，失败可恢复。离线补全采用预生成索引，支持分组、纠错与译名缓存，并保留补全来源选择。
- 图库：新增原比例布局和高清缩略图，胶片条插入／删除后保持浏览位置；固定收藏入口，加入可恢复删除的回收站与 30 天清理规则，保留独立副本、鼠标多选和后台生成跟随。
- 多画布：参考图、LoRA、底图与重绘状态随各自画布保存；加入画布历史、LoRA 组合和个人尺寸预设。旧存档可迁移，切画布后异步结果仍归属原画布。
- 助手：支持请求排队和自定义请求头，保留多图、取消与恢复、会话隔离；敏感配置加密保存，调试记录脱敏。
- 灵感库与法典：自定义类别可改名、排序、选择图标和布局；类别随备份导入导出。分区可批量保存，法典可按书屏蔽分类及其子分类，屏蔽同时影响搜索、随机和详情浏览。
- 钱包与中转：Bot 余额、分类汇总、筛选／分页流水和每日明细；显示服务器中转价格，切换失败保留原状态。旧后端兼容原账单，切换账号后忽略旧响应；直连仍显示 Anlas，保留 Medium／High 参数与费用规则。
- Windows 适配：继续保留画布快捷键、原位改名、分组边缘滚动、角色头像预览、独立图库副本、可配置后端与加密凭据；充值码使用桌面另存为，窄窗口余额显示自适应。

本版分 10 批选择性适配原版 [v1.2.2](https://github.com/mc5024/Plana-App/releases/tag/v1.2.2)，固定来源为 [`46deaa0`](https://github.com/mc5024/Plana-App/commit/46deaa02fab835df8ef88d5248015a79b0bf9b30)。保留此前从 [shenghuo2/Plana-App-Desktop](https://github.com/shenghuo2/Plana-App-Desktop) 整合的桌面能力；没有替换为固定后端，没有移除 Anima／Krea 和补全来源选择，也未照搬 Android 专用界面。

上游合并最初在本地 windows.58 验证；本次 windows.59 与代理改动一并发布。功能说明见 [上游 1.2.2 对齐](WINDOWS-README.md#上游-122-对齐)及[网络与代理](WINDOWS-README.md#网络与代理本地新增)。

## 上一轮更新：windows.57

- 保存工作台、助手会话或调试记录失败时保留最新待写内容，显示错误并支持重试；退出保存失败会取消退出。自定义接口读写失败保留原列表和表单，重载成功后才允许覆盖。
- 后台生成时切页、切图库再返回仍能看到新图，保存阶段也保留提交时的目标图库；切画布后保留当前草稿，用户主动选择历史图片仍优先。
- Bot 连续轮询失败显示错误与重试，慢请求不重叠；取消、过期或重新获取授权后忽略旧响应，授权信息成功写入后才报告完成。
- 图库数量、首图和封面共用一次汇总，搜索复用缓存；复制、移动、删除、撤销后及时刷新。统一现有网格的筛选和多选规则，保留 Windows 划选、Esc、右键及独立副本行为。

本轮选择性适配 Desktop [`64559c7 → bb70d08`](https://github.com/shenghuo2/Plana-App-Desktop/compare/64559c7b14419b4f13d37fab0579cb22965132c5...bb70d08da245998cdf357cb59f2ac032c4ab0edf) 中的相关修复，并补齐 Windows 授权、存储和图库边界验证。保留 Medium／High、加密凭据、作品目录与安装身份；未引入 Desktop 版本号、更新器或独立手机界面。验证结果见本版[发布说明](https://github.com/LiangXia979/Plana-App-for-windows/releases/tag/v1.2.1-windows.57)。

## 上一轮更新：windows.56

- 提示词分区和角色卡片拖动时，上下边缘触发范围扩大，越入同列固定栏仍能连续滚动，速度逐渐加快；两组分别停在各自首尾。
- 浮动卡片保持原尺寸，拖动期间隐藏悬浮提示；保留立即起拖、单击折叠、原位改名和现有让位动画。
- 版号前缀对齐原版 **1.2.1**，桌面迭代号继续为 **windows.56**。此前选择性同步的 Desktop 基线已合入原版 1.2.1，我们间接吸收了相关功能，保留 Windows 的 Medium／High、加密凭据和安装身份。功能对应关系见[核对记录](WINDOWS-README.md#上游-121-对齐)。

验证：2,320 项回归通过（其中 2 项在首轮未完成后单独重跑通过），1 项因缺少可选评测数据跳过；137 项针对性测试、静态分析、Windows 构建、安装／升级／卸载及保存退出与重启验证通过。

## 上一轮更新：windows.47 → windows.55

上一轮将此前分批完成的改动合并发布。更详细的版本记录见 [Windows 使用说明](WINDOWS-README.md#版本改动) 与 [发布说明](https://github.com/LiangXia979/Plana-App-for-windows/releases/tag/v1.1.1-windows.55)。

| 范围 | 更新内容 |
| --- | --- |
| 多画布与草稿 | 新建、复制、排序和删除后撤销；各画布分别保存提示词、角色、预设与生成参数，旧工作台自动迁移，后台生成与助手导入保持来源画布 |
| 画布标签 | 按住直接拖动、右键菜单、F2 原位全选改名；加号直接新建，Ctrl+Shift+N 新建、Ctrl+D 删除，× 关闭前确认；默认画布禁止改名和删除 |
| 提示词分区与编辑 | 分区排序、多选合并、启停和保存到灵感库；提示词块单击即时检视、连续双击拆解，检视器固定头尾并支持大屏编辑块内容；文本／标签切换保留块、直接显示文字并定位当前卡头；支持跨屏拖选；正负草稿、折叠关联与标签收藏 |
| 法典快捷使用 | 悬停可在词条图片上预览提示词，也可导入图片、复制提示词、创建分区或追加主提示词。随机灵感支持按当前筛选抽取一条、查看和清空抽取历史（本地日常版） |
| 卡片鼠标操作 | 移除独立手柄和折叠箭头，顶部空白单击折叠、按住移动立即排序；拖到侧栏边缘连续滚动，主提示词和角色分别限在本组首尾 |
| 角色头像与布局 | 删除重复选库按钮，头像顶部裁剪，左键选角色库、右键查看原图；按当前最长显示名称安排卡头，超过 10 个可见字符省略，编辑保留完整原名 |
| 助手与账号 | 免费模型标记、最多 200 轮上下文、规则全文编辑和 OC 占位符；账号可分别参与免费／点数生成，改进排队取消、调度及费用记录 |
| 桌面与稳定性 | 80%–140% 字号、导航布局、图片复制与导入窗口超分、重绘滚轮缩放；改进图片资源释放、导出与存档恢复，正常退出等待草稿写完 |

继续保留 Windows 的 Medium／High 档位、加密凭据、原生剪贴板、安装身份及作品目录。此轮同步以 Desktop 提交 [`64559c7`](https://github.com/shenghuo2/Plana-App-Desktop/commit/64559c7b14419b4f13d37fab0579cb22965132c5) 为基线；其后的桌面版改动另行评估。

验证：2,314 项完整回归通过，1 项因缺少可选评测数据跳过；静态分析、Windows 构建、安装／覆盖升级／卸载、正常保存退出和重启验证通过。

## 下载与安装

- [中文安装包（Windows x64，构建 89）](https://github.com/LiangXia979/Plana-App-for-windows/releases/download/v1.2.6-windows.69/Plana-Windows-1.2.6-windows.69-x64-build89-setup.exe)
- [便携版 ZIP（构建 89）](https://github.com/LiangXia979/Plana-App-for-windows/releases/download/v1.2.6-windows.69/Plana-Windows-1.2.6-windows.69-x64-build89.zip)
- [SHA-256 校验清单（构建 89）](https://github.com/LiangXia979/Plana-App-for-windows/releases/download/v1.2.6-windows.69/Plana-Windows-1.2.6-windows.69-x64-build89-SHA256.txt)

升级前请关闭旧版。作品自动保存到程序旁的 `output` 文件夹，卸载保留个人数据。发布包不附带个人账号、API/Bot/Web 授权、提示词草稿或私人 tag 库，首次使用请自行配置。当前安装包未进行代码签名。

开发与打包说明见 [Windows 使用说明](WINDOWS-README.md)。

## 界面预览

以下截图展示 Windows 工作台的主要布局，使用隔离的示例图库与演示对话。截图来自较早测试版，最新多画布与卡片鼠标操作以上方更新说明为准。

### 创作工作台

左侧编辑提示词与生成参数，中间查看画布与历史，右侧随时使用 AI 助手或灵感库。

![Windows 创作工作台：提示词、画布与助手同屏](screenshots/windows/workspace.png)

### 图库与作品详情

按图库整理作品，结合日期、模型与收藏筛选；打开大图即可查看尺寸、种子和完整提示词。

![Windows 图库：大图预览与作品信息](screenshots/windows/gallery.png)

### AI 助手

在独立页面中整理绘图想法、管理会话，将生成的提示词导入创作页；支持多图附件、历史选图和粘贴图片。侧栏与独立页面的生成图均可单击放大查看，支持缩放、拖动和 Esc 关闭。

![Windows AI 助手：会话列表、演示对话与提示词提案](screenshots/windows/assistant.png)

## 桌面版亮点

以下功能包含截至 windows.59 的桌面改进。

- **桌面工作台**：可调整侧栏宽度，提示词、画布与助手同屏；支持鼠标、键盘、文件拖入和快捷粘贴图片，图片按鼠标所在区域导入。
- **V5 Full 生成档位**：Medium／High 快捷切换；Medium 固定 14 步，切回 High 恢复原采样参数和负面草稿。档位保存、费用计算、图片导入与重新生成同步支持。
- **循环生成**：在创作页连续生成并查看进度与结果；中途手动切页不会被后续任务打断。
- **多画布与提示词**：独立保存画布草稿与参数，分区排序、多选合并、启停与大屏编辑；文本／标签视图切换，正负折叠联动，快捷小窗管理预设。
- **图库管理**：自建图库、日期筛选、收藏、多选与批量导出；一次复制到多个图库，每份副本独立保存。
- **AI 助手**：一次附加多张图片，从历史选择图片，拖入或粘贴到助手区域即可加入附件；支持会话管理、消息编辑及生成图原图预览。
- **参考与画布**：Vibe／角色参考单击立即切换、双击放大；图生图放大与超分辨率提供独立入口。
- **本地作品**：自动保存到程序根目录的 `output` 文件夹；创作历史、图库与生成参数可继续使用。

## 账号与使用

绘图需使用者自行配置 NovelAI 等相应服务；AI 助手需自行配置可用接口或相应服务授权。
发布包不附带开发者的 API 密钥、Web／Bot 授权、会话 Cookie 或个人图库。

## 反馈与上游

Windows 版的问题与建议请提交到[本仓库 Issues](https://github.com/LiangXia979/Plana-App-for-windows/issues)，并注明版本、复现步骤及相关截图。

本项目保留上游的开源许可与第三方声明。原版功能、Android 构建说明及原作者维护的版本见 [mc5024/Plana-App](https://github.com/mc5024/Plana-App)。

## 来源与致谢

- [mc5024/Plana-App](https://github.com/mc5024/Plana-App)：原版应用与 Android 上游，提供核心绘图、提示词、图库及助手基础；本版从固定 v1.2.2 分批适配离线补全、回收站、画布历史、灵感类别与钱包等更新。
- [shenghuo2/Plana-App-Desktop](https://github.com/shenghuo2/Plana-App-Desktop)：在本项目 Windows 重构版上继续开发的桌面项目；分批选择性同步其多画布、提示词分区、编辑器、助手、账号调度与后续存储恢复、后台生成、Bot 轮询和图库缓存改进，并适配本分支的 Windows 操作习惯。
- [LiangXia979/Plana-App-for-windows](https://github.com/LiangXia979/Plana-App-for-windows)：Windows 桌面重构、图库改进、本地交互整合与 Windows 安装包维护。

下方保留数据、模型及开源库的来源；随包分发内容的许可见 [第三方声明](THIRD_PARTY_NOTICES.md)。

## 贡献者

感谢原项目、桌面衍生项目及本分支的贡献。这里同时列出上游历史中记录的 AI 编程辅助署名。

| 贡献者 | 贡献与来源 |
| --- | --- |
| <a href="https://github.com/mc5024"><img src="https://avatars.githubusercontent.com/u/79186657?v=4" width="48" alt="mc5024 的头像"></a> [mc5024 · Sora Light](https://github.com/mc5024) | 原版 Plana App 作者与核心功能维护 |
| <a href="https://github.com/claude"><img src="https://avatars.githubusercontent.com/u/81847?v=4" width="48" alt="Claude 的头像"></a> [claude · Claude](https://github.com/claude) | AI 编程辅助；沿用上游历史提交中的 Claude 协作署名 |
| <a href="https://github.com/shenghuo2"><img src="https://avatars.githubusercontent.com/u/69127301?v=4" width="48" alt="shenghuo2 的头像"></a> [shenghuo2](https://github.com/shenghuo2) | Desktop 衍生项目的桌面功能、交互与稳定性改进 |
| <a href="https://github.com/LingXia979"><img src="https://avatars.githubusercontent.com/u/218984904?v=4" width="48" alt="LingXia979 的头像"></a> [LingXia979](https://github.com/LingXia979) | Windows 重构、图库优化、功能整合与发布维护 |

提交历史保留原作者及已有共同作者署名；GitHub 侧栏的 Contributors 由平台按提交记录统计，可能与这里列出的项目贡献范围不同。

## 数据与开源组件致谢

### 数据与上游

| 来源 | 用途 |
|---|---|
| [Danbooru](https://danbooru.donmai.us/) | 标签体系与别名数据 |
| [Auto-NovelAI-Refactor](https://github.com/zhulinyv/Auto-NovelAI-Refactor) · zhulinyv | 离线补全词库(`assets/danbooru.tsv`,随包分发)的标签表、热度、类目与中文译名,取自其 `danbooru_tags_full_zh.csv`(GPL-3.0) |
| [DanbooruSearchOnline](https://github.com/SuzumiyaAkizuki/DanbooruSearchOnline) · SuzumiyaAkizuki | 增强补全的在线中文搜词、译名与一句话简介 |
| [quicktagcloud](https://novelai.quicktagcloud.com/) | 法典图鉴的全部数据(词条 / 画师串 / 合集 / 例图)。只读接入,数据不随包分发,本应用不修改也不发布法典内容,所有内容归原作者所有 |
| [@huggingface/tokenizers](https://github.com/huggingface/tokenizers) | T5 分词器移植的参照实现 |
| [anime_censor_detection](https://huggingface.co/deepghs/anime_censor_detection) · deepghs | 自动打码的检测模型(`assets/models/censor_n.ort`,随包分发),即其 `censor_detect_v1.0_n`,本项目只做了格式转换与量化(MIT) |
| [NovelAI](https://novelai.net/) · Anlatan | 图像生成服务本身 |

第三方内容的版权归其各自作者所有;其中随包分发的部分(标签库、T5 词表、打码模型)见
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md),其余仅作运行时索引与调用。

### 开源库

由 [Flutter](https://flutter.dev)(BSD-3-Clause,© The Flutter Authors)构建,并使用:

- **状态与界面** — [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) ·
  [animations](https://pub.dev/packages/animations) ·
  [material_color_utilities](https://pub.dev/packages/material_color_utilities)
- **网络与编解码** — [http](https://pub.dev/packages/http) ·
  [archive](https://pub.dev/packages/archive) ·
  [msgpack_dart](https://pub.dev/packages/msgpack_dart) ·
  [image](https://pub.dev/packages/image) ·
  [crypto](https://pub.dev/packages/crypto) ·
  [cryptography](https://pub.dev/packages/cryptography)(Blake2b + Argon2id,账号密码登录靠它) ·
  [unorm_dart](https://pub.dev/packages/unorm_dart)
- **平台能力** — [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) ·
  [photo_manager](https://pub.dev/packages/photo_manager) ·
  [photo_manager_image_provider](https://pub.dev/packages/photo_manager_image_provider) ·
  [path_provider](https://pub.dev/packages/path_provider) ·
  [gal](https://pub.dev/packages/gal) ·
  [file_picker](https://pub.dev/packages/file_picker) ·
  [url_launcher](https://pub.dev/packages/url_launcher) ·
  [share_plus](https://pub.dev/packages/share_plus)
- **构建期** — [flutter_lints](https://pub.dev/packages/flutter_lints) ·
  [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons)

以上均为宽松许可(BSD / MIT / Apache-2.0),逐包清单见
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md);应用内「关于 → 开源许可」亦有完整入口。

## 许可

Copyright (C) 2026 Sora_Light

本项目以 GPL-3.0 发布,全文见 [LICENSE](LICENSE)。分发修改版(含打包为安装包或便携包分发)
须同样以 GPL-3.0 开源;本程序不作任何担保。

第三方内容不在本许可范围内,版权归各自作者所有,详见
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

## 免责声明

本项目为非官方的第三方客户端,与 NovelAI (Anlatan) 无关联。用户需自行遵守
NovelAI 的服务条款。因使用本应用导致的账号问题、内容问题及任何其他后果,
均由用户自行承担。
