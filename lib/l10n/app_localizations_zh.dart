// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get vaultSetupPassword => '加密口令（至少 12 个字符）';

  @override
  String get vaultSetupRepeat => '再次输入口令';

  @override
  String get vaultSetupTitle => '开启加密备份';

  @override
  String get vaultFirstSetup => '首次建库';

  @override
  String get vaultSetupSubtitle => '为你的云端加密库设置专属口令';

  @override
  String get vaultFirstTitle => '首次开启无需恢复文件';

  @override
  String get vaultFirstBody => '下一步会生成恢复码，并可保存离线恢复文件。忘记口令或云端密钥文件丢失时，可用它们找回备份。';

  @override
  String get vaultSetupAction => '创建并生成恢复码';

  @override
  String get vaultMissingBadge => '密钥缺失';

  @override
  String get vaultMissingSubtitle => '无法自动解锁云端加密库';

  @override
  String get vaultMissingTitle => '云端缺少密钥文件（evault.json）';

  @override
  String get vaultMissingBody => '请选择此前保存的离线恢复文件并输入恢复码，找回这个加密库的密钥。已有备份可以继续使用。';

  @override
  String get vaultNoFile => '暂时没有离线恢复文件？';

  @override
  String get vaultContinueCompatible => '继续使用兼容模式';

  @override
  String get vaultRecoverTitle => '离线恢复并重设口令';

  @override
  String get vaultRecoverSubtitle => '验证恢复文件后自设新口令，原有云端备份保持可用';

  @override
  String get vaultRecoveryStep => '导入原有恢复文件与恢复码';

  @override
  String get vaultNewPassStep => '为这个加密库设置新口令';

  @override
  String get vaultRecoveryFileHint => '选择此前导出的 plana-recovery-*.json';

  @override
  String get vaultCodeHint => '输入恢复码中的 40 位十六进制字符，可保留连字符';

  @override
  String get vaultPasswordHint => '输入一段好记的长口令';

  @override
  String get vaultRepeatHint => '再输入一次以防拼错';

  @override
  String get vaultMatch => '两次输入一致';

  @override
  String get vaultMismatch => '两次口令不一致';

  @override
  String get vaultResetAction => '恢复并重设口令';

  @override
  String get backupChooseSections => '选择同步内容';

  @override
  String backupSelection(int count, int total) {
    return '已选 $count / $total 项';
  }

  @override
  String backupApproximate(String size) {
    return '约 $size';
  }

  @override
  String get backupSelectOne => '请至少勾选 1 项';

  @override
  String get backupPlanaUploadHint => '将所选分类上传至 Plana 云端，可继续在后台备份';

  @override
  String get backupPlanaRestoreHint => '从 Plana 云端拉取数据，按 ID 与本机内容合并';

  @override
  String get backupDriveUploadHint => '对比电脑与云端差异，增量上传并同步两端变更';

  @override
  String get backupDriveRestoreHint => '从 Google 云端硬盘的最新备份恢复到当前电脑';

  @override
  String get backupReplaceSubtitle => '用当前电脑的清单替换 Google 云端硬盘中所选分类的记录';

  @override
  String get backupMergeTitle => '双向智能合并说明';

  @override
  String get backupReplaceWarning => '覆盖云端 · 谨慎操作';

  @override
  String get backupCloudOnlyRemoved => '仅在云端的条目将被移除';

  @override
  String get backupWillReplace => '云端清单将被本机替换';

  @override
  String get backupStartAction => '开始备份';

  @override
  String get backupRestoreAction => '开始恢复';

  @override
  String get backupReplaceAction => '确认覆盖云端';

  @override
  String get vaultImportCompatible => '从兼容备份导入';

  @override
  String get vaultImportHint => '将旧版手机的备份合并到本机。随后可用「备份到 Google 云端硬盘」写入加密库。';

  @override
  String get vaultTitle => '加密备份';

  @override
  String get vaultOff => '兼容模式';

  @override
  String get vaultOn => '已启用加密';

  @override
  String get vaultIntro => '加密保护灵感、预览图和 Vibe。旧版手机只读写兼容模式的备份，两种模式分别保留记录。';

  @override
  String get vaultCreate => '创建加密库';

  @override
  String get vaultUnlock => '解锁加密库';

  @override
  String get vaultPassword => '备份口令';

  @override
  String get vaultNewPassword => '新口令（至少 12 个字符）';

  @override
  String get vaultRepeat => '再次输入新口令';

  @override
  String get vaultPassHint => '请使用至少 12 个字符，并确认两次输入一致。';

  @override
  String get vaultCode => '恢复码';

  @override
  String get vaultKeepCode => '请将恢复码保存在安全的离线位置。下方的恢复文件需与恢复码配合，云端密钥文件丢失时也能找回备份。';

  @override
  String get vaultSaveRecovery => '保存恢复文件';

  @override
  String get vaultSavedRecovery => '恢复文件已保存';

  @override
  String get vaultSavedCode => '我已保存恢复码';

  @override
  String get vaultEnable => '启用加密备份';

  @override
  String get vaultSwitch => '切换到兼容模式';

  @override
  String get vaultSwitchHint => '下一次备份会以明文写入兼容模式。已有加密备份会保留。';

  @override
  String get vaultChange => '更换口令';

  @override
  String get vaultChangeHint => '用当前口令或恢复码验证，再设置新口令。已备份文件无需重新上传。';

  @override
  String get vaultRecover => '使用离线恢复文件';

  @override
  String get vaultChooseFile => '选择离线恢复文件';

  @override
  String get vaultRepairHint => '选择这个加密库的恢复文件并输入恢复码，再为同一批备份设置新口令。';

  @override
  String get vaultDeviceHint => '此设备使用系统安全存储记住密钥。';

  @override
  String get vaultUnlockFailed => '验证失败，请检查口令、恢复码或备份文件是否完整。';

  @override
  String get vaultLockedHint => '请打开「加密备份」解锁这个设备。';

  @override
  String get vaultMissing => '云端缺少密钥文件，请使用这个加密库的离线恢复文件。';

  @override
  String get vaultAmbiguous => '发现多个密钥文件，请用对应的恢复文件选择加密库。';

  @override
  String get vaultWrong => '恢复文件或密钥与此账号的加密库不匹配。';

  @override
  String get vaultInvalid => '加密文件格式、完整性或版本校验失败。请检查文件后重试。';

  @override
  String get quickInspirationButton => '快捷灵感弹窗按钮';

  @override
  String get quickInspirationButtonHint => '在提示词和角色提示词旁显示灵感库按钮。';

  @override
  String get removeCurrentImage => '移除当前图片';

  @override
  String get selectInspiration => '选择灵感';

  @override
  String get selectCharacter => '选择角色';

  @override
  String get replaceCharacter => '替换角色';

  @override
  String replaceFromInspiration(String name) {
    return '使用「$name」的提示词替换当前角色的提示词？';
  }

  @override
  String get quickAvatarHint => '点击预览，右键更换角色';

  @override
  String get promptTabPositive => '提示';

  @override
  String get promptTabNegative => '排除';

  @override
  String get enterPromptHint => '输入提示词…';

  @override
  String get expandPrompt => '展开提示词';

  @override
  String get collapsePrompt => '收起提示词';

  @override
  String get tapExpandPrompt => '点击展开编辑提示词…';

  @override
  String get selectSection => '选择分区';

  @override
  String get sectionPrompt => '分区提示词';

  @override
  String get expandSectionPrompt => '展开分区提示词';

  @override
  String get collapseSectionPrompt => '收起分区提示词';

  @override
  String get disableSection => '停用分区';

  @override
  String get enableSection => '启用分区';

  @override
  String get expandCharacterPrompt => '展开角色提示词';

  @override
  String get collapseCharacterPrompt => '收起角色提示词';

  @override
  String get avatarUnavailable => '这张角色图片暂时无法读取';

  @override
  String get chooseSaveFolder => '选择保存文件夹';

  @override
  String get continueProcessing => '继续处理';

  @override
  String get useImageAsInput => '将当前图片放入图生图';

  @override
  String get noImg2img => '当前模型不支持图生图';

  @override
  String get loadingImageUi => '正在载入';

  @override
  String get baseImageAction => '用作基础图像';

  @override
  String get canvasDirectorLabel => '导演工具';

  @override
  String get canvasBaseImageLabel => '基础图像';

  @override
  String get saveArtworkUi => '保存作品';

  @override
  String get allTimeUi => '全部时间';

  @override
  String get noGroupUi => '不分组';

  @override
  String get groupUi => '分组';

  @override
  String get backToGalleryList => '返回图库列表';

  @override
  String get autoByDate => '按日期自动';

  @override
  String get viewEveryImage => '查看所有图片';

  @override
  String get browseSaveHere => '浏览并保存到这里';

  @override
  String get selectedDateUi => '已选日期';

  @override
  String get pleaseChoose => '请选择';

  @override
  String get roundBrushUi => '圆形刷';

  @override
  String get squareBrushUi => '方形刷';

  @override
  String get rectSelectUi => '框选';

  @override
  String get edgeTopUi => '上';

  @override
  String get edgeBottomUi => '下';

  @override
  String get edgeLeftUi => '左';

  @override
  String get edgeRightUi => '右';

  @override
  String get edgeInteger => '请输入非负整数';

  @override
  String get edgeHelp => '每边向上取整到 64 像素；新增区域自动加蒙版。再次打开可继续添加。';

  @override
  String get globalTextSize => '全局字体大小';

  @override
  String get pageAlignUi => '页面对齐方式';

  @override
  String get navBarUi => '导航栏';

  @override
  String get hideAiTopHint => '关掉后顶部导航不再显示 AI 入口';

  @override
  String get collapsePromptOption => '提示词卡片折叠';

  @override
  String get compactSizePresets => '紧凑比例预设';

  @override
  String get compactSizePresetsHint => '在「选择比例 → 我的」使用双列横卡。关闭时使用经典三列大卡。';

  @override
  String get collapsePromptOptionHint => '允许折叠主体、分区和角色提示词，关闭后卡片始终展开';

  @override
  String get compactRolesHint => '收起头像预览，保留名称、位置与提示词';

  @override
  String get botUnauthorizedUi => '未授权';

  @override
  String get expiresOnUi => '有效期至';

  @override
  String get backendUi => '后端';

  @override
  String get revokeUi => '解除';

  @override
  String get noBotHint => '尚未授权 Bot,当前无法生成';

  @override
  String get useBotGeneration => '使用 Bot 账户生成图片,需按月结算费用';

  @override
  String get relayUiTitle => 'NovelAI 云端转发';

  @override
  String get relayUiHint =>
      '没有本机代理且直连 NovelAI 失败时，可通过 Plana 的 Cloudflare 中转访问官方接口。账号令牌与请求内容会经由该服务。已有 Clash 等本机代理时通常保持关闭。';

  @override
  String get relayActiveUi => '当前通过 Cloudflare 云端转发访问 NovelAI 官方接口。';

  @override
  String get systemProxyUi => '当前正使用运行环境提供的系统代理。';

  @override
  String get directActiveUi => '当前为直连模式（未启用应用内本机代理与云端转发）。';

  @override
  String get rulesSettingsTab => '资料与规则';

  @override
  String get chatReadingUi => '阅读与回复';

  @override
  String get chatTextSizeHint => '对话消息的文字大小';

  @override
  String get saveInlineHint => '生成图片仍会保存至图库';

  @override
  String get sidebarImagesUi => '侧栏图片按钮';

  @override
  String get sidebarFilesHint => '在创作页侧栏显示文件选择按钮，支持多选';

  @override
  String get sidebarHistHint => '在创作页侧栏显示历史图片按钮';

  @override
  String get sidebarPasteHint => '在创作页侧栏显示图片粘贴按钮';

  @override
  String get ocReferenceUi => 'OC 引用';

  @override
  String get chatMemoryUi => '对话记忆';

  @override
  String get promptResultUi => '提示词结果';

  @override
  String get promptTextOnlyHint => '提示词只显示为文本，不导入也不出图';

  @override
  String get autoActionsUi => '自动操作';

  @override
  String get autoWriteHint => '生成的提示词自动写回创作页';

  @override
  String get autoDrawHint => '提示词完成后立即生成图片';

  @override
  String get referenceDataUi => '参考资料';

  @override
  String get creationRulesUi => '创作规则';

  @override
  String get recordUi => '记录';

  @override
  String get saveChatLogHint => '保存当前对话的请求与回复';

  @override
  String get autoDisablePreviousSection => '自动停用上一分区';

  @override
  String get autoDisablePreviousSectionHint => '使用「新建分区」时，停用上一个由 AI 新建的分区，保留内容';

  @override
  String get allowAiNegative => '允许 AI 修改负面提示词';

  @override
  String get allowAiNegativeHint => '允许导入和直接生成使用 AI 的全局负面提示词';

  @override
  String get importDestHint => '手动导入和自动写入使用同一位置';

  @override
  String get closeTempChat => '关闭临时聊天';

  @override
  String get sendShortcutUi => '发送 (Enter) · Shift + Enter 换行';

  @override
  String get preparingImages => '正在准备图片…';

  @override
  String get emptyHistoryFilter => '没有匹配的会话';

  @override
  String get historyEmptyHint => '还没有历史会话\\n普通聊天开始后会显示在这里。';

  @override
  String get unpinUi => '取消置顶';

  @override
  String get pinUi => '置顶';

  @override
  String get emptyRequired => '待填写';

  @override
  String get optionalParen => '(可选)';

  @override
  String get exampleCharacter => '例如: 1girl, cat ears, white hair';

  @override
  String get exampleScene => '例如: cherry blossoms, garden, sunlight';

  @override
  String get ocPreviewHint => '建议竖图 832×1216,用于展示角色全身';

  @override
  String get stylePreviewHint => '横图 1216×832 · 四格画风样例,首张为封面';

  @override
  String get portraitHint => '建议竖图 832×1216';

  @override
  String get landscapeHint => '建议横图 1216×832';

  @override
  String get sceneSizeHint => '建议方图 1024×1024,展示场景氛围';

  @override
  String get linkBotHint => '公共库需要 Bot 授权';

  @override
  String get publicUnavailable => '公共库加载失败';

  @override
  String get emptyPublic => '公共库暂无内容';

  @override
  String noneInCategory(String category) {
    return '还没有$category';
  }

  @override
  String noCategoryMatches(String category) {
    return '没有匹配的$category';
  }

  @override
  String newInCategory(String category) {
    return '新建$category';
  }

  @override
  String editInCategory(String category) {
    return '编辑$category';
  }

  @override
  String nameInCategory(String category) {
    return '给$category起个名字';
  }

  @override
  String sortModeTip(String mode) {
    return '排序:$mode';
  }

  @override
  String aliasesAdded(int n) {
    return '（已加 $n 个）';
  }

  @override
  String movePickedUi(int n) {
    return '移动 ($n)';
  }

  @override
  String copyPickedUi(int n) {
    return '复制 ($n)';
  }

  @override
  String pasteImageShortcut(String shortcut) {
    return '从剪贴板粘贴图片 ($shortcut)';
  }

  @override
  String imageSizeUi(int width, int height) {
    return '尺寸 $width×$height';
  }

  @override
  String get expandHistoryUi => '展开历史';

  @override
  String historyCountUi(int n) {
    return '历史 · $n';
  }

  @override
  String historyPartUi(int n, int total) {
    return '历史 · $n / $total';
  }

  @override
  String expandEdgeMore(String edge) {
    return '$edge增加 64 像素';
  }

  @override
  String expandEdgeLess(String edge) {
    return '$edge减少 64 像素';
  }

  @override
  String get aiSectionTarget => 'AI 专属分区';

  @override
  String get appendMainTarget => '加到主提示词后方';

  @override
  String get bothLibrariesUi => '本地库 + 公共库';

  @override
  String get unusedLibrariesHint => '完全不使用你的灵感库内容';

  @override
  String get localLibraryHint => '使用你在灵感库中创建和收藏的内容';

  @override
  String get bothLibrariesHint => '使用本地和公共库的所有内容';

  @override
  String get desktopDragPhotoHint => '长按 0.2 秒进入多选；右键图片可预览、复用参数、保存或删除';

  @override
  String get mobilePhotoHint => '长按一张图可放大预览,并导入 / 保存 / 删除';

  @override
  String emptyCategoryNew(String category) {
    return '还没有$category,点右上角 + 新建';
  }

  @override
  String localCategoryTitle(String category) {
    return '我的$category';
  }

  @override
  String publicCategoryTitle(String category) {
    return '公共$category';
  }

  @override
  String favoriteCategoryTitle(String category) {
    return '收藏的$category';
  }

  @override
  String visibleEntriesCount(int n) {
    return '$n 个条目';
  }

  @override
  String visibleCharCount(int n) {
    return '$n 个角色';
  }

  @override
  String localProxyAddress(String address) {
    return '已启用本机代理：$address';
  }

  @override
  String saveFolderStatus(String folder) {
    return '保存到：$folder';
  }

  @override
  String get clickFolderHint => '点击更换文件夹';

  @override
  String get chooseAssetName => '选择作品保存文件夹';

  @override
  String selectionMetaReadFail(String error) {
    return '读取图片失败：$error';
  }

  @override
  String historyImageReadFail(String error) {
    return '读取历史图片失败：$error';
  }

  @override
  String readMetaFail(String error) {
    return '读取失败：$error';
  }

  @override
  String get chooseIncidentSession => '选择要导出的会话';

  @override
  String assistantImageLimit(int n) {
    return '每条消息最多添加 $n 张图片';
  }

  @override
  String assistantImageNumber(int n) {
    return '图片 $n';
  }

  @override
  String assistantAttachedCount(int n) {
    return '已添加 $n 张图片';
  }

  @override
  String assistantImageName(int n, String name) {
    return '图片 $n：$name';
  }

  @override
  String assistantAttachmentTitle(int n, int total) {
    return '消息附图 $n / $total';
  }

  @override
  String removeNamedImage(String label) {
    return '移除$label';
  }

  @override
  String get chooseImageUpdate => '当前应用无法打开文件选择器，请更新应用后重试';

  @override
  String get chooseImageRetry => '无法打开图片选择器，请重试';

  @override
  String get clipboardImageFailed => '无法读取剪贴板图片';

  @override
  String get editAskLaterHint => '保存后会从这条提问重新回答，并替换之后的对话。已导入创作页的内容保留。';

  @override
  String get editAskHint => '保存后会从这条提问重新回答。';

  @override
  String get editAnswerHint => '保存回复正文，之后续聊会使用修改后的内容。';

  @override
  String get editAskLabel => '提问内容';

  @override
  String get editAnswerLabel => '回复正文';

  @override
  String get saveAndAnswer => '保存并重新回答';

  @override
  String get proxyOcrLength => '识别内容过长，请只截取代理端口区域';

  @override
  String get proxyImageAddress => '截图 / 文本中的地址';

  @override
  String get proxyHostPort => '主机与端口';

  @override
  String get proxyLocalMixed => 'HTTP / Mixed 端口（本机）';

  @override
  String get proxyMaxScreenshot => '请使用一张不超过 32 MB 的代理设置截图';

  @override
  String get proxyNoOcr => '此平台暂不支持截图识别，可以复制代理地址后粘贴';

  @override
  String get proxyCropScreenshot => '截图过大，请只截取代理端口区域后重试';

  @override
  String get proxyOcrBusy => '正在识别，请稍后重试';

  @override
  String get proxyOcrUnavailable =>
      'Windows 文字识别暂不可用，请检查系统 OCR 语言组件；也可复制文字地址后粘贴';

  @override
  String get proxyOcrFailed => '截图识别失败，请重新截图或粘贴文字地址';

  @override
  String get proxyClipReadFailed => '剪贴板暂不可读，请重新复制截图后重试';

  @override
  String get proxyOneScreenshot => '请一次只复制一张代理设置截图';

  @override
  String get proxyImageTooLarge => '截图不能超过 32 MB';

  @override
  String get proxyHttpAddress => '请填写 http://主机:端口，使用 Clash 的 HTTP / Mixed 端口';

  @override
  String get proxyInvalidPort => '地址需包含主机和 1–65535 的端口，不含路径、账号或密码';

  @override
  String get proxyAuthRequired => '代理要求身份验证；请使用无需账号密码的本机 HTTP / Mixed 端口。';

  @override
  String proxyProbeResponse(int status) {
    return '已通过代理收到目标响应（HTTP $status）。这不代表账号或生成可用。';
  }

  @override
  String get proxyProbeTimeout => '连接超时，请检查 Clash 是否运行、端口及节点是否可用。';

  @override
  String get proxyProbeOffline => '无法连接，请检查 Clash 是否运行、HTTP / Mixed 地址与端口是否正确。';

  @override
  String get proxyProbeTls => '安全连接失败，请检查节点和证书；未跳过证书验证。';

  @override
  String get proxyProbeFailed => '代理未能建立连接，请检查 HTTP / Mixed 端口、节点及代理认证设置。';

  @override
  String get codexCreatedSection => '已创建分区并导入';

  @override
  String codexOverflowCharacters(int count) {
    return '另 $count 个超出上限';
  }

  @override
  String get clipboardCopyUi => '复制到剪贴板';

  @override
  String organizedImagesUi(int count) {
    return '已整理 $count 张';
  }

  @override
  String get phoneAlbumUi => '手机相册';

  @override
  String get superSourceLimit => '超分辨率：源图最多 3,145,728 像素';

  @override
  String superCostFolder(int cost) {
    return '固定 2× · $cost 点 · 保存到当前选定图库';
  }

  @override
  String get cannotEnlargeUi => '当前图片不可放大';

  @override
  String get noMagnificationUi => '无可用倍率';

  @override
  String seedAppliedUi(String seed) {
    return '已应用种子 $seed';
  }

  @override
  String seedAppliedCopiedUi(String seed) {
    return '已应用并复制种子 $seed';
  }

  @override
  String get proxyToggleUnsaved => '开关已在本次运行生效，但保存失败，重启可能丢失。请检查磁盘后重试。';

  @override
  String get proxyOptionsSaved => '已保存并应用。新请求使用当前设置，进行中的任务和连接不会被重启。';

  @override
  String get proxyOptionsUnsaved => '已在本次运行生效，但保存失败，重启可能丢失。请检查磁盘后重新保存。';

  @override
  String get proxyAddressNotFound =>
      '未找到 HTTP / Mixed 代理地址。请截取端口设置区域，或复制完整地址后粘贴。';

  @override
  String proxyAddressFilled(String address) {
    return '已填入 $address，确认后点「保存并应用」。';
  }

  @override
  String get proxyReadAgain => '读取失败，请重新复制截图或代理地址后重试';

  @override
  String get proxyClipboardEmpty => '剪贴板中没有截图或文字地址，请先复制代理设置截图或地址';

  @override
  String get proxyTestIncomplete => '测试未完成，请检查代理地址后重试。';

  @override
  String get proxyPasteLabel => '粘贴识别';

  @override
  String get proxySaveApply => '保存并应用';

  @override
  String get proxyTestBusy => '测试中…';

  @override
  String get proxyTestButton => '测试代理';

  @override
  String get proxyNameManual => '显示名称：已手动指定';

  @override
  String get proxyNameGeneric => '未识别出具体代理软件，暂显示为「代理软件」';

  @override
  String proxyNameDetected(String name) {
    return '已自动识别为 $name';
  }

  @override
  String get relayContinuousTitle => '无限循环生成';

  @override
  String relayContinuousCharge(String price) {
    return '每张按 $price 计费，将持续生成直到停止。';
  }

  @override
  String relayPricesShared(String v5, String earlier) {
    return '每张 · V5 $v5 · V4.5 及更早 $earlier';
  }

  @override
  String relayPricesSeparate(String v5, String v45, String earlier) {
    return '每张 · V5 $v5 · V4.5 $v45 · 更早 $earlier';
  }

  @override
  String get artworkFolder => '作品文件夹';

  @override
  String get openingFolder => '正在打开…';

  @override
  String autoSavePath(String path) {
    return '自动保存：$path';
  }

  @override
  String cannotOpenArtFolder(String path) {
    return '无法打开作品文件夹，请检查目录是否可用：$path';
  }

  @override
  String get promptTokenPriceQuery => '查询价格…';

  @override
  String get noQuote => '价格暂不可用';

  @override
  String get relayUnavailableUi => '中转不可用';

  @override
  String get relayDisabledUi => '中转未启用';

  @override
  String get metaChooseImage => '选择要处理的图片';

  @override
  String get metaInFolder => '选择输入文件夹';

  @override
  String get metaOutFolder => '选择输出文件夹';

  @override
  String metaFolderError(String error) {
    return '无法选择文件夹：$error';
  }

  @override
  String metaReadFolderError(String error) {
    return '无法读取输入文件夹：$error';
  }

  @override
  String get metaStripping => '正在清除元数据…';

  @override
  String get metaWriting => '正在写入元数据…';

  @override
  String get metaOneExported => '已导出 1 张';

  @override
  String metaExportFailed(String error) {
    return '导出失败：$error';
  }

  @override
  String get metaPreparing => '准备处理…';

  @override
  String metaFailed(String error) {
    return '处理失败：$error';
  }

  @override
  String get metaCopyPath => '请复制输出路径，在资源管理器中打开';

  @override
  String metaOpenFolderError(String error) {
    return '无法打开文件夹：$error';
  }

  @override
  String get metaReadImage => '读取图片元数据';

  @override
  String get metaAddBatch => '加入批量处理';

  @override
  String get metaCurrentImage => '当前图片';

  @override
  String get metaNoImage => '尚未选择图片 · PNG / JPEG / WebP';

  @override
  String get metaPreviewHint => '选择图片后显示预览';

  @override
  String get metaNoParams => '未检测到生成参数，可以直接填写新参数';

  @override
  String metaReadSource(String source) {
    return '已读取 $source 的生成参数';
  }

  @override
  String get metaGuidance => '引导强度';

  @override
  String get metaNoise => '噪声强度';

  @override
  String get metaInputFolder => '输入文件夹';

  @override
  String get metaOutputFolder => '输出文件夹';

  @override
  String get metaFolderHint => '选择或粘贴文件夹路径';

  @override
  String get metaDefaultFolder => '留空则使用输入文件夹';

  @override
  String get metaSaveLocation => '选择保存位置';

  @override
  String get metaInputImages => '输入图片';

  @override
  String get metaOutputDir => '输出目录';

  @override
  String get metaProcessMode => '处理内容';

  @override
  String get metaStripHint => '清除生成参数和隐藏元数据';

  @override
  String get metaExportTemplate => '导出模板';

  @override
  String get metaActiveTemplate => '当前模板';

  @override
  String get metaDefaultTemplate => '默认模板';

  @override
  String get metaNewTemplate => '新建模板';

  @override
  String get metaRenameTemplate => '重命名模板';

  @override
  String get metaDeleteTemplate => '删除模板';

  @override
  String get metaTemplateName => '模板名称';

  @override
  String get metaDuplicateTemplate => '已有同名模板';

  @override
  String metaDeleteTemplateQ(String name) {
    return '删除「$name」？';
  }

  @override
  String get metaTemplateUse => '修改会自动保存。图库自定义导出和批量自定义写入使用当前模板。';

  @override
  String get metaApplyTemplate => '套用导出模板';

  @override
  String get metaSaveAsTemplate => '存为导出模板';

  @override
  String metaAppliedTemplate(String name) {
    return '已套用「$name」';
  }

  @override
  String metaTemplateActivated(String name) {
    return '已将「$name」设为当前导出模板';
  }

  @override
  String metaWriteTemplateHint(String name) {
    return '将当前导出模板「$name」写入所选图片';
  }

  @override
  String get metaFieldRequired => '请填写此项';

  @override
  String metaIntegerMinimum(int min) {
    return '请输入不小于 $min 的整数';
  }

  @override
  String get metaNonnegativeNumber => '请输入不小于 0 的数值';

  @override
  String metaInvalidFields(String fields) {
    return '请检查这些参数：$fields';
  }

  @override
  String get metaPreviewEmpty => '选择输入文件夹或从历史选图，在这里预览图片';

  @override
  String get metaPreviewNoFiles => '没有图片，请确认路径后刷新（不含子文件夹）';

  @override
  String get metaResults => '处理结果';

  @override
  String get metaCancelling => '正在完成当前图片，随后取消…';

  @override
  String metaDestination(String folder) {
    return '实际输出：$folder';
  }

  @override
  String get metaChooseFolderFirst => '请先选择文件夹';

  @override
  String get metaStartBatch => '开始批量处理';

  @override
  String metaBatchSelected(int total, int n) {
    return '图片预览 · $total 张 · 已选 $n';
  }

  @override
  String metaSavedAt(String folder) {
    return '保存位置：$folder';
  }

  @override
  String metaFailureDetails(int n) {
    return '失败详情（$n）';
  }

  @override
  String metaExportCount(int n) {
    return '已导出 $n 张';
  }

  @override
  String metaFailures(int n) {
    return '$n 张失败';
  }

  @override
  String get weightSdPrompt => 'SD 提示词';

  @override
  String get weightNaiPrompt => 'NAI 提示词';

  @override
  String get weightSdResult => 'SD 转换结果';

  @override
  String get weightNaiResult => 'NAI 转换结果';

  @override
  String get weightMacShortcut => '⌘Enter 转换';

  @override
  String get weightWinShortcut => 'Ctrl+Enter 转换';

  @override
  String get editAsText => '切换文本编辑';

  @override
  String get editAsTags => '切换标签视图';

  @override
  String get routeDirect => '本机直连：Plana → NovelAI';

  @override
  String get routeEnvironment => '代理软件（环境代理）';

  @override
  String get routeCloudflare => 'Cloudflare 转发';

  @override
  String get recentSessionHistory => '保留最近会话的简要记录';

  @override
  String get recentSessionHistoryHint => '在本机记录切页、生图、窗口状态和明显较慢的图库操作，供反馈时导出。';

  @override
  String get exportIncidentReport => '导出诊断报告';

  @override
  String get exportIncidentReportHint =>
      '选择本次运行或最近四次已结束的会话，将操作经过和当时可用的环境信息保存为 ZIP。';

  @override
  String get noPreviousSession => '暂时没有可导出的会话。';

  @override
  String get currentDiagnosticSession => '本次运行';

  @override
  String get incompleteDiagnosticSession => '上次未完整退出';

  @override
  String get endedDiagnosticSession => '已结束的会话';

  @override
  String get incidentDumpTitle => '附加进程内存转储？';

  @override
  String get incidentDumpHint => '本次故障有可用的内存转储，可能包含提示词、图片或凭据。常规反馈可以只导出文本报告。';

  @override
  String get incidentWithDump => '附加内存转储';

  @override
  String get incidentTextOnly => '仅导出文本报告';

  @override
  String get incidentExported => '诊断报告已保存';

  @override
  String get incidentExportFailed => '诊断报告保存失败，请检查目标位置后重试。';

  @override
  String get updateReleaseNotes => '更新内容';

  @override
  String get updateNotesUnavailable => '此版本尚未填写更新说明。';

  @override
  String get updateReleasePage => '查看发布页';

  @override
  String get updateDownload => '下载更新';

  @override
  String get updateDownloading => '正在下载并校验更新';

  @override
  String get updateRunInstaller => '打开安装程序';

  @override
  String get updateOpenPackageFolder => '打开免安装包目录';

  @override
  String get updatePackageMissing => '此版本没有可校验的 Windows 安装包，可在发布页查看附件。';

  @override
  String get updateIntegrityFailed => '更新包校验失败，请重新下载。';

  @override
  String get updateDownloadFailed => '下载未完成，请检查网络和可用磁盘空间后重试。';

  @override
  String get updateLaunchFailed => '无法打开下载的更新包，请重试或查看发布页。';

  @override
  String get downloadWindowsPackage => '下载 Windows 版';

  @override
  String get preciseRefUsesHigh => '已切换到 High，以启用精确参考。';

  @override
  String get mediumPausesPreciseRefs => 'Medium 已暂停精确参考。';

  @override
  String get catalogAll => '显示全部类型';

  @override
  String get catalogBoth => '对话和出图';

  @override
  String get catalogEmbedding => '向量嵌入';

  @override
  String get catalogTranscription => '语音识别';

  @override
  String get catalogSpeech => '语音合成';

  @override
  String get catalogAuto => '恢复自动判断';

  @override
  String get catalogOther => '其他用途';

  @override
  String get catalogAssign => '指定模型用途';

  @override
  String get planHub => '接口与订阅';

  @override
  String get planManageHub => '管理接口与订阅';

  @override
  String get planSources => '订阅登录';

  @override
  String get planQuickSwitch => '快捷切换订阅账户';

  @override
  String get planMenuPreview => '助手下拉菜单预览';

  @override
  String get planWorkspaces => '已登录账户与工作区';

  @override
  String get planActive => '当前生效';

  @override
  String get planUsageShort => '管理用量';

  @override
  String get planSelectedModels => '选择的模型';

  @override
  String get planNoSelected => '点击「重新拉取模型」选择要使用的模型。';

  @override
  String get planNoAccounts => '尚未登录订阅账户';

  @override
  String get planCachedModels => '正在使用上次拉取的模型列表';

  @override
  String get planSection => 'ChatGPT 订阅';

  @override
  String get planLogin => '使用 ChatGPT 登录';

  @override
  String get planManage => '管理账户与工作区';

  @override
  String get planAdd => '添加账户或工作区';

  @override
  String get planNotice => '使用 ChatGPT 订阅须知';

  @override
  String get planDisclosure =>
      '你将前往 OpenAI 官方登录页，选择账户和工作区并授权 Plana。订阅模型会收到你的消息、对话上下文、附图和主动引用的画布，以及按资料库设置匹配的画风编号和角色参考。符合条件的请求将计入该工作区的套餐或获准使用的点数。登录凭据加密保存在本机，可随时退出并在 ChatGPT 设置中撤销授权。';

  @override
  String get planConduct =>
      '请遵守 OpenAI 使用政策和登录条款。请勿使用意图绕过安全限制的预设或提示词。Plana 会把当前启用的绘图规则作为创作参考发给 OpenAI，模型拒答时直接显示原回复。实际出图使用创作页选中的服务。';

  @override
  String get recoverDrawProposal => '识别为绘图方案';

  @override
  String get invalidDrawProposal => '这条回复里没有完整的绘图方案。';

  @override
  String get planTerms => '登录条款';

  @override
  String get planPolicy => '使用政策';

  @override
  String get planConfirm => '我已阅读并知悉';

  @override
  String get planUsage => '管理 ChatGPT 用量';

  @override
  String get planWaiting => '请在浏览器中完成 OpenAI 授权';

  @override
  String get planReady =>
      '符合条件的助手请求将使用所选 ChatGPT 工作区的额度。可在 ChatGPT 设置中查看或调整用量。';

  @override
  String get planRelogin => '重新登录';

  @override
  String get planLogout => '退出此工作区';

  @override
  String get planRevocation => '本机已退出。远程撤销未获确认，可在 ChatGPT 设置中断开 Plana。';

  @override
  String get planEmpty => '此工作区未列出可选模型';

  @override
  String get planAccountLabel => '工作区显示名称';

  @override
  String get planEditWorkspace => '编辑工作区';

  @override
  String get planWorkspaceType => '工作区类型';

  @override
  String get planPersonalWorkspace => '个人工作区';

  @override
  String get planTeamWorkspace => '团队工作区';

  @override
  String get planNotesEmpty => '工作区类型和订阅等级待标注';

  @override
  String planLocalNotes(String notes) {
    return '本机标注 · $notes';
  }

  @override
  String get planLocalNotesHint => '请按 ChatGPT 中显示的工作区类型和订阅等级填写。标注仅保存在此设备。';

  @override
  String get planQuotaLink => '关联 Codex 额度';

  @override
  String planQuotaConfirm(String name) {
    return '将下面的 Codex 工作区关联到 Plana 的「$name」？';
  }

  @override
  String get planQuotaUnlink => '取消额度关联';

  @override
  String get planQuotaWeekly => '周额度';

  @override
  String get planQuotaBalance => '当前套餐余量';

  @override
  String get planQuotaRefresh => '刷新用量';

  @override
  String get planQuotaFiveHours => '5 小时额度';

  @override
  String planQuotaRemaining(String window, String percent) {
    return '$window剩余 $percent';
  }

  @override
  String planQuotaResetsIn(String duration) {
    return '$duration后重置';
  }

  @override
  String planQuotaDaysHours(int days, int hours) {
    return '$days 天 $hours 小时';
  }

  @override
  String planQuotaHoursMinutes(int hours, int minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String get planQuotaResetPending => '等待额度更新';

  @override
  String get planQuotaNotInstalled => '未找到本机 Codex';

  @override
  String get planQuotaSignedOut => '请先在本机 Codex 登录 ChatGPT';

  @override
  String get planQuotaUnverified => 'Codex 未提供可核对的工作区标识';

  @override
  String get planQuotaWrongWorkspace => '本机 Codex 的账号或工作区不匹配';

  @override
  String get planQuotaUnavailable => '暂时无法读取 Codex 额度';

  @override
  String get planQuotaOpenWeb => '查看官方额度页';

  @override
  String get catalogUnknown => '未分类 · 勾选以指定用途';

  @override
  String get catalogAssigned => '已手动指定';

  @override
  String get catalogRemote => '服务商声明';

  @override
  String get catalogDirectory => '模型目录匹配';

  @override
  String get catalogRefresh => '重新拉取模型';

  @override
  String get language => '语言';

  @override
  String get uiLanguage => '界面语言';

  @override
  String get followSystem => '跟随系统';

  @override
  String get cancel => '取消';

  @override
  String get undo => '撤销';

  @override
  String get clear => '清空';

  @override
  String get confirm => '确认';

  @override
  String get generate => '生成';

  @override
  String get model => '模型';

  @override
  String get prompt => '提示词';

  @override
  String get positivePrompt => '正向提示词';

  @override
  String get negativePrompt => '负向提示词';

  @override
  String get characterPrompts => '角色提示词';

  @override
  String get importImage => '导入图片';

  @override
  String get advanced => '高级';

  @override
  String get advancedSettings => '高级设置';

  @override
  String get resetSettings => '恢复默认';

  @override
  String get resolution => '分辨率';

  @override
  String get size => '尺寸';

  @override
  String get imageCount => '张数';

  @override
  String get steps => '步数';

  @override
  String get seedRandom => '每次随机';

  @override
  String get paramSteps => '步数 Steps';

  @override
  String get paramCfg => '提示词引导 CFG';

  @override
  String get paramSampler => '采样器 Sampler';

  @override
  String get paramScheduler => '调度器 Scheduler';

  @override
  String get paramNoiseSchedule => '噪声调度 Noise Schedule';

  @override
  String get paramSeed => '种子 Seed';

  @override
  String get cfgRescale => 'CFG Rescale';

  @override
  String get varietyPlus => 'Variety+';

  @override
  String get sizeNormal => '小图';

  @override
  String get sizeLarge => '大图';

  @override
  String get sizeWallpaper => '壁纸';

  @override
  String get sizeCustom => '自定义';

  @override
  String get sizePortrait => '竖图';

  @override
  String get sizeLandscape => '横图';

  @override
  String get sizeSquare => '方形';

  @override
  String get sizePortraitScreen => '竖屏';

  @override
  String get sizeLandscapeScreen => '横屏';

  @override
  String get width => '宽度';

  @override
  String get height => '高度';

  @override
  String get swapDimensions => '交换宽高';

  @override
  String get img2img => '图生图';

  @override
  String get paramStrength => '强度 Strength';

  @override
  String get paramNoise => '噪声 Noise';

  @override
  String get strength => '强度';

  @override
  String get inpaint => '重绘';

  @override
  String get inpaintStrength => '重绘强度';

  @override
  String get inpaintPaint => '涂抹';

  @override
  String get removeMask => '移除遮罩';

  @override
  String get draw => '画笔';

  @override
  String get erase => '橡皮';

  @override
  String get penSize => '笔刷大小';

  @override
  String get penSizeShort => '笔刷';

  @override
  String get holdToCompare => '按住对比';

  @override
  String get presetHeavy => 'Heavy (重度)';

  @override
  String get presetLight => 'Light (轻度)';

  @override
  String get presetStandard => 'Standard (标准)';

  @override
  String get presetNone => 'None (无)';

  @override
  String get vibeTransfer => 'Vibe Transfer';

  @override
  String get referenceStrength => 'Strength 参考强度';

  @override
  String get infoExtracted => 'Info Extracted 信息提取';

  @override
  String get normalizeStrength => '均衡强度';

  @override
  String get preciseReference => '精确参考';

  @override
  String get fidelity => 'Fidelity 保真度';

  @override
  String get refCharacter => '角色';

  @override
  String get refStyle => '风格';

  @override
  String get v5PreciseReference => '精确参考';

  @override
  String get refOutfit => '服装';

  @override
  String get refPreferSameOutfit => '偏好相同服装';

  @override
  String get v5ReferenceInpaint => 'NAI 5 重绘会暂停使用精确参考。';

  @override
  String get outfitNeedsV5 => '服装参考仅在 NAI 5 下生效。';

  @override
  String get rulesLocalGroup => '破限';

  @override
  String get rulesLocalOnly =>
      '按模型启用后，仅自定义 API 会在普通规则之后附加这里的说明。Plana 后端和 Codex、反重力等订阅会跳过此分区。';

  @override
  String get refCharacterStyle => '角色&风格';

  @override
  String get characters => '角色';

  @override
  String get addCharacter => '添加角色';

  @override
  String get position => '设置角色位置';

  @override
  String get aiChoice => '自动';

  @override
  String get aiChoicePosition => '自动定位';

  @override
  String get aiChoiceAll => '全部自动 (AUTO)';

  @override
  String get savePosition => '确认保存';

  @override
  String get importSteps => 'Steps';

  @override
  String get importCfg => 'CFG';

  @override
  String get importSampler => 'Sampler';

  @override
  String get importScheduler => 'Scheduler';

  @override
  String get importSeed => 'Seed';

  @override
  String get creationLanguage => '创作参数语言';

  @override
  String get generationSettings => '生成设置';

  @override
  String get desktopPromptGuidance => '提示词引导';

  @override
  String get desktopSeed => '种子';

  @override
  String get seedEmptyRandom => '留空为随机';

  @override
  String get randomSeed => '随机种子';

  @override
  String get desktopSampler => '采样器';

  @override
  String get desktopScheduler => '调度器';

  @override
  String get desktopNoiseSchedule => '噪声调度';

  @override
  String get desktopGuidanceRescale => '引导重缩放';

  @override
  String get batchCount => '每次张数';

  @override
  String get chooseRatio => '选择比例';

  @override
  String get guidanceShort => '引导';

  @override
  String get ratioShort => '比例';

  @override
  String get randomShort => '随机';

  @override
  String get ok => '确定';

  @override
  String get add => '添加';

  @override
  String get remove => '移除';

  @override
  String get enable => '启用';

  @override
  String get start => '开始';

  @override
  String get free => '免费';

  @override
  String get loading => '加载中';

  @override
  String get notFetched => '未获取';

  @override
  String get commaSep => '，';

  @override
  String get tapToView => '点按查看';

  @override
  String get tapToReturn => '点按回到应用';

  @override
  String get shortDone => '完成';

  @override
  String get shortStopped => '中止';

  @override
  String get shortPaused => '暂停';

  @override
  String get shortFailed => '失败';

  @override
  String get shortPreparing => '准备';

  @override
  String get lpPreparing => '准备生成…';

  @override
  String get lpGenDone => '生成完成';

  @override
  String get lpAssistantThinking => 'AI 助手思考中…';

  @override
  String get lpAssistantThinkingShort => '思考中';

  @override
  String get lpAssistantReplied => 'AI 助手已回复';

  @override
  String get lpAssistantFailed => 'AI 助手回复失败';

  @override
  String get loopGenerate => '循环生成';

  @override
  String vibesDisabledNoEncoding(int n) {
    return '$n 个 Vibe 缺当前模型编码,已停用';
  }

  @override
  String cancelTrackedJob(int count) {
    return '取消当前跟随的这条($count 条在跑)';
  }

  @override
  String get cancelGeneration => '取消生成';

  @override
  String stepsFixed(String model, int steps) {
    return '$model 步数固定为 $steps';
  }

  @override
  String samplerFixed(String model, String sampler) {
    return '$model 采样器固定为 $sampler';
  }

  @override
  String noiseScheduleFixed(String model) {
    return '$model 噪声调度固定为 karras';
  }

  @override
  String paramUnsupported(String model, String param) {
    return '$model 不支持「$param」';
  }

  @override
  String get batchLockedHires => '重绘放大开着时只能出 1 张:二段采样要按放大后的尺寸再跑一遍,显存吃不下一批。';

  @override
  String get refDisable => '停用此参考图';

  @override
  String refIndex(int index) {
    return '参考图 $index';
  }

  @override
  String switchModelTooltip(String model) {
    return '切换模型：$model';
  }

  @override
  String switchModelSemantics(String model) {
    return '切换模型，当前 $model';
  }

  @override
  String get descNai5Full => '最新旗舰模型 · 1471 token · NSFW';

  @override
  String get descNai5Medium => '最新旗舰 Medium 档 · 节约 40% 额度 · NSFW';

  @override
  String get descNai5Curated => '最新精选版 · 703 token · SFW';

  @override
  String get descNai45Full => 'V4.5 旧模型 · NSFW';

  @override
  String get descNai45Curated => 'V4.5 旧模型精选版 · SFW';

  @override
  String get descNai4Full => 'V4 旧模型 · NSFW';

  @override
  String get descNai4Curated => 'V4 旧模型精选版 · SFW';

  @override
  String positionHint(int w, int h) {
    return '$w×$h · 点按或拖动放置角色';
  }

  @override
  String get sizeMine => '我的';

  @override
  String get sizePhone => '手机';

  @override
  String get savePreset => '存为预设';

  @override
  String get overPixelLimit => '超出像素上限';

  @override
  String confirmSize(int w, int h) {
    return '确认 · $w×$h';
  }

  @override
  String get tierCostsAnlas => '消耗点数';

  @override
  String get tierOverLimit => '超出上限';

  @override
  String get shrinkToLimit => '缩到上限';

  @override
  String get shrinkToFree => '缩到免费';

  @override
  String get promptPresets => '提示词预设';

  @override
  String get promptPresetsHelp => '生成时自动拼进正/负提示词,不占用输入框。V5 与 4.5 各有一套档。';

  @override
  String get sectionSampling => '采样';

  @override
  String get sectionAdjust => '修正';

  @override
  String get freeUpTo28 => '≤28 免费';

  @override
  String get seedRandomTooltip => '每次随机 · 点击手填种子';

  @override
  String get seedManualTooltip => '手填种子 · 点击改为每次随机';

  @override
  String get managePresets => '管理预设';

  @override
  String get loopIntro => '按当前参数一张接一张地出图,种子留空就每张随机。中途出错会自动停下,也可以退到后台,进度在通知栏继续。';

  @override
  String get estimatedCost => '预估消耗';

  @override
  String costPerImageTotal(int cost, int total) {
    return '$cost/张 · 共 $total Anlas';
  }

  @override
  String costPerImage(int cost) {
    return '$cost Anlas/张';
  }

  @override
  String costEncodeExtra(int fee) {
    return ' + 编码 $fee';
  }

  @override
  String get infiniteLoopTitle => '无限循环会持续扣点';

  @override
  String infiniteLoopBody(int cost) {
    return '当前参数每张约 $cost Anlas,张数为无限——不点停止就会一直生成,退到后台也会继续。确定开始?';
  }

  @override
  String infiniteLoopBodyFee(int cost, int fee) {
    return '当前参数每张约 $cost Anlas(另首张含 $fee 点 Vibe 编码费),张数为无限——不点停止就会一直生成,退到后台也会继续。确定开始?';
  }

  @override
  String get generationBusy => '当前有生成进行中';

  @override
  String startLoop(String count) {
    return '开始循环 $count';
  }

  @override
  String get loopRunning => '循环生成中';

  @override
  String loopImageOf(int n, int total) {
    return '第 $n / $total 张';
  }

  @override
  String loopImage(int n) {
    return '第 $n 张';
  }

  @override
  String get loopStopping => '本张后停止';

  @override
  String get loopStopAfterThis => '停止(本张跑完后)';

  @override
  String get loopDone => '循环完成';

  @override
  String get loopAborted => '循环中止';

  @override
  String get generationFailed => '生成失败';

  @override
  String loopDoneText(int n) {
    return '已出 $n 张 · 点按查看';
  }

  @override
  String get queueDone => '队列完成';

  @override
  String get queuePaused => '队列暂停';

  @override
  String queueDoneText(int n) {
    return '共 $n 张 · 点按查看';
  }

  @override
  String queueLeftText(int n) {
    return '剩 $n 项';
  }

  @override
  String get delete => '删除';

  @override
  String get save => '保存';

  @override
  String get rename => '重命名';

  @override
  String get disable => '停用';

  @override
  String get edit => '编辑';

  @override
  String get view => '查看';

  @override
  String get close => '关闭';

  @override
  String get name => '名称';

  @override
  String get on => '开';

  @override
  String get off => '关';

  @override
  String get untitled => '未命名';

  @override
  String get sectionMain => '主体';

  @override
  String get sectionStyle => '画风';

  @override
  String get sectionCodex => '法典';

  @override
  String sectionN(int n) {
    return '分区 $n';
  }

  @override
  String get clearPositivePrompt => '清空正向提示词';

  @override
  String get clearPromptAndSections => '清空提示词和分区';

  @override
  String get inspirationTagMatch => '灵感标签匹配';

  @override
  String get inspirationTagMatchHint => '收藏始终只显示已加星的结果。';

  @override
  String get tagIntersection => '交集';

  @override
  String get tagUnion => '并集';

  @override
  String get librarySelectionOff => '不使用';

  @override
  String get librarySourcePriority => '拖动调整优先级，靠前的库优先';

  @override
  String get allExternalLibraries => '全部外部库';

  @override
  String get selectLibrarySource => '切换资料库';

  @override
  String get externalOcResetTags => '删除这个条目的本地标签修改后，将重新显示来源中的标签。';

  @override
  String get externalOcLibraries => '外部库';

  @override
  String get externalOcImportHint => '从网址或本地 JSON 添加角色库';

  @override
  String get externalOcUrl => '资料库网址';

  @override
  String get externalOcFile => '本地 JSON 文件';

  @override
  String get externalOcName => '显示名称（可选）';

  @override
  String get externalOcPassword => '访客口令（如需要）';

  @override
  String get externalOcConnect => '连接';

  @override
  String get externalOcRefresh => '更新连接';

  @override
  String get externalOcRemove => '移除此来源';

  @override
  String get externalOcSearch => '搜索角色、作者、形态或标签';

  @override
  String get externalOcImages => '形态图片';

  @override
  String get inspirationLibraryBlocklist => '灵感库黑名单';

  @override
  String blocklistCount(int n) {
    return '已屏蔽 $n 项';
  }

  @override
  String get blocklistBlocked => '已屏蔽';

  @override
  String get ocBlocklistHint => '外部 OC 库 · 勾选要隐藏的角色';

  @override
  String get blocklistUnavailable => '已不在目录中';

  @override
  String get blocklistUncredited => '未署名';

  @override
  String get deletePublishedBody => '将删除公共库条目和本地副本，无法撤销。';

  @override
  String get deleteFavoriteCopyTitle => '移除收藏？';

  @override
  String deleteFavoriteCopyBody(String name) {
    return '将移除「$name」的本地副本，公共库原作会保留。';
  }

  @override
  String deletePublishedNLine(int n) {
    return '已发布的 $n 项会同时从公共库和本地移除。';
  }

  @override
  String deleteFavoritesNLine(int n) {
    return '收藏的 $n 项将移除本地副本，公共库原作会保留。';
  }

  @override
  String get inspirationLibraryBlocklistHint => '公共库可按作者或条目屏蔽，外部库可按来源屏蔽角色或作者。';

  @override
  String get blockOcCharacter => '屏蔽此角色';

  @override
  String driveCounts(int local, int cloud) {
    return '本机 $local · 云端 $cloud';
  }

  @override
  String get driveSmartBackup => '智能合并备份';

  @override
  String get driveMergeHint =>
      '会合并电脑和云端各自新增的条目，并将云端新增或更新的内容带回电脑。两端都改了同一条时采用电脑版本。';

  @override
  String get driveReplaceTitle => '以本机覆盖所选云端内容';

  @override
  String get driveReplaceHint => '将用电脑当前内容替换所选分类的云端清单。仅在云端的条目会从新清单移除。';

  @override
  String get driveSyncChanged => '备份期间内容发生变化，请重试。';

  @override
  String get driveSyncInvalid => '备份缺少文件或内容校验失败，请检查后重试。';

  @override
  String get blockPublicStyle => '屏蔽此画风';

  @override
  String get blockOcAuthor => '屏蔽此作者';

  @override
  String get publicLibraryBlocklist => '公共库黑名单';

  @override
  String get publicLibraryBlocklistHint => '分别屏蔽角色和画风，可按作者或单个条目选择。';

  @override
  String get blockPublicAuthor => '屏蔽此作者的全部条目';

  @override
  String get searchPublicEntries => '搜索作者、名称或编号';

  @override
  String get inspirationLibrary => '灵感库';

  @override
  String get addSection => '添加分区';

  @override
  String get tapToEditPositive => '点击编辑正面提示词…';

  @override
  String get tapToEditNegative => '点击编辑负面提示词…';

  @override
  String get tapToEdit => '点击编辑…';

  @override
  String get exitMultiSelect => '退出多选';

  @override
  String selectedCount(int n) {
    return '已选 $n';
  }

  @override
  String get saveToInspiration => '存到灵感库';

  @override
  String get merge => '合并';

  @override
  String sectionsDeleted(int n) {
    return '已删除 $n 个分区';
  }

  @override
  String mergedInto(String name) {
    return '已合并到「$name」';
  }

  @override
  String get inspirationAllExist => '灵感库里都已有了';

  @override
  String inspirationSavedSkipped(int saved, int skipped) {
    return '已存 $saved 条到灵感库,$skipped 条已有';
  }

  @override
  String inspirationSaved(int saved) {
    return '已存 $saved 条到灵感库';
  }

  @override
  String inspirationAlreadyHas(String name) {
    return '灵感库里已有「$name」';
  }

  @override
  String get clearedPositivePrompt => '已清空正向提示词';

  @override
  String get clearedPromptAndSections => '已清空提示词和分区';

  @override
  String charactersFull(int cap, int dropped) {
    return '角色已满 $cap 个,$dropped 个没加进去';
  }

  @override
  String get disableKeepConfig => '停用(保留配置)';

  @override
  String get deleteSection => '删除分区';

  @override
  String deletedNamed(String name) {
    return '已删除「$name」';
  }

  @override
  String get deletePreset => '删除预设';

  @override
  String deletePresetBody(String name) {
    return '「$name」将被删除;若正在激活,回落到「无」。';
  }

  @override
  String get newPreset => '新建预设';

  @override
  String get viewPreset => '查看预设';

  @override
  String get editPreset => '编辑预设';

  @override
  String get presetPageIntro => '生成时会按指定位置拼入预设的正负提示词。内置预设为只读，右上角可新建预设。';

  @override
  String get presetGroupLegacy => '4.5 及更早';

  @override
  String get presetGroupDefault => '默认';

  @override
  String get noPrefix => '无前缀';

  @override
  String get placement => '拼接位置';

  @override
  String get placementStart => '开头';

  @override
  String get placementEnd => '末尾';

  @override
  String get emptyHint => '空…';

  @override
  String get presetName => '预设名称';

  @override
  String get defaultPresetReadOnly => '默认预设不可修改,可新建自定义预设替代。';

  @override
  String get positivePrefix => '正向前缀';

  @override
  String get positiveSuffix => '正向后缀';

  @override
  String get negativePrefix => '负向前缀';

  @override
  String stepsN(int n) {
    return '$n 步';
  }

  @override
  String get sampler => '采样器';

  @override
  String get noiseSchedule => '噪声调度';

  @override
  String get scheduler => '调度器';

  @override
  String applyRecipeTitle(String name) {
    return '套用「$name」的推荐参数?';
  }

  @override
  String get apply => '套用';

  @override
  String get dontApply => '不用';

  @override
  String recipeApplied(String name) {
    return '已套用「$name」的推荐参数';
  }

  @override
  String get more => '更多';

  @override
  String get refDefaultName => '参考图';

  @override
  String get refMutexVibePaused => '与 Vibe 互斥,已暂停 Vibe 参考';

  @override
  String get refMutexCharRefPaused => '与精确参考互斥,已暂停精确参考';

  @override
  String get refLibrary => '参考图库';

  @override
  String get importCharRef => '导入精确参考图';

  @override
  String filesImportFailed(int n) {
    return '$n 个文件无法导入';
  }

  @override
  String get nothingToImport => '没有可导入的内容';

  @override
  String get inactiveWhenInpainting => '重绘时不生效';

  @override
  String get vibeLibrary => 'Vibe 库';

  @override
  String get importVibe => '导入 Vibe 参考图';

  @override
  String get infoExtractedFixed => 'Info Extracted 信息提取(随编码固定)';

  @override
  String resolutionMatchedBase(int w, int h) {
    return '分辨率已按底图调整为 $w×$h';
  }

  @override
  String get removeBaseImage => '移除底图';

  @override
  String get changeBaseImage => '更换底图';

  @override
  String get selectBaseImage => '选择底图';

  @override
  String get cantReadRef => '无法读取该参考图';

  @override
  String get deleteRefImage => '删除参考图';

  @override
  String deleteRefsBody(int n) {
    return '将从库中删除选中的 $n 张(文件与缩略图一并移除),不可恢复。';
  }

  @override
  String get refImageName => '参考图名称';

  @override
  String deleteRefBody(String name) {
    return '「$name」将从图库移除(不影响已添加到生成面板的),不可恢复。';
  }

  @override
  String refsAdded(int n) {
    return '已入库 $n 张参考图';
  }

  @override
  String get charRefLibrary => '精确参考图库';

  @override
  String get searchName => '搜索名称…';

  @override
  String get noCharRefs => '还没有精确参考图';

  @override
  String get noMatchingRefs => '没有匹配的参考图';

  @override
  String get charRefLibraryHint => '在生成页导入参考图后会自动收藏到这里';

  @override
  String confirmSelectionN(int n) {
    return '确认选择 ($n)';
  }

  @override
  String get confirmSelection => '确认选择';

  @override
  String get defaultCanvas => '默认画布';

  @override
  String canvasN(int n) {
    return '画布 $n';
  }

  @override
  String get canvasCopySuffix => ' · 副本';

  @override
  String characterN(int n) {
    return '角色 $n';
  }

  @override
  String get switchCanvas => '切换画布';

  @override
  String currentCanvasSemantics(String name, int count) {
    return '当前画布：$name，共 $count 张';
  }

  @override
  String get renameCanvas => '重命名画布';

  @override
  String get canvasName => '画布名称';

  @override
  String get canvases => '画布';

  @override
  String get newCanvas => '新建画布';

  @override
  String get duplicateCurrent => '复制当前';

  @override
  String get history => '历史';

  @override
  String get defaultCanvasLocked => '默认画布，固定在最上面，不能删除或改名';

  @override
  String get noPromptYet => '尚未填写提示词';

  @override
  String get noCharacters => '无角色';

  @override
  String get previewOnlyNoImage => '没收到成图,只拿到了预览帧';

  @override
  String poolFull(int n) {
    return '同时最多 $n 条任务,等前面的出完再提交';
  }

  @override
  String get jobWaiting => '等待中';

  @override
  String get jobSaving => '保存中';

  @override
  String get noEligibleToken => '没有能接这一单的令牌(检查各令牌的参与条件)';

  @override
  String get naiTokenNotSet => '未设置 NovelAI 令牌';

  @override
  String generationFailedWith(String error) {
    return '生成失败:$error';
  }

  @override
  String rateLimitedRetryIn(int secs, int n, int total) {
    return '限流 · ${secs}s 后重试($n/$total)';
  }

  @override
  String rateLimitedRetryNow(int n, int total) {
    return '限流 · 立即重试($n/$total)';
  }

  @override
  String get shortRateLimited => '限流';

  @override
  String notifyImageOf(int n, int total) {
    return '第 $n/$total 张';
  }

  @override
  String notifyQueueOf(int n, int total) {
    return '队列 $n/$total';
  }

  @override
  String shortImages(int n) {
    return '$n 张';
  }

  @override
  String generatingCount(int n) {
    return '生成中 · $n 张';
  }

  @override
  String get generatingEllipsis => '生成中…';

  @override
  String generatingCountStep(int n, int step, int total) {
    return '生成中 · $n 张 ($step/$total)';
  }

  @override
  String generatingStep(int step, int total) {
    return '生成中 $step/$total';
  }

  @override
  String get noTokenCantEncode => '未设置令牌,无法编码';

  @override
  String get anlasAndQuota => '点数与额度';

  @override
  String get refresh => '刷新';

  @override
  String get subscriptionTier => '订阅档位';

  @override
  String get anlasPoints => 'Anlas 点数';

  @override
  String get refillRate => '回充速率';

  @override
  String imagesPerHour(String n) {
    return '$n 张 / 时';
  }

  @override
  String get timeToFull => '距充满';

  @override
  String get nai5Quota => 'NAI 5 额度';

  @override
  String nai5QuotaAccounts(int n) {
    return 'NAI 5 额度 · $n 号';
  }

  @override
  String get notProvided => '接口未下发';

  @override
  String get opusOnly => '仅 Opus';

  @override
  String aboutImages(String n) {
    return '约 $n 张';
  }

  @override
  String get quotaExhausted => '已用尽 · 免费尺寸图改扣 Anlas';

  @override
  String get quotaFull => '已充满';

  @override
  String quotaIn24h(String pct) {
    return '24 小时后 $pct%';
  }

  @override
  String aboutHours(int n) {
    return '约 $n 小时';
  }

  @override
  String aboutDays(String n) {
    return '约 $n 天';
  }

  @override
  String switchedToModel(String model) {
    return '已切换到 $model 模型';
  }

  @override
  String moduleOfProvider(String module, String provider) {
    return '「$module」是 $provider 的功能';
  }

  @override
  String moduleHidden(String module) {
    return '「$module」已在创作页模块里隐藏';
  }

  @override
  String importedPreset(String name) {
    return '预设 $name';
  }

  @override
  String vibesEncodingOnly(int n, String model) {
    return '$n 个 Vibe 仅编码,只在 $model 下可用';
  }

  @override
  String get importedToCreate => '已导入到创作页';

  @override
  String importedWith(String details) {
    return '已导入 · $details';
  }

  @override
  String setAsBaseImageRes(int w, int h) {
    return '已设为图生图底图 · 分辨率 $w×$h';
  }

  @override
  String get setAsBaseImage => '已设为图生图底图';

  @override
  String get addedVibeMutex => '已加入 Vibe · 与精确参考互斥,已暂停精确参考';

  @override
  String get addedVibe => '已加入 Vibe 参考';

  @override
  String get addedCharRefMutex => '已加入精确参考 · 与 Vibe 互斥,已暂停 Vibe';

  @override
  String get addedCharRef => '已加入精确参考';

  @override
  String get importReplace => '完全覆盖';

  @override
  String get importNewSection => '新建分区';

  @override
  String get importAppend => '额外添加';

  @override
  String get noParamsUseAsRef => '未在这张图里找到生成参数,仍可把它用作参考。';

  @override
  String get useImageAs => '把这张图用作';

  @override
  String get importToCreate => '导入到生成页';

  @override
  String promptOnlyCrossModel(String image, String current) {
    return '这是 $image 模型的图片,当前为 $current 模型,只能导入提示词。';
  }

  @override
  String promptOnlyUnknown(String source) {
    return '$source 图片在本机没有对应的模型,只能导入提示词。';
  }

  @override
  String partialCrossModel(String other, String current) {
    return '这张图用的是 $other 的模型,当前为 $current,仅能导入部分参数';
  }

  @override
  String get partialUnknown => '这张图用的模型本机没有,仅能导入部分参数';

  @override
  String foreignModel(String other) {
    return '这张图用的是 $other 的模型';
  }

  @override
  String get notLocalModel => '不是本机支持的模型';

  @override
  String get presetNeedPrompt => '需要先勾选正向或负向提示词';

  @override
  String presetStripSwitch(String name) {
    return '以上文本会从提示词里删掉,档位切成「$name」。';
  }

  @override
  String get presetStripKeep => '以上文本会从提示词里删掉,档位不变。';

  @override
  String get presetNoPositive => '(这一档不加正向文本)';

  @override
  String get autoConvertPrompt => '自动转换提示词格式';

  @override
  String get autoConvertPromptHint => '把 (tag:1.2) 转成 NovelAI 的 1.2::tag::';

  @override
  String noParamsSize(String size) {
    return '未找到生成参数 · $size';
  }

  @override
  String charactersBadge(int n) {
    return '$n 角色';
  }

  @override
  String copyWhat(String what) {
    return '复制$what';
  }

  @override
  String copiedWhat(String what) {
    return '已复制$what';
  }

  @override
  String get seed => '种子';

  @override
  String copiedSeed(String value) {
    return '已复制种子 $value';
  }

  @override
  String vibeParams(String strength, String ie) {
    return '强度 $strength · IE $ie';
  }

  @override
  String encodingOnlyParams(String params) {
    return '仅编码 · $params';
  }

  @override
  String get encodingOnlyUnknown => '仅编码 · 来源模型未知,无法导入';

  @override
  String get paramsOnlyCantImport => '仅有参数,无法导入';

  @override
  String get genSettings => '生成设置';

  @override
  String unsupportedParams(String params) {
    return '含当前版本不支持的参数($params),无法导入生成设置。';
  }

  @override
  String get importMode => '导入方式';

  @override
  String get emptyParen => '(空)';

  @override
  String get importSelected => '导入所选内容';

  @override
  String get useAsReference => '参考';

  @override
  String get unknownSource => '未知来源';

  @override
  String get fullMetadataTwoLine => '完整\n元数据';

  @override
  String get fullMetadata => '完整元数据';

  @override
  String get closeImport => '关闭导入';

  @override
  String get goToImportPanel => '去导入面板(导入参数 / 用作参考)';

  @override
  String get fileSize => '大小';

  @override
  String get format => '格式';

  @override
  String get source => '来源';

  @override
  String get copy => '复制';

  @override
  String get copied => '已复制';

  @override
  String get transparentBg => '透明背景';

  @override
  String get transparentBgHint =>
      '生成时自动添加 transparent background，不改动编辑器。关闭后手写的标签仍然生效。';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get alphaStraight => '直通 Straight';

  @override
  String get alphaPremultiplied => '预乘 Premultiplied';

  @override
  String get genParams => '生成参数';

  @override
  String vibeStrengthLabel(String v) {
    return '强度: $v';
  }

  @override
  String vibeExtractedLabel(String v) {
    return '提取: $v';
  }

  @override
  String get rawData => '原始数据';

  @override
  String get genInProgressWait => '生成进行中,请稍候';

  @override
  String get notAligned64Expand => '图片尺寸非 64 对齐,无法扩图';

  @override
  String get expandTooLarge => '扩图后尺寸过大,请缩小扩展范围';

  @override
  String get savedToInpaint => '已存入重绘';

  @override
  String get censorNothingFound => '没检测到需要打码的区域';

  @override
  String censorDetected(int n) {
    return '检测到 $n 处,已预填';
  }

  @override
  String censorDetectFailed(String error) {
    return '自动识别失败: $error';
  }

  @override
  String get censorColor => '打码颜色';

  @override
  String get paintCensorFirst => '先涂抹要打码的区域';

  @override
  String get censoredSaved => '已打码并存入图库';

  @override
  String censorFailed(String error) {
    return '打码失败: $error';
  }

  @override
  String inpaintNeedNai(String model) {
    return '$model 模型不支持重绘,请先切回 NovelAI 模型';
  }

  @override
  String get dragEdgesFirst => '先拖动边缘扩展画布';

  @override
  String get paintInpaintFirst => '先用画笔涂抹要重绘的区域';

  @override
  String get noPaintInBox => '黄框内没有涂抹区域';

  @override
  String get paintOutsideBox => '黄框外还有涂抹,拉大黄框或分两次重绘';

  @override
  String get sendTooLarge => '发送尺寸过大,请开启「局部」缩小范围';

  @override
  String get notAligned64UseRegion => '图片尺寸非 64 对齐,请使用「局部」模式';

  @override
  String get tabExpand => '扩图';

  @override
  String get tabCensor => '打码';

  @override
  String get toolOffset => '偏位';

  @override
  String get toolRegion => '局部';

  @override
  String get censorBlock => '块';

  @override
  String get censorColorShort => '颜色';

  @override
  String get saveMask => '保存遮罩';

  @override
  String get saveExpand => '保存扩图';

  @override
  String get autoDetect => '自动识别';

  @override
  String get detecting => '识别中…';

  @override
  String get savingEllipsis => '保存中…';

  @override
  String get mosaicBlock => '马赛克块';

  @override
  String get expandSize => '扩图尺寸';

  @override
  String get widthShort => '宽';

  @override
  String get heightShort => '高';

  @override
  String expandHint(int w, int h) {
    return '原图 $w×$h,增量对称分配到两侧(64 对齐)';
  }

  @override
  String get censorMosaic => '马赛克';

  @override
  String get censorSolid => '纯色';

  @override
  String get colorBlack => '黑';

  @override
  String get colorDarkGray => '深灰';

  @override
  String get colorLightGray => '浅灰';

  @override
  String get colorWhite => '白';

  @override
  String weightGroupInfo(String group, String total) {
    return '处于权重组 ×$group · 合计 ×$total';
  }

  @override
  String weightGroupOnly(String group) {
    return '处于权重组 ×$group';
  }

  @override
  String get selectWholeGroup => '选中整组';

  @override
  String get sdWeightConvert => 'SD 权重语法 · 点击转换为 NAI 格式';

  @override
  String get sdWeightConvertShort => 'SD 权重语法 · 转成 NAI';

  @override
  String get weight => '权重';

  @override
  String get clearWeight => '清除权重';

  @override
  String get clearWeightShort => '清除权重';

  @override
  String get related => '关联';

  @override
  String get disableTag => '禁用';

  @override
  String get tagLabel => '标签';

  @override
  String get tagCopied => '已复制标签';

  @override
  String get cantOpenBrowser => '无法打开浏览器';

  @override
  String get tapPlusToMove => '点击加号移动';

  @override
  String selectedItems(int n) {
    return '已选 $n 项';
  }

  @override
  String get tapTagsToSelect => '点词条可多选';

  @override
  String get extractAsSection => '提取为新分区';

  @override
  String foldSegment(int n) {
    return '折叠段 · $n 个标签';
  }

  @override
  String get expand => '展开';

  @override
  String get collapse => '收起';

  @override
  String get overall => '整体';

  @override
  String get move => '移动';

  @override
  String get editorSettings => '编辑器设置';

  @override
  String get settingDisplay => '显示';

  @override
  String get showTranslations => '显示注释翻译';

  @override
  String get showTranslationsDesc => '在词条下方以小字标注中文翻译';

  @override
  String get weightHighlight => '权重高亮';

  @override
  String get weightHighlightDesc => '加权 / 降权词条按强度显示红 / 蓝色';

  @override
  String get textFontSize => '文本字号';

  @override
  String get textFontSizeDesc => '文本模式下的文本显示大小';

  @override
  String get chipFontSize => '芯片字号';

  @override
  String get chipFontSizeDesc => '芯片模式下的芯片显示大小';

  @override
  String get settingCompletion => '补全';

  @override
  String get enableCompletion => '启用补全提示';

  @override
  String get enableCompletionDesc => '输入时在底部给出标签补全建议';

  @override
  String get entitySuggestions => '实体建议';

  @override
  String get entitySuggestionsDesc => '补全中包含画师 / 角色 / OC / 作品';

  @override
  String get autoComma => '选词自动补逗号';

  @override
  String get autoCommaDesc => '选中补全后自动加「, 」,方便连打下一枚';

  @override
  String get settingTagBar => '词条栏';

  @override
  String get enableTagPanel => '启用标签面板';

  @override
  String get enableTagPanelDesc => '光标停在词条上时显示权重与操作栏';

  @override
  String get weightStep => '权重步进';

  @override
  String get weightStepDesc => '数值 +/− 每步的调整量';

  @override
  String get kindArtist => '画师';

  @override
  String get kindWork => '作品';

  @override
  String get kindTag => '标签';

  @override
  String get completionResults => '补全结果';

  @override
  String itemsCount(int n) {
    return '$n 项';
  }

  @override
  String get byHeat => '热度';

  @override
  String get wikiMissing => '没拿到 Wiki 摘要,可再点一次或前往 Danbooru 查看。';

  @override
  String get loadingWiki => '加载 Wiki…';

  @override
  String aliases(String list) {
    return '别名: $list';
  }

  @override
  String wikiLinkCopied(String url) {
    return '已复制 Wiki 链接:$url';
  }

  @override
  String unfavorited(String tag) {
    return '已取消收藏「$tag」';
  }

  @override
  String get noFavorites => '暂无收藏';

  @override
  String get modeText => '文本';

  @override
  String get modeChips => '芯片';

  @override
  String get positiveShort => '正面';

  @override
  String get negativeShort => '负面';

  @override
  String get translateFailed => '翻译失败,稍后再试';

  @override
  String copiedItems(int n) {
    return '已复制 $n 项';
  }

  @override
  String get cantExtractFold => '所选和折叠连在一起,没法提取';

  @override
  String extractedTo(String name) {
    return '已提取到「$name」';
  }

  @override
  String get editorInputHint => '点击输入标签,可输入中文自动触发翻译与联想';

  @override
  String get translating => '翻译中…';

  @override
  String querying(String q) {
    return '查询「$q」…';
  }

  @override
  String noMatchAddTag(String q) {
    return '无匹配 · 点此把「$q」加为新标签';
  }

  @override
  String get workNote => '点骰子随机抽一个角色';

  @override
  String get translateToEnglish => '翻译为英文';

  @override
  String get chipInputHint => '输入标签,可输入中文自动翻译';

  @override
  String get addMore => '继续添加…';

  @override
  String get saveAndBack => '保存并返回';

  @override
  String get localLibrary => '本地库';

  @override
  String get untitledVibe => '未命名 Vibe';

  @override
  String get favorites => '收藏';

  @override
  String get vibeNoEncodingForModel => '该 Vibe 无当前模型的编码,无法使用';

  @override
  String get cantReadVibe => '无法读取该 Vibe 文件';

  @override
  String ingestVibes(int n) {
    return '$n 条 Vibe';
  }

  @override
  String ingestImages(int n) {
    return '$n 张图';
  }

  @override
  String ingestFailed(int n) {
    return '$n 个失败';
  }

  @override
  String importDone(String details) {
    return '导入完成:$details';
  }

  @override
  String get deleteVibe => '删除 Vibe';

  @override
  String deleteVibesBody(int n) {
    return '将从库中删除选中的 $n 条 Vibe(文件与缩略图一并移除),不可恢复。';
  }

  @override
  String deleteVibeBody(String name) {
    return '「$name」将从库中删除(文件与缩略图一并移除),不可恢复。';
  }

  @override
  String vibesExported(int n) {
    return '已导出 $n 条 Vibe';
  }

  @override
  String exportedName(String name) {
    return '已导出 $name';
  }

  @override
  String exportFailed(String error) {
    return '导出失败:$error';
  }

  @override
  String get batchAddTag => '批量添加标签';

  @override
  String get tagNameHint => '标签名,如 风景';

  @override
  String tagAddedToN(int n, String tag) {
    return '已为 $n 条添加标签「$tag」';
  }

  @override
  String get addedToGenerate => '已添加到生成';

  @override
  String get alreadyInGenerate => '已在生成面板中';

  @override
  String get notAvailableYet => '暂未开放';

  @override
  String get vibeManager => 'Vibe 管理器';

  @override
  String get importLabel => '导入';

  @override
  String get importVibeFile => '导入 Vibe 文件';

  @override
  String get searchNameOrTag => '搜索名称或标签…';

  @override
  String localCount(int n) {
    return '本地 · $n';
  }

  @override
  String get publicLibrary => '公共库';

  @override
  String get all => '全部';

  @override
  String get manageTags => '管理标签';

  @override
  String get noLocalVibes => '暂无本地 Vibe';

  @override
  String get noMatchingVibes => '没有匹配的 Vibe';

  @override
  String get tapPlusToImport => '点击右上角 + 导入';

  @override
  String get publicVibeUnavailable => '公共 Vibe 库暂未开放';

  @override
  String get bundle => '打包';

  @override
  String get notEncoded => '未编码';

  @override
  String needsModels(String models) {
    return '需 $models';
  }

  @override
  String get detailsAndParams => '详情与参数';

  @override
  String get editTags => '编辑标签';

  @override
  String get publishToPublic => '发布到公共';

  @override
  String get export => '导出';

  @override
  String get noTagsYetBelow => '还没有标签,在下方输入新建。';

  @override
  String get newTagHint => '新建标签,如 风景';

  @override
  String tagExists(String name) {
    return '标签「$name」已存在';
  }

  @override
  String get renameTag => '重命名标签';

  @override
  String get deleteTag => '删除标签';

  @override
  String deleteTagBody(String tag) {
    return '标签「$tag」将从所有 Vibe 上移除(不删除 Vibe 本身)。';
  }

  @override
  String get newLabel => '新建';

  @override
  String get noTagsYetHint => '还没有标签\n在上方输入框新建,或在某条 Vibe 的「编辑标签」里新建';

  @override
  String get vibeNoImageOrEncoding => '该 Vibe 没有可用的图片或编码';

  @override
  String get encodingOnlyNoImage => '仅编码(无原图)';

  @override
  String get defaultStrength => 'Strength 默认强度';

  @override
  String get defaultInfoExtracted => 'Info Extracted 默认信息提取';

  @override
  String get ieFixedNoImage => 'Info Extracted 随编码固定,无原图不可调整。';

  @override
  String get addToGenerate => '添加到生成';

  @override
  String get encodings => '编码';

  @override
  String get checking => '检查中…';

  @override
  String encodedN(int n) {
    return '已编码 $n';
  }

  @override
  String get clearAllCharacters => '清空全部角色';

  @override
  String get characterLibrary => '角色库';

  @override
  String get clearAllCharactersQ => '清空全部角色?';

  @override
  String get clearAllCharactersBody => '将移除所有角色及其配置,此操作不可撤销。';

  @override
  String replaceCharQ(String name) {
    return '替换「$name」?';
  }

  @override
  String replaceCharBody(String name) {
    return '提示词将换成「$name」的。';
  }

  @override
  String get replace => '替换';

  @override
  String get deleteCharacter => '删除角色';

  @override
  String setCharPosition(String pos) {
    return '设置角色位置：$pos';
  }

  @override
  String get tapToEditPrompt => '点击编辑提示词…';

  @override
  String get pickFromCharLibrary => '从角色库选';

  @override
  String get swapCharacter => '换角色';

  @override
  String get canvasSingular => '画布';

  @override
  String canvasHistoryTitle(String name) {
    return '$name · 历史';
  }

  @override
  String get noHistoryYet => '这张画布还没有出过图';

  @override
  String get restoreThisVersion => '恢复到这版';

  @override
  String get duplicateAsNewCanvas => '复制为新画布';

  @override
  String get duplicatedAsNewCanvas => '已复制为新画布';

  @override
  String restoredTo(String time) {
    return '已恢复到 $time 的版本';
  }

  @override
  String imagesN(int n) {
    return '$n 张';
  }

  @override
  String get noPrompt => '没有提示词';

  @override
  String get negChanged => '负面有改动';

  @override
  String charsChange(int a, int b) {
    return '角色 $a→$b';
  }

  @override
  String get addedBaseImage => '加了底图';

  @override
  String get removedBaseImage => '去掉底图';

  @override
  String get addedInpaint => '加了重绘';

  @override
  String get removedInpaint => '去掉重绘';

  @override
  String stepsChange(int a, int b) {
    return '$a→$b 步';
  }

  @override
  String get paramsChanged => '参数有改动';

  @override
  String dateYesterday(String time) {
    return '昨天 $time';
  }

  @override
  String dateMonthDay(String month, int day, String time) {
    return '$month月$day日 $time';
  }

  @override
  String dateYearMonthDay(int year, String month, int day, String time) {
    return '$year年$month月$day日 $time';
  }

  @override
  String get tabCreate => '创作';

  @override
  String get gallery => '图库';

  @override
  String get tabInspiration => '灵感';

  @override
  String get tabProfile => '我的';

  @override
  String get setTokenFirst => '请先在「我的」页设置 NovelAI API Token';

  @override
  String get goToSettings => '去设置';

  @override
  String savedToAlbum(String name) {
    return '新图片已保存到「$name」';
  }

  @override
  String get viewAfterEditing => '结束编辑后可查看新图片';

  @override
  String get imageDeleted => '这张图片已被删除';

  @override
  String get keyWiped => '已存的 Key 被系统清掉了,重新添加后不会再丢';

  @override
  String get goToAdd => '去添加';

  @override
  String get allImages => '全部图片';

  @override
  String get albums => '相册';

  @override
  String get noAlbums => '没有相册';

  @override
  String get selectImage => '选择图片';

  @override
  String get pickFromFiles => '从文件选';

  @override
  String get noImages => '没有图片';

  @override
  String okCount(int n) {
    return '确定 ($n)';
  }

  @override
  String get limitedPhotoAccess => '仅可访问部分图片';

  @override
  String get adjust => '调整';

  @override
  String get needPhotoPermission => '需要相册访问权限';

  @override
  String get recheck => '重新检查';

  @override
  String get enterNumber => '请输入数字';

  @override
  String outOfRange(String range) {
    return '超出范围 $range';
  }

  @override
  String rangeHint(String range) {
    return '范围 $range';
  }

  @override
  String rangeStepHint(String range, String step) {
    return '范围 $range · 步长 $step';
  }

  @override
  String overwriteConflicts(int n) {
    return '其中 $n 条覆盖本地同 id';
  }

  @override
  String mergeWithConflicts(int n) {
    return '按 id 合并:同 id 覆盖($n 条),其余新增;本地独有的条目保留。';
  }

  @override
  String get mergeNoLoss => '按 id 合并:本地已有的条目一个都不会丢。';

  @override
  String get clearSelection => '取消选择';

  @override
  String get closeMenu => '关闭菜单';

  @override
  String floatCardsColor(String color) {
    return '浮卡 $color';
  }

  @override
  String get colorBlue => '蓝';

  @override
  String get colorOrange => '橙';

  @override
  String get colorPink => '粉';

  @override
  String get colorPurple => '紫';

  @override
  String get colorGreen => '绿';

  @override
  String get colorGold => '金';

  @override
  String get colorLightBlue => '浅蓝';

  @override
  String get inspirationCategoryBar => '灵感分类栏';

  @override
  String get inspirationCategoryBarHint => '分类放不下时，可收入更多菜单，或用滚轮和箭头横向浏览。';

  @override
  String get categoryMoreMenu => '更多菜单';

  @override
  String get categoryHorizontalScroll => '横向滚动';

  @override
  String get categoryScrollBack => '向前浏览分类';

  @override
  String get categoryScrollForward => '向后浏览分类';

  @override
  String get floatingPalette => '浮卡主题';

  @override
  String get materialPalette => 'Material 种子色';

  @override
  String get colorSakura => '樱浅粉';

  @override
  String get colorBlush => '甜桃粉';

  @override
  String get colorPeachApricot => '蜜桃杏';

  @override
  String get colorPeachPink => '蜜桃粉';

  @override
  String get colorIceCyan => '冰晴青';

  @override
  String get colorIceBlue => '冰雾蓝';

  @override
  String get colorCreamGold => '奶霜金';

  @override
  String get colorLilac => '淡丁香';

  @override
  String get colorMint => '薄荷青';

  @override
  String get colorLatte => '奶茶杏';

  @override
  String get colorSeedRed => '红';

  @override
  String get colorSeedPlum => '梅';

  @override
  String get colorSeedIndigo => '靛';

  @override
  String get colorSeedBrown => '棕';

  @override
  String get colorSeedGrey => '灰';

  @override
  String get colorTeal => '青';

  @override
  String get switchedToFloat => '已换成浮卡,可在「外观与触感」换回';

  @override
  String get switchBack => '换回';

  @override
  String get tryNewTheme => '试试新主题？';

  @override
  String get newThemeBody => '全新外观上线啦!卡片更清爽,挑个喜欢的吧~';

  @override
  String get later => '以后再说';

  @override
  String get tryIt => '试试';

  @override
  String get backup => '备份';

  @override
  String get about => '关于';

  @override
  String get accountAccess => '账号与接入';

  @override
  String get extendedAccessTitle => '扩展接入';

  @override
  String get extendedAccessEnabled => '已显示扩展接入，可在「账号与接入」中授权。';

  @override
  String get hideExtendedAccess => '关闭扩展接入';

  @override
  String get hideExtendedAccessBody => '关闭后使用直连生成。已保存的授权可在重新开启后使用。';

  @override
  String get directAccountSummary => 'NovelAI 令牌与补全来源';

  @override
  String get chooseFreeOrCustomEndpoint => '可以选择可用的免费模型，或添加自己的模型接口。';

  @override
  String get modelUnavailableOnRoute => '这个模型无法用于当前生成方式。';

  @override
  String get noExternalLibrariesToManage => '暂无可管理的外部库';

  @override
  String get accountAccessSub => 'Token 与 Bot 授权';

  @override
  String get stats => '统计';

  @override
  String get statsSub => '用量 · 钱包 · 全平台统计';

  @override
  String get promptPresetsSub => '正负面提示词模板';

  @override
  String get genSettingsSub => '自动重试 · 功能模块 · 默认保存';

  @override
  String get toolbox => '工具箱';

  @override
  String get toolboxSub => '权重转换 · 图片元数据';

  @override
  String get appearanceHaptics => '外观与触感';

  @override
  String get appearanceSub => '主题配色 · 振动反馈';

  @override
  String get storage => '存储管理';

  @override
  String get storageSub => '空间占用与清理';

  @override
  String get themeMode => '深浅模式';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get themeColor => '主题色';

  @override
  String get bottomNav => '底部导航';

  @override
  String get showAssistant => '显示 AI 助手';

  @override
  String get showAssistantSub => '关掉后底栏不再显示 AI 入口';

  @override
  String get createPage => '创作页';

  @override
  String get compactCharCards => '紧凑角色卡';

  @override
  String get haptics => '触感';

  @override
  String get hapticFeedback => '振动反馈';

  @override
  String get galleryPicker => '图库选择器';

  @override
  String get inApp => '应用内';

  @override
  String get system => '系统';

  @override
  String get beta => '内测';

  @override
  String get version => '版本';

  @override
  String get dataResources => '数据与资源';

  @override
  String get codexSource => '法典图鉴';

  @override
  String get offlineDict => '离线补全词库';

  @override
  String get zhSearch => '中文搜词与译名';

  @override
  String get imageGen => '图像生成';

  @override
  String get censorModel => '自动打码模型';

  @override
  String get community => '交流';

  @override
  String get qqGroup => 'QQ 交流群';

  @override
  String get guide => '引导';

  @override
  String get userManual => '使用手册';

  @override
  String get reviewGuide => '重新查看引导';

  @override
  String get legal => '法律';

  @override
  String get sourceCode => '源码';

  @override
  String get license => '开源协议';

  @override
  String get thirdPartyLicenses => '第三方许可';

  @override
  String disclaimer(String app) {
    return '$app 是第三方客户端,与 NovelAI 官方无关联。图像由 NovelAI 生成,账号与生成内容产生的一切责任由使用者承担。';
  }

  @override
  String qqCopied(String id) {
    return '已复制群号 $id';
  }

  @override
  String get cantOpenBrowserShort => '打不开浏览器';

  @override
  String get appTagline => 'NovelAI 移动创作端';

  @override
  String get desktopAppTagline => 'NovelAI 桌面创作端';

  @override
  String get quickPickerHint => '单击或拖选卡片，右键查看提示词。按选择顺序加入。';

  @override
  String get quickPickerWheelHint => 'Shift + 滚轮横向浏览已选条目';

  @override
  String get quickPickerCodexHint => '从收藏的法典词条中选择';

  @override
  String legaleseBody(String app) {
    return '本程序是自由软件,依据 GNU GPL v3 或更新版本分发。分发本程序是希望它有用,但不作任何担保。\n\n$app 是第三方客户端,与 NovelAI 官方无关联。';
  }

  @override
  String get noUpdateInfo => '暂无更新信息';

  @override
  String get onLatestVersion => '已是最新版本';

  @override
  String get checkFailed => '检查失败';

  @override
  String newVersion(String v) {
    return '新版本 $v';
  }

  @override
  String get upToDate => '已是最新';

  @override
  String get checkUpdates => '检查更新';

  @override
  String currentVersion(String v) {
    return '当前 $v';
  }

  @override
  String get downloadOnGithub => '去 GitHub 下载';

  @override
  String get ghRateLimited => 'GitHub 查询次数已达上限,请稍后再试';

  @override
  String updateHttpFailed(int code) {
    return '检查更新失败(HTTP $code)';
  }

  @override
  String get updateBadFormat => '更新信息格式异常';

  @override
  String get updateTimeout => '检查更新超时,请检查网络后重试';

  @override
  String get cantReachGithub => '连不上 GitHub,请检查网络后重试';

  @override
  String get updateFailed => '检查更新失败,请稍后重试';

  @override
  String get weightConverter => '权重转换';

  @override
  String get imageMetadata => '图片元数据';

  @override
  String get enterOverwritePrompt => '先填要覆写的提示词';

  @override
  String get noPhotoPermission => '未获相册权限';

  @override
  String savedToPhotos(int n) {
    return '已保存 $n 张到相册';
  }

  @override
  String savedToPhotosFailed(int saved, int failed) {
    return '已保存 $saved 张 · $failed 张失败';
  }

  @override
  String get selectAll => '全选';

  @override
  String get deselectAll => '取消全选';

  @override
  String get addImages => '添加图片';

  @override
  String get metadataToolIntro => '查看生成参数 · 批量清除或覆写元数据';

  @override
  String get overwritePromptHint => '要覆写进图片的提示词…';

  @override
  String get clearMeta => '清除';

  @override
  String get overwrite => '覆写';

  @override
  String saveToPhotosN(int n) {
    return '存相册 ($n)';
  }

  @override
  String get imageInfo => '图片信息';

  @override
  String noMetadataFor(String name) {
    return '$name · 未识别到元数据';
  }

  @override
  String get promptImported => '已导入提示词';

  @override
  String get stripLora => '去 Lora';

  @override
  String get convert => '转换';

  @override
  String get importPrompt => '导入提示词';

  @override
  String get copyResult => '复制结果';

  @override
  String get genNotify => '生成通知';

  @override
  String get streamingGen => '流式生成';

  @override
  String get straightAlpha => '透明图直通 Alpha';

  @override
  String get keepImageFormat => '保持图片格式';

  @override
  String get autoRetry => '限流后自动重试';

  @override
  String get retryDelay => '重试间隔';

  @override
  String secondsN(int n) {
    return '$n 秒';
  }

  @override
  String get immediately => '立即';

  @override
  String get unitSeconds => '秒';

  @override
  String get retryCount => '重试次数';

  @override
  String timesN(int n) {
    return '$n 次';
  }

  @override
  String get unitTimes => '次';

  @override
  String get galleryDefaultSave => '图库默认保存';

  @override
  String get createPageModules => '创作页模块';

  @override
  String modulesOn(int on, int total) {
    return '已开 $on/$total';
  }

  @override
  String get pngLossless => 'PNG 无损';

  @override
  String get jpgLossy => 'JPG 有损';

  @override
  String get rawMetadata => '原始元数据';

  @override
  String get compressQuality => '压缩质量';

  @override
  String get compressQualityDialog => '压缩质量(10~100)';

  @override
  String get customPrompt => '自定义提示词';

  @override
  String get customMetadata => '自定义元数据';

  @override
  String get toolboxMetadataSource => '使用「工具箱 → 图片元数据 → 导出模板」中选中的模板';

  @override
  String get customPromptHint => '写入图片的提示词(其余参数清除)…';

  @override
  String get notSet => '未设置';

  @override
  String get catCache => '缓存文件';

  @override
  String get catVibeEnc => 'Vibe 编码缓存';

  @override
  String get catModels => '超分模型(遗留)';

  @override
  String get catTagPrev => '灵感预览图';

  @override
  String get catGallery => '图库作品';

  @override
  String get catCharLib => '精确参考库';

  @override
  String get actClean => '清理';

  @override
  String freedSize(String size) {
    return '已释放 $size';
  }

  @override
  String get nothingToClean => '没有可清理的内容';

  @override
  String cleanFailed(String error) {
    return '清理失败: $error';
  }

  @override
  String get clearTagPreviews => '清空灵感预览图';

  @override
  String get clearTagPreviewsBody =>
      '将删除本机生成的条目预览图,并从条目上摘除引用;条目本身与提示词不受影响,预览需重新生成。';

  @override
  String clearTagPreviewsBodyN(int n) {
    return '将删除本机生成的 $n 张条目预览图,并从条目上摘除引用;条目本身与提示词不受影响,预览需重新生成。';
  }

  @override
  String get clearAllAlbums => '清空全部相册数据';

  @override
  String get clearAllAlbumsBody => '将删除全部作品、参数快照和自建相册及封面，不可恢复。已保存到系统相册的图片不受影响。';

  @override
  String clearAllAlbumsBodyN(int n) {
    return '将删除全部 $n 张作品、参数快照和自建相册及封面，不可恢复。已保存到系统相册的图片不受影响。';
  }

  @override
  String get clearEncodingCache => '清空编码缓存';

  @override
  String get clearEncodingCacheBody =>
      '清空后,下次用这些图生成时需重新编码;直连线路每张图约扣 2 Anlas。不影响 Vibe 库文件本身。';

  @override
  String get clearVibeLib => '清空 Vibe 库';

  @override
  String get clearVibeLibBody => '将删除库内全部文件(原图 / 缩略图 / 已存编码),不可恢复。';

  @override
  String clearVibeLibBodyN(int n) {
    return '将删除库内全部 $n 个文件(原图 / 缩略图 / 已存编码),不可恢复。';
  }

  @override
  String get clearCharRefLib => '清空精确参考库';

  @override
  String get clearCharRefLibBody => '将删除库内全部文件,不可恢复。图库作品里的参数快照不受影响。';

  @override
  String clearCharRefLibBodyN(int n) {
    return '将删除库内全部 $n 个文件,不可恢复。图库作品里的参数快照不受影响。';
  }

  @override
  String get deleteUpscaleModels => '删除超分模型';

  @override
  String deleteUpscaleModelsBody(String size) {
    return '本地超分功能已下线,这 $size 模型文件已经用不上了,删掉不会少任何功能。';
  }

  @override
  String get rescan => '重新扫描';

  @override
  String get autoCleanLimits => '自动清理上限';

  @override
  String get cleanable => '可清理';

  @override
  String get totalUsage => '总占用';

  @override
  String otherSize(String size) {
    return '其他 $size';
  }

  @override
  String get unitImages => '张';

  @override
  String get unitItems => '条';

  @override
  String capOf(String label) {
    return '$label上限';
  }

  @override
  String get noLimit => '无上限';

  @override
  String accountsCount(int n) {
    return '$n 账号';
  }

  @override
  String get tokenNeededHint => '直连生成需要你自己的 NovelAI 令牌,仅加密存储在本机';

  @override
  String tokensNoneJoined(int n) {
    return '存了 $n 把,但一把都没参与生成';
  }

  @override
  String get manageTokens => '管理令牌';

  @override
  String get naiProxy => '代理访问 NovelAI';

  @override
  String get naiProxyHint => '经 Cloudflare 转发,无法访问官网时开启';

  @override
  String get queryingAccount => '查询账户状态…';

  @override
  String quotaPct(int pct) {
    return '额度 $pct%';
  }

  @override
  String get statusSaved => '已保存';

  @override
  String get genMethod => '生成方式';

  @override
  String get directToken => 'API Token';

  @override
  String get useBotAccount => '使用 Bot 账户';

  @override
  String get tokenMissing => '尚未保存 Token,当前无法生成';

  @override
  String get useOwnAccount => '使用你的 NovelAI 账户生成图片';

  @override
  String get notSubscribed => '未订阅';

  @override
  String get tokenCopied => '已复制令牌';

  @override
  String get deleteToken => '删除令牌';

  @override
  String deleteTokenBody(String name) {
    return '将从本机删除「$name」,直连能同时出的张数也会少一路。';
  }

  @override
  String get tokenManage => '令牌管理';

  @override
  String maxTokens(int n) {
    return '最多 $n 把';
  }

  @override
  String get addToken => '添加令牌';

  @override
  String get noTokensYet => '还没有令牌';

  @override
  String get multiTokenHint => '存多把可以同时出多张 —— NAI 按账号限流,一把只能跑一条';

  @override
  String get primaryAccount => '主账号';

  @override
  String get copyToken => '复制令牌';

  @override
  String get primaryAlwaysOn => '生成与点数都用它,不可关闭';

  @override
  String get joinFree => '参与免费生成';

  @override
  String get joinPaid => '参与点数生成';

  @override
  String get thirdPartyNoStatus => '第三方接口未提供账户状态';

  @override
  String get tokenExpired => '令牌已失效';

  @override
  String get statusQueryFailedRetry => '状态查询失败,点按重试';

  @override
  String maxTokensSaved(int n) {
    return '最多保存 $n 把令牌';
  }

  @override
  String loginFailed(String error) {
    return '登录失败:$error';
  }

  @override
  String get urlNeedsHttp => '请填 http:// 或 https:// 开头的接口地址';

  @override
  String get pasteToken => '粘贴令牌';

  @override
  String get emailLogin => '邮箱登录';

  @override
  String get thirdParty => '第三方';

  @override
  String get thirdPartyApi => '第三方接口';

  @override
  String get loginAndAdd => '登录并添加';

  @override
  String get tokenWhere =>
      'NovelAI 网站 → User Settings → Account → Get Persistent API Token。';

  @override
  String get needNaiAccess => '直连生成需要你的网络可以访问 NovelAI 官网。';

  @override
  String get sentenceJoin => '';

  @override
  String get pasteTokenHint => '粘贴 pst-… 令牌或网页 eyJ… JWT';

  @override
  String get paste => '粘贴';

  @override
  String get show => '显示';

  @override
  String get hide => '隐藏';

  @override
  String get storedEncryptedLocal => '仅加密存储在本机';

  @override
  String get apiKey => '接口 key';

  @override
  String get passwordLocalHint =>
      '密码只在本机参与密钥计算,不上传也不保存;登录得到 30 天有效的令牌,到期前 App 会自动换新。';

  @override
  String get email => '邮箱';

  @override
  String get password => '密码';

  @override
  String get formatNai => 'NovelAI 格式';

  @override
  String get formatNaiHint => 'NovelAI 接口格式：/ai/generate-image';

  @override
  String get formatOpenai => 'OpenAI 格式';

  @override
  String get formatOpenaiHint => 'OpenAI 接口格式：/v1/chat/completions';

  @override
  String get naiAccountLogin => 'NovelAI 账号登录';

  @override
  String get login => '登录';

  @override
  String get tokenInvalid => '令牌无效';

  @override
  String get accountQueryFailedRetry => '账户状态查询失败,点按重试';

  @override
  String networkError(String error) {
    return '网络错误:$error';
  }

  @override
  String get wrongCredentials => '邮箱或密码错误';

  @override
  String loginHttpFailed(int code) {
    return '登录失败(HTTP $code)';
  }

  @override
  String get loginNoToken => '登录响应缺少 accessToken';

  @override
  String get getStarted => '开始使用';

  @override
  String get enableNotifications => '开启通知';

  @override
  String get next => '下一步';

  @override
  String get notNow => '暂不开启';

  @override
  String get skipForNow => '暂时跳过';

  @override
  String get welcomeTitle => '欢迎使用 Plana';

  @override
  String get featEditor => '全屏提示词编辑器';

  @override
  String get featGallery => '图库留参数,随时复现';

  @override
  String get featTools => 'Vibe · 参考 · 重绘 · 超分';

  @override
  String get appearanceColors => '外观配色';

  @override
  String get accessMethod => '生成接入方式';

  @override
  String get subscriptionRequired => '必须拥有官方或中转订阅才能进行生成';

  @override
  String get directNaiToken => '官方订阅';

  @override
  String get official => '官方';

  @override
  String get noTokenUseLogin => '没有令牌?用邮箱密码登录';

  @override
  String get notifyTitle => '生成进度通知';

  @override
  String get notifyDesc => '开启后可接收生成进度及完成通知,Android 16+ 支持灵动岛显示';

  @override
  String get allDone => '全部完成';

  @override
  String get channelProgress => '生成进度';

  @override
  String get channelProgressDesc => '生成期间的常驻进度条(静默)';

  @override
  String get channelDone => '生成完成';

  @override
  String get channelDoneDesc => '出图 / 队列 / 循环结束时提醒一次';

  @override
  String get cloudBackup => 'Plana 云端';

  @override
  String get backupToCloud => '备份到 Plana 云端';

  @override
  String get restoreFromCloud => '从 Plana 云端恢复';

  @override
  String get selectBackupFile => '选择备份文件';

  @override
  String get notBackupFile => '不是可识别的备份文件';

  @override
  String get importComplete => '导入完成';

  @override
  String importCompleteFailed(int n) {
    return '导入完成,$n 项失败';
  }

  @override
  String get notValidJson => '不是有效的 JSON 文件';

  @override
  String importFailed(String error) {
    return '导入失败:$error';
  }

  @override
  String get webBackupEmpty => '这份 web 备份里没有可导入的内容';

  @override
  String get customCatMissing => '文件里的自定义分类在本机不存在';

  @override
  String get fileNoEntries => '文件里没有条目';

  @override
  String inspirationOf(String cat) {
    return '灵感库 · $cat';
  }

  @override
  String get chooseImportContent => '选择要导入的内容';

  @override
  String itemsN(int n) {
    return '$n 条';
  }

  @override
  String addedUpdated(int a, int u) {
    return '新增 $a · 覆盖 $u';
  }

  @override
  String exportedNOf(int n, String cat) {
    return '已导出 $n 个$cat';
  }

  @override
  String get processing => '处理中…';

  @override
  String get importResult => '导入结果';

  @override
  String get dupImagesSkipped => '重复图自动跳过';

  @override
  String get embeddedPreviewsSkipped => '内嵌预览图不导入';

  @override
  String vibeImportFailed(String error) {
    return 'Vibe 导入失败: $error';
  }

  @override
  String charRefImportFailed(String name, String error) {
    return '精确参考「$name」失败: $error';
  }

  @override
  String inspirationImportFailed(String error) {
    return '灵感库导入失败: $error';
  }

  @override
  String presetImportFailed(String error) {
    return '预设导入失败: $error';
  }

  @override
  String get notValidBackup => '不是有效的备份文件';

  @override
  String get backupIdMismatch => '无效的备份文件:文件标识不匹配';

  @override
  String backupVersionUnsupported(String ver, String supported) {
    return '不支持的备份版本:$ver(本 app 支持 v$supported)';
  }

  @override
  String get backupIncomplete => '无效的备份文件:数据结构不完整';

  @override
  String get fileReadFailed => '文件读取失败';

  @override
  String get fileEmpty => '文件是空的';

  @override
  String get genCancelled => '已取消生成';

  @override
  String streamBadFrame(String len) {
    return '流数据格式异常(帧长 $len)';
  }

  @override
  String genFailedCode(String code) {
    return '生成失败(code $code)';
  }

  @override
  String noImageFrame(int bytes) {
    return '未收到图片帧(收到 $bytes 字节)';
  }

  @override
  String noImageFrameParse(int bytes, int fails, String err) {
    return '未收到图片帧(收到 $bytes 字节,$fails 帧解析失败:$err)';
  }

  @override
  String get genTimeout => '生成超时,请重试';

  @override
  String cantConnect(String host, String msg) {
    return '无法连接 $host:$msg';
  }

  @override
  String tlsFailed(String host) {
    return 'TLS 握手失败,当前网络可能拦截了 $host';
  }

  @override
  String streamGenFailed(String error) {
    return '流式生成失败:$error';
  }

  @override
  String unzipFailed(String error) {
    return '解压结果失败:$error';
  }

  @override
  String get noImageInResult => '结果中未找到图片';

  @override
  String get apiNoUpscale => '这个接口没有超分';

  @override
  String get apiNoAccountStatus => '这个接口不提供账户状态';

  @override
  String get apiNoVibe => '这个接口没有 Vibe 编码';

  @override
  String vibeEncodeFailed(String error) {
    return '编码参考图失败:$error';
  }

  @override
  String get http401 => 'Token 无效或已过期';

  @override
  String get http402 => '订阅 / 点数不足';

  @override
  String get http429 => '并发过多或触发限流,请稍后重试';

  @override
  String httpFailed(int code) {
    return '请求失败(HTTP $code)';
  }

  @override
  String get notJsonResponse => '接口返回的不是 JSON';

  @override
  String get noImageData => '未收到图片数据';

  @override
  String get helpCanvasTitle => '画布';

  @override
  String get helpCanvasBody =>
      '每张画布各存一套提示词和出图参数，随时切换。\n· 只有张数和循环档位是所有画布共用的\n💡 切换画布不影响进行中的出图\n💡「历史」保留最近 50 次出图，可恢复';

  @override
  String get helpResolutionTitle => '分辨率';

  @override
  String get helpResolutionBody =>
      '按总像素(宽 × 高)分档:\n· 免费 → ≤ 1024×1024,即绿线以内;需 Opus 订阅、步数 ≤28\n· 消耗点数 → 超出绿线,尺寸越大越贵\n· 超出上限 → 超过 1024×3072(红线),无法生成';

  @override
  String get helpImg2imgStrengthTitle => '图生图强度 (Strength)';

  @override
  String get helpImg2imgStrengthBody =>
      '控制原图对最终画面的影响程度。\n· 值越低 → 越接近原图，改动越少\n· 值越高 → 越自由发挥，重绘越多\n💡 0.01 时几乎不重绘；与 Noise 同时调到最低 → 完美复制原图\n💡 AI 过度忽略提示词时，可尝试提高 Prompt Guidance';

  @override
  String get helpImg2imgNoiseTitle => '噪声 (Noise)';

  @override
  String get helpImg2imgNoiseBody =>
      '在原图基础上额外注入随机扰动。\n· 0 → 完全基于原图，结果更稳定\n· 值越高 → 增加创作自由度，更多新元素\n💡 原图大面积空白时，调高可让 AI 主动补充细节\n💡 高 Noise 反复重生成可能产生视觉瑕疵';

  @override
  String get helpVibeStrengthTitle => '风格强度 (Reference Strength)';

  @override
  String get helpVibeStrengthBody =>
      '控制 Vibe 风格对画面的影响力度。\n· 值越高 → 越接近参考图的风格、配色等视觉线索\n· 值越低 → 仅作轻微风格指引\n💡 多个 Vibe 同时使用时，强度总和建议 ≤ 1\n💡 过高时 AI 会开始忽略文字 prompt';

  @override
  String get helpNormalizeVibeTitle => '均衡强度 (Normalize)';

  @override
  String get helpNormalizeVibeBody =>
      '开启 → 所有 Vibe 的强度按比例缩小，合计强度 ≤ 1\n关闭 → 每个 Vibe 的强度独立相加';

  @override
  String get helpInfoExtractedTitle => '信息提取 (Information Extracted)';

  @override
  String get helpInfoExtractedBody =>
      '从原图中提取的信息量。\n· 值越低 → 先丢失高频细节（纹理、风格），优先保留构图\n· 值越高 → 同时保留构图与纹理 / 风格细节\n💡 设置为新值时扣 2 点数，使用历史值时免费\n💡 无原图时无法重设该值';

  @override
  String get helpCharRefStrengthTitle => '参考强度 (Strength)';

  @override
  String get helpCharRefStrengthBody =>
      '控制角色 / 风格参考对画面的整体影响力。\n· 值越高 → 越严格还原参考图特征\n· 值越低 → 参考图仅作弱引导\n💡 每张图额外消耗 5 Anlas，多个 PR 累加\n💡 过高时面部表情 / 角度 / 姿势会过度贴近参考图';

  @override
  String get helpFidelityTitle => '还原度 (Fidelity)';

  @override
  String get helpFidelityBody =>
      '控制 prompt 能否压过参考图。\n· 值越高 → 参考图占主导，prompt 难以改变它\n· 值越低 → prompt 占主导，更易调整画面\n💡 实际效果可能因图而异，建议多尝试';

  @override
  String get helpStepsTitle => '采样步数 (Steps)';

  @override
  String get helpStepsBody =>
      '采样步数，控制去噪迭代次数。\n步数越高画面越精细，但生成越慢。\n步数过多反而收益递减，甚至适得其反。\n💡 步数 ≤28 时不额外消耗 Anlas';

  @override
  String get helpCfgTitle => '提示词引导强度 (CFG Scale)';

  @override
  String get helpCfgBody =>
      '控制 AI 对提示词的遵循程度。\n· 值越低 → AI 越自由发挥，画面更绘画感、柔和、梦幻\n· 值越高 → 越严格遵循描述，细节更精细锐利\n💡 V3 及以上模型官方推荐 5~6\n💡 过高反而会反作用，色彩过饱和、画面崩坏';

  @override
  String get helpVarietyPlusTitle => '多样性增强模式 (Variety+)';

  @override
  String get helpVarietyPlusBody =>
      '轻微调整采样过程，提升构图与姿势的多样性。\n开启 → 增加构图和姿势的变化\n关闭 → 出图更稳定一致\n💡 在低 Prompt Guidance 下效果更明显';

  @override
  String get helpSamplerTitle => '采样算法 (Sampler)';

  @override
  String get helpSamplerBody =>
      '决定去噪路径，影响画面风格与稳定性。\n· Euler Ancestral — 经典万能，随机性高\n· Euler — 确定性版本，构图更稳定\n· DPM++ 2S Ancestral — 细节丰富\n· DPM++ 2M SDE — 高质量 + 随机性\n· DPM++ 2M — 高质量确定性采样\n· DPM++ SDE — 兼具细节与多样性\n💡 建议保持默认或推荐 DPM++ 2M / Euler Ancestral\n💡 不同 sampler 的差异在低 Steps 时更明显';

  @override
  String get helpNoiseScheduleTitle => '噪声衰减曲线 (Noise Schedule)';

  @override
  String get helpNoiseScheduleBody =>
      '决定 Sampler 在每一步的噪声衰减节奏，影响画面质感。\n· karras — 最常用，出图稳定细节好\n· exponential — 指数衰减，对比度更强\n· polyexponential — 多项式衰减，过渡平滑\n💡建议保持默认 karras';

  @override
  String get helpSeedTitle => '随机种子 (Seed)';

  @override
  String get helpSeedBody =>
      '随机种子，决定初始噪声。\n相同种子 + 相同参数 → 基本一致的画面\n适合微调时锁定构图。\n留空 → 每次随机生成不同结果\n💡 sampler 本身有微小随机性，相同种子也可能存在细微差别\n💡 NAI / Anima / Krea 三者的 seed 互不通用，与外部 Stable Diffusion 也不通用';

  @override
  String get helpCfgRescaleTitle => 'CFG 引导修正系数 (Rescale)';

  @override
  String get helpCfgRescaleBody =>
      '抑制高引导值带来的过饱和与色彩溢出。\n0 = 不修正，值越高 → 修正越强\n通常保持 0；Guidance >7 时可尝试 0.1~0.3\n💡 画面出现「边缘色彩过强 / 油炸感 (deepfried)」时调高';

  @override
  String get allAlbumsName => '全部相册';

  @override
  String get trashName => '回收站';

  @override
  String get albumNameInvalid => '请输入 1–40 个字符的相册名称';

  @override
  String get albumNameExists => '这个相册名称已存在';

  @override
  String cantRenameFav(String name) {
    return '「$name」不能改名';
  }

  @override
  String cantDeleteFav(String name) {
    return '「$name」不能删除';
  }

  @override
  String cantBrowseFav(String name) {
    return '「$name」不能作为浏览相册';
  }

  @override
  String cantSaveFav(String name) {
    return '「$name」不能设为保存相册';
  }

  @override
  String get albumDeleted => '相册已被删除';

  @override
  String get imageWasDeleted => '图片已被删除';

  @override
  String get galleryGone => '图库已不存在，请重新选择';

  @override
  String get chooseDifferentAlbums => '请选择不同的来源和目标图库';

  @override
  String get albumsRestored => '相册数据已从最近一次备份恢复';

  @override
  String get albumsUnreadable => '相册归属数据暂时无法读取，原文件已保留；全部相册仍可查看';

  @override
  String get albumsReadOnly => '相册数据需要恢复，暂时不能修改';

  @override
  String get favorited => '已收藏';

  @override
  String get unfavoritedSnack => '已取消收藏';

  @override
  String get saveTo => '保存到';

  @override
  String get chooseAlbum => '选择相册';

  @override
  String get moveTo => '移动到';

  @override
  String get newAlbum => '新建相册';

  @override
  String get renameAlbum => '重命名相册';

  @override
  String get albumName => '相册名称';

  @override
  String get setAsSaveAlbum => '设为保存相册';

  @override
  String get dateLabel => '日期';

  @override
  String get today => '今天';

  @override
  String get yesterday => '昨天';

  @override
  String get earlier => '更早';

  @override
  String get last7Days => '近 7 天';

  @override
  String get last30Days => '近 30 天';

  @override
  String dayMonthDay(String month, int day) {
    return '$month月$day日';
  }

  @override
  String dayYearMonthDay(int year, String month, int day) {
    return '$year年$month月$day日';
  }

  @override
  String get groupByTime => '按时间';

  @override
  String get groupByCharacter => '按角色';

  @override
  String get groupByStyle => '按画风';

  @override
  String get ungrouped => '未归类';

  @override
  String get hintSaveLongPress => '长按「保存」可进入下载设置';

  @override
  String get hintStripSwipe => '底部胶片条里的图,向上滑可以分享、收藏或删除';

  @override
  String get nothingToShare => '没有可分享的图片';

  @override
  String get backToHistory => '返回历史';

  @override
  String savedToNamed(String name) {
    return '已保存到 $name';
  }

  @override
  String get browseAlbums => '浏览相册';

  @override
  String get movedToTrash => '已移到回收站';

  @override
  String get albumEmpty => '这个相册还没有照片';

  @override
  String get noWorksYet => '还没有作品';

  @override
  String get viewTrash => '查看回收站';

  @override
  String get goCreateFirst => '去「创作」生成第一张';

  @override
  String get savedAllAlbumFailed => '图片已保存在全部作品，目标图库不可用或归类失败';

  @override
  String get deletedAlbumCleanupFailed => '图片已删除，图库归属清理失败';

  @override
  String get upscaleV5 => 'V5 超分';

  @override
  String get redrawUpscale => '重绘放大';

  @override
  String get encodingImage => '编码图片…';

  @override
  String get uploadingNai => '上传 NAI…';

  @override
  String get noPaidToken => '没有可用于付费操作的 NAI Token';

  @override
  String get receivingResult => '接收结果…';

  @override
  String get saveToPhoneAlbum => '保存到手机相册';

  @override
  String saveToPhoneAlbumBody(int n, String album) {
    return '$n 张将存入系统相册的「$album」;相册不存在会自动创建。';
  }

  @override
  String get albumNameExample => '如 Plana 精选';

  @override
  String get dropToDelete => '拖到这里删除';

  @override
  String get releaseToDelete => '松手删除';

  @override
  String get dropToUnfav => '拖到这里取消收藏';

  @override
  String get dropToFav => '拖到这里收藏';

  @override
  String get releaseToUnfav => '松手取消收藏';

  @override
  String get releaseToFav => '松手收藏';

  @override
  String get dropToShare => '拖到这里分享';

  @override
  String get releaseToShare => '松手分享';

  @override
  String get selectDate => '选择日期';

  @override
  String get applyLabel => '应用';

  @override
  String get dateFieldHint => '年/月/日';

  @override
  String get filterByDate => '按日期筛选';

  @override
  String get reset => '重置';

  @override
  String get specificDate => '指定日期';

  @override
  String get pickADay => '选择某一天';

  @override
  String get dateRange => '日期范围';

  @override
  String dateRangeValue(String start, String end) {
    return '$start 至 $end';
  }

  @override
  String get pickStartEnd => '选择开始与结束日期';

  @override
  String get hintLongPressPreview => '点开「全部相册」后，长按图片可预览并导入 / 保存 / 删除';

  @override
  String get restoreAll => '全部恢复';

  @override
  String get emptyTrash => '清空回收站';

  @override
  String get deleteAlbum => '删除相册';

  @override
  String get reorderAlbums => '排序';

  @override
  String restoredN(int n) {
    return '已恢复 $n 张';
  }

  @override
  String get emptyTrashQ => '清空回收站?';

  @override
  String deletedForeverN(int n) {
    return '已彻底删除 $n 张';
  }

  @override
  String deleteAlbumQ(String name) {
    return '删除「$name」？';
  }

  @override
  String get deleteAlbumBody => '只删除相册，图片仍保留在全部相册。';

  @override
  String newImagesSaveTo(String name) {
    return '新图将保存到「$name」';
  }

  @override
  String get backToTop => '回到顶部';

  @override
  String get filterByModel => '按模型筛选';

  @override
  String get unknown => '未知';

  @override
  String get groupMode => '分组方式';

  @override
  String savingProgress(int done, int total) {
    return '保存中 $done/$total';
  }

  @override
  String get zipping => '打包中';

  @override
  String get packZip => '打包 ZIP';

  @override
  String restoreN(int n) {
    return '恢复 ($n)';
  }

  @override
  String deleteForeverN(int n) {
    return '彻底删除 ($n)';
  }

  @override
  String get photosAlbum => '相册';

  @override
  String quotedName(String name) {
    return '「$name」';
  }

  @override
  String savedNTo(int n, String where) {
    return '已保存 $n 张到$where';
  }

  @override
  String savedNToFailed(int n, String where, int failed) {
    return '保存 $n 张到$where,失败 $failed 张';
  }

  @override
  String get albumsNoImages => '所选相册里还没有图片';

  @override
  String savedAlbumsN(int albums, int n) {
    return '已保存 $albums 个相册,共 $n 张';
  }

  @override
  String savedNFailed(int n, int failed) {
    return '保存 $n 张,失败 $failed 张';
  }

  @override
  String deleteNAlbumsQ(int n) {
    return '删除 $n 个相册？';
  }

  @override
  String deletedNAlbums(int n) {
    return '已删除 $n 个相册';
  }

  @override
  String get packFailed => '打包失败';

  @override
  String packedN(int n) {
    return '已打包 $n 张';
  }

  @override
  String packedNFailed(int n, int failed) {
    return '已打包 $n 张,失败 $failed 张';
  }

  @override
  String saveFailedWith(String error) {
    return '保存失败:$error';
  }

  @override
  String get restore => '恢复';

  @override
  String get deleteForever => '彻底删除';

  @override
  String get unfavorite => '取消收藏';

  @override
  String get favoriteAction => '收藏';

  @override
  String get removeCover => '取消封面';

  @override
  String get setAsCover => '设为封面';

  @override
  String get restored => '已恢复';

  @override
  String get deleteForeverQ => '彻底删除这张作品?';

  @override
  String get deletedForever => '已彻底删除';

  @override
  String coverRemoved(String name) {
    return '已取消「$name」的封面';
  }

  @override
  String coverSet(String name) {
    return '已设为「$name」的封面';
  }

  @override
  String get imageNotReady => '图片尚未就绪';

  @override
  String unreadableSkipped(int n) {
    return '$n 张读不出来,已跳过';
  }

  @override
  String movedNToTrash(int n) {
    return '已将 $n 张移到回收站';
  }

  @override
  String deleteNForeverQ(int n) {
    return '彻底删除 $n 张作品？';
  }

  @override
  String get cantUndo => '删除后无法恢复。';

  @override
  String deleteNImagesQ(int n) {
    return '删除 $n 张作品?';
  }

  @override
  String alreadyInAlbum(String name) {
    return '图片已在「$name」';
  }

  @override
  String movedNTo(int n, String name) {
    return '已移动 $n 张到「$name」';
  }

  @override
  String deletesInDays(int n) {
    return '$n 天后删除';
  }

  @override
  String selectedNAlbums(int n) {
    return '已选 $n 个相册';
  }

  @override
  String selectedNImages(int n) {
    return '已选 $n 张';
  }

  @override
  String get selectNone => '全不选';

  @override
  String get done => '完成';

  @override
  String get backToAll => '回到全部';

  @override
  String get backToAlbums => '回到相册';

  @override
  String nAlbums(int n) {
    return '$n 个相册';
  }

  @override
  String filteredOfTotal(int n, int total) {
    return '$n/$total 张';
  }

  @override
  String get multiSelect => '多选';

  @override
  String get searchPromptTags => '搜索提示词标签';

  @override
  String get searchPromptTagsHint => '搜索提示词标签…';

  @override
  String indexingProgress(int done, int total) {
    return '索引 $done/$total';
  }

  @override
  String get grouping => '分组中';

  @override
  String get noMatchingWorks => '没有符合条件的作品';

  @override
  String get trashEmpty => '回收站是空的';

  @override
  String get galleryEmpty => '图库是空的';

  @override
  String get albumNoImages => '这个相册还没有图片';

  @override
  String saveN(int n) {
    return '保存 ($n)';
  }

  @override
  String deleteN(int n) {
    return '删除 ($n)';
  }

  @override
  String preparingProgress(int done, int total) {
    return '准备 $done/$total';
  }

  @override
  String get share => '分享';

  @override
  String get customAlbum => '自定义相册';

  @override
  String get finishing => '收尾中';

  @override
  String get preparing => '准备中';

  @override
  String get upscale => '放大';

  @override
  String get savedLabel => '已保存';

  @override
  String get compare => '对比';

  @override
  String get regenerate => '重新生成';

  @override
  String get inpaintInProgress => '重绘进行中,请稍候';

  @override
  String get noPixelData => '此图无像素数据';

  @override
  String get redrawNoSnapshot => '这张图没有参数快照,重绘放大用不了(只有本机生成的图带快照)';

  @override
  String redrawModelUnsupported(String model) {
    return '$model 不支持图生图,重绘放大要先切回 NAI 模型';
  }

  @override
  String redrawTooLarge(int w, int h) {
    return '源图 $w×$h 已超过 NAI 的总像素上限,重绘放不出任何倍率';
  }

  @override
  String get preparingEllipsis => '准备…';

  @override
  String upscaleDone(String method, int w, int h) {
    return '$method完成 $w×$h,已存入图库';
  }

  @override
  String upscaleFailed(String error) {
    return '超分失败: $error';
  }

  @override
  String get redrawNoSnapshotShort => '缺少参数快照,无法重绘放大';

  @override
  String redrawStartMax(int w, int h, String model) {
    return '开始 Max 重绘 ≈$w×$h · $model';
  }

  @override
  String redrawStart(String scale, int w, int h, String model) {
    return '开始 $scale 重绘 $w×$h · $model';
  }

  @override
  String get savedToPhotos1 => '已保存到相册';

  @override
  String get saveFailed => '保存失败';

  @override
  String saveFailedSpace(String error) {
    return '保存失败: $error';
  }

  @override
  String get regenNoSnapshot => '缺少参数快照,无法重新生成';

  @override
  String saveToNamed(String name) {
    return '保存到 $name';
  }

  @override
  String get cantReadImage => '无法读取这张图片';

  @override
  String upscaleNote(int price) {
    return 'V5 扩散超分 · 固定 2× · $price 点';
  }

  @override
  String upscaleTooLarge(int w, int h) {
    return '源图 $w×$h 超过 3,145,728 像素,超分不受理';
  }

  @override
  String get scaleNoteX1 => '同尺寸重新生成,只精修细节、不放大';

  @override
  String get scaleNoteMax => '发原图尺寸,由 NovelAI 放到最大后重绘';

  @override
  String scaleNoteScale(String scale) {
    return '以 $scale 分辨率重新生成,画面会变';
  }

  @override
  String maxOnlyV5(String model) {
    return 'Max 档只有 V5 有;当前模型是 $model,重绘也按它跑';
  }

  @override
  String maxTooLarge(int w, int h) {
    return 'Max 档要求源图小于 2,516,582 像素,这张 $w×$h 太大了';
  }

  @override
  String get upscaleResolution => '超分辨率';

  @override
  String get img2imgUpscale => '图生图放大';

  @override
  String get scaleLabel => '倍率';

  @override
  String get magnitudeLabel => '档位';

  @override
  String magnitudeN(String n) {
    return '档 $n';
  }

  @override
  String get strengthStrength => '强度 Strength';

  @override
  String get noiseNoise => '噪声 Noise';

  @override
  String get startUpscale => '开始放大';

  @override
  String savedToPhotosSize(String size) {
    return '已保存到相册 · $size';
  }

  @override
  String get setAsDefaultSave => '已设为默认保存方式';

  @override
  String estimatedSize(String size) {
    return '预估大小 $size';
  }

  @override
  String get calculating => '计算中…';

  @override
  String get jpgNoParams => 'JPG 不保留生成参数';

  @override
  String get keepOriginalMeta => '保留原始元数据';

  @override
  String get clearGenInfo => '清除生成信息';

  @override
  String get saveOnce => '单次保存';

  @override
  String get setAsDefault => '设为默认';

  @override
  String get newImagesSaveHere => '新图保存到这里';

  @override
  String get zipName => '压缩包名称';

  @override
  String get zipPassword => '压缩密码(可选)';

  @override
  String get stopping => '正在停下';

  @override
  String get pack => '打包';

  @override
  String get selectDateRange => '选择日期范围';

  @override
  String get backToCalendar => '返回日历';

  @override
  String get startDate => '开始日期';

  @override
  String get endDate => '结束日期';

  @override
  String get dragToAdjustDate => '可直接拖动调整日期';

  @override
  String get zipTooLarge => '包太大,超出 zip 的表示范围';

  @override
  String get zipInterrupted => '打包中断';

  @override
  String get enterNameFirst => '先填写名称';

  @override
  String get enterPromptFirst => '先填写提示词';

  @override
  String deleteNamedQ(String name) {
    return '删除「$name」?';
  }

  @override
  String get localOnlyDeleteBody => '仅删除本地条目,不可恢复。';

  @override
  String get deletedLabel => '已删除';

  @override
  String get numbersExhausted => '编号已用尽';

  @override
  String get importCharPrompt => '导入角色提示词';

  @override
  String get importMainPrompt => '导入主提示词';

  @override
  String get galleryNoImages => '图库还没有图片';

  @override
  String get pickFromGallery => '从图库选取';

  @override
  String totalImagesN(int n) {
    return '共 $n 张';
  }

  @override
  String get readImageFailed => '读取图片失败';

  @override
  String get enterPositiveFirst => '先填写正向提示词';

  @override
  String editInCat(String cat) {
    return '编辑$cat';
  }

  @override
  String newInCat(String cat) {
    return '新建$cat';
  }

  @override
  String get aliasLabel => '别名';

  @override
  String get enterAlias => '输入别名…';

  @override
  String get numberLabel => '编号';

  @override
  String get upload => '上传';

  @override
  String get generating => '生成中';

  @override
  String get exampleArtists => '例如: wlop, rurudo';

  @override
  String get negativePromptAlt => '负面提示词';

  @override
  String get exampleNegative => '例如: bad anatomy, worst quality';

  @override
  String get applicableModels => '适用模型';

  @override
  String get recommendedParams => '推荐参数';

  @override
  String get importToCreatePage => '导入创作页';

  @override
  String get tapToUpload => '点击上传';

  @override
  String get modelsNoneMeansAll => '一个都不选 = 通用,在所有模型下都会出现';

  @override
  String selectedNCount(int n) {
    return '已选 $n 个';
  }

  @override
  String get unknownModelOtherVersion => '未知模型(来自其它版本)';

  @override
  String get useCurrent => '换成当前';

  @override
  String get saveLocal => '保存到本地';

  @override
  String get saveAndPublish => '保存并发布';

  @override
  String get saveChanges => '保存修改';

  @override
  String get saveTagChanges => '保存标签修改';

  @override
  String get storeIn => '存到';

  @override
  String maxSelectN(int n) {
    return '最多选 $n 个';
  }

  @override
  String charsFullN(int n) {
    return '角色已满 $n 个';
  }

  @override
  String addedCharsTruncated(int added, int cap) {
    return '已加入 $added 个角色(超出 $cap 个截断)';
  }

  @override
  String addedChars(int n) {
    return '已加入 $n 个角色';
  }

  @override
  String get addedToPrompt => '已加入提示词';

  @override
  String taggedN(int n, String tag) {
    return '已给 $n 项加上「$tag」';
  }

  @override
  String deleteNItemsQ(int n) {
    return '删除 $n 项?';
  }

  @override
  String localOnlyNLine(int n) {
    return '将从本地删除 $n 项。';
  }

  @override
  String get cantUndoShort => '不可恢复。';

  @override
  String deletedNFailed(int done, int failed) {
    return '已删除 $done 项,$failed 项失败';
  }

  @override
  String deletedNItems(int n) {
    return '已删除 $n 项';
  }

  @override
  String addN(int n) {
    return '添加 ($n)';
  }

  @override
  String get filter => '筛选';

  @override
  String noMatchingInCat(String cat) {
    return '没有匹配的$cat';
  }

  @override
  String noneYetInCat(String cat) {
    return '还没有$cat';
  }

  @override
  String myInCat(String cat) {
    return '我的$cat';
  }

  @override
  String savedInCat(String cat) {
    return '收藏的$cat';
  }

  @override
  String get publicLibUnavailable => '公共库暂未开放';

  @override
  String get viewPrompt => '查看提示词';

  @override
  String get copyPrompt => '复制提示词';

  @override
  String get promptCopied => '已复制提示词';

  @override
  String get catCharacter => '角色';

  @override
  String get catStyle => '画风';

  @override
  String get catScene => '场景';

  @override
  String get catOther => '其它';

  @override
  String get searchCharHint => '搜索角色 / 别名…';

  @override
  String get searchStyleHint => '搜索名称 / 提示词 / 标签…';

  @override
  String get searchSceneHint => '搜索场景…';

  @override
  String get searchNamePromptHint => '搜索名称 / 提示词…';

  @override
  String get layoutPortrait => '竖图';

  @override
  String get layoutLandscape => '横图';

  @override
  String get layoutSquare => '方图';

  @override
  String get layoutNoImage => '无图';

  @override
  String get sortNumber => '编号';

  @override
  String get sortLatest => '最新';

  @override
  String get sortAuthor => '作者';

  @override
  String get notTagBackup => '不是 Tag 管理器的备份文件';

  @override
  String get backupCatUnknown => '备份文件的分类无法识别';

  @override
  String get noPreviewForCat => '该分类不支持生成预览';

  @override
  String get copySuffix => '(副本)';

  @override
  String get codexTypeDict => '词典';

  @override
  String get codexTypeComposition => '构图';

  @override
  String get codexTypePack => '合集';

  @override
  String codexNotFound(String id) {
    return '未找到法典:$id';
  }

  @override
  String get codexBadImageHost => '图床配置格式异常';

  @override
  String get codexBadIndex => '法典索引格式异常';

  @override
  String get codexBadData => '法典数据格式异常';

  @override
  String get codexOriginalImage => '法典原图';

  @override
  String get originalNotDownloaded => '原图没下下来,检查下网络';

  @override
  String get shuffleAnother => '换一个';

  @override
  String addedToPromptCharsDropped(int added, int dropped) {
    return '已加入提示词 · $added 个角色(另 $dropped 个超出上限)';
  }

  @override
  String addedToPromptChars(int added) {
    return '已加入提示词 · $added 个角色';
  }

  @override
  String get goCreate => '去创作';

  @override
  String get addToPrompt => '加入提示词';

  @override
  String favoritesFull(int n) {
    return '收藏已满($n 条),先去收藏夹清一些';
  }

  @override
  String get random => '随机';

  @override
  String get tapToFlip => '点击翻转查看提示词';

  @override
  String charNNegative(int n) {
    return '角色 $n · 负向';
  }

  @override
  String get selectCodex => '选择法典';

  @override
  String get clearFavorites => '清空收藏';

  @override
  String clearFavoritesBody(int n) {
    return '将移除全部 $n 条收藏,不可恢复。法典词条本身不受影响。';
  }

  @override
  String get noFavoritesYet => '还没有收藏';

  @override
  String get favoriteHowTo => '点开任意词条,左下角那颗星即可收藏';

  @override
  String allIn(String name) {
    return '全部「$name」';
  }

  @override
  String get unblock => '解除屏蔽';

  @override
  String get block => '屏蔽';

  @override
  String get unblockAll => '全部解除';

  @override
  String get upLevel => '上一级';

  @override
  String get categories => '分类';

  @override
  String get author => '作者';

  @override
  String get contributors => '贡献者';

  @override
  String get codexCopyright => '内容与例图版权归各法典作者所有,本页仅作可视化索引。';

  @override
  String get codexSiteLink => '法典图鉴 · 原站';

  @override
  String get codexIndexFailed => '法典索引加载失败';

  @override
  String get noCodex => '暂无法典';

  @override
  String get codexAbout =>
      '词条与例图数据来自\nhttps://novelai.quicktagcloud.com/\n\n本应用仅作展示与检索,内容版权归各法典作者所有。\n\n感谢所有法典作者与贡献者的整理分享。';

  @override
  String get sourcesThanks => '来源与致谢';

  @override
  String get gotIt => '我知道了';

  @override
  String loadingEntries(int n) {
    return '正在载入 $n 条词条…';
  }

  @override
  String get codexLoadFailed => '法典加载失败';

  @override
  String get noMatchingEntries => '没有匹配的词条';

  @override
  String get noEntries => '暂无词条';

  @override
  String get searchTitlePromptHint => '搜索标题 / 提示词…';

  @override
  String get allCategories => '全部分类';

  @override
  String get nothingToDraw => '当前没有可抽的词条';

  @override
  String get retry => '重试';

  @override
  String get categoryLabel => '类别';

  @override
  String get newCategory => '新建类别';

  @override
  String get renameShort => '改名';

  @override
  String get categoryExists => '已有同名类别';

  @override
  String get categoryEmpty => '这个类别还没有条目。';

  @override
  String categoryDeleteN(int n) {
    return '类别里的 $n 个条目会一起删除,不可恢复。';
  }

  @override
  String categoryReAdd(String name) {
    return '之后新建一个叫「$name」的类别,可以把它加回来。';
  }

  @override
  String get editCategory => '编辑类别';

  @override
  String get categoryName => '类别名称';

  @override
  String get manageInspirationCategories => '管理灵感类别';

  @override
  String get categoryManageHint => '拖动或用上下箭头调整顶栏顺序，点击类别可编辑';

  @override
  String categoryManagerCount(int total, int removable) {
    return '共 $total 个类别 · $removable 个可删除';
  }

  @override
  String get categoryMoveUp => '上移';

  @override
  String get categoryMoveDown => '下移';

  @override
  String get categoryEditHint => '自定义灵感库分类名称、图标与卡片比例';

  @override
  String get categoryNameHint => '输入类别名称（例如服装、动作、光影）';

  @override
  String categoryIconCount(int count) {
    return '$count 个内置图标';
  }

  @override
  String get categoryCoverRatio => '卡片预览图比例';

  @override
  String get categoryRatioHint => '决定该类别下词条卡片的封面形状';

  @override
  String get categoryTextOnly => '纯文字';

  @override
  String get categoryBackToManager => '返回管理';

  @override
  String get categoryCreateAction => '创建类别';

  @override
  String temporaryBatchCanvas(int count) {
    return '临时图库批量操作 · 当前画布 $count 张';
  }

  @override
  String temporaryBatchMoveTo(String name) {
    return '整批转入「$name」';
  }

  @override
  String temporaryUnfiledCount(int count) {
    return '$count 张未收录';
  }

  @override
  String get temporaryBatchMoveHint => '存入标准图库，退出时也会保留';

  @override
  String get temporaryBatchPickHint => '可将所选图片转入相册或打包 ZIP';

  @override
  String get icon => '图标';

  @override
  String get previewImage => '预览图';

  @override
  String get create => '创建';

  @override
  String get manageCategories => '类别管理';

  @override
  String addLibN(int n) {
    return '加入创作 ($n)';
  }

  @override
  String addCharsN(int n) {
    return '加入角色 ($n)';
  }

  @override
  String get scopeMine => '我的';

  @override
  String scopeMineN(int n) {
    return '我的 · $n';
  }

  @override
  String scopePublicShortN(int n) {
    return '公共 $n';
  }

  @override
  String get scopePublicShort => '公共';

  @override
  String scopePublicN(int n) {
    return '公共库 · $n';
  }

  @override
  String get manageTagPool => '标签池管理';

  @override
  String get sort => '排序';

  @override
  String get nicknameOrQq => '昵称或 QQ 号';

  @override
  String get noSignedEntries => '库里还没有署名的条目';

  @override
  String get noMatchingAuthors => '没有匹配的作者';

  @override
  String get genericModel => '通用';

  @override
  String genericUnlabeled(String label) {
    return '$label(没标注的)';
  }

  @override
  String authorNamed(String name) {
    return '作者 $name';
  }

  @override
  String get positiveLabel => '正向';

  @override
  String get negativeLabel => '负面';

  @override
  String get tagExistsShort => '标签已存在';

  @override
  String catTagPool(String cat) {
    return '$cat标签池';
  }

  @override
  String get newTagEllipsis => '新建标签…';

  @override
  String get noTags => '暂无标签';

  @override
  String deleteTagQ(String tag) {
    return '删除标签「$tag」?';
  }

  @override
  String deleteTagEntriesBody(int n) {
    return '$n 个条目会摘掉该标签,条目本身保留。';
  }

  @override
  String get addTag => '添加标签';

  @override
  String get use => '使用';

  @override
  String charRangeLabel(String n) {
    return '角色 $n';
  }

  @override
  String imagesScopeSuffix(String scope) {
    return '张 · $scope生图';
  }

  @override
  String costPts(String n) {
    return '消耗 $n 点';
  }

  @override
  String selectedLabel(String name) {
    return '已选 $name';
  }

  @override
  String get peakSlot => '最高时段';

  @override
  String get peakDay => '最高单日';

  @override
  String get unitTxns => '笔';

  @override
  String get genDetails => '生成详情';

  @override
  String get pointsDetails => '点数详情';

  @override
  String get activeSlots => '活跃时段';

  @override
  String get activeDays => '活跃天数';

  @override
  String get avgPerSlot => '段均生图';

  @override
  String get avgPerDay => '日均生图';

  @override
  String get v5Gens => 'V5 生图';

  @override
  String get v5Anlas => 'V5 点数';

  @override
  String get estimatedSpend => '估算消耗';

  @override
  String get vsPrevSlot => '较上一时段';

  @override
  String get vsPrevDay => '较上一日';

  @override
  String get unchanged => '持平';

  @override
  String todayRange(String from, String to) {
    return '今天 $from–$to';
  }

  @override
  String todayHour(String h) {
    return '今天 $h:00';
  }

  @override
  String get dataSource => '数据源';

  @override
  String get directKey => '直连 Key';

  @override
  String get botAuth => 'Bot 授权';

  @override
  String get rangeToday => '今日';

  @override
  String get rangeWeek => '本周';

  @override
  String get rangeMonth => '本月';

  @override
  String minusPts(String n) {
    return '-$n 点';
  }

  @override
  String genSize(int w, int h) {
    return '生图 $w×$h';
  }

  @override
  String get upscale4x => '超分 4x';

  @override
  String get vibeEncoding => 'Vibe 编码';

  @override
  String get dayGens => '当日生图';

  @override
  String freeN(int n) {
    return '免费 $n';
  }

  @override
  String get perItemSpend => '逐笔消耗';

  @override
  String get perItemGens => '逐笔生成';

  @override
  String get detailsRolledOff => '该日明细已超出保留窗口,仅剩汇总';

  @override
  String get noRecordsDay => '该日无记录';

  @override
  String get noData => '暂无数据';

  @override
  String get modeNone => '无';

  @override
  String get modeComic => '漫画模式';

  @override
  String get modeNatural => '仅自然语言';

  @override
  String get toolCharLib => '角色库';

  @override
  String get toolStyleLib => '画风库';

  @override
  String get toolTagWiki => 'Tag 百科';

  @override
  String get toolSafeMode => '安全模式';

  @override
  String get toolOcLib => 'OC 库';

  @override
  String get assistantTools => '工具';

  @override
  String get assistantToolsDesc => 'AI 查资料时能用的工具';

  @override
  String toolsEnabledN(int n) {
    return '$n 个已开';
  }

  @override
  String get imageModelField => '出图模型';

  @override
  String get drawingImage => '出图中';

  @override
  String get imagePromptEmpty => '说一句要画什么或者怎么改';

  @override
  String get aspectLabel => '比例';

  @override
  String resolutionChip(String v) {
    return '分辨率 $v';
  }

  @override
  String aspectChip(String v) {
    return '比例 $v';
  }

  @override
  String get imageAuto => '自动';

  @override
  String get quoteImage => '引用';

  @override
  String imagesMax(int n) {
    return '最多带 $n 张图';
  }

  @override
  String get imageGenNoModel => '这个图像模型现在用不了';

  @override
  String get imageGenNoImage => '没有出图';

  @override
  String get toolSearchArtist => '使用画风库';

  @override
  String get toolSearchOc => '使用角色库';

  @override
  String get toolSearchCharacter => '搜索角色';

  @override
  String get toolLookupTag => '搜索 tag';

  @override
  String randomN(int n) {
    return '随机 $n 个';
  }

  @override
  String lookedUpN(int n) {
    return '查了 $n 处资料';
  }

  @override
  String get untitledChat => '未命名对话';

  @override
  String get thinkOff => '关闭';

  @override
  String get thinkAuto => '自动';

  @override
  String get thinkLow => '低';

  @override
  String get thinkMedium => '中等';

  @override
  String get thinkHigh => '高';

  @override
  String get thinkUltra => '超高';

  @override
  String get importReplaceMain => '替换主体';

  @override
  String get importClearSections => '清空分区';

  @override
  String get assistantNoModal => 'AI 助手暂不支持 Anima / Krea,去创作页换成 NAI 再来';

  @override
  String get builtinModelUnavailable => '内置模型暂未开放,先在顶部选一个自定义接口';

  @override
  String get thinking => '思考中';

  @override
  String get lookingUp => '查资料中';

  @override
  String get turnInterrupted => 'AI 这轮没跑完就断了,再试一次';

  @override
  String get replyDoneFallback => '改好了喵~';

  @override
  String get replyEmptyFallback => '这轮没什么可说的喵…';

  @override
  String get epNoModels => '拿到了,但一个模型都没有';

  @override
  String get modelEmptyReply => '模型回了一段空的';

  @override
  String get backendUnset => '未配置后端地址';

  @override
  String noDataIn(String secs) {
    return '$secs 秒内没有收到数据';
  }

  @override
  String get channelEndedEarly => '连接在收到结果前结束了';

  @override
  String modelBadDraw(String count) {
    return '出图块重写 $count 次仍不对,模型最后一次的原文:';
  }

  @override
  String assistantRefused(String count, String keyword) {
    return '模型拒绝了这次请求(重试 $count 次仍命中「$keyword」)';
  }

  @override
  String modelNoReplyIn(String secs) {
    return '模型 $secs 秒内没有回复';
  }

  @override
  String get thinkNoOffFormat => '该格式没有「关闭」档,按最低档发送';

  @override
  String get thinkNoUltraFormat => '该格式没有「超高」档,按「高」发送';

  @override
  String get thinkNoOffModel => '该模型不能关闭思考,按「低」发送';

  @override
  String get thinkNoUltraModel => '该模型没有「超高」档,按「高」发送';

  @override
  String get replyUnreadable => '接口有响应,但没读出回复内容,检查格式是否选对';

  @override
  String get suggest1 => '画一个白发红瞳的猫娘,站在樱花树下';

  @override
  String get suggest2 => '帮我抽一个好看的画风';

  @override
  String get suggest3 => '随机画一个蔚蓝档案的角色';

  @override
  String get suggest4 => '看看我现在这串 tag 有什么问题';

  @override
  String get aiAssistant => 'AI 助手';

  @override
  String get selectModel => '选择模型';

  @override
  String get assistantSettings => '助手设置';

  @override
  String get chatHistory => '历史会话';

  @override
  String get newChat => '新对话';

  @override
  String get askAnything => '想画什么,直接说';

  @override
  String get copyContent => '复制内容';

  @override
  String get editMessage => '编辑该消息';

  @override
  String get regenerateFromHere => '从这里重新生成';

  @override
  String get cancelSend => '取消发送';

  @override
  String get discardAfterQ => '丢掉之后的对话?';

  @override
  String get discardAfterBody => '这条之后的对话都会丢掉,已经写进创作页的改动不受影响。';

  @override
  String get discard => '丢掉';

  @override
  String get createPageShort => '创作页';

  @override
  String get quoteCreatePage => '引用创作页';

  @override
  String get quoteCanvas => '引用画布';

  @override
  String get quoteCanvasPrompts => '引用当前画布的提示词';

  @override
  String get removeCanvasPrompts => '从这条消息中移除画布提示词';

  @override
  String thinkingLevelTooltip(String level) {
    return '思考等级：$level';
  }

  @override
  String get createPageEmpty => '创作页还没写提示词,没东西可引用';

  @override
  String get modeLabel => '模式';

  @override
  String rulesNoMode(String mode) {
    return '当前规则预设不支持「$mode」';
  }

  @override
  String thinkChip(String level) {
    return '思考 $level';
  }

  @override
  String get attachImage => '带图';

  @override
  String get systemAlbum => '系统相册';

  @override
  String get inputHint => '想画什么、想改哪里…';

  @override
  String get stop => '停止';

  @override
  String get send => '发送';

  @override
  String get assistantModelUnsupported => 'AI 助手暂不支持这个模型';

  @override
  String get assistantModelUnsupportedBody =>
      'Anima 与 Krea 的提示词体系和 NAI 是两套。\n去创作页换成 NAI 4.5 或 5 再来。';

  @override
  String get goChangeModel => '去换模型';

  @override
  String get pickEndpointFirst => '还没有可用的模型';

  @override
  String get builtinUnavailableBody => '先添加一个自己的模型接口';

  @override
  String get selectEndpoint => '选择模型接口';

  @override
  String get queued => '排队中';

  @override
  String get quotedCreatePage => '引用了创作页';

  @override
  String durSecs(int s) {
    return '$s 秒';
  }

  @override
  String durMinSecs(int m, String s) {
    return '$m 分 $s 秒';
  }

  @override
  String get discardChangesQ => '放弃修改?';

  @override
  String get unsavedLost => '没保存的改动会丢掉。';

  @override
  String get unsavedLost2 => '还没保存的改动会丢掉。';

  @override
  String get discardAction => '放弃';

  @override
  String savedNamed(String name) {
    return '已保存「$name」';
  }

  @override
  String get deleteEndpointQ => '删除这个接口?';

  @override
  String get deleteEndpointBody => '地址和 API Key 都会从本机删除。已经发生过的对话不受影响。';

  @override
  String get myEndpoints => '我的接口';

  @override
  String get addEndpoint => '添加接口';

  @override
  String get notComplete => '还没填全';

  @override
  String formatOf(String format) {
    return '$format 格式';
  }

  @override
  String get inUse => '使用中';

  @override
  String get pickServiceOrUrl => '先选服务或填接口地址';

  @override
  String get urlMustHttp => '接口地址要以 http:// 或 https:// 开头';

  @override
  String get noApiKeyYet => '还没填 API Key';

  @override
  String get noModelYet => '还没添加模型';

  @override
  String headerLineBad(int n) {
    return '请求头第 $n 行要写成「名称: 值」,只能用英文字符';
  }

  @override
  String linkCopied(String url) {
    return '已复制链接:$url';
  }

  @override
  String modelConnOk(String model, String secs) {
    return '$model 连接正常 · $secs 秒';
  }

  @override
  String connOk(String secs) {
    return '连接正常 · $secs 秒';
  }

  @override
  String get formatField => '格式';

  @override
  String get urlField => '地址';

  @override
  String get getKey => '获取 Key';

  @override
  String get modelField => '模型';

  @override
  String get modelIdHint => '模型 ID';

  @override
  String get addAnotherModel => '再加一个模型';

  @override
  String get modelList => '模型列表';

  @override
  String get pathField => '路径';

  @override
  String get headersField => '请求头';

  @override
  String get headersHint => '一行一条,如 X-Title: Plana';

  @override
  String headersN(int n) {
    return '请求头 $n';
  }

  @override
  String get test => '测试';

  @override
  String searchNModels(int n) {
    return '搜索 $n 个模型';
  }

  @override
  String doneSelectedN(int n) {
    return '完成 · 已选 $n 个';
  }

  @override
  String get rulePresets => '规则预设';

  @override
  String sectionsN(int n) {
    return '$n 段';
  }

  @override
  String get notUtf8 => '读不了这个文件,请确认是 UTF-8 文本';

  @override
  String importedNamed(String name) {
    return '已导入「$name」';
  }

  @override
  String savedAsNamed(String name) {
    return '已另存为「$name」';
  }

  @override
  String exportedNamed(String name) {
    return '已导出「$name」';
  }

  @override
  String get deletePresetQ => '删除预设?';

  @override
  String deleteRulePresetBody(String name) {
    return '「$name」将被删除,正在使用它的模型改用默认规则。';
  }

  @override
  String get listSep => '、';

  @override
  String get importRulePreset => '导入规则预设';

  @override
  String totalSectionsN(int n) {
    return '共 $n 段';
  }

  @override
  String get hasConditional => '含条件段';

  @override
  String get ruleSecRole => '角色定义';

  @override
  String get ruleSecModelTraits => '模型特性';

  @override
  String get ruleSecPromptConstruction => '提示词构建';

  @override
  String get ruleSecNaturalConstruction => '纯自然语言构建';

  @override
  String get ruleSecWeightControl => '权重控制';

  @override
  String get ruleSecCharacters => '角色处理';

  @override
  String get ruleSecMultiCharacter => '多角色绘图';

  @override
  String get ruleSecComic => '漫画 / 分镜';

  @override
  String get ruleSecCustomTags => '自定义标签';

  @override
  String get ruleSecTextRendering => '画面文字';

  @override
  String get ruleSecAlpha => '透明通道';

  @override
  String get ruleSecOutput => '绘图输出';

  @override
  String get ruleSecModeComic => '当前模式：漫画';

  @override
  String get ruleSecModeNatural => '当前模式：仅自然语言';

  @override
  String get enabledModels => '启用的模型';

  @override
  String get notEnabled => '未启用';

  @override
  String get duplicatePreset => '创建副本';

  @override
  String get ruleSectionsLabel => '段落';

  @override
  String whenOffTag(String mode) {
    return '$mode时不发';
  }

  @override
  String charsN(int n) {
    return '$n 字';
  }

  @override
  String get fullTextEdit => '全文编辑';

  @override
  String get addRuleSection => '添加一段';

  @override
  String get ruleSectionName => '标题名称';

  @override
  String get deleteRuleSectionQ => '删除这一段?';

  @override
  String deleteRuleSectionBody(String name) {
    return '「$name」的内容会一起删掉。';
  }

  @override
  String get ruleSectionEmpty => '内容不能为空';

  @override
  String get ruleSectionNameReserved => '这个段名留给工具层,换一个';

  @override
  String get supportedModels => '支持的模型';

  @override
  String get missingPresetName => '缺少预设名称(name)';

  @override
  String get missingModels => '缺少支持的模型(models 写 nai45、nai5)';

  @override
  String rulesTooManySections(int n) {
    return '规则段数太多(上限 $n 段)';
  }

  @override
  String rulesTooLong(int n) {
    return '规则太长(上限 $n 字)';
  }

  @override
  String get rulesHeader1 => '# Plana AI 助手规则预设';

  @override
  String get rulesHeader2 =>
      '# 每段一个 name 和 content。带 when 的是条件段,例如 when: comic 只在画漫画时发送。';

  @override
  String get rulesHeader3 =>
      '# when 以 mode: 开头的是模式段,例如 when: \"mode:comic\" 只在选了漫画模式时发送。';

  @override
  String get rulesHeader4 =>
      '# when 前面加 ! 表示没选时才发送,例如 when: \"!mode:natural\" 选了仅自然语言就不发。';

  @override
  String badFileFormat(String detail) {
    return '文件格式不对:$detail';
  }

  @override
  String badFileFormatLine(int line, String detail) {
    return '文件格式不对(第 $line 行):$detail';
  }

  @override
  String get noSections => '文件格式不对:找不到 sections';

  @override
  String get noUsableRules => '文件里没有可用的规则段';

  @override
  String get clearHistoryQ => '清空历史会话?';

  @override
  String clearHistoryBody(int n) {
    return '$n 段对话都会删掉,已经写进创作页的改动不受影响。';
  }

  @override
  String get noArchivedChats => '还没有归档的对话。\n点右上角「新对话」就会把当前这段存进来。';

  @override
  String turnsN(int n) {
    return '$n 轮';
  }

  @override
  String get justNow => '刚刚';

  @override
  String get libraryScope => '资料库范围';

  @override
  String get usageHabits => '使用习惯';

  @override
  String get autoDraw => '生成提示词后自动出图';

  @override
  String get autoDrawDesc => '提示词生成完成后立即开始出图';

  @override
  String get inlineImages => '在对话内显示图片';

  @override
  String get inlineImagesDesc => '生成的图片显示在对话内,同时保存至图库';

  @override
  String get autoWrite => '自动写入创作页';

  @override
  String get autoWriteDesc => '生成的提示词自动写回创作页,无需手动导入';

  @override
  String get startUsingAssistant => '开始使用 AI 助手';

  @override
  String get previous => '上一步';

  @override
  String get chatMode => '对话模式';

  @override
  String get planaBackend => 'Plana 后端';

  @override
  String get freeModels => '免费模型';

  @override
  String get incompleteTapToFix => '还没填全,点一下去补';

  @override
  String get writtenToCreate => '已写入创作页';

  @override
  String get undoImportQ => '撤销这次导入?';

  @override
  String get undoImportBody => '你在导入之后又动过提示词。撤销会一并丢掉你那些改动,回到导入之前的样子。';

  @override
  String get undoAnyway => '仍要撤销';

  @override
  String get undone => '已撤销';

  @override
  String get imported => '已导入';

  @override
  String get added => '新增';

  @override
  String proposalAddedCount(int count) {
    return '新增 $count';
  }

  @override
  String proposalRemovedCount(int count) {
    return '移除 $count';
  }

  @override
  String get anlasEstimateRelayHint => '按钮显示预计 Anlas 点数。实际中转费用可在钱包账单中查看。';

  @override
  String get fullPrompt => '完整提示词';

  @override
  String get sameAsLastTurn => '和上一轮的提示词一样';

  @override
  String generatedNTags(int n) {
    return '生成了 $n tag';
  }

  @override
  String writtenNChars(int n) {
    return '已写入 · $n 个角色';
  }

  @override
  String aiGaveNChars(int n) {
    return 'AI 给了 $n 个角色';
  }

  @override
  String get aiWroteFull => 'AI 写了一整份提示词';

  @override
  String get sameAsYours => '和你现在的提示词一样';

  @override
  String get aiChanges => 'AI 的改动';

  @override
  String get settingMessageSize => '消息字号';

  @override
  String get settingMessageSizeDesc => '对话消息的文字显示大小';

  @override
  String get streamOutput => '流式输出';

  @override
  String get streamOutputDesc => '逐字显示回复';

  @override
  String get settingDraw => '出图';

  @override
  String get plainTextFormat => '纯文本格式';

  @override
  String get plainTextFormatDesc => '提示词只显示为文本,不导入也不出图';

  @override
  String get importModeDesc => '提示词写入创作页主提示词的位置';

  @override
  String get settingAuto => '自动';

  @override
  String get settingChat => '对话';

  @override
  String get contextTurns => '上下文轮数';

  @override
  String get contextTurnsDesc => '每次发送带上最近几轮对话';

  @override
  String get failRetries => '失败重试';

  @override
  String get failRetriesDesc => '出错时自动重发，重发时不带附图';

  @override
  String get refusalRetries => '拒绝重试';

  @override
  String get refusalRetriesDesc => '回复像拒绝时自动重新生成';

  @override
  String get refusalKeywords => '拒绝关键词';

  @override
  String get refusalKeywordsDesc => '不出图的回复命中其中一个就算拒绝';

  @override
  String get addRefusalKeyword => '添加关键词，逗号隔开可加多个';

  @override
  String get restoreDefaultKeywordsQ => '恢复默认关键词？';

  @override
  String get restoreDefaultKeywordsBody => '添加和删除过的关键词都会还原';

  @override
  String keywordsN(int n) {
    return '$n 个';
  }

  @override
  String get settingLibrary => '资料';

  @override
  String get ocPlaceholder => 'OC 使用占位符';

  @override
  String get ocPlaceholderDesc => 'OC 只给 AI 占位符，出图时还原；调整原设时请关闭';

  @override
  String get modelUnsupported => '当前模型不支持';

  @override
  String get settingRules => '规则';

  @override
  String get rulePresetsDesc => '生成提示词时遵循的规则';

  @override
  String get settingDebug => '调试';

  @override
  String get exportChatLog => '导出对话记录';

  @override
  String get exportChatLogDesc => '当前对话每一轮发给 AI 的内容和返回';

  @override
  String get chatEmpty => '当前对话是空的';

  @override
  String get chatLogExported => '已导出对话记录';

  @override
  String get adjustThinkDepth => '调整模型思考深度';

  @override
  String get thinkDepthNote => '并非所有模型都支持深度调整,请参考模型和提供商的文档。';

  @override
  String naiStatusLine(String state) {
    return 'NovelAI 官方:图像生成$state';
  }

  @override
  String get naiStateDown => '服务中断';

  @override
  String get naiStatePartial => '部分中断';

  @override
  String get naiStateDegraded => '性能下降';

  @override
  String get naiStateMaintenance => '维护中';

  @override
  String get naiStateSecurity => '安全事件';

  @override
  String get naiStateIssue => '异常';

  @override
  String get naiStatusDetails => '详情';

  @override
  String get desktopDriveImportConfig => '导入桌面 OAuth 客户端配置';

  @override
  String get desktopDriveConfigSaved => '已保存桌面客户端配置';

  @override
  String get desktopDriveConfigInvalid =>
      '请选择 Google Cloud 导出的桌面应用 OAuth 客户端 JSON。';

  @override
  String get desktopDriveDisconnectFirst => '断开账号后可更换';

  @override
  String get desktopPreviousImage => '上一张';

  @override
  String get desktopPreviousImageLabel => '上一张 (←)';

  @override
  String get desktopPreviousImageLabelLabel => '上一张（←）';

  @override
  String get desktopNextImage => '下一张';

  @override
  String get desktopNextImageLabel => '下一张 (→)';

  @override
  String get desktopNextImageLabelLabel => '下一张（→）';

  @override
  String get desktopClearTagFilter => '不按标签筛选';

  @override
  String get desktopClearMetadataOnly => '仅清除元数据';

  @override
  String get desktopImagesWereKeptBecauseGenerationIsStillRunning =>
      '仍有生成任务，已保留全部作品';

  @override
  String get desktopChooseFromHistory => '从历史选择';

  @override
  String get desktopImageDetails => '作品信息';

  @override
  String get desktopGettingStarted => '使用引导';

  @override
  String get desktopCloseEsc => '关闭 (Esc)';

  @override
  String get desktopWriteMetadataAndExport => '写入元数据并导出';

  @override
  String get desktopSwitchGallery => '切换图库';

  @override
  String get desktopCreateAResultsSubfolderRecommended => '创建结果子文件夹（推荐）';

  @override
  String get desktopDeleteCurrentCanvas => '删除当前画布';

  @override
  String get desktopRefreshImages => '刷新图片列表';

  @override
  String get desktopCouldNotLoadModelsClickToRetry => '加载模型列表失败，点击重试';

  @override
  String get desktopSingleImage => '单张处理';

  @override
  String get desktopCancelProcessing => '取消处理';

  @override
  String get desktopRightSidebar => '右侧栏';

  @override
  String get desktopScrollTagsRight => '向右查看更多标签';

  @override
  String get desktopScrollTagsLeft => '向左查看更多标签';

  @override
  String get desktopCouldNotDecodeImage => '图片无法解码';

  @override
  String get desktopCopyTo => '复制到';

  @override
  String get desktopDuplicateCurrentCanvas => '复制当前画布';

  @override
  String get desktopCopySeed => '复制种子';

  @override
  String get desktopOpenFullScreenPromptEditor => '大屏编辑提示词';

  @override
  String get desktopViewDetailsAndImport => '完整信息与导入';

  @override
  String get desktopExportAPNGCopyAndKeepTheOriginal => '导出 PNG 副本，原图片保留。';

  @override
  String get desktopExportPNGCopiesDuplicateFilenamesAreNumberedAutomatically =>
      '导出 PNG 副本，重名文件自动编号。';

  @override
  String get desktopLeftSidebar => '左侧栏';

  @override
  String get desktopCanvasDeleted => '已删除画布';

  @override
  String get desktopExportedFiles => '已导出的文件';

  @override
  String get desktopAuthorized => '已授权';

  @override
  String get desktopImageSettingsReloaded => '已重新读取图片中的参数';

  @override
  String get desktopNewImagesAreSavedToTheGalleryYou => '当前图库同时用于浏览和保存新图。';

  @override
  String get desktopOpenOutputFolder => '打开输出文件夹';

  @override
  String get desktopExtensions => '扩展功能';

  @override
  String get desktopBatchProcessing => '批量处理';

  @override
  String get desktopFilterByTag => '按标签筛选';

  @override
  String get desktopSearchGalleries => '搜索图库名称…';

  @override
  String get desktopSearchTags => '搜索标签…';

  @override
  String get desktopNewGallery => '新建图库';

  @override
  String get desktopNewCanvasCtrlShiftN => '新建画布 (Ctrl+Shift+N)';

  @override
  String get desktopCouldNotLoadTheImageItsFileMay => '无法读取这张历史图片，文件可能已被移动或删除';

  @override
  String get desktopMoreSettings => '更多参数';

  @override
  String get desktopViewAndEditMetadata => '查看与编辑写入参数';

  @override
  String get desktopLoadingEndpoints => '正在读取接口…';

  @override
  String get desktopPositivePrompt => '正面提示词';

  @override
  String get desktopNoMatchingTags => '没有匹配的标签';

  @override
  String get desktopNoMatchingGalleries => '没有符合条件的图库';

  @override
  String get desktopClearAllImages => '清空全部作品？';

  @override
  String get desktopClearSearch => '清空搜索';

  @override
  String get desktopRemoveMetadataAndExport => '清除元数据并导出';

  @override
  String get desktopClearSearchLabel => '清除搜索';

  @override
  String get desktopClickToCopyOrDragToAnotherApp => '点击复制图片；按住拖到其他应用';

  @override
  String get desktopGenerateWithABotAccount => '用 Bot 账户生成';

  @override
  String get desktopCanvasesAndReferences => '画布与参考图';

  @override
  String get desktopCanvasHistory => '画布历史';

  @override
  String get desktopConnectWithANovelAIToken => '直连 NovelAI Token';

  @override
  String get desktopGotIt => '知道了';

  @override
  String get desktopPreviewCardSizesAndAspectRatiosImportImages =>
      '示例预览 · 用来查看卡片大小和不同画幅，导入素材后显示你的图片。';

  @override
  String get desktopRemoveThisCanvasAndItsSettingsGeneratedImages =>
      '移除这张画布的提示词和参数，已生成的图片会保留。';

  @override
  String get desktopYouCanAddATokenOrACustom => '稍后可在「我的 → 账号与接入」添加官方令牌或第三方接口。';

  @override
  String get desktopFinishInpaintingToSwitchGalleries => '结束重绘后可切换图库';

  @override
  String get desktopEditEndpoints => '编辑接口';

  @override
  String get desktopCustomCover => '自定义封面';

  @override
  String get desktopSettingsCategories => '设置分类';

  @override
  String get desktopSetupComplete => '设置完成';

  @override
  String get desktopWaitForGenerationToFinishBeforeDeletingThis =>
      '该图库仍有生成任务，请任务结束后再删除';

  @override
  String get desktopCheckTheHighlightedGenerationSettings => '请检查标出的生成参数';

  @override
  String get desktopReadAndEditGenerationSettingsThenExportThe =>
      '读取与编辑生成参数，导出处理后的图片';

  @override
  String get desktopCouldNotReadEndpointsClickToReload => '读取接口失败，重新加载接口';

  @override
  String get desktopAccountsCreationPreferencesAndAppSettings => '账户、创作偏好与应用设置';

  @override
  String get desktopBack => '返回';

  @override
  String get desktopFitToWindow => '适应窗口';

  @override
  String get desktopChooseGallery => '选择图库';

  @override
  String get desktopReloadMetadata => '重新读取元数据';

  @override
  String get desktopBotAccountsRequireAnInvitationYouCanAlso =>
      '需先完成 Bot 授权,当前仅为邀请制;没有邀请请先用直连 Token';

  @override
  String get desktopAccountsAndServices => '账户与服务';

  @override
  String get desktopCreationPreferences => '创作偏好';

  @override
  String get desktopApplication => '应用';

  @override
  String get desktopNetworkAndProxy => '网络与代理';

  @override
  String get desktopBackupAndImport => '备份与导入';

  @override
  String get desktopAppearanceAndExperience => '外观与体验';

  @override
  String get desktopAboutPlana => '关于 Plana';

  @override
  String get desktopReloadEndpoints => '重新加载接口';

  @override
  String get desktopRemoveReference => '移除参考图';

  @override
  String get desktopEachCanvasKeepsItsOwnPromptsCharactersPresets =>
      '每张画布分别保存提示词、角色、预设和采样参数。\n\nVibe、精确参考、图生图、重绘和 LoRA 在画布之间共享。';

  @override
  String get skipStep => '跳过';

  @override
  String get desktopCreationControls => '创作参数';

  @override
  String get desktopRightPanelTabs => '助手 · 灵感 · 法典';

  @override
  String get desktopImagesAndHistory => '图片与历史';

  @override
  String get desktopExpandLeft => '展开左侧栏';

  @override
  String get desktopCollapseLeft => '收起左侧栏';

  @override
  String get desktopExpandRight => '展开右侧栏';

  @override
  String get desktopCollapseRight => '收起右侧栏';

  @override
  String get desktopAllImages => '全部作品';

  @override
  String desktopGalleryCount(int count) {
    return '$count 个图库';
  }

  @override
  String desktopImageCount(int count) {
    return '$count 张作品';
  }

  @override
  String get desktopCouldNotDragThisImageTryAgainOr => '无法拖出这张图片，请重试或使用复制图片';

  @override
  String get desktopTips => '💡 使用提示';

  @override
  String get desktopCouldNotQueueThisMessageYourDraftAnd =>
      '未能加入发送队列，输入和图片已保留，请重试';

  @override
  String get desktopCouldNotReadTheImageSelectItAgain => '读取图片失败，请重新选择';

  @override
  String get desktopCouldNotLoadTheOriginalImageFromHistory =>
      '无法读取选中的历史原图，文件可能已被移动或删除，本次未添加图片';

  @override
  String get desktopCouldNotAddTheOriginalImageFromHistory =>
      '读取历史原图失败，本次未添加图片，请重新选择';

  @override
  String get desktopTheClipboardHasNoImage => '剪贴板里没有图片';

  @override
  String get desktopAddImagesToChat => '将图片添加到对话框';

  @override
  String get desktopTemporaryChatsDisappearWhenYouLeaveImageJobs =>
      '不保存在历史会话中。离开后聊天消失，已开始的出图会继续完成并保存到图库。';

  @override
  String get desktopFinishAddingOrRemovingTheAttachmentsInYour =>
      '请先处理输入框中的附件，排队消息已保留';

  @override
  String get desktopThisChatIsExcludedFromConversationHistory => '此聊天不保存在历史会话中';

  @override
  String get desktopTemporaryChat => '临时聊天';

  @override
  String get desktopAddOneOrMoreImages => '添加图片（可多选）';

  @override
  String get desktopOlderServersCombineMultipleImagesIntoANumbered =>
      '新版接口逐张发送图片；旧版服务会合并为编号参考图。';

  @override
  String get desktopChooseAModelEndpointFirst => '先选一个模型接口';

  @override
  String get desktopWithoutBotAuthorizationChooseAnAvailableFreeModel =>
      '没有 Bot 授权时，可选择可用的免费模型或自己的接口。\n资料只使用本地库。';

  @override
  String get desktopAuthorizeBot => '去 Bot 授权';

  @override
  String get desktopEditMessage => '编辑该信息';

  @override
  String get desktopMessageActions => '消息操作';

  @override
  String get desktopScrollToBottom => '回到底部';

  @override
  String get desktopChatNavigation => '对话导航';

  @override
  String get desktopEnterAnAPIKeyToLoadModels => '先填 API Key 才能拉列表';

  @override
  String get desktopNoModelConfigured => '还没填模型';

  @override
  String get desktopClearConversationHistory => '清空历史会话';

  @override
  String get desktopSearchConversations => '搜索会话';

  @override
  String get desktopConversationActions => '会话操作';

  @override
  String get desktopRenameConversation => '重命名会话';

  @override
  String get desktopConversationName => '会话名称';

  @override
  String get desktopOpenFullImage => '打开大图';

  @override
  String get desktopCopyImage => '复制图片';

  @override
  String get desktopTheOriginalImageIsTemporarilyUnavailable => '原图暂时无法读取';

  @override
  String get desktopAIAssistantImage => 'AI 助手图片';

  @override
  String get desktopImageTemporarilyUnavailable => '图片暂时无法读取';

  @override
  String get desktopViewOriginal => '查看原图';

  @override
  String get desktopChatAndCreationPreferences => '调整对话与创作习惯';

  @override
  String get desktopCloseAssistantSettings => '关闭助手设置';

  @override
  String get desktopPasteFromClipboard => '从剪贴板粘贴';

  @override
  String get desktopPlainTextIsOnAutomaticImportAndGeneration =>
      '纯文本格式已开启，自动写入与自动出图暂不生效。';

  @override
  String get desktopSourcesUsedToLookUpArtistPromptsAnd => '查询画师串与角色时使用的资料来源';

  @override
  String get desktopChangesAreSavedAutomatically => '修改后自动保存';

  @override
  String get desktopImportCharacterReferenceImages => '导入精确参考图库';

  @override
  String get desktopSelectImagesToAddAsCharacterReferences => '点选图片加入精确参考';

  @override
  String get desktopCouldNotSaveCheckFolderPermissionsAndAvailable =>
      '保存失败，请检查文件夹权限和剩余空间';

  @override
  String get desktopBackToCreate => '返回创作';

  @override
  String get desktopDirectorTools => '导演工具';

  @override
  String get desktopInputImages => '待处理图片';

  @override
  String get desktopResultAndHistoryPreview => '结果／历史预览';

  @override
  String get desktopRetrySave => '重试保存';

  @override
  String get desktopAddToInputImages => '加入待处理图片';

  @override
  String get desktopPasteImage => '粘贴图片';

  @override
  String get desktopRemoveInputImage => '移除待处理图片';

  @override
  String get desktopAddAsInput => '加入待处理';

  @override
  String get desktopUsesYourGallerySaveSettingsJPGFillsTransparent =>
      '遵循图库默认保存设置；JPG 会将透明区域合成为白色';

  @override
  String get desktopPaletteSize2256 => '颜色数 2–256';

  @override
  String get desktopAvoidOverRefining => '避免过度细化';

  @override
  String get desktopUpscaleOutput => '放大输出';

  @override
  String get desktopPromptOptional => '提示词（可选）';

  @override
  String get desktopTheResultIsStillInMemoryFreeSome =>
      '保存失败，结果仍在内存中。请释放磁盘空间后重试保存。';

  @override
  String get desktopConversionFinishedRetrySavingTheResultWithoutRunning =>
      '转换已完成，但保存失败。请重试保存；不会再次请求转换。';

  @override
  String get desktopClickTextToEditItTheControlsBelow => '点击文字即可编辑；下方操作作用于整块。';

  @override
  String get desktopFavoriteTag => '收藏标签';

  @override
  String get desktopRemoveFromFavorites => '移出收藏';

  @override
  String get desktopRemovedFromFavorites => '已移出收藏';

  @override
  String get desktopMediumUsesAFixedNegativePresetYourOriginal =>
      'Medium 使用固定负面预设，原负面词已保留';

  @override
  String get desktopSwitchPreset => '切换预设';

  @override
  String get desktopUseThisImageAsTheCover => '用此图片制作封面';

  @override
  String get desktopChooseFromThisGallery => '从这个图库里选择';

  @override
  String get desktopThisGalleryHasNoImagesYet => '这个图库还没有作品';

  @override
  String get desktopChooseFromHistoryLabel => '从历史里选择';

  @override
  String get desktopNoImagesInHistoryYet => '历史里还没有作品';

  @override
  String get desktopUploadAnImageFromDisk => '从本地上传图片';

  @override
  String get desktopRestoreAutomaticCover => '恢复自动封面';

  @override
  String get desktopAutomaticCoverRestored => '已恢复自动封面';

  @override
  String get desktopCoverUpdated => '封面已更新';

  @override
  String get desktopAdjustCover => '调整封面';

  @override
  String get desktopHorizontalPosition => '水平位置';

  @override
  String get desktopVerticalPosition => '垂直位置';

  @override
  String get desktopOrganizeIntoGalleries => '整理到图库';

  @override
  String get desktopRemoveFromWhichGalleries => '从哪些图库移出';

  @override
  String get desktopOnlyMoveImagesFromTheSelectedSourceGalleries =>
      '只移动属于所选来源的图片，其他归属保留';

  @override
  String get desktopTheseImagesHaveNoGalleryYetUseAdd => '这些图片还没有所属图库，请使用“添加”';

  @override
  String get desktopKeepMembershipsInOtherGalleries => '其他图库中的归属保留';

  @override
  String get desktopCreateAGalleryFirst => '先创建一个图库';

  @override
  String get desktopBrowse => '浏览';

  @override
  String get desktopNewImages => '新图';

  @override
  String get desktopGalleryName => '图库名称';

  @override
  String get desktopImagesRemainInAllImagesAndAnyOther =>
      '只删除这个图库，图片仍保存在全部作品和其他所属图库中。';

  @override
  String get desktopDeleteGallery => '删除图库';

  @override
  String get desktopChooseFromThisGalleryLabel => '从本图库选择';

  @override
  String get desktopChooseFromAllImages => '从全部作品选择';

  @override
  String get desktopChooseFromDevicePhotos => '从手机相册选择';

  @override
  String get desktopSetAsGalleryCover => '设为图库封面';

  @override
  String get desktopAddFromAllImages => '从全部作品添加';

  @override
  String get desktopChangeCover => '更换封面';

  @override
  String get desktopAlsoSaveNewImagesHere => '新图也保存到这里';

  @override
  String get desktopFinishEditingToSwitchGalleries => '结束编辑后可切换图库';

  @override
  String get desktopSearchPrompts => '搜索提示词';

  @override
  String get desktopNoPhotosMatchTheseFilters => '没有符合条件的照片';

  @override
  String get desktopImagePreview => '图片预览';

  @override
  String get desktopThisImageIsTemporarilyUnavailable => '这张图片暂时无法读取';

  @override
  String get desktopCreateAnotherGalleryFirst => '还没有其他图库，可以先新建一个';

  @override
  String get desktopSwitchToTheImageSGallery => '切换到图片所属图库';

  @override
  String get desktopChooseAGalleryOrKeepUsingTheCurrent => '选择一个图库；未选定时沿用当前图库';

  @override
  String get desktopAlsoSaveNewImagesToThisGallery => '新图也保存到该图库';

  @override
  String get desktopBrowseGallery => '浏览图库';

  @override
  String get desktopReadyToCreate => '等待灵感落笔';

  @override
  String get desktopEnterAPromptToCreateYourFirstImage => '写下提示词，开始第一张创作';

  @override
  String get desktopChooseOrCreateAGallery => '选择 / 创建图库';

  @override
  String get desktopSaveNewImagesHere => '将新图保存到这里';

  @override
  String get desktopCouldNotPrepareTheImageForCopyingTry => '无法准备要复制的图片，请重试';

  @override
  String get desktopConfirmExport => '确认导出';

  @override
  String get desktopConfirmAndExport => '确认导出并执行';

  @override
  String get desktopExportImages => '导出图片';

  @override
  String get desktopExportFolder => '导出文件夹';

  @override
  String get desktopChooseASaveLocation => '浏览选择保存位置';

  @override
  String get desktopCreateSubfolder => '创建子文件夹';

  @override
  String get desktopAfterExport => '导出后';

  @override
  String get desktopAllImagesIsTheDefaultGalleryThisAction =>
      '“全部作品”是基础图库，始终保留；这里只清理图片。';

  @override
  String get desktopItemsMovedToTrashCanBeRestoredFor =>
      '移入回收站后保留 30 天，可恢复或撤销。';

  @override
  String get desktopQuickBrowseAndBatchExport => '快速浏览与批量导出';

  @override
  String get desktopCloseQuickBrowse => '关闭快速浏览';

  @override
  String get desktopSearchPromptsSeedsOrImageIDs => '搜索提示词、种子或图片编号…';

  @override
  String get desktopClearFilters => '清除筛选';

  @override
  String get desktopSomeOlderImagesAreStillInTheirOriginal =>
      '部分旧作品未能迁移，仍保留在原目录；图库历史可正常使用';

  @override
  String get desktopOpeningTheImagesFolderTimedOutTryAgain => '打开作品文件夹超时，请稍后重试';

  @override
  String get desktopEnterDate => '输入日期';

  @override
  String get desktopChooseADateRangeIncludingTheEndDate => '选择起止日期（包含结束当天）';

  @override
  String get desktopCloseCalendar => '关闭日历';

  @override
  String get desktopPermanentlyDeleteTheOriginalsGenerationSettingsAndApp =>
      '将删除原图、生成参数和应用管理的作品文件，此操作不可恢复。';

  @override
  String get desktopCleanupIsIncompleteCheckYourDiskAndTry => '清理尚未完成，请检查磁盘后重试';

  @override
  String get desktopCouldNotSaveFavoritesCheckYourDiskAnd =>
      '收藏更改尚未保存，请检查磁盘后重试';

  @override
  String get desktopTrashPreview => '回收站预览';

  @override
  String get desktopBackToGallery => '返回图库';

  @override
  String get desktopTrashIsEmpty => '回收站为空';

  @override
  String get desktopCouldNotReadImage => '无法读取图片';

  @override
  String get desktopImportIntoCreate => '导入到创作';

  @override
  String get desktopOriginal => '旧的';

  @override
  String get desktopSaveToTheSelectedFolderRightClickOr =>
      '保存到选定文件夹；右键或长按打开保存设置';

  @override
  String get desktopFolder => '文件夹';

  @override
  String get desktopCurrentImageSetAsTheBaseImage => '已将当前图片用作基础图像';

  @override
  String get desktopHoldToSeeTheMaskedAreaBeforeInpainting =>
      '按住查看重绘前的蒙版区域，松开恢复结果';

  @override
  String get desktopHoldToSeeTheOriginalInpaintArea => '按住查看旧的重绘区域';

  @override
  String get desktopNoOriginalInpaintDataIsAvailableForThis => '这张作品没有可用的重绘前数据';

  @override
  String get desktopCouldNotReadThisImageSOriginalInpaint => '无法读取这张作品的重绘前数据';

  @override
  String get desktopInvalidImageDimensions => '图片尺寸无效';

  @override
  String get desktopImageSaved => '作品已保存';

  @override
  String get desktopImageResolution => '图片分辨率';

  @override
  String get desktopApplyAndCopySeed => '应用并复制种子';

  @override
  String get desktopImportPresetsJSON => '导入预设（JSON）';

  @override
  String get desktopClosePresets => '关闭预设窗口';

  @override
  String get desktopNaturalLanguage => '自然语言';

  @override
  String get desktopAdded => '已写入';

  @override
  String get desktopOptionalInstructionsEGEmphasizeTheRainSoaked =>
      '补充要求(可选)· 例:强调雨天湿透的质感';

  @override
  String get desktopWritingWithAI => 'AI 正在写句子…';

  @override
  String get desktopClickToAddOrRemoveFromThePositive => '点击写入/移出正向提示词';

  @override
  String get desktopRewriteFromAnotherAngle => '换个角度重写';

  @override
  String get desktopClearResultsAndKeepSentencesAlreadyInThe =>
      '清空结果(不动已写进正向词的句子)';

  @override
  String get desktopMyNAI5Quota => '我的 NAI 5 额度';

  @override
  String get desktopIneligible => '无资格';

  @override
  String get desktopCouldNotSaveThisSettingTryAgainLater => '没有设置成功,请稍后再试';

  @override
  String get desktopRelayGeneration => '中转出图';

  @override
  String get desktopTemporarilyUnavailable => '暂不可用';

  @override
  String get desktopCouldNotLoadCanvasHistoryTheOriginalHistory =>
      '无法读取画布历史，原记录已保留';

  @override
  String get desktopCouldNotLoadTheHistoryOrReferencesThe =>
      '历史内容或参考图片无法读取，当前画布未替换';

  @override
  String get desktopAddCharacterReference => '加入精确参考';

  @override
  String get desktopDisabled => '已禁用';

  @override
  String get desktopDoubleClickToEnlarge => '双击放大查看';

  @override
  String get desktopUpscaleFactor => '放大倍率 Scale';

  @override
  String get desktopUpscalingMethod => '放大方式';

  @override
  String get desktopUpscaleThenInpaint => '先超分后重绘';

  @override
  String get desktopInpaintDirectly => '直接重绘';

  @override
  String get desktopUpscaleModel => '超分模型';

  @override
  String get desktopDenoisingStrength => '重绘强度 Denoise';

  @override
  String get desktopHiresSteps => '二段步数 Hires Steps';

  @override
  String get desktopUseAsImageToImageInput => '用作图生图底图';

  @override
  String get desktopReplaced => '已替换';

  @override
  String get desktopOptionalInstructionsEGUseWarmEveningLight =>
      '补充要求(可选)· 例:改成黄昏的暖光';

  @override
  String get desktopAIIsRevising => 'AI 正在整理…';

  @override
  String get desktopReviseAgain => '重新整理一次';

  @override
  String get desktopClearTheResultAndKeepTheTextIn => '清空结果(不动提示词框里的内容)';

  @override
  String get desktopRestorePreviousPrompt => '还原成替换前';

  @override
  String get desktopReplacePositivePrompt => '替换正向提示词';

  @override
  String get desktopStyleReference => '风格参考';

  @override
  String get desktopSwitchToTurbo => '切到 Turbo';

  @override
  String get desktopAddStyleReference => '加入风格参考';

  @override
  String get desktopCustomImageCount => '自定义张数';

  @override
  String get desktopSaveAsLoRAStack => '保存为 LoRA 堆';

  @override
  String get desktopLoRAManager => 'LoRA 管理器';

  @override
  String get desktopWeight => 'Weight 权重';

  @override
  String get desktopThisLoRAHasNoTrainedTextEncoderCLIP =>
      '该 LoRA 未训练文本编码器,CLIP 强度对它无效';

  @override
  String get desktopLinkCLIPToWeight => 'CLIP 跟随权重';

  @override
  String get desktopCLIPStrength => 'CLIP 强度';

  @override
  String get desktopTriggerWordsClickToAddOrRemoveFrom => '触发词 · 点击写入/移出正向提示词';

  @override
  String get desktopDisabledLabel => '已停用';

  @override
  String get desktopClosePreview => '关闭预览';

  @override
  String get desktopLoadingImage => '正在加载图片…';

  @override
  String get desktopScrollToZoomDragToPanDoubleClick =>
      '滚轮缩放 · 拖动查看 · 双击还原或放大 · Esc 关闭';

  @override
  String get desktopComputeAndCosts => '算力与费用';

  @override
  String get desktopAnimaAndKrea2ShareAnInstance => 'Anima 与 Krea 2 共用同一实例';

  @override
  String get desktopSharedQueue => '共享队列';

  @override
  String get desktopNoCharge => '不计费';

  @override
  String get desktopTheFreePublicComputePoolCanBeSlow => '免费公共算力池,不稳定,生成较慢。';

  @override
  String get desktopShutDownWhenIdle => '空闲自动关机';

  @override
  String get desktopInstances => '台数';

  @override
  String get desktopStopThisInstance => '关掉这台';

  @override
  String get desktopShutDown => '关机';

  @override
  String get desktopStopThisInstanceOnly => '只关这一台';

  @override
  String get desktopTheInstanceWasAutomaticallyRemovedThereWasNo =>
      '实例已自动销毁,没有产生费用。';

  @override
  String get desktopDedicatedInstancesRequireBotAuthorizationConnectInProfile =>
      '独享实例需要 Bot 授权,可在「我的」→「账号与接入」中授权。';

  @override
  String get desktopCouldNotSaveTheSizePresetCheckYour => '尺寸预设未能保存，请检查磁盘后重试';

  @override
  String get desktopCouldNotSaveTheDeletionCheckYourDisk => '删除未能保存，请检查磁盘后重试';

  @override
  String get desktopSaveSizePreset => '保存尺寸预设';

  @override
  String get desktopFreeTier105MPOpusCoversA =>
      '免费档（≤1.05 MP）：Opus ≤28 步单张免费；更大按张扣 Anlas。';

  @override
  String get desktopEnterWidthAndHeightDecimalsAreTruncatedAnd =>
      '可手动输入宽高；小数取整数部分，尺寸自动对齐 64 像素。';

  @override
  String get desktopDeleteSizePreset => '删除尺寸预设';

  @override
  String get desktopGenerationTier => '生成档位';

  @override
  String get desktopMedium14FixedStepsEulerAncestral =>
      'Medium · 固定 14 步 · Euler Ancestral';

  @override
  String get desktopAuthorizeYourBotAccountInProfileUnderAccounts =>
      '尚未授权 Bot,去「我的 → 账号与接入」授权后可切';

  @override
  String get desktopAddVibeReference => '加入 Vibe 参考';

  @override
  String get desktopExtractPrompt => '反推提示词';

  @override
  String get desktopExtractedPrompt => '反推结果';

  @override
  String get desktopClaiming => '正在认领…';

  @override
  String get desktopPromptImportMode => '提示词导入方式';

  @override
  String get desktopAIImageCaptioning => 'AI 反推';

  @override
  String get desktopChooseACaptioningModel => '选择反推模型';

  @override
  String get desktopExtractingPrompt => '反推中,请稍候…';

  @override
  String get desktopExtractPromptLabel => '开始反推';

  @override
  String get desktopAddPixelsAroundTheCurrentCanvas => '向当前画布四周添加像素';

  @override
  String get desktopExtendCanvas => '扩展画布';

  @override
  String get desktopThisImageIsTooSmallForAFocused => '图片过小，无法框选重绘';

  @override
  String get desktopFullImageMask => '整图蒙版';

  @override
  String get desktopContextMargin => '上下文边距';

  @override
  String get desktopExtendEdges => '扩展边缘';

  @override
  String get desktopLoadingPreview => '预览加载中…';

  @override
  String get desktopCouldNotDownloadTheOriginalCheckYourConnection =>
      '原图没下下来，检查下网络';

  @override
  String get desktopCouldNotSaveTheRandomDrawTryAgain => '抽取结果保存失败，请重试';

  @override
  String get desktopDeleteDrawHistory => '删除抽取历史？';

  @override
  String get desktopCouldNotDeleteHistoryTryAgain => '历史删除失败，请重试';

  @override
  String get desktopBackToCodex => '返回法典浏览';

  @override
  String get desktopDrawAtRandom => '随机抽取';

  @override
  String get desktopDeleteHistory => '删除历史';

  @override
  String get desktopCouldNotLoadDrawHistoryClickToRetry => '抽取历史加载失败，点击重试';

  @override
  String get desktopNoDrawsYetDrawsWillAppearHereIn => '还没有抽取记录\n抽取结果会按时间保存在这里';

  @override
  String get desktopFavoritesAreFull => '收藏夹已满';

  @override
  String get desktopPreviousEntry => '上一条';

  @override
  String get desktopNextEntry => '下一条';

  @override
  String get desktopPreviousExample => '上一张例图';

  @override
  String get desktopNextExample => '下一张例图';

  @override
  String get desktopImportIntoANewSection => '创建分区并导入';

  @override
  String get desktopAppendedToTheMainPrompt => '已追加到主提示词';

  @override
  String get desktopSearchCodicesByNameOrAuthor => '搜索法典名称 / 作者…';

  @override
  String get desktopClearCodexSearch => '清空法典搜索';

  @override
  String get desktopNoMatchingCodices => '没有匹配的法典';

  @override
  String get desktopRandomInspiration => '随机灵感';

  @override
  String get codexAllEntries => '全部词条';

  @override
  String get desktopBrowseCategories => '分类浏览';

  @override
  String get desktopCouldNotSaveThePreviewSampleTryAgain => '预览示例保存失败，请重试';

  @override
  String get desktopSearchNamesTagsOrPrompts => '搜索名称 / 标签 / 提示词…';

  @override
  String get desktopAddPreviewSample => '添加预览示例';

  @override
  String get desktopDataBackup => '数据备份';

  @override
  String get desktopRefreshPublicLibrary => '刷新公共库';

  @override
  String get desktopManageCategories => '管理类别';

  @override
  String get desktopOnline => '在线';

  @override
  String get desktopSwitchCategory => '切换分类';

  @override
  String get desktopMainPrompt => '主提示词';

  @override
  String get desktopAddCharacter => '加入角色';

  @override
  String get desktopBatchActionsOrRightClickACard => '批量操作（也可右键卡片）';

  @override
  String get desktopMoreActions => '更多操作';

  @override
  String get desktopClickToShowOriginal => '点击显示原图';

  @override
  String get desktopViewDetails => '查看详情';

  @override
  String get desktopPublishingRequiresBotAuthorization => '发布需要 Bot 授权';

  @override
  String get desktopAddAPreviewImageBeforePublishing => '发布需要一张预览图';

  @override
  String get desktopPublishedToThePublicLibrary => '已发布到公共库';

  @override
  String get desktopSyncRequiresBotAuthorization => '同步需要 Bot 授权';

  @override
  String get desktopSavedAndSynced => '已保存并同步';

  @override
  String tagSavedLocallySyncFailed(String reason) {
    return '已保存到本机，公共库同步失败（$reason）。';
  }

  @override
  String get desktopSavedAsALocalCopy => '已存为本地副本';

  @override
  String get desktopUnpublishFromThePublicLibrary => '撤回公共发布';

  @override
  String get desktopBotAuthorizationRequired => '需要 Bot 授权';

  @override
  String get desktopUnpublishedTheLocalCopyIsSaved => '已撤回发布,本地保留';

  @override
  String get desktopTransferOwnership => '转让所有者';

  @override
  String get desktopNewOwnerIDQQNumber => '新主人 ID(QQ 号)';

  @override
  String get desktopConfirmTransfer => '确认转让';

  @override
  String get desktopOwnershipTransferred => '已转让';

  @override
  String get desktopPublished => '已发布';

  @override
  String get desktopCloseEditor => '关闭编辑器';

  @override
  String get desktopCompleteTheRequiredFieldsMarkedInRed => '还有必填项未完成,已用红色标出';

  @override
  String get desktopRequired => '必填';

  @override
  String get desktopImportPreviewImage => '导入预览图';

  @override
  String get desktopCover => '封面';

  @override
  String get desktopReplaceThisPreview => '替换这张预览图';

  @override
  String get desktopOfferToApplyTheseSettingsWhenTheStyle =>
      '用这条画风时,模型对得上会问要不要套用';

  @override
  String get desktopUnpublish => '取消发布';

  @override
  String get desktopTransfer => '转让';

  @override
  String get desktopSaveAsALocalCopy => '另存为本地副本';

  @override
  String get desktopSaveLocalCopy => '存为本地副本';

  @override
  String get desktopSaveAndSync => '保存并同步';

  @override
  String get desktopCloseFilters => '关闭筛选';

  @override
  String get desktopDragToReorderTags => '拖动调整标签顺序';

  @override
  String get desktopDataBackupRequiresBotAuthorization => '数据备份需要 Bot 授权';

  @override
  String get desktopUploadBackup => '上传备份?';

  @override
  String get desktopNoCloudBackupsYet => '云端暂无备份';

  @override
  String get desktopLocalFiles => '本地文件';

  @override
  String get desktopImportOrExportJSONByCategoryFilesAre =>
      '按分类导出 / 导入 JSON,与网页端互通';

  @override
  String get desktopSignInWithABotAccount => '需要 Bot 授权登录';

  @override
  String get desktopRemovedFromMyLibrary => '已移出我的库';

  @override
  String get desktopAddedToMyLibrary => '已加入我的库';

  @override
  String get desktopDownloading => '正在下载…';

  @override
  String get desktopBrowseOnlineDownloads => '去在线下载 →';

  @override
  String get desktopRetrySendingToTheGenerationServer => '重试推送到机房';

  @override
  String get desktopRemoveFromMyLibrary => '删除(移出我的库)';

  @override
  String get desktopUploadMyLoRASafetensors => '上传我的 LoRA(.safetensors)';

  @override
  String get desktopCouldNotSaveTheUndoCheckYourDisk => '撤销未能保存，请检查磁盘后重试';

  @override
  String get desktopAnime => '二次元';

  @override
  String get desktopLoadMore => '加载更多';

  @override
  String get desktopInMyLibrary => '已在我的库';

  @override
  String get desktopAlreadyInLibrary => '库内已有';

  @override
  String get desktopTriggerWords => '触发词';

  @override
  String get desktopViewOnCivitai => '在 Civitai 查看';

  @override
  String get desktopPrivate => '私有';

  @override
  String get desktopViewSource => '查看来源';

  @override
  String get desktopDescription => '简介';

  @override
  String get desktopLoading => '读取中…';

  @override
  String get desktopNoDescription => '(无简介)';

  @override
  String get desktopCouldNotSaveTheLoRAStackCheckYour => 'LoRA 组合未能保存，请检查存档后重试';

  @override
  String get desktopSavingWillReplaceTheLoRAStackWithThe =>
      '已有同名的 LoRA 堆,保存会覆盖它';

  @override
  String get desktopChooseASafetensorsFile => '只支持 .safetensors 文件';

  @override
  String get desktopCouldNotReadTheFileTryAnotherLocation => '读不到这个文件,换个位置再试';

  @override
  String get desktopInvalidSafetensorsFile => '不是有效的 safetensors 文件';

  @override
  String get desktopUploadLoRA => '上传 LoRA';

  @override
  String get desktopAddThisSet => '添加这一组';

  @override
  String get desktopVisibility => '可见性';

  @override
  String get desktopPublic => '公开';

  @override
  String get desktopStartUpload => '开始上传';

  @override
  String get desktopChooseAgain => '重选';

  @override
  String get desktopStillSendingToTheGenerationServerCheckThe =>
      '还在推送机房,稍后到管理器里看';

  @override
  String get desktopImportWebBackup => '导入 web 备份';

  @override
  String get desktopThisBackupContainsNoDataTheAppCan => '这份备份里没有 app 能接收的数据。';

  @override
  String get desktopEnterTheBackendURLFirst => '请先填写后端地址';

  @override
  String get desktopBotAuthorizationComplete => 'Bot 授权成功';

  @override
  String get desktopGetACodeThenCopyTheCommandAnd =>
      '获取授权码后,复制指令发送给 Bot 即可完成授权';

  @override
  String get desktopBackendURL => '后端地址';

  @override
  String get desktopGetAuthorizationCode => '获取授权码';

  @override
  String get desktopCopiedPasteTheCommandIntoYourBotChat => '已复制,粘贴发给 Bot';

  @override
  String get desktopCopyTheCommandAndSendItToThe => '复制指令发送给 Bot';

  @override
  String get desktopCopyCommand => '复制指令';

  @override
  String get desktopDisconnectBotAuthorization => '解除 Bot 授权';

  @override
  String get desktopTheSessionWillBeRemovedFromThisDevice =>
      '将从本机删除会话,需重新授权才能用后端生成。';

  @override
  String get desktopAuthorizationRemoved => '已解除授权';

  @override
  String get desktopAPIKeys => 'API 密钥';

  @override
  String get desktopGenerateWithYourNovelAIClientAndPayFrom =>
      '用自己的 NovelAI 客户端出图,费用从钱包扣';

  @override
  String get desktopDirectToken => '直连 Token';

  @override
  String get desktopTagCompletion => '标签补全';

  @override
  String get desktopEnhancedCompletion => '增强补全';

  @override
  String get desktopOfflineTagLibrary => '离线词库';

  @override
  String get desktopReauthorize => '重新授权';

  @override
  String get desktopDisconnect => '解除授权';

  @override
  String get desktopAuthorize => '去授权';

  @override
  String get desktopCreateKey => '新建密钥';

  @override
  String get desktopNameOptional => '名字(可不填)';

  @override
  String get desktopForExampleTheClientThatWillUseThis => '比如用在哪个客户端';

  @override
  String get desktopKeyCreated => '密钥已新建';

  @override
  String get desktopCopyTheKeyIntoYourClientNowThe =>
      '完整密钥只显示这一次,关掉就看不到了。先复制下来填进客户端;丢了只能撤销再建一把。';

  @override
  String get desktopISavedTheKey => '我已保存';

  @override
  String get desktopRevokeKey => '撤销密钥';

  @override
  String get desktopGenerateWithYourNovelAIClient => '用自己的 NovelAI 客户端出图';

  @override
  String get desktopCopyAddress => '复制地址';

  @override
  String get desktopNoKeysYet => '还没有密钥';

  @override
  String get desktopAdjustTextSizeThroughoutTheAppTheDefault =>
      '即时调整整个应用的文字大小，100% 为默认';

  @override
  String get desktopSetTheHorizontalAlignmentOfTheProfileContent =>
      '调整「我的」页面右侧内容区域的水平位置';

  @override
  String get desktopCenter => '居中';

  @override
  String get desktopLeft => '居左';

  @override
  String get desktopShowToolbox => '显示工具箱';

  @override
  String get desktopShowToolboxInTheTopNavigationOrAccess =>
      '开启时在顶部导航显示，关闭后移回「我的」';

  @override
  String get desktopCodexHoverPreview => '法典悬停预览大图';

  @override
  String get desktopCodexImageHoverHint =>
      '鼠标在词条图片上停留约 0.4 秒可查看大图，单击、移开或滚动即可收起。';

  @override
  String get desktopNoLocalContentToBackUp => '本地没有可备份的内容';

  @override
  String get desktopChooseContentToBackUp => '选择要备份的内容';

  @override
  String get desktopChooseContentToRestore => '选择要恢复的内容';

  @override
  String get desktopCanceled => '已取消';

  @override
  String get desktopDisconnectGoogleAccount => '断开 Google 账号';

  @override
  String get desktopYourDriveBackupsAreRetainedReconnectTheSame =>
      '云端硬盘里的备份会保留,重新连接同一账号即可恢复。';

  @override
  String get desktopNoBackupsInGoogleDriveYet => '云端硬盘里还没有备份';

  @override
  String get desktopNoLocalContentToExport => '本地没有可导出的内容';

  @override
  String get desktopChooseContentToExport => '选择要导出的内容';

  @override
  String get desktopExported => '已导出';

  @override
  String get desktopAccount => '账号';

  @override
  String get desktopBackUpToGoogleDrive => '备份到 Google 云端硬盘';

  @override
  String get desktopRestoreFromGoogleDrive => '从 Google 云端硬盘恢复';

  @override
  String get desktopExportToFile => '导出到文件';

  @override
  String get desktopRestorePreviews => '恢复预览';

  @override
  String get desktopRestoreVibes => '恢复 Vibe';

  @override
  String get desktopSavingCopyingAndDraggingImagesToOtherApps =>
      '保存、复制图片和拖到其他应用共用此设置。';

  @override
  String get desktopImportPreviews => '导入预览';

  @override
  String get desktopImportVibes => '导入 Vibe';

  @override
  String get desktopChooseADetectedProxyAddress => '选择识别到的代理地址';

  @override
  String get desktopReadProxySettingsFromAScreenshot => '识别代理设置截图';

  @override
  String get desktopLocalProxy => '本机代理';

  @override
  String get desktopConnectThroughClashOrAnotherProxyAppStart =>
      '让 Plana 经由 Clash 等本机代理软件联网（请先启动代理软件；已开启系统 TUN 全局接管时通常无需额外配置）。';

  @override
  String get desktopUseLocalHTTPProxy => '使用本机 HTTP 代理';

  @override
  String get desktopTakesEffectImmediatelyUsingTheSavedAddress =>
      '立即启用或关闭，按下方已保存的代理地址生效';

  @override
  String get desktopRetrySavingProxyToggle => '重试保存开关';

  @override
  String get desktopHTTPOrMixedProxyAddress => 'HTTP / Mixed 代理地址';

  @override
  String get desktop7890IsAnExampleUseYourProxyApp =>
      '请填写代理软件中的 HTTP / Mixed 端口（7890 仅为常见示例，勿填订阅链接、控制端口或 SOCKS 端口）；也可点击上方「本机代理」展开，直接粘贴或拖入设置截图自动识别。';

  @override
  String get desktopUnsavedChangesExpandToSave => '有未应用的修改，展开后保存';

  @override
  String get desktopSelectScreenshot => '选择截图';

  @override
  String get desktopCopyAScreenshotOrAddressThenChoosePaste =>
      '复制代理设置截图或端口文字后点「粘贴识别」，也可在本页直接 Ctrl+V 或拖入截图；识别全程在本机完成，不会上传。';

  @override
  String get desktopAppNameForTheConnectionPath => '软件名称（用于路线显示）';

  @override
  String get desktopProxyApplication => '代理软件';

  @override
  String get desktopConnectDirectlyToLocalNetworkAddresses => '本机与局域网直连';

  @override
  String get desktopBypassLocalhostLocalNamesAndPrivateIPAddresses =>
      '访问本机（localhost）、.local 与局域网设备时不走代理，避免本地服务无法连接';

  @override
  String get desktopUnappliedChanges => '有未应用的修改';

  @override
  String get desktopSaveAndApplyUpdatesTheAddressAppName =>
      '「保存并应用」会更新代理地址、软件名称与直连规则，不会改动上方代理开关。';

  @override
  String get desktopTestTheEnteredProxyWithNovelAITestingDoes =>
      '「测试代理」仅检测当前所填地址能否连通 NovelAI，不发送账号令牌、不消耗点数，也不会自动保存或启用代理。';

  @override
  String get desktopActiveConnectionPath => '当前已应用的路线';

  @override
  String get desktopDetectAgain => '重新识别';

  @override
  String get desktopTheLocalProxyAppliesToPlanaNetworkRequests =>
      '本机代理适用于 Plana 的联网请求，包括 NovelAI、AI 助手与资源下载。云端转发仅作用于 NovelAI 官方接口。';

  @override
  String get desktopThePathAboveIsForOfficialNovelAIRequests =>
      '• 路线说明：上方路线仅反映 Plana 应用内设置（系统 TUN 等外部接管不在识别范围）；同时开启两项时，请求会先经过本机代理，再经过云端转发。';

  @override
  String get desktopClearAllGalleryData => '清空全部图库数据';

  @override
  String get desktopCleanUpOriginalInpaintImagesAndMasks => '清理历史重绘原图与蒙版';

  @override
  String get desktopAppStorageUsage => '应用数据占用';

  @override
  String get desktopIncludesPlanaDataCacheAndAutomaticallySavedImages =>
      '仅统计 Plana 数据、缓存与自动保存作品，不含程序本体';

  @override
  String get desktopWalletInformationIsTemporarilyUnavailable => '暂时无法取得钱包信息';

  @override
  String get desktopTransactionsForThisDayAreTemporarilyUnavailable =>
      '当天的流水暂时查不到,稍后再试';

  @override
  String get desktopIndividualTransactions => '逐笔流水';

  @override
  String get desktopNoWalletTransactionsOnThisDay => '当天没有钱包流水';

  @override
  String get desktopPointsSpent => '点数消耗';

  @override
  String get desktopFreeImages => '免费张数';

  @override
  String get desktopAverageSteps => '平均步数';

  @override
  String get desktopDailyDetailsAreUnavailableTheSessionMayHave =>
      '该日明细取不到,可能是会话过期或后端未开放';

  @override
  String get desktopNoGenerationsOnThisDay => '该日无生成记录';

  @override
  String get desktopNoChargesOnThisDay => '该日无计费记录';

  @override
  String get desktopComputeBill => '算力账单';

  @override
  String get desktopCouldNotLoadTheBillPullToRetry => '账单加载失败,下拉重试';

  @override
  String get desktopSharedImageGenerationIsFreeDedicatedInstancesAnd =>
      '免费共享出图不计费,只有独享实例和生成视频才产生费用。';

  @override
  String get desktopGPURentalForImageGeneration => '出图租卡';

  @override
  String get desktopVideoGeneration => '生成视频';

  @override
  String get desktopSharedImageGenerationIsFree => '免费共享出图不计费';

  @override
  String get desktopPreviousBill => '上期账单';

  @override
  String get desktopBillingInProgress => '正在计费中';

  @override
  String get desktopChargeDetails => '消费明细';

  @override
  String get desktopBilling => '账单';

  @override
  String get desktopDailyTransactions => '流水 · 每日';

  @override
  String get desktopCouldNotLoadTheBillReopenThePage => '账单加载失败,退出重进或稍后再试';

  @override
  String get desktopNoPaymentDueThisPeriod => '本期无需支付';

  @override
  String get desktopTotal => '累计';

  @override
  String get desktopNoGenerationsThisMonth => '本月暂无生图记录';

  @override
  String get desktopLocalBilling => '本机账单';

  @override
  String get desktopTransactions => '流水';

  @override
  String get desktopLocalEstimatesMayDifferFromActualNovelAICharges =>
      '本机记录 · 估算值,与 NAI 实扣可能略有出入';

  @override
  String get desktopNoRecordsYetNewDirectModeGenerationsWill =>
      '暂无记录。直连模式的生成会从现在开始记入。';

  @override
  String get desktopPlatformStatistics => '全平台统计';

  @override
  String get desktopAuthorizeABotAccountInProfileUnderAccounts =>
      '全平台统计需 Bot 授权后可见。在「我的 → 账号与接入」完成授权即可。';

  @override
  String get desktopDailyLoadPeriods => '每日负载时段';

  @override
  String get desktopUserActivityPeriods => '用户活跃时段';

  @override
  String get desktopAverageGenerationTime => '平均生成耗时';

  @override
  String get desktopImageGenerations => '生图次数';

  @override
  String get desktopAIChats => 'AI 对话';

  @override
  String get desktopActiveUsers => '活跃用户';

  @override
  String get desktopAllTimePlatformTotals => '历史全局';

  @override
  String get desktopAuthorizeABotAccountInProfileUnderAccountsLabel =>
      '尚未 Bot 授权。在「我的 → 账号与接入」完成授权后,可查看服务端统计与钱包。';

  @override
  String get desktopWallet => '钱包';

  @override
  String get desktopCurrentPeriodLoadPeriodsAverageGenerationTime =>
      '当期指标 · 负载时段 · 平均耗时';

  @override
  String get desktopLow => '低 ';

  @override
  String get desktopHigh => ' 高';

  @override
  String get desktopAuthorizeABotAccountToViewYourWallet =>
      '请先完成 Bot 授权，再查看钱包。';

  @override
  String get desktopThisBackendUsesSeparateNovelAIAndComputeBills =>
      '当前后端使用原账单，可分别查看 NAI 与算力费用。';

  @override
  String get desktopNovelAIBill => 'NAI 账单';

  @override
  String get desktopRefreshWallet => '刷新钱包';

  @override
  String get desktopTransactionsAreTemporarilyUnavailable => '流水暂时查不到';

  @override
  String get desktopMoreTransactionsCouldNotBeLoadedRefreshTo =>
      '后续流水暂未取得，仅显示已加载记录；可刷新重试。';

  @override
  String get desktopBalance => '余额';

  @override
  String get desktopBalanceTemporarilyUnavailableRefreshToRetry =>
      '余额暂时查不到，请刷新重试';

  @override
  String get desktopYourBalanceIsNegativeTopItUpTo => '余额为负,请充值';

  @override
  String get desktopTotalCharges => '累计扣款';

  @override
  String get desktopTotalTopUps => '累计充值';

  @override
  String get desktopPaymentQRCodeSaved => '已保存收款码';

  @override
  String get desktopTheAccountOrBackendHasChangedReopenThe =>
      '账号或后端已切换，请重新打开充值。';

  @override
  String get desktopTopUp => '充值';

  @override
  String get desktopWeChatPay => '微信';

  @override
  String get desktopAlipay => '支付宝';

  @override
  String get desktopPaymentQRCodeNotConfigured => '收款码待配置';

  @override
  String get desktopScanToTransferThenContactTheAdministratorTo =>
      '扫码转账后联系管理员入账';

  @override
  String get desktopClearInput => '清空输入';

  @override
  String get desktopTheConvertedResultWillAppearHere => '转换结果会显示在这里';

  @override
  String get desktopRemoveLoRA => '去除 LoRA';

  @override
  String get desktopScanStopped => '已停止扫描';

  @override
  String get desktopCouldNotReadTheFolderCheckItsPath => '文件夹暂时无法读取，请检查路径后重试';

  @override
  String get desktopUnlinkAndKeepTheOriginalFiles => '取消关联（保留原文件）';

  @override
  String get desktopAllModels => '全部模型';

  @override
  String get desktopClearSelection => '清空选择';

  @override
  String get desktopSupportsNaiv4vibeNaiv4vibebundleAndJson =>
      '支持 .naiv4vibe、.naiv4vibebundle 和 .json';

  @override
  String get desktopReadTheSelectedFolderOnlySubfoldersAreExcluded =>
      '读取所选文件夹，不含子文件夹。';

  @override
  String get desktopAssetActions => '素材操作';

  @override
  String get desktopPinForThisSession => '本次置顶';

  @override
  String get desktopHideForThisSessionAndKeepTheOriginal => '本次隐藏（保留原文件）';

  @override
  String get desktopAddTheSelectionToCreateKeepTheOriginal =>
      '选择后加入创作，保留原文件与已有编码。';

  @override
  String get desktopVibeCloudBackupRequiresBotAuthorization =>
      'Vibe 云备份需要 Bot 授权';

  @override
  String get desktopNoLocalVibesToBackUp => '本地没有 Vibe 可备份';

  @override
  String get desktopBackUpToTheCloud => '备份到云端?';

  @override
  String get desktopTheLocalLibraryIsInSync => '本地已与云端一致';

  @override
  String get desktopRestoreFromTheCloud => '从云端恢复?';

  @override
  String get desktopVibeCloudBackup => 'Vibe 云备份';

  @override
  String get desktopRestoreFromCloud => '从云端恢复';

  @override
  String get desktopBackUpToCloud => '备份到云端';

  @override
  String get desktopPublishingToThePublicLibraryRequiresBotAuthorization =>
      '发布到公共库需要 Bot 授权';

  @override
  String get desktopCouldNotReadTheOriginalPublishingWasCanceled =>
      '无法读取原图,发布已取消';

  @override
  String get desktopAlreadyInTheLocalLibrary => '已在本地库';

  @override
  String get desktopAddedToLocalFavorites => '已收藏到本地';

  @override
  String get desktopNoContentAvailableToPack => '打包失败:无可用内容';

  @override
  String get desktopImportVibeLibrary => '导入 Vibe 素材库';

  @override
  String get desktopCloudBackup => '云备份';

  @override
  String get desktopVibeLibrary => 'Vibe 素材库';

  @override
  String get desktopImportFiles => '导入文件';

  @override
  String get desktopClickToRetry => '点击重试';

  @override
  String get desktopPublishToPublicLibrary => '发布到公共库';

  @override
  String get desktopAllBotUsersWillBeAbleToView =>
      '发布后所有 Bot 用户可在公共库看到并使用此 Vibe(含原图与编码)。';

  @override
  String get desktopPrimaryName => '主名称';

  @override
  String get desktopNameThisVibe => '为这个 Vibe 起个名字';

  @override
  String get desktopEncodingModel => '编码模型';

  @override
  String get desktopRequiredAbout2AnlasPerUncachedEncoding =>
      '必选 · 未缓存约 2 Anlas/个';

  @override
  String get desktopThisVibeHasNoOriginalImageItsExisting =>
      '该 Vibe 无原图,将使用其自带编码直接发布。';

  @override
  String get backupDriveName => 'Google 云端硬盘';

  @override
  String get backupConnecting => '连接中…';

  @override
  String get backupNotConnected => '未连接';

  @override
  String get backupUnchanged => '无改动';

  @override
  String get backupUpToDate => '已一致';

  @override
  String get backupReadFailed => '读取失败';

  @override
  String get backupNoneYet => '暂无备份';

  @override
  String get backupComparing => '比对中…';

  @override
  String get backupCloudReadFailed => '读取云端失败';

  @override
  String get backupNothingToRestore => '没有需要恢复的内容';

  @override
  String get backupCodexFavorites => '法典收藏';

  @override
  String backupPreviewSize(String size) {
    return '预览 $size';
  }

  @override
  String backupReplaceCloudItems(int count) {
    return '覆盖云端现有 $count 条';
  }

  @override
  String backupPreviewLimit(String limit) {
    return '超过 $limit 上限';
  }

  @override
  String backupUploadSize(String size) {
    return '要上传 $size';
  }

  @override
  String backupUploadPreviews(String size) {
    return '要上传预览 $size';
  }

  @override
  String backupGoogleSignInFailed(String error) {
    return 'Google 登录失败：$error';
  }

  @override
  String backupComparingPercent(int percent) {
    return '比对中 $percent%';
  }

  @override
  String backupDriveReadFailed(String error) {
    return '读取云端硬盘失败：$error';
  }

  @override
  String backupDriveInsufficient(String free) {
    return '云端硬盘剩余 $free，空间不足';
  }

  @override
  String backupDriveRemaining(String free, String need) {
    return '云端硬盘剩余 $free，这次要传 $need';
  }

  @override
  String backupFavoritesAdded(int n) {
    return '新增 $n';
  }

  @override
  String backupMinutesAgo(int n) {
    return '$n 分钟前';
  }

  @override
  String backupHoursAgo(int n) {
    return '$n 小时前';
  }

  @override
  String backupDaysAgo(int n) {
    return '$n 天前';
  }

  @override
  String get signInGoogleDrive => '使用 Google 账号登录';

  @override
  String get driveClientNotConfigured =>
      '本版本尚未配置 Google 登录。你可以在高级设置中导入自己的桌面客户端配置。';

  @override
  String get useBundledDriveClient => '使用应用内置的 Google 客户端';

  @override
  String get sidebarEntryMenu => '菜单';

  @override
  String get sidebarPickEntry => '选择用于创作';

  @override
  String get sidebarSelectAndReturn => '选中并返回';

  @override
  String get sidebarDeselectAndReturn => '取消选择并返回';

  @override
  String get sidebarPreviousEntry => '上一项';

  @override
  String get sidebarNextEntry => '下一项';

  @override
  String get temporaryInspirationBlocks => '临时灵感块';

  @override
  String get semanticPromptGrouping => '语义分块';

  @override
  String get semanticPromptGroupingLite => '语义分块 · 轻量版';

  @override
  String get saveSelectionAsInspiration => '存为灵感块';

  @override
  String get editInspirationBlock => '编辑灵感';

  @override
  String get blockEditorPlacement => '块编辑面板位置';

  @override
  String get blockEditorPlacementHint => '点击命名块时，在词块附近或提示词侧边栏旁打开编辑面板。';

  @override
  String get completionPlacement => '提示词补全位置';

  @override
  String get studioCompletionPlacement => '大屏编辑提示词补全位置';

  @override
  String get studioCompletionPlacementHint => '在光标附近或大屏编辑器右侧检视器下方显示补全建议';

  @override
  String get completionPlacementHint => '在光标附近或提示词卡片侧面显示补全建议';

  @override
  String get completionFollow => '跟随';

  @override
  String get completionSide => '固定侧面';

  @override
  String get increaseTagWeight => '提高权重';

  @override
  String get decreaseTagWeight => '降低权重';

  @override
  String get danbooruWiki => 'D 站 Wiki';

  @override
  String get deleteWholeBlock => '删除整块';

  @override
  String get wholeBlock => '整块';

  @override
  String get disableBlock => '禁用整块';

  @override
  String get enableBlock => '启用整块';

  @override
  String get unpackBlock => '解散为散词';

  @override
  String get selectBlockTag => '点击块内词条即可编辑';

  @override
  String get pairedPromptBlock => '正负配对';

  @override
  String get vibeOriginalPreview => '参考原图';

  @override
  String get vibePreviewFull => '查看完整比例';

  @override
  String get vibePreviewFill => '铺满预览';

  @override
  String get vibeDetailStrength => '默认强度';

  @override
  String get vibeDetailExtracted => '默认信息提取';

  @override
  String get vibeEncodeOnGenerate => '未编码（生成时自动编码）';

  @override
  String get vibeRemoveFromPanel => '从生成面板移除';

  @override
  String get materialLibrarySamples => '示例预览';

  @override
  String get materialLibraryMyAssets => '我的素材';

  @override
  String get materialLibraryLocalFolder => '本地文件夹';

  @override
  String get publicVibeSearchHint => '搜索公共库名称…';

  @override
  String get publicVibeSelectHint => '点选公共 Vibe，确认后下载并加入创作';

  @override
  String get libraryCollectLocally => '收藏到本地';

  @override
  String get foldLibraryImports => '导入时自动成块';

  @override
  String get foldLibraryImportsHint =>
      '控制灵感库、外部库、法典和 AI 助手基础预设导入的库词。关闭后可逐词编辑，语义分块预设仍会生成命名块。';

  @override
  String get foldAfterInspirationSave => '保存后自动合并成块';

  @override
  String get foldAfterInspirationSaveHint => '把选中的提示词存入灵感库后，在原位置合并为一个命名块。';

  @override
  String get savedWithoutFolding => '已存入灵感库。当前选区已变化或与其他块共用权重，保留原文。';

  @override
  String sidebarLocalEntries(int n) {
    return '$n 个本地条目';
  }

  @override
  String codexDeckCandidates(int count) {
    return '$count 候选';
  }

  @override
  String get codexDeckSeen => '已阅';

  @override
  String get codexDeckNoRepeat => '不重复';

  @override
  String get codexDeckReshuffle => '重洗';

  @override
  String get codexDeckRecent => '最近抽取';

  @override
  String get codexDeckHistory => '全部历史';

  @override
  String get codexDeckBack => '返回随机灵感';

  @override
  String get codexDeckFirst => '抽一张看看';

  @override
  String get codexDeckDayBefore => '前天';

  @override
  String get codexDeckDates => '按日期跳转';

  @override
  String get codexDeckClear => '清空历史';

  @override
  String codexDeckClearMessage(int count) {
    return '将清空所有法典的 $count 条抽取记录。';
  }

  @override
  String get codexCloseDrawDesk => '收起随机灵感';

  @override
  String get codexMyFavorites => '我的收藏';

  @override
  String get codexRecentAdditions => '本次更新';

  @override
  String get codexGalleryView => '图册视图';

  @override
  String get codexGroupNavigation => '画风分组定位';

  @override
  String get codexGroupNavigationHint =>
      '点击或拖动跳转分组。滚轮和上下方向键可切换分组，Home 和 End 可跳到首尾。';

  @override
  String get codexGroupedView => '按画风分组';

  @override
  String get codexListView => '紧凑列表';

  @override
  String get codexDensityCompact => '紧凑';

  @override
  String get codexDensityNormal => '标准';

  @override
  String get codexDensityLarge => '大图';

  @override
  String get codexCardDensity => '切换卡片密度';

  @override
  String get codexEntryDetails => '词条详情';

  @override
  String get codexCollapseTree => '全部收起';

  @override
  String get codexExpandTree => '展开目录';

  @override
  String get codexEnterCategory => '进入分类';

  @override
  String get codexDrawCategory => '仅抽此类';

  @override
  String get codexResetFilters => '重置筛选';

  @override
  String get codexCategoryless => '未分类';

  @override
  String get codexOnlyFavorites => '仅看收藏';

  @override
  String get codexEmptyFavorites => '没有匹配的收藏词条';

  @override
  String get codexFullDetails => '展开详情';

  @override
  String get codexAppendMain => '追加主提示词';

  @override
  String get codexNewSection => '导入新分区';

  @override
  String get codexDrawScope => '抽选范围';

  @override
  String get codexWideOriginal => '导入原图';

  @override
  String get codexWideSingle => '单张大展台';

  @override
  String get codexWideTrio => '三张并排挑';

  @override
  String get codexWideReshuffle => '重洗牌堆';

  @override
  String get codexWideSameCategory => '在此类中继续抽取';

  @override
  String get codexWideBrowseCategory => '去图鉴看全部';

  @override
  String get codexWideNext => '抽下一张';

  @override
  String get codexWideDeal => '换一批';

  @override
  String get codexWideHistory => '查看历史';

  @override
  String get codexWideHideHistory => '收起历史';

  @override
  String rulesDropUnsupported(String file) {
    return '$file：请选择 YAML 或 JSON 规则预设';
  }

  @override
  String rulesDropUnreadable(String file) {
    return '无法读取 $file';
  }

  @override
  String metadataRemoveBatchImage(String name) {
    return '从本批次移除 $name';
  }

  @override
  String get proxyExpandDetails => '展开详细设置';

  @override
  String get proxyCollapseDetails => '收起详细设置';

  @override
  String get modelPresetMemory => '按模型独立记住启用状态';

  @override
  String get modelPresetOfficial => '官方预设';

  @override
  String get modelPresetCustom => '自定义';

  @override
  String get modelPresetNew => '新建自定义';

  @override
  String get modelPresetNone => '无预设';

  @override
  String get modelPresetOff => '无';

  @override
  String get modelPresetEnabled => '已启用';

  @override
  String get modelPresetUsingCustom => '正在使用自定义';

  @override
  String get modelPresetIdle => '已关闭（无拼接）';

  @override
  String get modelPresetOriginal => '直接使用画布中的原始提示词。';

  @override
  String get modelPresetQuality => '正面质量词';

  @override
  String get modelPresetNegative => '负面预设';

  @override
  String get modelPresetView => '查看全文';

  @override
  String get modelPresetCopy => '存为自定义';

  @override
  String get modelPresetShared => '我的自定义预设（全模型共用）';

  @override
  String get modelPresetImportSort => '拖入 JSON 导入，拖动卡片排序';

  @override
  String get modelPresetEmpty => '暂无自定义预设';

  @override
  String get modelPresetBound => '已绑定';

  @override
  String get modelPresetTemporary => '画布临时使用';

  @override
  String modelPresetReset(String model) {
    return '$model 设为无';
  }

  @override
  String get modelPresetMedium => 'Medium 档生成时使用固定的 Heavy 负面预设。';

  @override
  String get modelPresetHuman => 'Human Focus 人物';

  @override
  String get modelPresetFurry => 'Furry Focus 兽人';

  @override
  String get modelPresetQualityTier => 'Quality 质量词';

  @override
  String get promptPresetDesktopImportHint => '可拖入或多选 JSON 文件导入，拖动预设可调整顺序。';

  @override
  String get promptPresetTouchImportHint => '可多选 JSON 文件导入，长按预设可调整顺序。';

  @override
  String get promptPresetSelectJson => '请选择 JSON 预设文件';

  @override
  String get promptPresetFileTooLarge => '单个预设文件不能超过 5 MB';

  @override
  String promptPresetsImported(int count) {
    return '已导入 $count 个预设，相同编号已更新';
  }

  @override
  String get promptPresetSaveFailed => '预设保存失败，请检查存储空间和文件权限后重试。';

  @override
  String emptyTemporaryPrompt(String side) {
    return '这个块还没有$side提示词，在这里输入即可添加';
  }

  @override
  String releaseToAction(String action) {
    return '松开以$action';
  }

  @override
  String codexWideRelated(String category, int count) {
    return '同属 $category · $count 条词条';
  }

  @override
  String get savedEndpoints => '已保存的接口';

  @override
  String get endpointService => '服务商';

  @override
  String get endpointConnection => '连接设置';

  @override
  String get endpointName => '接口名称';

  @override
  String get endpointPath => '请求路径';

  @override
  String get chatModelField => '对话模型';

  @override
  String get galleryDragFeel => '拖动跟手曲线';

  @override
  String get galleryDragFeelHint => '调整拖动图库卡片时相邻卡片让位、松手后卡片归位的动画。';

  @override
  String get galleryDragCrisp => '利落';

  @override
  String get galleryDragSmooth => '丝滑';

  @override
  String get galleryDragBouncy => '微弹';

  @override
  String galleryMovedTo(String name, int position) {
    return '已将「$name」移至第 $position 位';
  }

  @override
  String get noImageModelsAvailable => '暂无可用的出图模型';

  @override
  String get noModelsInGroup => '这个接口没有列出此类模型，可手动填写模型 ID。';

  @override
  String get endpointModelTypeMismatch => '请将此模型填入对应的模型栏。';

  @override
  String get diagnosticLogs => '日志诊断';

  @override
  String get writeDiagnosticLogs => '写入日志文件';

  @override
  String get writeDiagnosticLogsHint =>
      '排查问题时开启，记录启动、页面切换和错误。文本日志不含提示词、API Key 或登录凭据。';

  @override
  String get diagnosticDirectory => '日志目录';

  @override
  String get diagnosticDirectoryHint => '在资源管理器中查看当前用户的日志文件。';

  @override
  String get diagnosticOpen => '打开';

  @override
  String get copyDiagnostics => '复制诊断信息';

  @override
  String get copyDiagnosticsHint => '复制版本、系统、显卡和本机服务配置状态，方便反馈问题。';

  @override
  String get diagnosticWriteFailed => '无法更改日志设置，请检查用户数据目录是否可写。';

  @override
  String get diagnosticOpenFailed => '无法打开日志目录，请检查当前用户是否有访问权限。';

  @override
  String get diagnosticCopyFailed => '复制诊断信息失败，请重试。';

  @override
  String get diagnosticTimestamp => '记录时间 (UTC)';

  @override
  String get diagnosticOperatingSystem => '操作系统';

  @override
  String get diagnosticDisplayAdapters => '显卡';

  @override
  String get diagnosticAccountMode => '账号接入方式';

  @override
  String get diagnosticNaiAccount => 'NovelAI 直连配置';

  @override
  String get diagnosticBotSession => 'Bot 本地授权';

  @override
  String get diagnosticEnabledEndpoints => '已启用的 AI 接口数量';

  @override
  String get diagnosticHttpProxy => '本机 HTTP 代理';

  @override
  String get diagnosticConfigured => '已配置';

  @override
  String get diagnosticExpired => '已过期';

  @override
  String get compareImages => '图片比对';

  @override
  String get swapAB => '交换 A / B';

  @override
  String get onlyInA => '仅 A';

  @override
  String get onlyInB => '仅 B';

  @override
  String get weightChanged => '权重不同';

  @override
  String get orderChanged => '位置不同';

  @override
  String get identical => '相同';

  @override
  String identicalN(int n) {
    return '$n 项相同';
  }

  @override
  String differentN(int n) {
    return '$n 项不同';
  }

  @override
  String get retryStripImage => '最后一次重试不带图';

  @override
  String get retryStripImageDesc => '最后一次失败重试时去掉附图';

  @override
  String get compareSideBySide => '并排对照';

  @override
  String get compareContain => '完整';

  @override
  String get compareCover => '铺满';

  @override
  String get compareResetView => '重置视图';

  @override
  String get compareClear => '清空槽位';

  @override
  String get compareOpenFile => '打开本地文件';

  @override
  String get comparePickGallery => '从图库选图';

  @override
  String compareDrop(String slot) {
    return '拖入图片到槽位 $slot';
  }

  @override
  String get comparePairHint => '一次选择两张可同时填入 A 和 B';

  @override
  String compareEmptySlot(String slot) {
    return '未选择图 $slot';
  }

  @override
  String get compareEmpty => '选择两张带生成信息的图片';

  @override
  String get compareInspectHint => '可对比生成参数、正负向提示词、权重和角色坐标。';

  @override
  String get compareAllChanges => '全部变更';

  @override
  String get compareDiffOnly => '仅看差异词';

  @override
  String get compareNoMatches => '没有这类差异';

  @override
  String compareUseSide(String slot) {
    return '导入图 $slot 参数';
  }

  @override
  String get compareCopyReport => '复制差异报告';

  @override
  String get compareOriginals => '查看 A / B 原文';

  @override
  String get compareReady => '两张图已就绪';

  @override
  String get compareZoomIn => '放大';

  @override
  String get compareZoomOut => '缩小';

  @override
  String get compareTagPosition => '位置';

  @override
  String get compareMetadataHint => '使用带生成信息的原图可同时比对提示词';

  @override
  String get studioSearchLibrary => '搜索灵感名称、拼音或词条…';

  @override
  String get studioNoMatches => '没有匹配的灵感';

  @override
  String get studioOriginalWeights => '原权重';

  @override
  String get studioBlockWeight => '整块权重';

  @override
  String get studioIndependentWeights => '保留块内独立权重';

  @override
  String get studioCopyBlock => '复制整块';

  @override
  String get studioParent => '返回上级';

  @override
  String get temporaryBatchPick => '多选挑图批量处理…';

  @override
  String get temporaryBatchTarget => '目标图库';

  @override
  String get temporaryBatchFile => '转入标准图库';

  @override
  String get temporaryBatchZip => '仅打包所选 ZIP';

  @override
  String temporaryBatchAll(int count, String name) {
    return '整批转入「$name」（$count 张未收录）';
  }

  @override
  String temporaryBatchCount(int count, int total) {
    return '已选 $count / $total 张';
  }

  @override
  String temporaryBatchFiled(int count) {
    return '已转入 $count 张';
  }

  @override
  String get studioMain => '主体提示词';

  @override
  String get studioSections => '主提示词与分区';

  @override
  String get studioPosOnly => '仅正面';

  @override
  String get studioNegOnly => '仅负面';

  @override
  String get studioGlobal => '全局主体';

  @override
  String get studioWritePositive => '写入：正面';

  @override
  String get studioWriteNegative => '写入：负面';

  @override
  String get studioSection => '分区';

  @override
  String get studioFocusHere => '切到此栏输入';

  @override
  String get studioPack => '合并成块';

  @override
  String get studioBoth => '同屏';

  @override
  String get studioExpand => '在中栏展开编辑';

  @override
  String get studioBlock => '块编辑';

  @override
  String get studioCopyComplete => '复制完整提示词';

  @override
  String get studioFocused => '当前输入焦点';

  @override
  String get studioOutline => '提示词大纲';

  @override
  String get studioNoLocal => '暂无可插入的本地灵感';

  @override
  String get studioTranslateFailed => '暂时无法翻译，可按原文插入。';

  @override
  String get studioLoading => '正在读取灵感库…';

  @override
  String get studioNoPositive => '此块没有正面提示词';

  @override
  String get studioNoNegative => '此块没有负面提示词';

  @override
  String get studioLibrary => '灵感库快插';

  @override
  String get studioInspectHint => '点选词条调整权重，双击块进入编辑。';

  @override
  String get studioPosition => '画布站位';

  @override
  String get studioRemoveBlock => '移除此块';

  @override
  String get studioInspector => '词条与块检视器';

  @override
  String get studioNegative => '负面排除词';

  @override
  String get studioAddTags => '输入英文或中文添加标签';

  @override
  String get studioUp => '返回上一级';

  @override
  String get studioRedo => '重做';

  @override
  String get studioResetWeight => '重置权重';

  @override
  String get studioManual => '手动';

  @override
  String get studioCopyTag => '复制词条';

  @override
  String get studioDisableTag => '暂时禁用';

  @override
  String get studioDeleteTag => '删除词条';

  @override
  String get studioCompleting => '正在补全';

  @override
  String get studioReturnInspector => '返回检视';

  @override
  String get temporaryName => '临时图库';

  @override
  String get temporaryScope => '当前画布 · 退出时清理';

  @override
  String get temporaryCollectSaved => '收录到「已保存」图库';

  @override
  String get temporaryCollectHint => '单独保存图片时，同时收录到 Plana 的「已保存」图库。';

  @override
  String get temporaryExitPolicy => '临时图库退出清理';

  @override
  String get temporaryPolicyHint => '按画布处理未收录的临时图片，已收藏或已保存到图库的作品不受影响。';

  @override
  String get temporaryClearAll => '全部清理';

  @override
  String get temporaryKeepLatest => '保留最近';

  @override
  String get temporaryKeepCount => '每画布保留最新未收录图';

  @override
  String get temporaryKeepHint => '每个画布各自保留此数量的临时图片。';

  @override
  String get temporaryConfirmExit => '退出时处理方式';

  @override
  String get temporaryConfirmHint => '有未收录临时图待清理时弹窗确认，可选择先按画布打包 ZIP。';

  @override
  String get temporaryDirectHint => '退出时直接按上方规则清理未收录的临时图。';

  @override
  String get temporaryArchiveHint => '退出时先按画布打包 ZIP 到单独保存文件夹，成功后再按上方规则清理。';

  @override
  String get temporaryHistoryCount => '底栏历史初始加载数';

  @override
  String get temporaryHistoryHint => '打开或切换图库时加载全部历史图，本轮新图继续追加。';

  @override
  String get temporaryHistoryHelp => '填 0 表示全部加载。此设置仅影响创作页底栏的显示。';

  @override
  String get temporaryFolder => '选择单独保存文件夹';

  @override
  String get temporaryPacking => '正在打包 ZIP';

  @override
  String get temporaryCancelPack => '取消打包';

  @override
  String get temporaryDeleteQuestion => '删除画布及其临时图片？';

  @override
  String get temporaryExitQuestion => '退出前处理临时图库';

  @override
  String get temporarySkipPrompt => '记住本次选择，下次退出不再询问';

  @override
  String get temporaryZipDelete => '打包 ZIP 并删除画布';

  @override
  String get temporaryZipExit => '按画布打包 ZIP 并退出';

  @override
  String get temporaryCleanDelete => '清理并删除画布';

  @override
  String get temporaryCleanExit => '清理并退出';

  @override
  String get temporaryStar => '收藏到图库';

  @override
  String get temporaryFile => '加入标准图库';

  @override
  String get temporaryFiled => '已加入所选图库';

  @override
  String get temporaryRecoveryQuestion => '清理上次异常退出留下的临时图片？';

  @override
  String get temporaryRecoveryHint => '已收录到正式图库的作品会继续保留。';

  @override
  String get temporaryLoadError => '临时图库未能载入 · 重试';

  @override
  String temporaryCount(int n) {
    return '$n 张';
  }

  @override
  String temporaryMore(int n) {
    return '加载更多（+$n）';
  }

  @override
  String temporaryCloseCounts(int total, int collected, int kept, int removed) {
    return '共 $total 张，$collected 张已收录到图库，$kept 张将留到下次，$removed 张将被清理。';
  }

  @override
  String temporaryRecovered(int n) {
    return '上次异常退出留下 $n 张临时图片';
  }

  @override
  String temporaryPacked(int n) {
    return '已按画布打包 $n 个 ZIP';
  }

  @override
  String get temporaryBusy => '临时图库仍在生成、排队或保存，请在任务完成或取消后重试。';

  @override
  String temporaryOpenFailed(String error) {
    return '无法打开临时图库：$error';
  }

  @override
  String temporaryActionFailed(String error) {
    return '操作失败：$error';
  }

  @override
  String temporarySavedPath(String path) {
    return '已保存到 $path';
  }

  @override
  String temporaryCleanupFailed(String error) {
    return '临时图库处理未完成：$error';
  }

  @override
  String get temporaryAsk => '每次询问';

  @override
  String get temporaryDirectClean => '直接清理';

  @override
  String get temporaryArchiveThenClean => '打包后清理';

  @override
  String get temporaryInitialCountLabel => '打开或切换图库时初始加载';

  @override
  String temporaryLimitedHistory(int n) {
    return '打开或切换图库时初始加载最近 $n 张，本轮新图继续追加。';
  }

  @override
  String temporarySingleLead(String quantity) {
    return '本次有 $quantity未收录临时图将被清理。';
  }

  @override
  String temporaryMultiLead(int canvases, String quantity) {
    return '$canvases 个画布共有 $quantity未收录临时图将被清理。';
  }

  @override
  String temporaryCleanStat(int n) {
    return '$n 张待清理';
  }

  @override
  String temporaryCollectedStat(int n) {
    return '$n 张已收录保留';
  }

  @override
  String temporaryKeptStat(int n) {
    return '$n 张留到下次';
  }

  @override
  String temporarySingleDetail(String name) {
    return '涉及画布：$name。已收藏或已保存到图库的作品不受影响。';
  }

  @override
  String temporaryMultiDetail(String details) {
    return '按画布拆分：$details。打包 ZIP 会按画布名分别归档。';
  }

  @override
  String temporaryCanvasCountDetail(String name, String status) {
    return '$name（$status）';
  }

  @override
  String get temporaryRememberHint =>
      '选择「打包 ZIP 并退出」会记为「打包后清理」，选择「清理并退出」会记为「直接清理」。';

  @override
  String get temporarySingleZipExit => '打包 ZIP 并退出';

  @override
  String get guideBrowseManual => '浏览使用手册';

  @override
  String get guideBanner => '初次使用 Plana？可以先设置生成接入和图片保存位置。';

  @override
  String get guideOpen => '打开使用引导';

  @override
  String get guideWelcome => '欢迎';

  @override
  String get guideAppearance => '外观';

  @override
  String get guideGeneration => '生成接入';

  @override
  String get guideBotStep => 'Bot 授权与扩展';

  @override
  String get guideStorage => '保存与图库';

  @override
  String get guideFinish => '完成与速查';

  @override
  String get guideWelcomeSub => '认识桌面工作台';

  @override
  String get guideAppearanceSub => '主题与配色';

  @override
  String get guideAccessSub => '账号与接口';

  @override
  String get guideBotSub => '生成或可选扩展';

  @override
  String get guideStorageSub => '目录、图库与格式';

  @override
  String get guideFinishSub => '核对设置，开始创作';

  @override
  String guideProgress(int step, int total, String title) {
    return '第 $step 步，共 $total 步 · $title';
  }

  @override
  String get guideLater => '之后可以在「我的」中调整这些设置。';

  @override
  String get guideCompleteBack => '完成并返回';

  @override
  String get guideStart => '开始创作';

  @override
  String get guideSkipExtensions => '跳过扩展';

  @override
  String get guideNeedAccess => '请保存令牌，或暂时跳过接入设置。';

  @override
  String get guideNeedBot => '使用 Bot 生成需要先完成授权。';

  @override
  String get guideIntroLead => '选好外观、生成接入和保存习惯，就可以在桌面工作台开始创作。';

  @override
  String get guideWrite => '写提示词';

  @override
  String get guideWriteBody =>
      '在三栏工作台编排分区和角色，边写边补全，也能从灵感库快插。AI 助手可通过 API 或 ChatGPT 订阅起草提示词。';

  @override
  String get guideCanvases => '管理多画布';

  @override
  String get guideCanvasesBody => '点画布栏的＋新建，双击标签改名。每个画布分别保留提示词、画幅和临时图库。';

  @override
  String get guideContinueImage => '从图片继续创作';

  @override
  String get guideImageBody => '拖入带生成参数的图片，可逐项选择提示词、角色和参数。普通图片可以用作参考图或图生图底图。';

  @override
  String get guideThemeLead => '更改明暗模式或配色，可以在画布预览里看到效果。';

  @override
  String get guideThemePreview => '画布预览';

  @override
  String get guideOfficial => '官方 Token';

  @override
  String get guideOfficialHint => '使用 NovelAI 访问令牌';

  @override
  String get guideEmailHint => '使用 NovelAI 官方账号登录';

  @override
  String get guideThirdHint => 'NovelAI 或 OpenAI 兼容格式';

  @override
  String get guideBotHint => '使用受邀账号，在下一步授权';

  @override
  String get guideAccessLead => '选择生成图片的方式，也可以暂时跳过，先浏览工作台。';

  @override
  String get guideLocalProxy => '本机代理快速配置';

  @override
  String get guideAuthorize => '授权 Bot 以生成图片';

  @override
  String get guideOptional => '可选扩展';

  @override
  String get guideOptionalBody => '受邀账号可在这里开启扩展。使用官方或第三方接口生成图片时，可以跳过这一步。';

  @override
  String get guidePerks =>
      'Anima、Krea 2 等额外模型，公共 Vibe、画师串和角色 OC，以及 WD Tagger 图片反推。';

  @override
  String get guideBackupOptions =>
      'Plana 云备份通过 Bot 同步灵感库与 Vibe。Google 云端硬盘使用 Google 登录，本地文件备份可直接使用。';

  @override
  String get guideStorageLead => '选择单图导出位置、当前画布的图库和单图格式。';

  @override
  String get guideDirectory => '单独保存文件夹';

  @override
  String get guideDirectoryHint => '单图保存和临时图库 ZIP 共用此位置。';

  @override
  String get guideUnset => '首次保存时选择';

  @override
  String get guidePickFolder => '选择文件夹';

  @override
  String get guideClearFolder => '恢复未指定';

  @override
  String get guideCurrentGallery => '当前画布的图库';

  @override
  String get guideStandard => '标准图库';

  @override
  String get guideStandardHint => '生成时自动归档，保留原图与生成参数。';

  @override
  String get guideTempHint => '按画布暂存；未收录的图片按退出规则处理，可提前收录或打包 ZIP。';

  @override
  String get guideNewTemp => '新建画布也默认使用临时图库';

  @override
  String get guideFormat => '默认单图保存格式';

  @override
  String get guideJpgHint =>
      'JPG 不保留生成参数。需要从导出图恢复参数时，请选 PNG 或 WebP，并在保存设置中保留原始元数据。';

  @override
  String get guideReady => '生成接入已配置，可以开始创作。';

  @override
  String get guideNotReady => '偏好已保存。准备生成时，可在「我的 → 账号与接入」添加账号。';

  @override
  String get guideNoAccess => '暂未配置';

  @override
  String get guideSavedOfficial => '官方 Token · 已保存';

  @override
  String get guideBotReady => 'Bot 账户 · 已授权';

  @override
  String get guideNoBot => '暂未授权，可按需开启';

  @override
  String get guideSaveFormat => '保存与格式';

  @override
  String get guideMode => '图库模式';

  @override
  String get guideTips => '桌面速查';

  @override
  String get guideImportTip => '把参数带回画布';

  @override
  String get guideImportTipBody => '把原图拖到创作页，在导入预览里勾选要使用的部分。';

  @override
  String get guideStudioTip => '打开大屏提示词编辑';

  @override
  String get guideStudioTipBody => '点提示词卡的展开按钮进入三栏工作台。点命名块可以编辑整块或块内词条。';

  @override
  String get guideTempTip => '多选收录或打包临时图';

  @override
  String get guideTempTipBody => '在临时图库打开「批量处理」，可挑图转入标准图库，或只打包所选。';

  @override
  String get guideToolsTip => '去工具箱比图、查参数';

  @override
  String get guideToolsTipBody => '在「图片比对」把两张原图放入 A、B 槽。在「图片元数据」可查看、改写或批量导出副本。';

  @override
  String get temporaryNewCanvas => '新建画布默认使用临时图库';

  @override
  String get temporaryNewCanvasHint => '新建、复制或恢复画布时自动使用临时图库；已有画布保持原样。';

  @override
  String get guideTempDetail =>
      '收藏或转入标准图库的图片会保留；单张保存与打包 ZIP 写入所选文件夹（开启「收录到已保存」时单张保存也会在 Plana 留一份）；打包 ZIP 后临时图仍按退出规则处理。';

  @override
  String get guideNewTempShort => '新画布默认临时图库';

  @override
  String get captureCrashDumps => '保留原生崩溃转储';

  @override
  String get captureCrashDumpsHint => 'Windows 闪退时在本机保留小型内存转储。导出报告时可单独选择是否附带。';

  @override
  String get interruptedSessionNotice => '上次运行未完整退出。要导出那次的诊断报告吗？';

  @override
  String get cleanDiagnosticLogs => '清理历史诊断日志';

  @override
  String get cleanDiagnosticLogsBody =>
      '将删除已结束会话的诊断记录、详细文本日志和本机崩溃转储。如需反馈，请先导出。正在运行的窗口会继续记录。';

  @override
  String diagnosticStorageHint(String size) {
    return '共 $size，右侧为已结束会话可释放的空间。';
  }

  @override
  String get diagnosticCleanupPartial => '部分诊断文件正被占用或无法删除，可稍后重试。';

  @override
  String get rulesSettingsTabHint => '资料、规则与预设';

  @override
  String get imageImportExtractWithAi => 'AI 反推提示词';

  @override
  String get galleryExportNoFilename => '无法分配新的图片文件名';

  @override
  String get galleryExportOutsideTemporary => '请选择临时图库以外的保存位置';

  @override
  String get imageImportPromptsOnly => '仅提示词';

  @override
  String get imageImportWithCharacters => '词 + 角色';

  @override
  String get imageImportFullSetup => '完整复现';

  @override
  String get imageImportReplaceAll => '完全覆盖';

  @override
  String get imageImportReplaceAllHint => '清空全部分区，将勾选的提示词写入主体。';

  @override
  String get imageImportAddSectionHint => '保留主体和已有分区，新建「图片导入1、2……」分区。';

  @override
  String get imageImportReplaceMainHint => '只替换主体中勾选的提示词，保留全部分区。';

  @override
  String imageImportSectionName(int n) {
    return '图片导入$n';
  }

  @override
  String get imageImportAlbumUnavailable => '来源图库已变化，沿用当前图库';

  @override
  String get imageImportAlbumAfter => '完成导入后生效';

  @override
  String get imageImportAlbumKeep => '未勾选，沿用当前图库';

  @override
  String get imageImportAlbumEditing => '结束编辑后可切换图库，已沿用当前图库';

  @override
  String imageImportBrowseGallery(String name) {
    return '浏览图库：$name';
  }

  @override
  String get imageImportSaveHere => '新图也保存到这里';

  @override
  String get imageImportSummary => '将导入';

  @override
  String get imageImportUseAsReference => '直接用作图像参考';

  @override
  String get imageImportCopyMetadata => '复制完整元数据';

  @override
  String imageImportPositiveSections(int n) {
    return '正向 $n 分区';
  }

  @override
  String imageImportParameterCount(int n) {
    return '$n 项参数';
  }

  @override
  String imageImportLoraCount(int n) {
    return '$n 个 LoRA';
  }

  @override
  String get imageImportApplyPreset => '导入预设';

  @override
  String get imageImportStripPreset => '剥离预设';

  @override
  String get imageImportStrip => '剥离';

  @override
  String imageImportPresetRemoved(String name) {
    return '剥掉 $name';
  }

  @override
  String get imageImportStripAndSwitch => '剥离并切换到所选预设';

  @override
  String get imageImportStripAndKeep => '剥离内嵌预设，保留当前档位';

  @override
  String imageImportSwitchAlbum(String name) {
    return '切换到$name';
  }

  @override
  String get imageImportReading => '正在读取图片…';

  @override
  String get imageImportReferenceImage => '参考图片';

  @override
  String get imageImportNoSettings => '这张图片没有生成参数。可以直接用作参考图，也可以用 AI 反推提示词。';

  @override
  String imageImportSelectedCount(int n) {
    return '导入所选（$n 项）';
  }

  @override
  String get imageImportExtracted => '已导入反推结果到正向提示词';

  @override
  String get imageImportExtractTitle => 'AI 反推结果';

  @override
  String get imageImportExtractAction => '导入反推提示词';

  @override
  String get imageImportNegativeIncluded => '含负面词';

  @override
  String get imageImportSelectCharacters => '全选角色';

  @override
  String get imageImportUpscaling => '正在超分辨率…';

  @override
  String get imageImportUpscaleHint => 'NAI 固定 2× · 1–4 点 · 保存到当前选定图库';

  @override
  String imageImportSwitchModel(String model) {
    return '切换到 $model 模型';
  }

  @override
  String imageImportModelNeedsBot(String model) {
    return '$model 需要 Bot 授权登录后可用,无法切换';
  }

  @override
  String imageImportSupportedRange(String min, String max) {
    return '支持 $min–$max';
  }

  @override
  String get imageImportUnsupportedSampler => '不支持的采样器';

  @override
  String get imageImportUnsupportedScheduler => '不支持的调度器';

  @override
  String imageImportVibeName(int n) {
    return '导入的 Vibe $n';
  }

  @override
  String get imageImportLoraMatching => '认领中';

  @override
  String get imageImportLoraUnmatched => '未认领';

  @override
  String get imageImportLoraNameMatch => '名称匹配·版本可能不同';

  @override
  String get imageImportLoraInLibrary => '库中已有';

  @override
  String imageImportCivitaiBase(String model) {
    return 'Civitai · 底模 $model';
  }

  @override
  String get imageImportCivitaiDownload => 'Civitai · 导入后自动下载';

  @override
  String get imageImportLoraNotFound => '库中与 Civitai 都没有';

  @override
  String get imageImportLoraNoHash => '无哈希,只能靠名字找';

  @override
  String get imageImportExtractNeedsBot => 'AI 反推需 Bot 后端会话,请先在「我的」里登录 Bot';

  @override
  String get imageImportExtractFailed => '反推失败,请稍后重试';

  @override
  String get imageImportTaggerHint => 'Danbooru 标签体系 · 识别角色 / 画风 / 通用标签';

  @override
  String get galleryExportSampleRule =>
      '每组优先保留本次选中的图，其次是收藏，其余按最新保留。同一优先级取最新一张，忽略种子。';

  @override
  String get galleryExportKeep => '保留图库图片';

  @override
  String get galleryExportDeleteSelected => '删除所选图片';

  @override
  String get galleryExportKeepSamples => '每组保留一张样图';

  @override
  String get galleryExportRemoveOthers => '删除图库其余图片，每组保留一张样图';

  @override
  String get galleryExportClearAll => '清空全部作品';

  @override
  String get galleryExportClearDefault => '清空全部作品，保留基础图库';

  @override
  String get galleryExportDeleteAlbum => '清空并删除图库';

  @override
  String get galleryExportDirectoryPicker => '选择图片导出文件夹';

  @override
  String galleryExportConfirmQuestion(String operation) {
    return '你确认导出图片并执行“$operation”操作？';
  }

  @override
  String galleryExportCounts(int exported, String name, int deleted) {
    return '导出所选 $exported 张；从「$name」删除 $deleted 张。';
  }

  @override
  String galleryExportUnselected(int n) {
    return '其中 $n 张未选择导出，也会被删除。';
  }

  @override
  String galleryExportShared(int n) {
    return '其中 $n 张也属于其他图库，删除时会同步移除。';
  }

  @override
  String galleryExportSamplesRetained(int n) {
    return '保留 $n 张样图。';
  }

  @override
  String galleryExportMissingMetadata(int n) {
    return '$n 张缺少完整生成信息，会分别保留。';
  }

  @override
  String get galleryExportDeleteSuccessful => '只有成功导出的所选图片会被删除。';

  @override
  String get galleryExportWaitForSuccess => '所选图片全部导出成功后执行；导出失败或停止时保留图库。';

  @override
  String get galleryExportFixedScope => '固定入口仅支持清理所选图片';

  @override
  String get galleryExportStoppedClean => '已停止，未清理图库';

  @override
  String get galleryExportIncomplete => '导出未全部成功，未执行图库清理';

  @override
  String get galleryExportGalleryChanged => '图库内容已变化，未执行清理，请重新操作';

  @override
  String get galleryExportGenerationActive => '该图库仍有生成任务，已保留图库';

  @override
  String galleryExportPartialDelete(int deleted, int remaining) {
    return '已删除 $deleted 张；$remaining 张未能删除，已保留图片和图库，请稍后重试';
  }

  @override
  String galleryExportKeptChanged(int n) {
    return '已删除 $n 张；图库有新内容或任务，已保留图库';
  }

  @override
  String get galleryExportClearedDefault => '已清空全部作品，基础图库已保留';

  @override
  String galleryExportDeletedNamed(String name) {
    return '已清空并删除「$name」';
  }

  @override
  String galleryExportDeletedKept(int deleted, int kept) {
    return '已删除 $deleted 张，保留 $kept 张样图';
  }

  @override
  String galleryExportDeletedExported(int n) {
    return '已删除 $n 张已导出图片';
  }

  @override
  String get galleryExportChooseDirectory => '请先选择导出文件夹';

  @override
  String get galleryExportPreparing => '正在准备导出';

  @override
  String get galleryExportMissingDirectory => '导出文件夹不存在，请重新选择';

  @override
  String get galleryExportChangedSelection => '所选图片已变化，请关闭后重新选择';

  @override
  String get galleryExportWaitBeforeClear => '仍有生成任务，请任务结束后再清空全部作品';

  @override
  String get galleryExportWaitBeforeDelete => '该图库仍有生成任务，请任务结束后再执行删除图库';

  @override
  String get galleryExportRunning => '正在导出';

  @override
  String get galleryExportFinishing => '正在完成导出';

  @override
  String get galleryExportStopped => '已停止';

  @override
  String galleryExportCleanupError(int n, String error) {
    return '已导出 $n 张，图库清理未完成：$error';
  }

  @override
  String galleryExportSelection(String name, int n) {
    return '「$name」· 已选 $n 张';
  }

  @override
  String get galleryExportFolderDate => '以导出日期命名';

  @override
  String get galleryExportFolderGallery => '以图库名称命名';

  @override
  String get galleryExportOnlyHint => '不选以上选项时，只导出图片。';

  @override
  String get galleryExportSelectedHint => '导出成功后删除所选图片。';

  @override
  String get galleryExportGroupHint => '清理范围包括当前图库中未选导出的图片。';

  @override
  String get galleryExportClearDefaultHint => '清空全部作品（包含未选导出的图片），保留基础图库。';

  @override
  String get galleryExportClearGalleryHint => '清空当前图库全部图片（包含未选导出的图片），并删除图库。';

  @override
  String get galleryExportStopping => '正在停止…';

  @override
  String get galleryExportStop => '停止导出';

  @override
  String galleryExportSubmit(int n) {
    return '导出 $n 张';
  }

  @override
  String get galleryExportMissingImage => '图片原文件缺失或为空';

  @override
  String get galleryExportWriteFailed => '导出文件未通过写入验证';

  @override
  String get galleryExportOutsideDirectory => '导出子文件夹必须位于所选文件夹内';

  @override
  String get gallerySaveNewTo => '新图保存到';

  @override
  String galleryBrowseNamed(String name) {
    return '浏览图库：$name';
  }

  @override
  String get galleryEmptyPhotos => '这个图库还没有照片';

  @override
  String get galleryDeleted => '图库已被删除';

  @override
  String get galleryBrowsing => '正在浏览';

  @override
  String get galleryLoad => '加载图库';

  @override
  String galleryChooseFrom(String name) {
    return '从$name选择';
  }

  @override
  String get galleryUseCover => '使用此封面';

  @override
  String get galleryCoverError => '无法制作封面，请换一张图片重试';

  @override
  String get galleryRemoveHere => '从本图库移除';

  @override
  String gallerySourceName(String name) {
    return '来源：$name';
  }

  @override
  String get galleryAddToMany => '添加到（可多选）';

  @override
  String galleryAffected(int n) {
    return '涉及 $n 张';
  }

  @override
  String galleryOutsideSource(int n) {
    return '$n 张不属于所选来源';
  }

  @override
  String get galleryAlreadyAtTarget => '所选图片已在目标图库中';

  @override
  String galleryCopiedCount(int n) {
    return '已复制 $n 张';
  }

  @override
  String galleryMovedCount(int n) {
    return '已移动 $n 张';
  }

  @override
  String get galleryCopyTo => '复制到图库';

  @override
  String get galleryMoveTo => '移动到图库';

  @override
  String get galleryCopyHint => '可选择多个图库。每个目标各保存一份独立副本，全部作品也会显示新增图片。';

  @override
  String get galleryMoveAllHint => '图片将从原有图库移至目标图库，全部作品仍会显示。';

  @override
  String get galleryMoveHereHint => '图片将从本图库移至目标图库，其他图库中的副本保留。';

  @override
  String galleryCopySelection(int n, int total) {
    return '复制 ($n × $total 个图库)';
  }

  @override
  String galleryHistoryPick(int total) {
    return '共 $total 张 · 点击选择图片';
  }

  @override
  String galleryHistoryMulti(int total, int n) {
    return '共 $total 张 · 已选 $n 张 · 点击或拖动勾选';
  }

  @override
  String get galleryHistoryEmpty => '暂无历史图片，生成的作品会显示在这里';

  @override
  String galleryAddImages(int n) {
    return '添加（$n 张）';
  }

  @override
  String galleryTrashRetention(int days) {
    return '保留 $days 天，到期自动彻底删除。恢复后回到原位置和仍存在的图库。';
  }

  @override
  String galleryTrashDay(String day, int days) {
    return '$day删除 · 剩余 $days 天';
  }

  @override
  String get galleryDeleteFailedKept => '未能完成删除，图片仍保留';

  @override
  String galleryPurged(int n) {
    return '已彻底删除 $n 张';
  }

  @override
  String get galleryRestInTrash => '其余图片仍在回收站';

  @override
  String get galleryTrashRestoreFailed => '恢复更改尚未保存，请检查磁盘后重试';

  @override
  String galleryFavoriteRestoreFailed(String error) {
    return '恢复收藏失败：$error';
  }

  @override
  String galleryClearedCount(int n) {
    return '已删除 $n 张作品，图库已保留';
  }

  @override
  String galleryClearFailed(int n, int remaining) {
    return '已删除 $n 张作品；$remaining 张未能删除，仍保留在图库中';
  }

  @override
  String galleryDeleteContents(int n) {
    return '是否删除这个图库（包含 $n 张图片）？';
  }

  @override
  String galleryDeleteExclusive(int n) {
    return '将一并删除仅在此图库中的 $n 张图片，并从全部作品中移除。';
  }

  @override
  String galleryKeepShared(int n) {
    return '$n 张图片也属于其他图库，将保留这些图片。';
  }

  @override
  String get galleryDeleteEmpty => '图库里没有图片，将只删除这个空图库。';

  @override
  String get galleryDeleteBusy => '图库有生成任务，已保留图库';

  @override
  String get galleryDeleteChanged => '图库内容或归属已变化，已保留图库，请重新操作';

  @override
  String get galleryDeleteFilesRemain => '部分图片未能删除，已保留图片和图库，请稍后重试';

  @override
  String galleryDeletedReason(int n, String reason) {
    return '已删除 $n 张图片；$reason';
  }

  @override
  String get galleryReadingParams => '正在读取作品参数…';

  @override
  String get galleryMissingSettings => '这张作品没有保存参数快照，可通过导入读取图片元数据。';

  @override
  String get galleryNoPositive => '未填写正面提示词';

  @override
  String get galleryNoSettings => '未保存生成参数';

  @override
  String galleryModelSteps(int steps, String model) {
    return '$steps 步 · $model';
  }

  @override
  String get galleryTimeUnknown => '生成时间未知';

  @override
  String galleryImageInLibrary(String name, String id) {
    return '$name · 作品 $id';
  }

  @override
  String get galleryClickAgain => '再次点击删除';

  @override
  String get galleryDoubleDelete => '删除（点击两次）';

  @override
  String galleryJobIn(String name) {
    return '任务 · $name';
  }

  @override
  String galleryDeleteError(String error) {
    return '删除失败：$error';
  }

  @override
  String get galleryCopiedImage => '图片已按图库默认保存设置复制';

  @override
  String get galleryClipboardBusy => '复制失败：剪贴板暂时不可用，请重试';

  @override
  String galleryBaseLoadFailed(String error) {
    return '基础图像载入失败：$error';
  }

  @override
  String galleryFolderFailed(String error) {
    return '文件夹选择失败：$error';
  }

  @override
  String get galleryJpgDate => 'JPG 不保留生成参数；保存时保留生成日期';

  @override
  String get galleryStripKeepDate => '清除生成信息（保留生成日期）';

  @override
  String galleryClearAllBody(int n) {
    return '将删除全部 $n 张作品及其历史参数，移除它们在各图库中的归属。“全部作品”和其他图库容器会保留，已导出的文件不受影响。此操作不可恢复。';
  }

  @override
  String galleryDeletedWithImages(int n) {
    return '已删除图库及 $n 张图片';
  }

  @override
  String galleryInputTooLarge(int w, int h) {
    return '源图 $w×$h 已超过图生图的 3,145,728 像素上限。请使用超分前的原图或较小图片；下方设置仍可调整。';
  }

  @override
  String get createKreaSchedule => 'Karras 在 Krea 2 上实测效果不好,建议换回 Simple。';

  @override
  String get createRandomSeedHint => '清空种子，改为每次随机';

  @override
  String createTapToSet(String label, String value) {
    return '$label：$value · 点击设置';
  }

  @override
  String createLoopRange(int limit) {
    return '输入 1–$limit 的整数';
  }

  @override
  String get createLoopEstimate => '填写有效张数后计算';

  @override
  String get createLoopNeedCount => '请填写生成张数';

  @override
  String get createSizePaid => '付费';

  @override
  String get createSizeOverLimit => '超限';

  @override
  String get createBotAccount => 'Bot 账户';

  @override
  String createRestoredVersion(String time) {
    return '已恢复到 $time 的版本';
  }

  @override
  String createCloseCanvas(String name) {
    return '关闭画布「$name」';
  }

  @override
  String get createDisableHires => '停用重绘放大';

  @override
  String get createEnableHires => '启用重绘放大';

  @override
  String get createFollowSteps => '跟随主步数';

  @override
  String createImageSizeAdjusted(int w, int h) {
    return '分辨率已按底图调整为 $w×$h';
  }

  @override
  String get createPositiveReplaced => '已替换正向提示词';

  @override
  String get createOrganizedPrompt => '整理结果';

  @override
  String createRefLimitDropped(int limit, int n) {
    return '最多 $limit 张参考图,已忽略 $n 张';
  }

  @override
  String createRefLimit(int limit) {
    return '已达上限 $limit 张,请先移除一张';
  }

  @override
  String get createImportStyleRef => '导入风格参考图';

  @override
  String get createStyleRefTurbo =>
      '官方风格参考 LoRA 基于 Turbo 档训练,Raw 档下画面易涂抹、透视塌陷。';

  @override
  String createDragLabel(String label) {
    return '$label · 按住拖动排序';
  }

  @override
  String get createVibePreview => 'Vibe 参考图';

  @override
  String get createSavedInpaint => '已存入重绘';

  @override
  String createInpaintSaveError(String error) {
    return '无法保存框选: $error';
  }

  @override
  String get createCfgNegativeHint =>
      'CFG=1,负面提示词不参与引导(没有无条件分支可对比)。想让它生效,把 CFG 调过 1。';

  @override
  String get createOneStyleHint =>
      '同时启用多张时,参考图中的物体可能被一并带入画面。想要纯粹的画风迁移,建议只启用 1 张。';

  @override
  String createTokensMedium(int pos) {
    return '正向 $pos · Medium 使用固定负面';
  }

  @override
  String createTokens(int pos, int neg) {
    return '正向 $pos · 负面 $neg';
  }

  @override
  String get createClickRename => '单击重命名';

  @override
  String get createDragOrder => '按住拖动排序';

  @override
  String get createReferencePreview => '参考图预览';

  @override
  String get createWalletBalance => '钱包余额';

  @override
  String get createWalletRelay => '钱包与中转';

  @override
  String get createWalletQuota => '钱包与额度';

  @override
  String get createLegacyBilling => '原账单';

  @override
  String get createViewBill => '查看账单';

  @override
  String get createUnavailable => '暂未取得';

  @override
  String get createPointBalance => '点数余额';

  @override
  String createImagesPerDay(String value) {
    return '$value 张 / 天';
  }

  @override
  String get createPlatformQuota => '全平台额度';

  @override
  String createQuotaBonus(String value) {
    return '+$value 赠';
  }

  @override
  String get createQuotaUnlimited => '当前无限制额度,暂不扣减';

  @override
  String get createQuotaAdmin => '管理员不受额度限制';

  @override
  String createDurationMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String createDurationHours(String value) {
    return '$value 小时';
  }

  @override
  String createDurationDays(String value) {
    return '$value 天';
  }

  @override
  String createLoraFavorited(String name) {
    return 'LoRA「$name」库里已有,已为你收藏';
  }

  @override
  String createLoraUploaded(String name) {
    return 'LoRA「$name」已上传好,可在管理器里挂载';
  }

  @override
  String get createDownloadFailed => '下载失败';

  @override
  String createLoraDownloadError(String name, String error) {
    return 'LoRA「$name」下载失败：$error';
  }

  @override
  String createLoraReady(String name) {
    return 'LoRA「$name」已下载,现在可以用了';
  }

  @override
  String createLoraAdd(String name) {
    return 'LoRA「$name」已下载,可在管理器里挂载';
  }

  @override
  String createLoraUploading(String name, String progress) {
    return 'LoRA · 上传 $name $progress';
  }

  @override
  String createLoraQueued(int n) {
    return 'LoRA · 下载排队 $n';
  }

  @override
  String createDownloading(String progress) {
    return '下载中 $progress';
  }

  @override
  String get createLoraWaitHint => '下载完成后可调(元数据里的值已记下)';

  @override
  String createInspirationExists(String name) {
    return '灵感库里已有「$name」';
  }

  @override
  String createPixelCount(int n) {
    return '$n 像素';
  }

  @override
  String createResizePane(String name, String dimension) {
    return '拖动调整$name$dimension，双击恢复默认';
  }

  @override
  String get createV5QuotaHelp => 'V5 额度只发给上线前用过 bot 出图的老用户,可找管理员开通;其它模型不受影响';

  @override
  String createRefillTime(String value, String duration) {
    return '每天回 $value 张 · 约 $duration回满';
  }

  @override
  String createLoraPending(int n) {
    return '$n 个 LoRA 正在下载,暂时不参与生成,装好会自动接上';
  }

  @override
  String get unknownErrorLabel => '未知原因';

  @override
  String get createInstanceStarting => '启动中';

  @override
  String get createInstanceStopping => '关机中';

  @override
  String get createInstanceStartFailed => '开机失败';

  @override
  String get createDedicatedStopped => '独享 · 未启动';

  @override
  String get createFreeShared => '免费共享';

  @override
  String get createInstanceOffline => '未启动';

  @override
  String get createDedicatedCompute => '独享算力';

  @override
  String get createDedicatedInstance => '独享实例';

  @override
  String createHourlyRate(String price) {
    return '$price 元/时';
  }

  @override
  String createStartInstances(int n, String price) {
    return '启动 $n 台 · $price 元/时';
  }

  @override
  String get createStartInstance => '启动实例';

  @override
  String createUptimeLimit(int hours) {
    return '仍受 $hours 小时硬上限约束';
  }

  @override
  String get createInstanceRunning => '运行中';

  @override
  String createInstanceCount(int n) {
    return '$n 台';
  }

  @override
  String get createBilledTime => '已计费';

  @override
  String get createInstanceCost => '费用';

  @override
  String createStatusError(String error) {
    return '状态同步失败：$error';
  }

  @override
  String get createStopFailed => '关机失败,稍后再试';

  @override
  String createStoppedCharge(String duration, String price) {
    return '已关机 · $duration 分钟 · $price';
  }

  @override
  String createStopAllCount(int n) {
    return '全部关机并结账($n 台)';
  }

  @override
  String get createStopPay => '关机并结账';

  @override
  String createStopNamed(String name) {
    return '关掉「$name」';
  }

  @override
  String createStoppedName(String name, String price) {
    return '已关掉 $name · $price';
  }

  @override
  String get createStopAllPay => '全部关机并结账';

  @override
  String createStartAnother(String name) {
    return '再开一台 · $name';
  }

  @override
  String get createComputeSource => '算力来源';

  @override
  String createVram(int n) {
    return '$n GB 显存';
  }

  @override
  String createCpuCores(int n) {
    return '$n 核';
  }

  @override
  String get createNoAutoStop => '不自动关';

  @override
  String get createFailedDestroyed => '开机失败,实例已自动销毁';

  @override
  String get createRouteDisconnected => '生成路由尚未接通。出图仍走免费共享队列，启动此实例会产生租金。';

  @override
  String createBootTime(int a, int b) {
    return '正在建实例，通常约 $a 秒。就绪后首张图还需约 $b 秒加载权重。';
  }

  @override
  String get createBootBilling => '这段时长计入租用，且就绪之前出图仍走免费队列。';

  @override
  String createStopOneBody(String duration, String price, int n) {
    return '这一台结算 $duration（$price）。其余 $n 台继续运行。实例及其数据将被删除。';
  }

  @override
  String createStopBody(String duration, String price, int n) {
    return '本次将结算 $duration（$price）。实例及其数据将被删除。下次启动约需 $n 秒。';
  }

  @override
  String createStopAllNotice(int n) {
    return '这会关掉你名下全部 $n 台。';
  }

  @override
  String get createAnimaTurbo => '蒸馏版 · 12 步 · 快，适合初稿';

  @override
  String get createAnimaAesthetic => '画风美学微调 · 36 步 · 适合试风格';

  @override
  String get createAnimaBase => '标准基础模型 · 36 步';

  @override
  String get createAnimaBeta => '社区层扩展版 · 数据截至 7 月 · LoRA 效果打折';

  @override
  String get createKreaTurbo => '蒸馏版 · 8 步 · 最快，负向词不生效';

  @override
  String get createKreaRaw => '标准基础模型 · 36 步 · 负向词生效';

  @override
  String get galleryNameLength => '请输入 1–40 个字符的图库名称';

  @override
  String get galleryNameExists => '这个图库名称已存在';

  @override
  String get galleryFixedRename => '固定入口不能改名';

  @override
  String get galleryFixedDelete => '固定入口不能删除';

  @override
  String get gallerySelectTarget => '请选择目标图库';

  @override
  String get galleryCopyChanged => '来源图片或目标图库已变化，请重新复制';

  @override
  String get galleryCopiesRemain => '部分副本未能删除，请稍后重试';

  @override
  String get galleryFixedCover => '固定入口使用图标封面';

  @override
  String get galleryReadOnly => '图库数据需要恢复，暂时不能修改';

  @override
  String get galleryMarkDisk => '作品文件已保存，图库标记暂未写入磁盘，请检查可用空间。';

  @override
  String get galleryUnfavoriteError => '暂时无法取消收藏，请重试';

  @override
  String get galleryTempSourceMissing => '无法读取临时原图或生成参数';

  @override
  String get galleryAutoExportFailed => '图片已保存在应用内，但导出到作品文件夹失败；可从图库重新导出。';

  @override
  String get gallerySelectionMissing => '所选图片已不存在，请重新选择';

  @override
  String get galleryCopyReadFailed => '无法读取图片或生成参数，已停止复制';

  @override
  String get galleryTrashSaveFailed => '回收站更改尚未保存，图片仍保留，请检查磁盘后重试';

  @override
  String get galleryRestoreMissing => '原图不存在，无法恢复；可以重试彻底删除以完成清理';

  @override
  String get galleryExpiredPending => '过期图片清理尚未完成，请稍后重试';

  @override
  String get galleryCleanupBusy => '正在生成或保存图片，请完成后再清理';

  @override
  String get createRandomCharacter => '从作品随机抽取角色';

  @override
  String get createKeepInserting => '连续插入';

  @override
  String gallerySaveNamed(String name) {
    return '新图保存到：$name';
  }

  @override
  String get galleryEmptyScope => '这个图库暂无图片';

  @override
  String galleryDeletedWithShared(int n, int remaining) {
    return '已删除图库及 $n 张图片；$remaining 张其他图库共用的图片已保留';
  }

  @override
  String get createRefReadError => '这张参考图暂时无法读取';

  @override
  String get createNoCharacterToPick => '暂时没有可抽取的角色';

  @override
  String createTranslateSuggestion(String q) {
    return 'AI 翻译「$q」为英文提示词标签并插入';
  }

  @override
  String createInsertSuggestion(String q) {
    return '直接将「$q」作为原文词条插入';
  }

  @override
  String get createSuggestKeysEmpty => '↑↓ 选择    Enter 插入    Esc 关闭';

  @override
  String get createSuggestKeys =>
      '↑↓ 选择    Enter 替换    Shift+Enter 连插    Tab 切分类    Esc 关闭';

  @override
  String get createSortByPopularity => '按热度';

  @override
  String get createSortAlphabetically => '按字母';

  @override
  String get createUpscaleSessionMissing => '未登录(bot 会话缺失)';

  @override
  String get createSubmittingToBackend => '提交后端…';

  @override
  String get createNaiUpscaleFailed => 'NAI 超分失败';

  @override
  String get galleryZipFolderMissing => '单独保存文件夹不存在';

  @override
  String galleryZipIncomplete(String name) {
    return '画布「$name」打包未完成，临时图片已保留';
  }

  @override
  String get galleryZipSelection => '精选';

  @override
  String get createPngConvertFailed => '图片无法转换为 PNG';

  @override
  String get createUpscaleMinimum => '超分辨率需要图片宽高均不少于 16 像素';

  @override
  String get preferSameOutfit => '同时参考服装';

  @override
  String get cantReachUpdateServer => '连不上服务器,请检查网络后重试';

  @override
  String get newAlbumGroup => '新建分组';

  @override
  String get renameAlbumGroup => '重命名分组';

  @override
  String get albumGroupName => '分组名称';

  @override
  String get albumGroupNameInvalid => '请输入 1–40 个字符的分组名称';

  @override
  String get albumGroupNameExists => '这个分组名称已存在';

  @override
  String get albumGroupDeleted => '分组已被删除';

  @override
  String get ungroupedAlbums => '未分组';

  @override
  String get albumGroup => '分组';

  @override
  String get moveToGroup => '移至分组';

  @override
  String get removeFromGroup => '移出分组';

  @override
  String ungroupQ(String name) {
    return '解散「$name」？';
  }

  @override
  String get ungroupBody => '只解散分组，里面的相册和图片都会保留。';

  @override
  String get ungroupAction => '解散分组';

  @override
  String groupUngrouped(String name) {
    return '已解散「$name」';
  }

  @override
  String movedAlbumsToGroup(int n, String name) {
    return '已将 $n 个相册移至「$name」';
  }

  @override
  String removedAlbumsFromGroup(int n) {
    return '已将 $n 个相册移出分组';
  }

  @override
  String albumsAlreadyInGroup(String name) {
    return '所选相册已在「$name」';
  }

  @override
  String get albumsAlreadyUngrouped => '所选相册尚未分组';

  @override
  String get noAlbumsInGroup => '暂无相册';

  @override
  String get newAlbumInGroup => '在此分组新建相册';

  @override
  String get moveUp => '上移';

  @override
  String get moveDown => '下移';

  @override
  String get assistantQueueFull => '排队消息或附图已达上限';

  @override
  String modelCharCapTruncated(int cap, int dropped) {
    return '当前模型最多支持 $cap 个角色，已截断 $dropped 个';
  }

  @override
  String get trashRetention => '回收站保留时长';

  @override
  String get trashRetentionHint => '图片移入回收站后，超过所选时长将被彻底删除。';

  @override
  String daysN(int n) {
    return '$n 天';
  }

  @override
  String get neverAutoClean => '不自动清理';

  @override
  String get savePublicWithTag => '收藏并打标签';

  @override
  String get showTagWiki => '示例图与 Wiki';

  @override
  String get randomWorkCharacter => '随机角色';

  @override
  String get sortAlbumGroups => '分组排序';
}
