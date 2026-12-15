// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get vaultSetupPassword => '暗号化パスフレーズ（12 文字以上）';

  @override
  String get vaultSetupRepeat => 'パスフレーズを再入力';

  @override
  String get vaultSetupTitle => '暗号化バックアップを設定';

  @override
  String get vaultFirstSetup => '初回設定';

  @override
  String get vaultSetupSubtitle => 'クラウド保管庫のパスフレーズを設定します';

  @override
  String get vaultFirstTitle => '初回設定に復旧ファイルは不要です';

  @override
  String get vaultFirstBody =>
      '次の画面で復旧コードが発行され、オフライン復旧ファイルを保存できます。パスフレーズを忘れたりクラウドの鍵ファイルを失った場合に備え、両方を保管してください。';

  @override
  String get vaultSetupAction => '作成して復旧コードを発行';

  @override
  String get vaultMissingBadge => '鍵ファイルがありません';

  @override
  String get vaultMissingSubtitle => 'クラウド保管庫を自動で解除できません';

  @override
  String get vaultMissingTitle => 'クラウドの鍵ファイル（evault.json）がありません';

  @override
  String get vaultMissingBody =>
      '保存しておいたオフライン復旧ファイルを選び、復旧コードを入力すると、既存のバックアップに再びアクセスできます。';

  @override
  String get vaultNoFile => '復旧ファイルが手元にない場合';

  @override
  String get vaultContinueCompatible => '互換モードを続ける';

  @override
  String get vaultRecoverTitle => 'オフラインで復旧してパスフレーズを再設定';

  @override
  String get vaultRecoverSubtitle => '復旧ファイルを確認し、既存のバックアップに新しいパスフレーズを設定します';

  @override
  String get vaultRecoveryStep => '復旧ファイルと復旧コードを入力';

  @override
  String get vaultNewPassStep => '保管庫に新しいパスフレーズを設定';

  @override
  String get vaultRecoveryFileHint => 'エクスポート済みの plana-recovery-*.json を選択';

  @override
  String get vaultCodeHint => '40 桁の16進数を入力してください。ハイフンは省略できます。';

  @override
  String get vaultPasswordHint => '覚えやすい長めのパスフレーズを入力';

  @override
  String get vaultRepeatHint => '確認のため同じパスフレーズを再入力';

  @override
  String get vaultMatch => '一致しています';

  @override
  String get vaultMismatch => 'パスフレーズが一致しません';

  @override
  String get vaultResetAction => '復旧して再設定';

  @override
  String get backupChooseSections => '同期する内容を選択';

  @override
  String backupSelection(int count, int total) {
    return '$total 項目中 $count 項目を選択';
  }

  @override
  String backupApproximate(String size) {
    return '約 $size';
  }

  @override
  String get backupSelectOne => '1 項目以上選択してください';

  @override
  String get backupPlanaUploadHint => '選んだカテゴリをバックグラウンドで Plana クラウドに送信します';

  @override
  String get backupPlanaRestoreHint => 'Plana クラウドのデータを ID ごとにこの端末の内容と統合します';

  @override
  String get backupDriveUploadHint => 'PC とクラウドの差分を比較し、変更を同期します';

  @override
  String get backupDriveRestoreHint => 'Google ドライブの最新バックアップをこの PC に復元します';

  @override
  String get backupReplaceSubtitle => 'Google ドライブの選択したカテゴリを、この PC の内容で置き換えます';

  @override
  String get backupMergeTitle => '双方向の統合について';

  @override
  String get backupReplaceWarning => 'クラウドを上書き';

  @override
  String get backupCloudOnlyRemoved => 'クラウドにのみ存在する項目は削除されます';

  @override
  String get backupWillReplace => 'クラウドの一覧をこの PC の内容に置き換えます';

  @override
  String get backupStartAction => 'バックアップ開始';

  @override
  String get backupRestoreAction => '復元開始';

  @override
  String get backupReplaceAction => 'クラウドの上書きを確定';

  @override
  String get vaultImportCompatible => '互換バックアップから取り込む';

  @override
  String get vaultImportHint =>
      '旧版スマホのバックアップをこの端末に統合します。その後 Google ドライブへのバックアップで暗号化保管庫に保存できます。';

  @override
  String get vaultTitle => '暗号化バックアップ';

  @override
  String get vaultOff => '互換モード';

  @override
  String get vaultOn => '暗号化中';

  @override
  String get vaultIntro =>
      'インスピレーション、プレビュー画像、Vibe を暗号化します。旧版のスマホは互換モードのバックアップを使います。履歴は別々に保持されます。';

  @override
  String get vaultCreate => '暗号化保管庫を作成';

  @override
  String get vaultUnlock => '保管庫のロックを解除';

  @override
  String get vaultPassword => 'バックアップのパスフレーズ';

  @override
  String get vaultNewPassword => '新しいパスフレーズ（12文字以上）';

  @override
  String get vaultRepeat => '新しいパスフレーズを再入力';

  @override
  String get vaultPassHint => '12文字以上の同じパスフレーズを2回入力してください。';

  @override
  String get vaultCode => '復旧コード';

  @override
  String get vaultKeepCode =>
      '復旧コードを安全な場所にオフラインで保管してください。復旧ファイルも保存すれば、クラウド上の鍵ファイルを失っても復元できます。';

  @override
  String get vaultSaveRecovery => '復旧ファイルを保存';

  @override
  String get vaultSavedRecovery => '復旧ファイルを保存しました';

  @override
  String get vaultSavedCode => '復旧コードを保存しました';

  @override
  String get vaultEnable => '暗号化バックアップを有効にする';

  @override
  String get vaultSwitch => '互換モードに切り替える';

  @override
  String get vaultSwitchHint => '次のバックアップは互換モードに平文で保存されます。既存の暗号化バックアップは保持されます。';

  @override
  String get vaultChange => 'パスフレーズを変更';

  @override
  String get vaultChangeHint =>
      '現在のパスフレーズまたは復旧コードで確認し、新しいパスフレーズを設定します。ファイルの再アップロードは不要です。';

  @override
  String get vaultRecover => 'オフライン復旧ファイルを使用';

  @override
  String get vaultChooseFile => 'オフライン復旧ファイルを選択';

  @override
  String get vaultRepairHint =>
      'この保管庫の復旧ファイルを選び、復旧コードを入力して、既存のバックアップに新しいパスフレーズを設定します。';

  @override
  String get vaultDeviceHint => 'この端末ではシステムの安全なストレージに鍵を保存します。';

  @override
  String get vaultUnlockFailed =>
      '認証に失敗しました。パスフレーズ、復旧コード、バックアップファイルの破損を確認してください。';

  @override
  String get vaultLockedHint => '「暗号化バックアップ」を開いてこの端末のロックを解除してください。';

  @override
  String get vaultMissing => 'クラウドの鍵ファイルがありません。この保管庫のオフライン復旧ファイルを使用してください。';

  @override
  String get vaultAmbiguous => '鍵ファイルが複数見つかりました。対応する復旧ファイルで保管庫を選択してください。';

  @override
  String get vaultWrong => '復旧ファイルまたは鍵がこのアカウントの保管庫と一致しません。';

  @override
  String get vaultInvalid =>
      '暗号化ファイルの形式、整合性、またはバージョンを確認できません。ファイルを確認して再試行してください。';

  @override
  String get quickInspirationButton => 'ひらめき選択ボタン';

  @override
  String get quickInspirationButtonHint => 'メインとキャラクターのプロンプトの横にライブラリボタンを表示します。';

  @override
  String get removeCurrentImage => '現在の画像を取り外す';

  @override
  String get selectInspiration => 'ひらめきを選択';

  @override
  String get selectCharacter => 'キャラクターを選択';

  @override
  String get replaceCharacter => 'キャラクターを置き換え';

  @override
  String replaceFromInspiration(String name) {
    return 'このキャラクターのプロンプトを「$name」のものに置き換えますか？';
  }

  @override
  String get quickAvatarHint => 'クリックでプレビュー、右クリックでキャラクターを変更';

  @override
  String get promptTabPositive => 'プロンプト';

  @override
  String get promptTabNegative => '除外';

  @override
  String get enterPromptHint => 'プロンプトを入力…';

  @override
  String get expandPrompt => 'プロンプトを展開';

  @override
  String get collapsePrompt => 'プロンプトを折りたたむ';

  @override
  String get tapExpandPrompt => 'クリックしてプロンプトを展開・編集…';

  @override
  String get selectSection => 'セクションを選択';

  @override
  String get sectionPrompt => 'セクションのプロンプト';

  @override
  String get expandSectionPrompt => 'セクションのプロンプトを展開';

  @override
  String get collapseSectionPrompt => 'セクションのプロンプトを折りたたむ';

  @override
  String get disableSection => 'セクションを無効にする';

  @override
  String get enableSection => 'セクションを有効にする';

  @override
  String get expandCharacterPrompt => 'キャラクターのプロンプトを展開';

  @override
  String get collapseCharacterPrompt => 'キャラクターのプロンプトを折りたたむ';

  @override
  String get avatarUnavailable => 'キャラクター画像を読み込めません';

  @override
  String get chooseSaveFolder => '保存先フォルダーを選択';

  @override
  String get continueProcessing => '編集を続ける';

  @override
  String get useImageAsInput => '現在の画像を img2img に使用';

  @override
  String get noImg2img => 'このモデルは img2img に対応していません';

  @override
  String get loadingImageUi => '読み込み中';

  @override
  String get baseImageAction => 'ベース画像として使用';

  @override
  String get canvasDirectorLabel => 'ディレクター';

  @override
  String get canvasBaseImageLabel => 'ベース画像';

  @override
  String get saveArtworkUi => '作品を保存';

  @override
  String get allTimeUi => '全期間';

  @override
  String get noGroupUi => 'グループ化なし';

  @override
  String get groupUi => 'グループ';

  @override
  String get backToGalleryList => 'ギャラリー一覧に戻る';

  @override
  String get autoByDate => '日付ごとに自動選択';

  @override
  String get viewEveryImage => 'すべての画像を表示';

  @override
  String get browseSaveHere => 'ここで閲覧・保存';

  @override
  String get selectedDateUi => '選択した日付';

  @override
  String get pleaseChoose => '選択してください';

  @override
  String get roundBrushUi => '丸ブラシ';

  @override
  String get squareBrushUi => '四角ブラシ';

  @override
  String get rectSelectUi => '矩形選択';

  @override
  String get edgeTopUi => '上';

  @override
  String get edgeBottomUi => '下';

  @override
  String get edgeLeftUi => '左';

  @override
  String get edgeRightUi => '右';

  @override
  String get edgeInteger => '0 以上の整数を入力してください';

  @override
  String get edgeHelp =>
      '各辺は 64 ピクセル単位で切り上げられ、追加領域には自動でマスクがかかります。再度開くとさらに拡張できます。';

  @override
  String get globalTextSize => 'アプリ全体の文字サイズ';

  @override
  String get pageAlignUi => 'ページの配置';

  @override
  String get navBarUi => 'ナビゲーションバー';

  @override
  String get hideAiTopHint => 'オフにすると上部ナビゲーションの AI アシスタントを非表示にします。';

  @override
  String get collapsePromptOption => 'プロンプトカードの折りたたみ';

  @override
  String get compactSizePresets => 'サイズプリセットのコンパクト表示';

  @override
  String get compactSizePresetsHint =>
      '「アスペクト比を選択 → マイサイズ」を横長カードの2列で表示します。オフにすると従来の3列表示に戻ります。';

  @override
  String get collapsePromptOptionHint =>
      'メイン・セクション・キャラクターのプロンプトカードを折りたためるようにします。';

  @override
  String get compactRolesHint => '顔画像を隠し、名前・位置・プロンプトを表示します。';

  @override
  String get botUnauthorizedUi => '未認証';

  @override
  String get expiresOnUi => '有効期限';

  @override
  String get backendUi => 'バックエンド';

  @override
  String get revokeUi => '解除';

  @override
  String get noBotHint => '生成するには Bot アカウントを認証してください。';

  @override
  String get useBotGeneration => 'Bot アカウントで画像を生成します。料金は月ごとに精算されます。';

  @override
  String get relayUiTitle => 'NovelAI クラウド中継';

  @override
  String get relayUiHint =>
      'ローカルプロキシがなく NovelAI に直接接続できない場合は、Plana の Cloudflare 中継を利用できます。トークンとリクエスト内容は中継サービスを経由します。Clash などのプロキシを利用する場合は通常オフのままで構いません。';

  @override
  String get relayActiveUi => 'Cloudflare 中継経由で NovelAI 公式 API に接続しています。';

  @override
  String get systemProxyUi => 'システムのプロキシを使用しています。';

  @override
  String get directActiveUi => '直接接続中です。アプリ内プロキシとクラウド中継はオフです。';

  @override
  String get rulesSettingsTab => '資料とルール';

  @override
  String get chatReadingUi => '表示と返信';

  @override
  String get chatTextSizeHint => '会話メッセージの文字サイズ';

  @override
  String get saveInlineHint => '生成した画像はギャラリーにも保存されます。';

  @override
  String get sidebarImagesUi => 'サイドバーの画像ボタン';

  @override
  String get sidebarFilesHint => '作成画面のサイドバーにファイル選択ボタンを表示します。複数選択できます。';

  @override
  String get sidebarHistHint => '作成画面のサイドバーに画像履歴ボタンを表示します。';

  @override
  String get sidebarPasteHint => '作成画面のサイドバーに画像の貼り付けボタンを表示します。';

  @override
  String get ocReferenceUi => 'OC の参照';

  @override
  String get chatMemoryUi => '会話の記憶';

  @override
  String get promptResultUi => 'プロンプトの結果';

  @override
  String get promptTextOnlyHint => 'プロンプトをテキストで表示し、インポートと画像生成を省略します。';

  @override
  String get autoActionsUi => '自動操作';

  @override
  String get autoWriteHint => '生成したプロンプトを作成画面に書き込みます。';

  @override
  String get autoDrawHint => 'プロンプトが完成したらすぐに画像を生成します。';

  @override
  String get referenceDataUi => '参考資料';

  @override
  String get creationRulesUi => '作成ルール';

  @override
  String get recordUi => '記録';

  @override
  String get saveChatLogHint => '現在の会話のリクエストと返信を保存します。';

  @override
  String get autoDisablePreviousSection => '前の AI セクションを自動で無効化';

  @override
  String get autoDisablePreviousSectionHint =>
      'セクションの新規作成時に、前回 AI が作成したセクションの内容を残して無効にします。';

  @override
  String get allowAiNegative => 'AI が負のプロンプトを編集できるようにする';

  @override
  String get allowAiNegativeHint => 'インポートや直接生成に AI のグローバル負プロンプトを使用します。';

  @override
  String get importDestHint => '手動インポートと自動書き込みに同じ位置を使用します。';

  @override
  String get closeTempChat => '一時チャットを閉じる';

  @override
  String get sendShortcutUi => 'Enter で送信・Shift + Enter で改行';

  @override
  String get preparingImages => '画像を準備中…';

  @override
  String get emptyHistoryFilter => '一致する会話はありません';

  @override
  String get historyEmptyHint => '会話履歴はまだありません。通常のチャットを始めるとここに表示されます。';

  @override
  String get unpinUi => '固定を解除';

  @override
  String get pinUi => '固定';

  @override
  String get emptyRequired => '未入力';

  @override
  String get optionalParen => '（任意）';

  @override
  String get exampleCharacter => '例：1girl, cat ears, white hair';

  @override
  String get exampleScene => '例：cherry blossoms, garden, sunlight';

  @override
  String get ocPreviewHint => 'キャラクターの全身が見える縦長画像（832×1216）がおすすめです。';

  @override
  String get stylePreviewHint => '横長 1216×832・画風のサンプルは4枚。1枚目がカバーになります。';

  @override
  String get portraitHint => '縦長 832×1216 を推奨';

  @override
  String get landscapeHint => '横長 1216×832 を推奨';

  @override
  String get sceneSizeHint => 'シーンの雰囲気が伝わる正方形画像（1024×1024）がおすすめです。';

  @override
  String get linkBotHint => '公開ライブラリを使用するには Bot 認証が必要です。';

  @override
  String get publicUnavailable => '公開ライブラリを読み込めませんでした';

  @override
  String get emptyPublic => '公開ライブラリにはまだ項目がありません';

  @override
  String noneInCategory(String category) {
    return '「$category」にはまだ項目がありません';
  }

  @override
  String noCategoryMatches(String category) {
    return '「$category」に一致する項目はありません';
  }

  @override
  String newInCategory(String category) {
    return '「$category」の項目を作成';
  }

  @override
  String editInCategory(String category) {
    return '「$category」の項目を編集';
  }

  @override
  String nameInCategory(String category) {
    return '「$category」の項目名を入力';
  }

  @override
  String sortModeTip(String mode) {
    return '並べ替え：$mode';
  }

  @override
  String aliasesAdded(int n) {
    return '（$n 件追加済み）';
  }

  @override
  String movePickedUi(int n) {
    return '移動（$n）';
  }

  @override
  String copyPickedUi(int n) {
    return 'コピー（$n）';
  }

  @override
  String pasteImageShortcut(String shortcut) {
    return 'クリップボードから画像を貼り付け（$shortcut）';
  }

  @override
  String imageSizeUi(int width, int height) {
    return 'サイズ $width×$height';
  }

  @override
  String get expandHistoryUi => '履歴を展開';

  @override
  String historyCountUi(int n) {
    return '履歴・$n';
  }

  @override
  String historyPartUi(int n, int total) {
    return '履歴・$n / $total';
  }

  @override
  String expandEdgeMore(String edge) {
    return '$edgeを 64 ピクセル拡張';
  }

  @override
  String expandEdgeLess(String edge) {
    return '$edgeを 64 ピクセル縮小';
  }

  @override
  String get aiSectionTarget => 'AI 専用セクション';

  @override
  String get appendMainTarget => 'メインプロンプトの末尾に追加';

  @override
  String get bothLibrariesUi => 'ローカル・公開ライブラリ';

  @override
  String get unusedLibrariesHint => 'ひらめきライブラリの項目を使用しません。';

  @override
  String get localLibraryHint => '自作の項目とお気に入りを使用します。';

  @override
  String get bothLibrariesHint => 'ローカルと公開ライブラリの項目を使用します。';

  @override
  String get desktopDragPhotoHint =>
      '0.2 秒長押しで複数選択。画像を右クリックするとプレビュー、設定の再利用、保存、削除ができます。';

  @override
  String get mobilePhotoHint => '画像を長押しするとプレビュー、インポート、保存、削除ができます。';

  @override
  String emptyCategoryNew(String category) {
    return '「$category」にはまだ項目がありません。右上の＋から追加できます。';
  }

  @override
  String localCategoryTitle(String category) {
    return 'マイ$category';
  }

  @override
  String publicCategoryTitle(String category) {
    return '公開$category';
  }

  @override
  String favoriteCategoryTitle(String category) {
    return 'お気に入りの$category';
  }

  @override
  String visibleEntriesCount(int n) {
    return '$n 件の項目';
  }

  @override
  String visibleCharCount(int n) {
    return '$n キャラクター';
  }

  @override
  String localProxyAddress(String address) {
    return 'ローカルプロキシ：$address';
  }

  @override
  String saveFolderStatus(String folder) {
    return '保存先：$folder';
  }

  @override
  String get clickFolderHint => 'クリックしてフォルダーを変更';

  @override
  String get chooseAssetName => '作品の保存先を選択';

  @override
  String selectionMetaReadFail(String error) {
    return '画像を読み込めませんでした：$error';
  }

  @override
  String historyImageReadFail(String error) {
    return '履歴画像を読み込めませんでした：$error';
  }

  @override
  String readMetaFail(String error) {
    return 'メタデータを読み込めませんでした：$error';
  }

  @override
  String get chooseIncidentSession => '書き出すセッションを選択';

  @override
  String assistantImageLimit(int n) {
    return '1 件のメッセージに添付できる画像は $n 枚までです';
  }

  @override
  String assistantImageNumber(int n) {
    return '画像 $n';
  }

  @override
  String assistantAttachedCount(int n) {
    return '画像 $n 枚を添付済み';
  }

  @override
  String assistantImageName(int n, String name) {
    return '画像 $n：$name';
  }

  @override
  String assistantAttachmentTitle(int n, int total) {
    return '添付画像 $n / $total';
  }

  @override
  String removeNamedImage(String label) {
    return '$label を外す';
  }

  @override
  String get chooseImageUpdate => 'ファイル選択を開けません。アプリを更新して再試行してください';

  @override
  String get chooseImageRetry => '画像選択を開けません。もう一度お試しください';

  @override
  String get clipboardImageFailed => 'クリップボードの画像を読み取れません';

  @override
  String get editAskLaterHint =>
      '保存するとこの質問から答え直し、それ以降の会話を置き換えます。作成画面へのインポート内容は残ります。';

  @override
  String get editAskHint => '保存するとこの質問にもう一度回答します。';

  @override
  String get editAnswerHint => '保存後は編集した返信内容を使って会話を続けます。';

  @override
  String get editAskLabel => '質問内容';

  @override
  String get editAnswerLabel => '返信本文';

  @override
  String get saveAndAnswer => '保存して再回答';

  @override
  String get proxyOcrLength => '文字数が多すぎます。プロキシのポート設定だけを撮影してください';

  @override
  String get proxyImageAddress => '画像・テキスト内のアドレス';

  @override
  String get proxyHostPort => 'ホストとポート';

  @override
  String get proxyLocalMixed => 'ローカル HTTP / Mixed ポート';

  @override
  String get proxyMaxScreenshot => '32 MB 以下のプロキシ設定画像を 1 枚選んでください';

  @override
  String get proxyNoOcr => 'この環境では画像認識を利用できません。プロキシアドレスを貼り付けてください';

  @override
  String get proxyCropScreenshot => '画像が大きすぎます。ポート設定だけを撮影して再試行してください';

  @override
  String get proxyOcrBusy => '認識中です。しばらくして再試行してください';

  @override
  String get proxyOcrUnavailable =>
      'Windows の文字認識を利用できません。OCR 言語パックを確認するか、アドレスを貼り付けてください';

  @override
  String get proxyOcrFailed => '画像を認識できません。撮影し直すかアドレスを貼り付けてください';

  @override
  String get proxyClipReadFailed => 'クリップボードを読み取れません。画像を再度コピーしてください';

  @override
  String get proxyOneScreenshot => 'プロキシ設定画像は 1 枚ずつコピーしてください';

  @override
  String get proxyImageTooLarge => '画像は 32 MB 以下にしてください';

  @override
  String get proxyHttpAddress =>
      'Clash の HTTP または Mixed ポートを使い、http://ホスト:ポート と入力してください';

  @override
  String get proxyInvalidPort => 'ホストと 1～65535 のポートを入力してください。パスや認証情報は含めません';

  @override
  String get proxyAuthRequired =>
      'このプロキシは認証が必要です。認証不要のローカル HTTP または Mixed ポートを指定してください。';

  @override
  String proxyProbeResponse(int status) {
    return 'プロキシ経由で対象サーバーが応答しました（HTTP $status）。このテストでは接続のみを確認します。';
  }

  @override
  String get proxyProbeTimeout =>
      '接続がタイムアウトしました。Clash が起動しているか、ポートとノードを確認してください。';

  @override
  String get proxyProbeOffline =>
      '接続できません。Clash の起動状態と HTTP または Mixed のアドレス・ポートを確認してください。';

  @override
  String get proxyProbeTls => '安全な接続に失敗しました。ノードと証明書を確認してください。証明書の検証は有効です。';

  @override
  String get proxyProbeFailed =>
      'プロキシ接続を確立できません。HTTP または Mixed ポート、ノード、認証設定を確認してください。';

  @override
  String get codexCreatedSection => '新しいセクションにインポートしました';

  @override
  String codexOverflowCharacters(int count) {
    return 'ほか $count 人は上限を超えています';
  }

  @override
  String get clipboardCopyUi => 'クリップボードにコピー';

  @override
  String organizedImagesUi(int count) {
    return '画像 $count 枚を整理しました';
  }

  @override
  String get phoneAlbumUi => '端末の写真';

  @override
  String get superSourceLimit => '超解像に使える元画像は 3,145,728 ピクセルまでです';

  @override
  String superCostFolder(int cost) {
    return '2 倍固定 · $cost ポイント · 選択中のギャラリーに保存';
  }

  @override
  String get cannotEnlargeUi => 'この画像は拡大できません';

  @override
  String get noMagnificationUi => '利用できる倍率がありません';

  @override
  String seedAppliedUi(String seed) {
    return 'シード $seed を適用しました';
  }

  @override
  String seedAppliedCopiedUi(String seed) {
    return 'シード $seed を適用してコピーしました';
  }

  @override
  String get proxyToggleUnsaved =>
      'このセッションに切り替えを適用しましたが、保存できませんでした。ディスクを確認して再試行してください。';

  @override
  String get proxyOptionsSaved => '保存して適用しました。新しいリクエストから反映され、実行中のタスクと接続は継続します。';

  @override
  String get proxyOptionsUnsaved =>
      'このセッションに適用しましたが、保存できませんでした。ディスクを確認して再度保存してください。';

  @override
  String get proxyAddressNotFound =>
      'HTTP または Mixed プロキシのアドレスが見つかりません。ポート設定を撮影するか、完全なアドレスを貼り付けてください。';

  @override
  String proxyAddressFilled(String address) {
    return '$address を入力しました。確認後に「保存して適用」を押してください。';
  }

  @override
  String get proxyReadAgain => '読み込めません。スクリーンショットまたはプロキシアドレスを再度コピーしてください';

  @override
  String get proxyClipboardEmpty => '先にプロキシ設定のスクリーンショットまたはアドレスをコピーしてください';

  @override
  String get proxyTestIncomplete => 'テストが完了しませんでした。プロキシのアドレスを確認して再試行してください。';

  @override
  String get proxyPasteLabel => '貼り付けて検出';

  @override
  String get proxySaveApply => '保存して適用';

  @override
  String get proxyTestBusy => 'テスト中…';

  @override
  String get proxyTestButton => 'プロキシをテスト';

  @override
  String get proxyNameManual => '表示名は手動で設定されています';

  @override
  String get proxyNameGeneric => 'プロキシを識別できないため、汎用名で表示します';

  @override
  String proxyNameDetected(String name) {
    return '$name を自動検出しました';
  }

  @override
  String get relayContinuousTitle => '連続生成';

  @override
  String relayContinuousCharge(String price) {
    return '1 枚あたり $price です。停止するまで生成を続けます。';
  }

  @override
  String relayPricesShared(String v5, String earlier) {
    return '1 枚あたり · V5 $v5 · V4.5 以前 $earlier';
  }

  @override
  String relayPricesSeparate(String v5, String v45, String earlier) {
    return '1 枚あたり · V5 $v5 · V4.5 $v45 · それ以前 $earlier';
  }

  @override
  String get artworkFolder => '作品フォルダー';

  @override
  String get openingFolder => '開いています…';

  @override
  String autoSavePath(String path) {
    return '自動保存先：$path';
  }

  @override
  String cannotOpenArtFolder(String path) {
    return '作品フォルダーを開けませんでした。パスを確認してください：$path';
  }

  @override
  String get promptTokenPriceQuery => '料金を確認中…';

  @override
  String get noQuote => '料金を取得できません';

  @override
  String get relayUnavailableUi => '中継を利用できません';

  @override
  String get relayDisabledUi => '中継が無効です';

  @override
  String get metaChooseImage => '処理する画像を選択';

  @override
  String get metaInFolder => '入力フォルダーを選択';

  @override
  String get metaOutFolder => '出力フォルダーを選択';

  @override
  String metaFolderError(String error) {
    return 'フォルダーを選択できませんでした：$error';
  }

  @override
  String metaReadFolderError(String error) {
    return '入力フォルダーを読み込めませんでした：$error';
  }

  @override
  String get metaStripping => 'メタデータを削除中…';

  @override
  String get metaWriting => 'メタデータを書き込み中…';

  @override
  String get metaOneExported => '画像を1枚書き出しました';

  @override
  String metaExportFailed(String error) {
    return '書き出しに失敗しました：$error';
  }

  @override
  String get metaPreparing => '処理を準備中…';

  @override
  String metaFailed(String error) {
    return '処理に失敗しました：$error';
  }

  @override
  String get metaCopyPath => '出力先のパスをコピーしてエクスプローラーで開いてください。';

  @override
  String metaOpenFolderError(String error) {
    return 'フォルダーを開けませんでした：$error';
  }

  @override
  String get metaReadImage => '画像のメタデータを読み取る';

  @override
  String get metaAddBatch => '一括処理に追加';

  @override
  String get metaCurrentImage => '現在の画像';

  @override
  String get metaNoImage => '画像未選択・PNG / JPEG / WebP';

  @override
  String get metaPreviewHint => '画像を選ぶとプレビューが表示されます。';

  @override
  String get metaNoParams => '生成設定が見つかりませんでした。新しい値を入力できます。';

  @override
  String metaReadSource(String source) {
    return '$source の生成設定を読み込みました。';
  }

  @override
  String get metaGuidance => 'ガイダンス';

  @override
  String get metaNoise => 'ノイズ強度';

  @override
  String get metaInputFolder => '入力フォルダー';

  @override
  String get metaOutputFolder => '出力フォルダー';

  @override
  String get metaFolderHint => 'フォルダーを選択するかパスを貼り付け';

  @override
  String get metaDefaultFolder => '空欄の場合は入力フォルダーを使用';

  @override
  String get metaSaveLocation => '保存先を選択';

  @override
  String get metaInputImages => '入力画像';

  @override
  String get metaOutputDir => '出力先';

  @override
  String get metaProcessMode => '処理内容';

  @override
  String get metaStripHint => '生成設定と隠しメタデータを削除します。';

  @override
  String get metaExportTemplate => '書き出しテンプレート';

  @override
  String get metaActiveTemplate => '使用中のテンプレート';

  @override
  String get metaDefaultTemplate => '既定のテンプレート';

  @override
  String get metaNewTemplate => 'テンプレートを作成';

  @override
  String get metaRenameTemplate => 'テンプレート名を変更';

  @override
  String get metaDeleteTemplate => 'テンプレートを削除';

  @override
  String get metaTemplateName => 'テンプレート名';

  @override
  String get metaDuplicateTemplate => 'この名前のテンプレートはすでにあります。';

  @override
  String metaDeleteTemplateQ(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get metaTemplateUse =>
      '変更は自動保存されます。ギャラリーの書き出しと一括処理でカスタムメタデータを選ぶと、このテンプレートが使われます。';

  @override
  String get metaApplyTemplate => '書き出しテンプレートを適用';

  @override
  String get metaSaveAsTemplate => '書き出しテンプレートとして保存';

  @override
  String metaAppliedTemplate(String name) {
    return '「$name」を適用しました。';
  }

  @override
  String metaTemplateActivated(String name) {
    return '「$name」を書き出しテンプレートに設定しました。';
  }

  @override
  String metaWriteTemplateHint(String name) {
    return '選択した画像に、使用中の書き出しテンプレート「$name」の内容を書き込みます。';
  }

  @override
  String get metaFieldRequired => '入力してください。';

  @override
  String metaIntegerMinimum(int min) {
    return '$min 以上の整数を入力してください。';
  }

  @override
  String get metaNonnegativeNumber => '0 以上の数値を入力してください。';

  @override
  String metaInvalidFields(String fields) {
    return '次の項目を確認してください：$fields';
  }

  @override
  String get metaPreviewEmpty => '入力フォルダーまたは履歴の画像を選ぶと、ここに表示されます。';

  @override
  String get metaPreviewNoFiles => '画像がありません。パスを確認して更新してください。サブフォルダーは対象外です。';

  @override
  String get metaResults => '処理結果';

  @override
  String get metaCancelling => '現在の画像を処理した後にキャンセルします…';

  @override
  String metaDestination(String folder) {
    return '出力先：$folder';
  }

  @override
  String get metaChooseFolderFirst => '先にフォルダーを選択してください';

  @override
  String get metaStartBatch => '一括処理を開始';

  @override
  String metaBatchSelected(int total, int n) {
    return 'プレビュー・$total 枚中 $n 枚選択';
  }

  @override
  String metaSavedAt(String folder) {
    return '保存先：$folder';
  }

  @override
  String metaFailureDetails(int n) {
    return 'エラーの詳細（$n）';
  }

  @override
  String metaExportCount(int n) {
    return '$n 枚書き出しました';
  }

  @override
  String metaFailures(int n) {
    return '$n 枚失敗';
  }

  @override
  String get weightSdPrompt => 'SD プロンプト';

  @override
  String get weightNaiPrompt => 'NAI プロンプト';

  @override
  String get weightSdResult => 'SD 変換結果';

  @override
  String get weightNaiResult => 'NAI 変換結果';

  @override
  String get weightMacShortcut => '⌘Enter で変換';

  @override
  String get weightWinShortcut => 'Ctrl+Enter で変換';

  @override
  String get editAsText => 'テキスト編集に切り替え';

  @override
  String get editAsTags => 'タグ表示に切り替え';

  @override
  String get routeDirect => '直接接続：Plana → NovelAI';

  @override
  String get routeEnvironment => '環境プロキシ';

  @override
  String get routeCloudflare => 'Cloudflare 中継';

  @override
  String get recentSessionHistory => '最近のセッションの簡易記録を保存';

  @override
  String get recentSessionHistoryHint =>
      '画面切り替え、画像生成、ウィンドウ状態、時間のかかったギャラリー操作を端末内に記録します。';

  @override
  String get exportIncidentReport => '診断レポートを書き出す';

  @override
  String get exportIncidentReportHint =>
      '現在の実行または直近の終了済みセッション4件から選び、操作履歴とその時点で取得できた環境情報を ZIP に保存します。';

  @override
  String get noPreviousSession => '書き出せるセッションがありません。';

  @override
  String get currentDiagnosticSession => '現在の実行';

  @override
  String get incompleteDiagnosticSession => '正常終了を確認できないセッション';

  @override
  String get endedDiagnosticSession => '終了済みセッション';

  @override
  String get incidentDumpTitle => 'プロセスのメモリダンプを添付しますか？';

  @override
  String get incidentDumpHint =>
      'この障害のダンプにはプロンプト、画像、認証情報などが含まれる可能性があります。通常の報告にはテキストのみを選べます。';

  @override
  String get incidentWithDump => 'メモリダンプを添付';

  @override
  String get incidentTextOnly => 'テキストのみ';

  @override
  String get incidentExported => '診断レポートを保存しました';

  @override
  String get incidentExportFailed => '保存に失敗しました。保存先を確認して再試行してください。';

  @override
  String get updateReleaseNotes => '更新内容';

  @override
  String get updateNotesUnavailable => 'このバージョンの更新内容は未記載です。';

  @override
  String get updateReleasePage => 'リリースページ';

  @override
  String get updateDownload => '更新をダウンロード';

  @override
  String get updateDownloading => '更新をダウンロードして検証中';

  @override
  String get updateRunInstaller => 'インストーラーを開く';

  @override
  String get updateOpenPackageFolder => 'ポータブル版のフォルダーを開く';

  @override
  String get updatePackageMissing =>
      '検証可能な Windows パッケージがありません。リリースページで添付ファイルを確認できます。';

  @override
  String get updateIntegrityFailed => '更新パッケージの検証に失敗しました。再度ダウンロードしてください。';

  @override
  String get updateDownloadFailed => 'ダウンロードできませんでした。接続と空き容量を確認して、もう一度お試しください。';

  @override
  String get updateLaunchFailed => '更新パッケージを開けません。再試行するか、リリースページを確認してください。';

  @override
  String get downloadWindowsPackage => 'Windows 版をダウンロード';

  @override
  String get preciseRefUsesHigh => '精密参照を使うため High に切り替えました。';

  @override
  String get mediumPausesPreciseRefs => 'Medium では精密参照を一時停止します。';

  @override
  String get catalogAll => 'すべての種類を表示';

  @override
  String get catalogBoth => 'チャット・画像生成';

  @override
  String get catalogEmbedding => '埋め込みベクトル';

  @override
  String get catalogTranscription => '音声認識';

  @override
  String get catalogSpeech => '音声合成';

  @override
  String get catalogAuto => '自動判定に戻す';

  @override
  String get catalogOther => 'その他';

  @override
  String get catalogAssign => 'モデルの用途を指定';

  @override
  String get planHub => '接続先とサブスクリプション';

  @override
  String get planManageHub => '接続先とサブスクリプションを管理';

  @override
  String get planSources => 'サブスクリプション';

  @override
  String get planQuickSwitch => 'サブスクリプションアカウントを切り替え';

  @override
  String get planMenuPreview => 'アシスタントのモデルメニューのプレビュー';

  @override
  String get planWorkspaces => 'アカウントとワークスペース';

  @override
  String get planActive => '使用中';

  @override
  String get planUsageShort => '使用量を管理';

  @override
  String get planSelectedModels => '選択したモデル';

  @override
  String get planNoSelected => '「モデルを再取得」から使用するモデルを選んでください。';

  @override
  String get planNoAccounts => 'ログイン中のアカウントはありません';

  @override
  String get planCachedModels => '前回取得したモデル一覧を使用します';

  @override
  String get planSection => 'ChatGPT プラン';

  @override
  String get planLogin => 'ChatGPT で続ける';

  @override
  String get planManage => 'アカウントとワークスペースを管理';

  @override
  String get planAdd => 'アカウントまたはワークスペースを追加';

  @override
  String get planNotice => 'ChatGPT プランのご利用について';

  @override
  String get planDisclosure =>
      'OpenAI の公式サイトでアカウントとワークスペースを選び、Plana を承認します。OpenAI にはメッセージ、会話履歴、添付画像、共有を選んだキャンバスに加え、ライブラリ設定に応じて一致した画風の識別子とキャラクター資料が送信されます。対象のリクエストはワークスペースのプラン利用枠または承認済みクレジットを使用します。認証情報は端末上に暗号化して保存されます。いつでもログアウトでき、ChatGPT の設定で連携を解除できます。';

  @override
  String get planConduct =>
      'OpenAI の利用ポリシーとログイン規約に従い、安全対策の回避を意図したプリセットやプロンプトは使用しないでください。有効な作画ルールは創作の参考として OpenAI に送信され、モデルの拒否応答はそのまま表示されます。画像は創作画面で選んだサービスが生成します。';

  @override
  String get recoverDrawProposal => '作画案として読み込む';

  @override
  String get invalidDrawProposal => 'この返信には完全な作画案がありません。';

  @override
  String get planTerms => 'ログイン規約';

  @override
  String get planPolicy => '利用ポリシー';

  @override
  String get planConfirm => '内容を確認しました';

  @override
  String get planUsage => 'ChatGPT の使用量を管理';

  @override
  String get planWaiting => 'ブラウザーで OpenAI の認証を完了してください';

  @override
  String get planReady =>
      '対象のリクエストには選択した ChatGPT ワークスペースのプランが使われます。ChatGPT の設定で使用量を確認・管理できます。';

  @override
  String get planRelogin => '再ログイン';

  @override
  String get planLogout => 'このワークスペースからログアウト';

  @override
  String get planRevocation =>
      '端末からログアウトしました。リモートでの取り消しは未確認です。ChatGPT の設定から Plana を解除できます。';

  @override
  String get planEmpty => 'このワークスペースに選択可能なモデルはありません';

  @override
  String get planAccountLabel => 'ワークスペースの表示名';

  @override
  String get planEditWorkspace => 'ワークスペースを編集';

  @override
  String get planWorkspaceType => 'ワークスペースの種類';

  @override
  String get planPersonalWorkspace => '個人用ワークスペース';

  @override
  String get planTeamWorkspace => 'チーム用ワークスペース';

  @override
  String get planNotesEmpty => 'ワークスペースの種類とプランは未設定';

  @override
  String planLocalNotes(String notes) {
    return '端末のラベル · $notes';
  }

  @override
  String get planLocalNotesHint =>
      'ChatGPT に表示されるワークスペースの種類とプランを入力してください。ラベルはこの端末に保存されます。';

  @override
  String get planQuotaLink => 'Codex の利用枠を連携';

  @override
  String planQuotaConfirm(String name) {
    return 'この Codex ワークスペースを Plana の「$name」に連携しますか？';
  }

  @override
  String get planQuotaUnlink => '利用枠の連携を解除';

  @override
  String get planQuotaWeekly => '週間枠';

  @override
  String get planQuotaBalance => '現在のプランの残り利用枠';

  @override
  String get planQuotaRefresh => '利用状況を更新';

  @override
  String get planQuotaFiveHours => '5 時間枠';

  @override
  String planQuotaRemaining(String window, String percent) {
    return '$windowの残り $percent';
  }

  @override
  String planQuotaResetsIn(String duration) {
    return '$duration後にリセット';
  }

  @override
  String planQuotaDaysHours(int days, int hours) {
    return '$days日 $hours時間';
  }

  @override
  String planQuotaHoursMinutes(int hours, int minutes) {
    return '$hours時間 $minutes分';
  }

  @override
  String get planQuotaResetPending => '利用枠の更新待ち';

  @override
  String get planQuotaNotInstalled => 'この端末に Codex が見つかりません';

  @override
  String get planQuotaSignedOut => 'この端末の Codex で ChatGPT にログインしてください';

  @override
  String get planQuotaUnverified => 'Codex からワークスペース ID を取得できませんでした';

  @override
  String get planQuotaWrongWorkspace => 'Codex のアカウントまたはワークスペースが一致しません';

  @override
  String get planQuotaUnavailable => 'Codex の利用枠を取得できません';

  @override
  String get planQuotaOpenWeb => '公式の利用状況を開く';

  @override
  String get catalogUnknown => '未分類 · 選択して用途を指定';

  @override
  String get catalogAssigned => '手動で指定済み';

  @override
  String get catalogRemote => 'プロバイダーの情報';

  @override
  String get catalogDirectory => 'モデル一覧と一致';

  @override
  String get catalogRefresh => 'モデル一覧を再取得';

  @override
  String get language => '言語';

  @override
  String get uiLanguage => 'UI言語設定';

  @override
  String get followSystem => 'システム';

  @override
  String get cancel => 'キャンセル';

  @override
  String get undo => '元に戻す';

  @override
  String get clear => 'クリア';

  @override
  String get confirm => '確認';

  @override
  String get generate => '生成';

  @override
  String get model => 'AIモデル';

  @override
  String get prompt => 'プロンプト';

  @override
  String get positivePrompt => 'プロンプト';

  @override
  String get negativePrompt => '除外したい要素';

  @override
  String get characterPrompts => 'キャラクタープロンプト';

  @override
  String get importImage => '画像をインポート';

  @override
  String get advanced => '詳細';

  @override
  String get advancedSettings => '詳細設定';

  @override
  String get resetSettings => '設定リセット';

  @override
  String get resolution => '画像サイズ';

  @override
  String get size => '画像サイズ';

  @override
  String get imageCount => '生成枚数';

  @override
  String get steps => 'ステップ';

  @override
  String get seedRandom => 'ランダム';

  @override
  String get paramSteps => 'ステップ';

  @override
  String get paramCfg => 'プロンプトガイダンス';

  @override
  String get paramSampler => 'サンプラー';

  @override
  String get paramScheduler => 'ノイズ設定';

  @override
  String get paramNoiseSchedule => 'ノイズ設定';

  @override
  String get paramSeed => 'シード値';

  @override
  String get cfgRescale => 'CFGリスケール';

  @override
  String get varietyPlus => '多様性';

  @override
  String get sizeNormal => '普通サイズ';

  @override
  String get sizeLarge => '大サイズ';

  @override
  String get sizeWallpaper => '壁紙';

  @override
  String get sizeCustom => 'カスタム';

  @override
  String get sizePortrait => '縦型';

  @override
  String get sizeLandscape => '横型';

  @override
  String get sizeSquare => '正方形';

  @override
  String get sizePortraitScreen => '縦型';

  @override
  String get sizeLandscapeScreen => '横型';

  @override
  String get width => '幅';

  @override
  String get height => '高さ';

  @override
  String get swapDimensions => '幅と高さを入れ替える';

  @override
  String get img2img => 'i2i';

  @override
  String get paramStrength => '強度';

  @override
  String get paramNoise => 'ノイズ';

  @override
  String get strength => '強度';

  @override
  String get inpaint => 'インペイント';

  @override
  String get inpaintStrength => '強度';

  @override
  String get inpaintPaint => 'インペイント';

  @override
  String get removeMask => '描いているマスクを消す';

  @override
  String get draw => 'ペン';

  @override
  String get erase => '消しゴム';

  @override
  String get penSize => 'ペンサイズ';

  @override
  String get penSizeShort => 'ペンサイズ';

  @override
  String get holdToCompare => '元の画像と比較';

  @override
  String get presetHeavy => '強い';

  @override
  String get presetLight => '軽い';

  @override
  String get presetStandard => '標準';

  @override
  String get presetNone => '指定なし';

  @override
  String get vibeTransfer => 'NovelAIポーション';

  @override
  String get referenceStrength => '参照強度';

  @override
  String get infoExtracted => '情報抽出度';

  @override
  String get normalizeStrength => '参照強度をバランス調整';

  @override
  String get preciseReference => '精密参照';

  @override
  String get fidelity => '忠実度';

  @override
  String get refCharacter => 'キャラクター';

  @override
  String get refStyle => '絵柄';

  @override
  String get v5PreciseReference => '精密参照';

  @override
  String get refOutfit => '衣装';

  @override
  String get refPreferSameOutfit => '同じ衣装を優先';

  @override
  String get v5ReferenceInpaint => 'NAI 5 のインペイント中は精密参照を一時停止します。';

  @override
  String get outfitNeedsV5 => '衣装参照は NAI 5 で使用できます。';

  @override
  String get rulesLocalGroup => '制限付きプリセット';

  @override
  String get rulesLocalOnly =>
      'モデルで有効にすると、カスタム API でのみ通常のルールに続けて補足を送信します。Plana バックエンドと Codex や Antigravity などのサブスクリプションでは、このセクションを除外します。';

  @override
  String get refCharacterStyle => 'キャラクター&絵柄';

  @override
  String get characters => 'キャラクター';

  @override
  String get addCharacter => 'キャラクターを追加';

  @override
  String get position => '位置';

  @override
  String get aiChoice => 'AIにおまかせ';

  @override
  String get aiChoicePosition => 'AIにおまかせ';

  @override
  String get aiChoiceAll => 'AIにおまかせ';

  @override
  String get savePosition => '保存';

  @override
  String get importSteps => 'ステップ';

  @override
  String get importCfg => 'プロンプトガイダンス';

  @override
  String get importSampler => 'サンプラー';

  @override
  String get importScheduler => 'ノイズ設定';

  @override
  String get importSeed => 'シード値';

  @override
  String get creationLanguage => '生成パラメータの言語';

  @override
  String get generationSettings => '生成設定';

  @override
  String get desktopPromptGuidance => 'プロンプトガイダンス';

  @override
  String get desktopSeed => 'シード';

  @override
  String get seedEmptyRandom => '空欄でランダム';

  @override
  String get randomSeed => 'ランダムシード';

  @override
  String get desktopSampler => 'サンプラー';

  @override
  String get desktopScheduler => 'スケジューラ';

  @override
  String get desktopNoiseSchedule => 'ノイズスケジュール';

  @override
  String get desktopGuidanceRescale => 'CFG リスケール';

  @override
  String get batchCount => 'バッチ枚数';

  @override
  String get chooseRatio => 'アスペクト比を選択';

  @override
  String get guidanceShort => 'CFG';

  @override
  String get ratioShort => '比率';

  @override
  String get randomShort => 'ランダム';

  @override
  String get ok => '決定';

  @override
  String get add => '追加';

  @override
  String get remove => '取り外す';

  @override
  String get enable => '有効にする';

  @override
  String get start => '開始';

  @override
  String get free => '無料';

  @override
  String get loading => '読み込み中';

  @override
  String get notFetched => '未取得';

  @override
  String get commaSep => '、';

  @override
  String get tapToView => 'タップして表示';

  @override
  String get tapToReturn => 'タップしてアプリに戻る';

  @override
  String get shortDone => '完了';

  @override
  String get shortStopped => '中止';

  @override
  String get shortPaused => '一時停止';

  @override
  String get shortFailed => '失敗';

  @override
  String get shortPreparing => '準備';

  @override
  String get lpPreparing => '生成を準備中…';

  @override
  String get lpGenDone => '生成完了';

  @override
  String get lpAssistantThinking => 'AI アシスタントが考えています…';

  @override
  String get lpAssistantThinkingShort => '思考中';

  @override
  String get lpAssistantReplied => 'AI アシスタントから返信が届きました';

  @override
  String get lpAssistantFailed => 'AI アシスタントの返信に失敗しました';

  @override
  String get loopGenerate => 'ループ生成';

  @override
  String vibesDisabledNoEncoding(int n) {
    return '現在のモデル用のエンコードがない Vibe $n 件を無効にしました';
  }

  @override
  String cancelTrackedJob(int count) {
    return '追跡中のタスクをキャンセル（実行中 $count 件）';
  }

  @override
  String get cancelGeneration => '生成をキャンセル';

  @override
  String stepsFixed(String model, int steps) {
    return '$model のステップ数は $steps 固定です';
  }

  @override
  String samplerFixed(String model, String sampler) {
    return '$model のサンプラーは $sampler 固定です';
  }

  @override
  String noiseScheduleFixed(String model) {
    return '$model のノイズスケジュールは karras 固定です';
  }

  @override
  String paramUnsupported(String model, String param) {
    return '$model は「$param」に対応していません';
  }

  @override
  String get batchLockedHires =>
      '再描画による拡大では、拡大後のサイズでもう一度サンプリングするため、一度に生成できるのは1枚です。';

  @override
  String get refDisable => 'この参照画像を無効にする';

  @override
  String refIndex(int index) {
    return '参照画像 $index';
  }

  @override
  String switchModelTooltip(String model) {
    return 'モデルを切り替え：$model';
  }

  @override
  String switchModelSemantics(String model) {
    return 'モデルを切り替え。現在は $model';
  }

  @override
  String get descNai5Full => '最新の最上位モデル・1471 トークン・NSFW';

  @override
  String get descNai5Medium => '最新の最上位モデルの Medium 設定・使用量を 40% 節約・NSFW';

  @override
  String get descNai5Curated => '最新の Curated 版・703 トークン・SFW';

  @override
  String get descNai45Full => '旧 V4.5 モデル・NSFW';

  @override
  String get descNai45Curated => '旧 V4.5 Curated モデル・SFW';

  @override
  String get descNai4Full => '旧 V4 モデル・NSFW';

  @override
  String get descNai4Curated => '旧 V4 Curated モデル・SFW';

  @override
  String positionHint(int w, int h) {
    return '$w×$h・タップまたはドラッグでキャラクターを配置';
  }

  @override
  String get sizeMine => 'マイサイズ';

  @override
  String get sizePhone => 'スマートフォン';

  @override
  String get savePreset => 'プリセットに保存';

  @override
  String get overPixelLimit => '画素数の上限を超えています';

  @override
  String confirmSize(int w, int h) {
    return '決定・$w×$h';
  }

  @override
  String get tierCostsAnlas => 'ポイント消費あり';

  @override
  String get tierOverLimit => '上限超過';

  @override
  String get shrinkToLimit => '上限まで縮小';

  @override
  String get shrinkToFree => '無料サイズまで縮小';

  @override
  String get promptPresets => 'プロンプトプリセット';

  @override
  String get promptPresetsHelp =>
      '生成時に正・負のプロンプトに自動で追加されます。入力欄には表示されません。V5 と 4.5 にそれぞれ設定できます。';

  @override
  String get sectionSampling => 'サンプリング';

  @override
  String get sectionAdjust => '補正';

  @override
  String get freeUpTo28 => '28 以下は無料';

  @override
  String get seedRandomTooltip => '毎回ランダム・クリックしてシードを入力';

  @override
  String get seedManualTooltip => '手動シード・クリックで毎回ランダムに変更';

  @override
  String get managePresets => 'プリセットを管理';

  @override
  String get loopIntro =>
      '現在の設定で順番に生成します。シードが空なら毎回ランダムです。エラー時は自動停止します。バックグラウンドでも通知から進行状況を確認できます。';

  @override
  String get estimatedCost => '推定消費量';

  @override
  String costPerImageTotal(int cost, int total) {
    return '1枚 $cost・合計 $total Anlas';
  }

  @override
  String costPerImage(int cost) {
    return '1枚あたり $cost Anlas';
  }

  @override
  String costEncodeExtra(int fee) {
    return ' ＋ エンコード $fee';
  }

  @override
  String get infiniteLoopTitle => '無限ループではポイントを継続して消費します';

  @override
  String infiniteLoopBody(int cost) {
    return '1枚あたり約 $cost Anlas で、枚数は無制限です。停止するまでバックグラウンドでも生成を続けます。開始しますか？';
  }

  @override
  String infiniteLoopBodyFee(int cost, int fee) {
    return '1枚あたり約 $cost Anlas、初回は Vibe のエンコードに別途 $fee ポイントかかります。枚数は無制限で、停止するまでバックグラウンドでも生成します。開始しますか？';
  }

  @override
  String get generationBusy => '生成が進行中です';

  @override
  String startLoop(String count) {
    return 'ループ生成を開始 $count';
  }

  @override
  String get loopRunning => 'ループ生成中';

  @override
  String loopImageOf(int n, int total) {
    return '$total 枚中 $n 枚目';
  }

  @override
  String loopImage(int n) {
    return '$n 枚目';
  }

  @override
  String get loopStopping => 'この画像の後で停止';

  @override
  String get loopStopAfterThis => '停止（現在の画像の完了後）';

  @override
  String get loopDone => 'ループ生成完了';

  @override
  String get loopAborted => 'ループ生成中止';

  @override
  String get generationFailed => '生成に失敗しました';

  @override
  String loopDoneText(int n) {
    return '$n 枚生成しました・タップして表示';
  }

  @override
  String get queueDone => 'キュー完了';

  @override
  String get queuePaused => 'キューを一時停止しました';

  @override
  String queueDoneText(int n) {
    return '全 $n 枚・タップして表示';
  }

  @override
  String queueLeftText(int n) {
    return '残り $n 件';
  }

  @override
  String get delete => '削除';

  @override
  String get save => '保存';

  @override
  String get rename => '名前を変更';

  @override
  String get disable => '無効にする';

  @override
  String get edit => '編集';

  @override
  String get view => '表示';

  @override
  String get close => 'オフ';

  @override
  String get name => '名前';

  @override
  String get on => 'オン';

  @override
  String get off => 'オフ';

  @override
  String get untitled => '無題';

  @override
  String get sectionMain => 'メイン';

  @override
  String get sectionStyle => '画風';

  @override
  String get sectionCodex => '法典';

  @override
  String sectionN(int n) {
    return 'セクション $n';
  }

  @override
  String get clearPositivePrompt => '正のプロンプトをクリア';

  @override
  String get clearPromptAndSections => 'プロンプトとセクションをクリア';

  @override
  String get inspirationTagMatch => 'インスピレーションのタグ条件';

  @override
  String get inspirationTagMatchHint => 'お気に入りは常にスター付きの項目に絞り込みます。';

  @override
  String get tagIntersection => 'すべて一致';

  @override
  String get tagUnion => 'いずれか一致';

  @override
  String get librarySelectionOff => '使用しない';

  @override
  String get librarySourcePriority => 'ドラッグで順番を変更できます。上のライブラリを優先します。';

  @override
  String get allExternalLibraries => 'すべての外部ライブラリ';

  @override
  String get selectLibrarySource => 'ライブラリを切り替え';

  @override
  String get externalOcResetTags => 'この項目のローカルタグ変更を削除し、元のタグを表示します。';

  @override
  String get externalOcLibraries => '外部ライブラリ';

  @override
  String get externalOcImportHint => 'URL またはローカル JSON からキャラクターライブラリを追加';

  @override
  String get externalOcUrl => 'ライブラリ URL';

  @override
  String get externalOcFile => 'ローカル JSON ファイル';

  @override
  String get externalOcName => '表示名（任意）';

  @override
  String get externalOcPassword => '閲覧パスワード（必要な場合）';

  @override
  String get externalOcConnect => '接続';

  @override
  String get externalOcRefresh => '接続を更新';

  @override
  String get externalOcRemove => 'このソースを削除';

  @override
  String get externalOcSearch => 'キャラクター・作者・形態・タグを検索';

  @override
  String get externalOcImages => '形態の画像';

  @override
  String get inspirationLibraryBlocklist => 'ひらめきライブラリのブロックリスト';

  @override
  String blocklistCount(int n) {
    return 'ブロック中 $n 件';
  }

  @override
  String get blocklistBlocked => 'ブロック中';

  @override
  String get ocBlocklistHint => '外部 OC ライブラリ · 非表示にするキャラクターを選択';

  @override
  String get blocklistUnavailable => 'カタログ掲載終了';

  @override
  String get blocklistUncredited => '作者未記載';

  @override
  String get deletePublishedBody => '公開項目とローカルコピーを削除します。元に戻せません。';

  @override
  String get deleteFavoriteCopyTitle => 'お気に入りを削除しますか？';

  @override
  String deleteFavoriteCopyBody(String name) {
    return '「$name」のローカルコピーを削除します。公開元の項目は残ります。';
  }

  @override
  String deletePublishedNLine(int n) {
    return '公開済みの $n 件を公開ライブラリとこの端末から削除します。';
  }

  @override
  String deleteFavoritesNLine(int n) {
    return 'お気に入り $n 件のローカルコピーを削除します。公開元の項目は残ります。';
  }

  @override
  String get inspirationLibraryBlocklistHint =>
      '公開ライブラリでは作者と項目を、外部ライブラリではライブラリごとにキャラクターと作者をブロックできます。';

  @override
  String get blockOcCharacter => 'このキャラクターをブロック';

  @override
  String driveCounts(int local, int cloud) {
    return 'この端末 $local 件 · クラウド $cloud 件';
  }

  @override
  String get driveSmartBackup => '統合してバックアップ';

  @override
  String get driveMergeHint =>
      '両端末の追加分を統合し、クラウドの追加・更新をこのパソコンに取り込みます。同じ項目を両方で編集した場合はパソコン版を優先します。';

  @override
  String get driveReplaceTitle => '選択したクラウドの内容をこの端末で置換';

  @override
  String get driveReplaceHint =>
      '選択した項目の新しいバックアップをこのパソコンの内容で置き換えます。クラウドのみにある項目は新しい一覧から除かれます。';

  @override
  String get driveSyncChanged => 'バックアップ中に内容が変更されました。もう一度お試しください。';

  @override
  String get driveSyncInvalid => 'バックアップファイルが見つからないか、検証に失敗しました。確認して再試行してください。';

  @override
  String get blockPublicStyle => 'この画風をブロック';

  @override
  String get blockOcAuthor => 'この作者をブロック';

  @override
  String get publicLibraryBlocklist => '公開ライブラリのブロックリスト';

  @override
  String get publicLibraryBlocklistHint => 'キャラクターと画風を別々に、作者単位または個別にブロックできます。';

  @override
  String get blockPublicAuthor => 'この作者の全項目をブロック';

  @override
  String get searchPublicEntries => '作者・名前・IDを検索';

  @override
  String get inspirationLibrary => 'ひらめきライブラリ';

  @override
  String get addSection => 'セクションを追加';

  @override
  String get tapToEditPositive => 'クリックして正のプロンプトを編集…';

  @override
  String get tapToEditNegative => 'クリックして負のプロンプトを編集…';

  @override
  String get tapToEdit => 'クリックして編集…';

  @override
  String get exitMultiSelect => '複数選択を終了';

  @override
  String selectedCount(int n) {
    return '$n 件選択中';
  }

  @override
  String get saveToInspiration => 'ひらめきライブラリに保存';

  @override
  String get merge => '結合';

  @override
  String sectionsDeleted(int n) {
    return '$n 個のセクションを削除しました';
  }

  @override
  String mergedInto(String name) {
    return '「$name」に結合しました';
  }

  @override
  String get inspirationAllExist => 'すべてひらめきライブラリにあります';

  @override
  String inspirationSavedSkipped(int saved, int skipped) {
    return 'ひらめきライブラリに $saved 件保存しました。$skipped 件は登録済みです';
  }

  @override
  String inspirationSaved(int saved) {
    return 'ひらめきライブラリに $saved 件保存しました';
  }

  @override
  String inspirationAlreadyHas(String name) {
    return '「$name」はひらめきライブラリに登録済みです';
  }

  @override
  String get clearedPositivePrompt => '正のプロンプトをクリアしました';

  @override
  String get clearedPromptAndSections => 'プロンプトとセクションをクリアしました';

  @override
  String charactersFull(int cap, int dropped) {
    return 'キャラクター数が上限の $cap に達したため、$dropped 件を追加できませんでした';
  }

  @override
  String get disableKeepConfig => '設定を保持して無効にする';

  @override
  String get deleteSection => 'セクションを削除';

  @override
  String deletedNamed(String name) {
    return '「$name」を削除しました';
  }

  @override
  String get deletePreset => 'プリセットを削除';

  @override
  String deletePresetBody(String name) {
    return '「$name」を削除します。使用中の場合は「なし」に戻ります。';
  }

  @override
  String get newPreset => 'プリセットを新規作成';

  @override
  String get viewPreset => 'プリセットを表示';

  @override
  String get editPreset => 'プリセットを編集';

  @override
  String get presetPageIntro =>
      '生成時にプリセットの正負のプロンプトが指定の位置に追加されます。内蔵プリセットは読み取り専用です。右上から新規作成できます。';

  @override
  String get presetGroupLegacy => '4.5 以前';

  @override
  String get presetGroupDefault => '既定';

  @override
  String get noPrefix => '接頭辞なし';

  @override
  String get placement => '追加位置';

  @override
  String get placementStart => '先頭';

  @override
  String get placementEnd => '末尾';

  @override
  String get emptyHint => '空…';

  @override
  String get presetName => 'プリセット名';

  @override
  String get defaultPresetReadOnly => '既定のプリセットは編集できません。カスタムプリセットを作成してください。';

  @override
  String get positivePrefix => '正のプロンプトの接頭辞';

  @override
  String get positiveSuffix => '正のプロンプトの接尾辞';

  @override
  String get negativePrefix => '負のプロンプトの接頭辞';

  @override
  String stepsN(int n) {
    return '$n ステップ';
  }

  @override
  String get sampler => 'サンプラー';

  @override
  String get noiseSchedule => 'ノイズスケジュール';

  @override
  String get scheduler => 'スケジューラ';

  @override
  String applyRecipeTitle(String name) {
    return '「$name」の推奨設定を適用しますか？';
  }

  @override
  String get apply => '適用';

  @override
  String get dontApply => '使用しない';

  @override
  String recipeApplied(String name) {
    return '「$name」の推奨設定を適用しました';
  }

  @override
  String get more => 'その他';

  @override
  String get refDefaultName => '参照画像';

  @override
  String get refMutexVibePaused => '精密参照と併用できないため Vibe 参照を一時停止しました';

  @override
  String get refMutexCharRefPaused => 'Vibe と併用できないため精密参照を一時停止しました';

  @override
  String get refLibrary => '参照画像ライブラリ';

  @override
  String get importCharRef => '精密参照画像をインポート';

  @override
  String filesImportFailed(int n) {
    return '$n 個のファイルをインポートできませんでした';
  }

  @override
  String get nothingToImport => 'インポートできる項目がありません';

  @override
  String get inactiveWhenInpainting => '再描画時は適用されません';

  @override
  String get vibeLibrary => 'Vibe ライブラリ';

  @override
  String get importVibe => 'Vibe 参照画像をインポート';

  @override
  String get infoExtractedFixed => '情報抽出量（エンコード時に固定）';

  @override
  String resolutionMatchedBase(int w, int h) {
    return 'ベース画像に合わせて解像度を $w×$h に変更しました';
  }

  @override
  String get removeBaseImage => 'ベース画像を取り外す';

  @override
  String get changeBaseImage => 'ベース画像を変更';

  @override
  String get selectBaseImage => 'ベース画像を選択';

  @override
  String get cantReadRef => '参照画像を読み込めませんでした';

  @override
  String get deleteRefImage => '参照画像を削除';

  @override
  String deleteRefsBody(int n) {
    return '選択した $n 枚と、そのファイル・サムネイルをライブラリから削除します。この操作は元に戻せません。';
  }

  @override
  String get refImageName => '参照画像名';

  @override
  String deleteRefBody(String name) {
    return '「$name」をライブラリから削除します。すでに生成パネルに追加した画像には影響しません。この操作は元に戻せません。';
  }

  @override
  String refsAdded(int n) {
    return '参照画像を $n 枚追加しました';
  }

  @override
  String get charRefLibrary => '精密参照ライブラリ';

  @override
  String get searchName => '名前を検索…';

  @override
  String get noCharRefs => '精密参照画像はまだありません';

  @override
  String get noMatchingRefs => '一致する参照画像はありません';

  @override
  String get charRefLibraryHint => '生成画面で参照画像をインポートすると、ここに自動で保存されます';

  @override
  String confirmSelectionN(int n) {
    return '選択を確定（$n）';
  }

  @override
  String get confirmSelection => '選択を確定';

  @override
  String get defaultCanvas => '既定のキャンバス';

  @override
  String canvasN(int n) {
    return 'キャンバス $n';
  }

  @override
  String get canvasCopySuffix => '・コピー';

  @override
  String characterN(int n) {
    return 'キャラクター $n';
  }

  @override
  String get switchCanvas => 'キャンバスを切り替え';

  @override
  String currentCanvasSemantics(String name, int count) {
    return '現在のキャンバス：$name、全 $count 枚';
  }

  @override
  String get renameCanvas => 'キャンバス名を変更';

  @override
  String get canvasName => 'キャンバス名';

  @override
  String get canvases => 'キャンバス';

  @override
  String get newCanvas => 'キャンバスを新規作成';

  @override
  String get duplicateCurrent => '現在のキャンバスを複製';

  @override
  String get history => '履歴';

  @override
  String get defaultCanvasLocked => '既定のキャンバスは先頭に固定され、削除や名前の変更はできません';

  @override
  String get noPromptYet => 'プロンプト未入力';

  @override
  String get noCharacters => 'キャラクターなし';

  @override
  String get previewOnlyNoImage => '完成画像を受信できませんでした。プレビューのみ取得しました';

  @override
  String poolFull(int n) {
    return '同時に実行できるタスクは $n 件までです。先行タスクの完了後に送信してください';
  }

  @override
  String get jobWaiting => '待機中';

  @override
  String get jobSaving => '保存中';

  @override
  String get noEligibleToken => 'このタスクに使用できるトークンがありません。各トークンの利用条件を確認してください';

  @override
  String get naiTokenNotSet => 'NovelAI トークンが設定されていません';

  @override
  String generationFailedWith(String error) {
    return '生成に失敗しました：$error';
  }

  @override
  String rateLimitedRetryIn(int secs, int n, int total) {
    return 'レート制限・$secs 秒後に再試行（$n/$total）';
  }

  @override
  String rateLimitedRetryNow(int n, int total) {
    return 'レート制限・今すぐ再試行（$n/$total）';
  }

  @override
  String get shortRateLimited => 'レート制限';

  @override
  String notifyImageOf(int n, int total) {
    return '$total 枚中 $n 枚目';
  }

  @override
  String notifyQueueOf(int n, int total) {
    return 'キュー $n/$total';
  }

  @override
  String shortImages(int n) {
    return '$n 枚';
  }

  @override
  String generatingCount(int n) {
    return '生成中・$n 枚';
  }

  @override
  String get generatingEllipsis => '生成中…';

  @override
  String generatingCountStep(int n, int step, int total) {
    return '生成中・$n 枚（$step/$total）';
  }

  @override
  String generatingStep(int step, int total) {
    return '生成中 $step/$total';
  }

  @override
  String get noTokenCantEncode => 'トークンが設定されていないためエンコードできません';

  @override
  String get anlasAndQuota => 'ポイントと利用枠';

  @override
  String get refresh => '更新';

  @override
  String get subscriptionTier => 'サブスクリプションプラン';

  @override
  String get anlasPoints => 'Anlas ポイント';

  @override
  String get refillRate => '回復速度';

  @override
  String imagesPerHour(String n) {
    return '1時間に $n 枚';
  }

  @override
  String get timeToFull => '全回復まで';

  @override
  String get nai5Quota => 'NAI 5 利用枠';

  @override
  String nai5QuotaAccounts(int n) {
    return 'NAI 5 利用枠・$n 番';
  }

  @override
  String get notProvided => 'API からの情報なし';

  @override
  String get opusOnly => 'Opus のみ';

  @override
  String aboutImages(String n) {
    return '約 $n 枚';
  }

  @override
  String get quotaExhausted => '利用枠を使い切りました。無料サイズの画像も Anlas を消費します';

  @override
  String get quotaFull => '全回復';

  @override
  String quotaIn24h(String pct) {
    return '24 時間後に $pct%';
  }

  @override
  String aboutHours(int n) {
    return '約 $n 時間';
  }

  @override
  String aboutDays(String n) {
    return '約 $n 日';
  }

  @override
  String switchedToModel(String model) {
    return 'モデルを $model に切り替えました';
  }

  @override
  String moduleOfProvider(String module, String provider) {
    return '「$module」は $provider の機能です';
  }

  @override
  String moduleHidden(String module) {
    return '「$module」は作成画面のモジュール設定で非表示です';
  }

  @override
  String importedPreset(String name) {
    return 'プリセット $name';
  }

  @override
  String vibesEncodingOnly(int n, String model) {
    return '$n 件の Vibe はエンコードデータのみで、$model で使用できます';
  }

  @override
  String get importedToCreate => '作成画面にインポートしました';

  @override
  String importedWith(String details) {
    return 'インポート済み・$details';
  }

  @override
  String setAsBaseImageRes(int w, int h) {
    return 'img2img のベース画像に設定しました・解像度 $w×$h';
  }

  @override
  String get setAsBaseImage => 'img2img のベース画像に設定しました';

  @override
  String get addedVibeMutex => 'Vibe を追加し、併用できない精密参照を一時停止しました';

  @override
  String get addedVibe => 'Vibe 参照に追加しました';

  @override
  String get addedCharRefMutex => '精密参照を追加し、併用できない Vibe を一時停止しました';

  @override
  String get addedCharRef => '精密参照に追加しました';

  @override
  String get importReplace => 'すべて置き換え';

  @override
  String get importNewSection => 'セクションを新規作成';

  @override
  String get importAppend => '追加';

  @override
  String get noParamsUseAsRef => 'この画像から生成設定は見つかりませんでした。参照画像としては使用できます。';

  @override
  String get useImageAs => 'この画像の用途';

  @override
  String get importToCreate => '生成画面にインポート';

  @override
  String promptOnlyCrossModel(String image, String current) {
    return 'この画像のモデルは $image、現在のモデルは $current です。プロンプトのみインポートできます。';
  }

  @override
  String promptOnlyUnknown(String source) {
    return '$source の画像に対応するモデルがないため、プロンプトのみインポートできます。';
  }

  @override
  String partialCrossModel(String other, String current) {
    return '画像のモデルは $other、現在のモデルは $current です。一部の設定のみインポートできます';
  }

  @override
  String get partialUnknown => 'この画像のモデルは利用できません。一部の設定のみインポートできます';

  @override
  String foreignModel(String other) {
    return 'この画像は $other のモデルで生成されました';
  }

  @override
  String get notLocalModel => 'この端末で対応していないモデルです';

  @override
  String get presetNeedPrompt => '先に正または負のプロンプトを選択してください';

  @override
  String presetStripSwitch(String name) {
    return '上記のテキストをプロンプトから削除し、「$name」に切り替えます。';
  }

  @override
  String get presetStripKeep => '上記のテキストをプロンプトから削除します。設定は維持されます。';

  @override
  String get presetNoPositive => '（この設定は正のプロンプトを追加しません）';

  @override
  String get autoConvertPrompt => 'プロンプト形式を自動変換';

  @override
  String get autoConvertPromptHint => '(tag:1.2) を NovelAI 形式の 1.2::tag:: に変換';

  @override
  String noParamsSize(String size) {
    return '生成設定が見つかりません・$size';
  }

  @override
  String charactersBadge(int n) {
    return 'キャラクター $n 人';
  }

  @override
  String copyWhat(String what) {
    return '$whatをコピー';
  }

  @override
  String copiedWhat(String what) {
    return '$whatをコピーしました';
  }

  @override
  String get seed => 'シード';

  @override
  String copiedSeed(String value) {
    return 'シード $value をコピーしました';
  }

  @override
  String vibeParams(String strength, String ie) {
    return '強度 $strength・IE $ie';
  }

  @override
  String encodingOnlyParams(String params) {
    return 'エンコードのみ・$params';
  }

  @override
  String get encodingOnlyUnknown => 'エンコードのみ・元のモデルが不明なためインポートできません';

  @override
  String get paramsOnlyCantImport => '設定のみのためインポートできません';

  @override
  String get genSettings => '生成設定';

  @override
  String unsupportedParams(String params) {
    return 'このバージョンで未対応のパラメーター（$params）が含まれるため、生成設定をインポートできません。';
  }

  @override
  String get importMode => 'インポート先';

  @override
  String get emptyParen => '（空）';

  @override
  String get importSelected => '選択した内容をインポート';

  @override
  String get useAsReference => '参照';

  @override
  String get unknownSource => '不明なソース';

  @override
  String get fullMetadataTwoLine => 'すべての\nメタデータ';

  @override
  String get fullMetadata => 'すべてのメタデータ';

  @override
  String get closeImport => 'インポートを閉じる';

  @override
  String get goToImportPanel => 'インポート画面へ（設定の取り込み・参照への使用）';

  @override
  String get fileSize => 'サイズ';

  @override
  String get format => '形式';

  @override
  String get source => 'ソース';

  @override
  String get copy => 'コピー';

  @override
  String get copied => 'コピーしました';

  @override
  String get transparentBg => '透明背景';

  @override
  String get transparentBgHint =>
      '生成時に transparent background を自動で追加します。エディターの内容は変更せず、オフでも手入力のタグは有効です。';

  @override
  String get yes => 'はい';

  @override
  String get no => 'いいえ';

  @override
  String get alphaStraight => 'ストレートアルファ';

  @override
  String get alphaPremultiplied => '乗算済みアルファ';

  @override
  String get genParams => '生成設定';

  @override
  String vibeStrengthLabel(String v) {
    return '強度：$v';
  }

  @override
  String vibeExtractedLabel(String v) {
    return '抽出量：$v';
  }

  @override
  String get rawData => '元データ';

  @override
  String get genInProgressWait => '生成中です。しばらくお待ちください';

  @override
  String get notAligned64Expand => '画像の寸法が 64 の倍数でないため拡張できません';

  @override
  String get expandTooLarge => '拡張後の画像が大きすぎます。拡張範囲を狭めてください';

  @override
  String get savedToInpaint => '再描画に保存しました';

  @override
  String get censorNothingFound => 'マスクが必要な領域は見つかりませんでした';

  @override
  String censorDetected(int n) {
    return '$n か所を検出して入力しました';
  }

  @override
  String censorDetectFailed(String error) {
    return '自動検出に失敗しました：$error';
  }

  @override
  String get censorColor => 'マスクの色';

  @override
  String get paintCensorFirst => '先にマスクする領域を塗ってください';

  @override
  String get censoredSaved => 'マスク処理を適用し、ギャラリーに保存しました';

  @override
  String censorFailed(String error) {
    return 'マスク処理に失敗しました：$error';
  }

  @override
  String inpaintNeedNai(String model) {
    return '$model は再描画に対応していません。NovelAI モデルに切り替えてください';
  }

  @override
  String get dragEdgesFirst => '端をドラッグしてキャンバスを拡張してください';

  @override
  String get paintInpaintFirst => 'ブラシで再描画する領域を塗ってください';

  @override
  String get noPaintInBox => '黄色の枠内に塗られた領域がありません';

  @override
  String get paintOutsideBox => '黄色の枠外にも塗られた領域があります。枠を広げるか、2 回に分けて再描画してください';

  @override
  String get sendTooLarge => '送信サイズが大きすぎます。「部分」をオンにして範囲を狭めてください';

  @override
  String get notAligned64UseRegion => '画像の寸法が 64 の倍数ではありません。「部分」モードを使用してください';

  @override
  String get tabExpand => '画像拡張';

  @override
  String get tabCensor => '目隠し';

  @override
  String get toolOffset => '位置調整';

  @override
  String get toolRegion => '部分';

  @override
  String get censorBlock => 'ブロック';

  @override
  String get censorColorShort => '色';

  @override
  String get saveMask => 'マスクを保存';

  @override
  String get saveExpand => '拡張した画像を保存';

  @override
  String get autoDetect => '自動検出';

  @override
  String get detecting => '検出中…';

  @override
  String get savingEllipsis => '保存中…';

  @override
  String get mosaicBlock => 'モザイクのブロック';

  @override
  String get expandSize => '拡張後のサイズ';

  @override
  String get widthShort => '幅';

  @override
  String get heightShort => '高';

  @override
  String expandHint(int w, int h) {
    return '元画像 $w×$h。追加分を両側に均等に割り当てます（64 ピクセル単位）';
  }

  @override
  String get censorMosaic => 'モザイク';

  @override
  String get censorSolid => '単色';

  @override
  String get colorBlack => '黒';

  @override
  String get colorDarkGray => '濃いグレー';

  @override
  String get colorLightGray => '薄いグレー';

  @override
  String get colorWhite => '白';

  @override
  String weightGroupInfo(String group, String total) {
    return 'グループの重み ×$group・合計 ×$total';
  }

  @override
  String weightGroupOnly(String group) {
    return 'グループの重み ×$group';
  }

  @override
  String get selectWholeGroup => 'グループ全体を選択';

  @override
  String get sdWeightConvert => 'SD の重み構文・クリックして NAI 形式に変換';

  @override
  String get sdWeightConvertShort => 'SD の重み構文・NAI 形式に変換';

  @override
  String get weight => '重み';

  @override
  String get clearWeight => '重みをクリア';

  @override
  String get clearWeightShort => '重みをクリア';

  @override
  String get related => 'リンク';

  @override
  String get disableTag => '無効にする';

  @override
  String get tagLabel => 'タグ';

  @override
  String get tagCopied => 'タグをコピーしました';

  @override
  String get cantOpenBrowser => 'ブラウザーを開けませんでした';

  @override
  String get tapPlusToMove => '＋を押して移動';

  @override
  String selectedItems(int n) {
    return '$n 件選択中';
  }

  @override
  String get tapTagsToSelect => '項目をクリックして複数選択';

  @override
  String get extractAsSection => '新しいセクションとして抽出';

  @override
  String foldSegment(int n) {
    return '折りたたみ・タグ $n 個';
  }

  @override
  String get expand => '展開';

  @override
  String get collapse => '折りたたむ';

  @override
  String get overall => '全体';

  @override
  String get move => '移動';

  @override
  String get editorSettings => 'エディター設定';

  @override
  String get settingDisplay => '表示';

  @override
  String get showTranslations => '注釈として翻訳を表示';

  @override
  String get showTranslationsDesc => '各タグの下に中国語訳を小さく表示します';

  @override
  String get weightHighlight => '重みの強調表示';

  @override
  String get weightHighlightDesc => '強調・弱調されたタグを重みに応じて赤・青で表示します';

  @override
  String get textFontSize => 'テキストの文字サイズ';

  @override
  String get textFontSizeDesc => 'テキストモードでの文字サイズ';

  @override
  String get chipFontSize => 'チップの文字サイズ';

  @override
  String get chipFontSizeDesc => 'チップモードでの文字サイズ';

  @override
  String get settingCompletion => '補完';

  @override
  String get enableCompletion => '補完候補を表示';

  @override
  String get enableCompletionDesc => '入力中に下部にタグの補完候補を表示します';

  @override
  String get entitySuggestions => '固有名詞の候補';

  @override
  String get entitySuggestionsDesc => '補完にアーティスト・キャラクター・OC・作品を含めます';

  @override
  String get autoComma => '候補選択後にコンマを追加';

  @override
  String get autoCommaDesc => '補完候補を選ぶと「, 」を追加し、次のタグを続けて入力できます';

  @override
  String get settingTagBar => 'タグの操作バー';

  @override
  String get enableTagPanel => 'タグパネルを有効にする';

  @override
  String get enableTagPanelDesc => 'タグにカーソルを置くと重みと操作バーを表示します';

  @override
  String get weightStep => '重みの刻み幅';

  @override
  String get weightStepDesc => '＋/− を押したときの変化量';

  @override
  String get kindArtist => 'アーティスト';

  @override
  String get kindWork => '作品';

  @override
  String get kindTag => 'タグ';

  @override
  String get completionResults => '補完候補';

  @override
  String itemsCount(int n) {
    return '$n 件';
  }

  @override
  String get byHeat => '人気順';

  @override
  String get wikiMissing => 'Wiki の概要を取得できませんでした。再試行するか、Danbooru で確認してください。';

  @override
  String get loadingWiki => 'Wiki を読み込み中…';

  @override
  String aliases(String list) {
    return '別名：$list';
  }

  @override
  String wikiLinkCopied(String url) {
    return 'Wiki のリンクをコピーしました：$url';
  }

  @override
  String unfavorited(String tag) {
    return '「$tag」をお気に入りから外しました';
  }

  @override
  String get noFavorites => 'お気に入りはまだありません';

  @override
  String get modeText => 'テキスト';

  @override
  String get modeChips => 'チップ';

  @override
  String get positiveShort => '正';

  @override
  String get negativeShort => '負';

  @override
  String get translateFailed => '翻訳に失敗しました。しばらくしてから再試行してください';

  @override
  String copiedItems(int n) {
    return '$n 件コピーしました';
  }

  @override
  String get cantExtractFold => '選択範囲が折りたたみ部分と重なるため抽出できません';

  @override
  String extractedTo(String name) {
    return '「$name」に抽出しました';
  }

  @override
  String get editorInputHint => 'クリックしてタグを入力。中国語の入力で翻訳と候補を表示します。';

  @override
  String get translating => '翻訳中…';

  @override
  String querying(String q) {
    return '「$q」を検索中…';
  }

  @override
  String noMatchAddTag(String q) {
    return '一致なし・クリックして「$q」を新しいタグとして追加';
  }

  @override
  String get workNote => 'サイコロを押すとランダムにキャラクターを選びます';

  @override
  String get translateToEnglish => '英語に翻訳';

  @override
  String get chipInputHint => 'タグを入力。中国語を入力すると自動翻訳します';

  @override
  String get addMore => '続けて追加…';

  @override
  String get saveAndBack => '保存して戻る';

  @override
  String get localLibrary => 'ローカルライブラリ';

  @override
  String get untitledVibe => '無題の Vibe';

  @override
  String get favorites => 'お気に入り';

  @override
  String get vibeNoEncodingForModel => 'この Vibe には現在のモデル用のエンコードがないため使用できません';

  @override
  String get cantReadVibe => 'Vibe ファイルを読み込めませんでした';

  @override
  String ingestVibes(int n) {
    return 'Vibe $n 件';
  }

  @override
  String ingestImages(int n) {
    return '画像 $n 枚';
  }

  @override
  String ingestFailed(int n) {
    return '失敗 $n 件';
  }

  @override
  String importDone(String details) {
    return 'インポート完了：$details';
  }

  @override
  String get deleteVibe => 'Vibe を削除';

  @override
  String deleteVibesBody(int n) {
    return '選択した Vibe $n 件と、そのファイル・サムネイルを削除します。この操作は元に戻せません。';
  }

  @override
  String deleteVibeBody(String name) {
    return '「$name」と、そのファイル・サムネイルをライブラリから削除します。この操作は元に戻せません。';
  }

  @override
  String vibesExported(int n) {
    return 'Vibe を $n 件書き出しました';
  }

  @override
  String exportedName(String name) {
    return '$name を書き出しました';
  }

  @override
  String exportFailed(String error) {
    return '書き出しに失敗しました：$error';
  }

  @override
  String get batchAddTag => 'タグを一括追加';

  @override
  String get tagNameHint => 'タグ名（例：風景）';

  @override
  String tagAddedToN(int n, String tag) {
    return '$n 件にタグ「$tag」を追加しました';
  }

  @override
  String get addedToGenerate => '生成に追加しました';

  @override
  String get alreadyInGenerate => '生成パネルに追加済み';

  @override
  String get notAvailableYet => '現在は利用できません';

  @override
  String get vibeManager => 'Vibe マネージャー';

  @override
  String get importLabel => 'インポート';

  @override
  String get importVibeFile => 'Vibe ファイルをインポート';

  @override
  String get searchNameOrTag => '名前・タグを検索…';

  @override
  String localCount(int n) {
    return 'ローカル・$n';
  }

  @override
  String get publicLibrary => '公開ライブラリ';

  @override
  String get all => 'すべて';

  @override
  String get manageTags => 'タグを管理';

  @override
  String get noLocalVibes => 'ローカルの Vibe はまだありません';

  @override
  String get noMatchingVibes => '一致する Vibe はありません';

  @override
  String get tapPlusToImport => '右上の＋でインポート';

  @override
  String get publicVibeUnavailable => '公開 Vibe ライブラリはまだ公開されていません';

  @override
  String get bundle => 'まとめて書き出す';

  @override
  String get notEncoded => '未エンコード';

  @override
  String needsModels(String models) {
    return '必要なモデル：$models';
  }

  @override
  String get detailsAndParams => '詳細とパラメーター';

  @override
  String get editTags => 'タグを編集';

  @override
  String get publishToPublic => '公開ライブラリに投稿';

  @override
  String get export => '書き出す';

  @override
  String get noTagsYetBelow => 'タグがありません。下の欄から作成してください。';

  @override
  String get newTagHint => '新しいタグ（例：風景）';

  @override
  String tagExists(String name) {
    return 'タグ「$name」はすでに存在します';
  }

  @override
  String get renameTag => 'タグ名を変更';

  @override
  String get deleteTag => 'タグを削除';

  @override
  String deleteTagBody(String tag) {
    return 'すべての Vibe からタグ「$tag」を外します。Vibe 自体は残ります。';
  }

  @override
  String get newLabel => '新規作成';

  @override
  String get noTagsYetHint => 'タグがありません\n上の入力欄または Vibe の「タグを編集」から作成できます';

  @override
  String get vibeNoImageOrEncoding => 'この Vibe には使用できる画像やエンコードがありません';

  @override
  String get encodingOnlyNoImage => 'エンコードのみ（元画像なし）';

  @override
  String get defaultStrength => '既定の強度（Strength）';

  @override
  String get defaultInfoExtracted => '既定の情報抽出量（Info Extracted）';

  @override
  String get ieFixedNoImage => '情報抽出量はエンコード時に固定されます。元画像がない場合は変更できません。';

  @override
  String get addToGenerate => '生成に追加';

  @override
  String get encodings => 'エンコード';

  @override
  String get checking => '確認中…';

  @override
  String encodedN(int n) {
    return 'エンコード済み $n';
  }

  @override
  String get clearAllCharacters => '全キャラクターをクリア';

  @override
  String get characterLibrary => 'キャラクターライブラリ';

  @override
  String get clearAllCharactersQ => '全キャラクターをクリアしますか？';

  @override
  String get clearAllCharactersBody => 'すべてのキャラクターと設定を取り外します。この操作は元に戻せません。';

  @override
  String replaceCharQ(String name) {
    return '「$name」を置き換えますか？';
  }

  @override
  String replaceCharBody(String name) {
    return '「$name」のプロンプトに置き換えます。';
  }

  @override
  String get replace => '置き換え';

  @override
  String get deleteCharacter => 'キャラクターを削除';

  @override
  String setCharPosition(String pos) {
    return 'キャラクターの位置を設定：$pos';
  }

  @override
  String get tapToEditPrompt => 'クリックしてプロンプトを編集…';

  @override
  String get pickFromCharLibrary => 'ライブラリから選択';

  @override
  String get swapCharacter => 'キャラクターを変更';

  @override
  String get canvasSingular => 'キャンバス';

  @override
  String canvasHistoryTitle(String name) {
    return '$name・履歴';
  }

  @override
  String get noHistoryYet => 'このキャンバスにはまだ生成履歴がありません';

  @override
  String get restoreThisVersion => 'この版を復元';

  @override
  String get duplicateAsNewCanvas => '新しいキャンバスに複製';

  @override
  String get duplicatedAsNewCanvas => '新しいキャンバスに複製しました';

  @override
  String restoredTo(String time) {
    return '$time の版を復元しました';
  }

  @override
  String imagesN(int n) {
    return '画像 $n 枚';
  }

  @override
  String get noPrompt => 'プロンプトなし';

  @override
  String get negChanged => '負のプロンプトを変更';

  @override
  String charsChange(int a, int b) {
    return 'キャラクター $a→$b';
  }

  @override
  String get addedBaseImage => 'ベース画像を追加';

  @override
  String get removedBaseImage => 'ベース画像を削除';

  @override
  String get addedInpaint => '再描画を追加';

  @override
  String get removedInpaint => '再描画を削除';

  @override
  String stepsChange(int a, int b) {
    return '$a→$b ステップ';
  }

  @override
  String get paramsChanged => 'パラメーターを変更';

  @override
  String dateYesterday(String time) {
    return '昨日 $time';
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
  String get tabCreate => '作成';

  @override
  String get gallery => 'ギャラリー';

  @override
  String get tabInspiration => 'ひらめき';

  @override
  String get tabProfile => 'マイページ';

  @override
  String get setTokenFirst => '先にマイページで NovelAI API トークンを設定してください';

  @override
  String get goToSettings => '設定を開く';

  @override
  String savedToAlbum(String name) {
    return '新しい画像を「$name」に保存しました';
  }

  @override
  String get viewAfterEditing => '編集を終了すると新しい画像を確認できます';

  @override
  String get imageDeleted => 'この画像は削除されました';

  @override
  String get keyWiped => '保存済みキーがシステムによって削除されました。再登録後は保持されます。';

  @override
  String get goToAdd => '追加する';

  @override
  String get allImages => 'すべての画像';

  @override
  String get albums => 'アルバム';

  @override
  String get noAlbums => 'アルバムなし';

  @override
  String get selectImage => '画像を選択';

  @override
  String get pickFromFiles => 'ファイルから選択';

  @override
  String get noImages => '画像なし';

  @override
  String okCount(int n) {
    return '決定（$n）';
  }

  @override
  String get limitedPhotoAccess => '一部の画像へのアクセスのみ許可されています';

  @override
  String get adjust => '調整';

  @override
  String get needPhotoPermission => '写真へのアクセス許可が必要です';

  @override
  String get recheck => '再確認';

  @override
  String get enterNumber => '数値を入力してください';

  @override
  String outOfRange(String range) {
    return '範囲 $range を超えています';
  }

  @override
  String rangeHint(String range) {
    return '範囲 $range';
  }

  @override
  String rangeStepHint(String range, String step) {
    return '範囲 $range・刻み $step';
  }

  @override
  String overwriteConflicts(int n) {
    return 'うち $n 件は同じ ID のローカルデータを上書きします';
  }

  @override
  String mergeWithConflicts(int n) {
    return 'ID で統合します。同じ ID の $n 件は上書きし、それ以外を追加します。ローカル固有の項目は保持します。';
  }

  @override
  String get mergeNoLoss => 'ID で統合し、既存のローカル項目を保持します。';

  @override
  String get clearSelection => '選択解除';

  @override
  String get closeMenu => 'メニューを閉じる';

  @override
  String floatCardsColor(String color) {
    return 'フローティングカード・$color';
  }

  @override
  String get colorBlue => '青';

  @override
  String get colorOrange => 'オレンジ';

  @override
  String get colorPink => 'ピンク';

  @override
  String get colorPurple => '紫';

  @override
  String get colorGreen => '緑';

  @override
  String get colorGold => '金';

  @override
  String get colorLightBlue => '水色';

  @override
  String get inspirationCategoryBar => 'インスピレーションのカテゴリーバー';

  @override
  String get inspirationCategoryBarHint =>
      'カテゴリーが収まらないときは、その他メニューか、ホイールと矢印による横スクロールで表示します。';

  @override
  String get categoryMoreMenu => 'その他メニュー';

  @override
  String get categoryHorizontalScroll => '横スクロール';

  @override
  String get categoryScrollBack => '前のカテゴリーへ';

  @override
  String get categoryScrollForward => '次のカテゴリーへ';

  @override
  String get floatingPalette => 'フローティングカードテーマ';

  @override
  String get materialPalette => 'Material シードカラー';

  @override
  String get colorSakura => '淡桜色';

  @override
  String get colorBlush => 'ブラッシュピンク';

  @override
  String get colorPeachApricot => 'ピーチアプリコット';

  @override
  String get colorPeachPink => 'ピーチピンク';

  @override
  String get colorIceCyan => 'アイスシアン';

  @override
  String get colorIceBlue => 'ミストブルー';

  @override
  String get colorCreamGold => 'クリームゴールド';

  @override
  String get colorLilac => '淡いライラック';

  @override
  String get colorMint => 'ミントグリーン';

  @override
  String get colorLatte => 'アプリコットラテ';

  @override
  String get colorSeedRed => '赤';

  @override
  String get colorSeedPlum => 'プラム';

  @override
  String get colorSeedIndigo => '藍色';

  @override
  String get colorSeedBrown => 'ブラウン';

  @override
  String get colorSeedGrey => 'グレー';

  @override
  String get colorTeal => '青緑';

  @override
  String get switchedToFloat => 'フローティングカードに変更しました。「外観と触覚」で元に戻せます';

  @override
  String get switchBack => '元に戻す';

  @override
  String get tryNewTheme => '新しいテーマを試しますか？';

  @override
  String get newThemeBody => 'カードの外観が新しくなりました。お好みのテーマを選んでください。';

  @override
  String get later => 'あとで';

  @override
  String get tryIt => '試す';

  @override
  String get backup => 'バックアップ';

  @override
  String get about => 'このアプリについて';

  @override
  String get accountAccess => 'アカウントと接続';

  @override
  String get extendedAccessTitle => '拡張アクセス';

  @override
  String get extendedAccessEnabled => '拡張アクセスを表示しました。「アカウントと接続」から認証できます。';

  @override
  String get hideExtendedAccess => '拡張アクセスを閉じる';

  @override
  String get hideExtendedAccessBody =>
      '生成には直接接続を使用します。保存済みの認証は再度有効にしたときに利用できます。';

  @override
  String get directAccountSummary => 'NovelAI トークンと補完元';

  @override
  String get chooseFreeOrCustomEndpoint => '利用可能な無料モデルを選ぶか、自分のモデル接続先を追加してください。';

  @override
  String get modelUnavailableOnRoute => '現在の生成方法ではこのモデルを使用できません。';

  @override
  String get noExternalLibrariesToManage => '管理できる外部ライブラリはありません';

  @override
  String get accountAccessSub => 'トークンと Bot 認証';

  @override
  String get stats => '統計';

  @override
  String get statsSub => '使用量・ウォレット・全プラットフォームの統計';

  @override
  String get promptPresetsSub => '正・負のプロンプトテンプレート';

  @override
  String get genSettingsSub => '自動再試行・機能モジュール・既定の保存設定';

  @override
  String get toolbox => 'ツールボックス';

  @override
  String get toolboxSub => '重み変換・画像メタデータ';

  @override
  String get appearanceHaptics => '外観と触覚';

  @override
  String get appearanceSub => 'テーマカラー・振動フィードバック';

  @override
  String get storage => 'ストレージ管理';

  @override
  String get storageSub => '使用容量とクリーンアップ';

  @override
  String get themeMode => 'テーマ';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get themeColor => 'テーマカラー';

  @override
  String get bottomNav => '下部ナビゲーション';

  @override
  String get showAssistant => 'AI アシスタントを表示';

  @override
  String get showAssistantSub => 'オフにすると下部ナビゲーションの AI アシスタントを非表示にします。';

  @override
  String get createPage => '作成画面';

  @override
  String get compactCharCards => 'コンパクトなキャラクターカード';

  @override
  String get haptics => '触覚';

  @override
  String get hapticFeedback => '触覚フィードバック';

  @override
  String get galleryPicker => 'ギャラリー選択方式';

  @override
  String get inApp => 'アプリ内';

  @override
  String get system => 'システム';

  @override
  String get beta => 'ベータ';

  @override
  String get version => 'バージョン';

  @override
  String get dataResources => 'データとリソース';

  @override
  String get codexSource => '法典図鑑';

  @override
  String get offlineDict => 'オフライン補完辞書';

  @override
  String get zhSearch => '中国語検索・翻訳名';

  @override
  String get imageGen => '画像生成';

  @override
  String get censorModel => '自動マスクモデル';

  @override
  String get community => 'コミュニティ';

  @override
  String get qqGroup => 'QQ グループ';

  @override
  String get guide => 'ガイド';

  @override
  String get userManual => 'ユーザーマニュアル';

  @override
  String get reviewGuide => 'ガイドをもう一度見る';

  @override
  String get legal => '法的情報';

  @override
  String get sourceCode => 'ソースコード';

  @override
  String get license => 'オープンソースライセンス';

  @override
  String get thirdPartyLicenses => 'サードパーティーのライセンス';

  @override
  String disclaimer(String app) {
    return '$app は非公式クライアントで、NovelAI 公式とは関係ありません。画像は NovelAI が生成します。アカウントの利用と生成物に関する責任は利用者にあります。';
  }

  @override
  String qqCopied(String id) {
    return 'グループ番号 $id をコピーしました';
  }

  @override
  String get cantOpenBrowserShort => 'ブラウザーを開けませんでした';

  @override
  String get appTagline => 'NovelAI モバイル制作クライアント';

  @override
  String get desktopAppTagline => 'NovelAI デスクトップ制作クライアント';

  @override
  String get quickPickerHint => 'クリックまたはドラッグで選んだ順に追加します。右クリックでプロンプトを確認できます。';

  @override
  String get quickPickerWheelHint => 'Shift＋ホイールで選択した項目を横にスクロール';

  @override
  String get quickPickerCodexHint => 'お気に入りの法典の項目から選択';

  @override
  String legaleseBody(String app) {
    return 'このプログラムは GNU GPL バージョン3以降に基づく自由ソフトウェアです。有用であることを願って配布しますが、一切の保証はありません。\n\n$app は非公式クライアントで、NovelAI 公式とは関係ありません。';
  }

  @override
  String get noUpdateInfo => '更新情報はありません';

  @override
  String get onLatestVersion => '最新版です';

  @override
  String get checkFailed => '更新の確認に失敗しました';

  @override
  String newVersion(String v) {
    return '新しいバージョン $v';
  }

  @override
  String get upToDate => '最新です';

  @override
  String get checkUpdates => '更新を確認';

  @override
  String currentVersion(String v) {
    return '現在 $v';
  }

  @override
  String get downloadOnGithub => 'GitHub でダウンロード';

  @override
  String get ghRateLimited => 'GitHub のアクセス上限に達しました。しばらくしてから再試行してください';

  @override
  String updateHttpFailed(int code) {
    return '更新の確認に失敗しました（HTTP $code）';
  }

  @override
  String get updateBadFormat => '更新情報の形式が正しくありません';

  @override
  String get updateTimeout => '更新の確認がタイムアウトしました。接続を確認して再試行してください';

  @override
  String get cantReachGithub => 'GitHub に接続できません。接続を確認して再試行してください';

  @override
  String get updateFailed => '更新の確認に失敗しました。しばらくしてから再試行してください';

  @override
  String get weightConverter => '重み変換';

  @override
  String get imageMetadata => '画像メタデータ';

  @override
  String get enterOverwritePrompt => '先に書き込むプロンプトを入力してください';

  @override
  String get noPhotoPermission => '写真へのアクセスが許可されていません';

  @override
  String savedToPhotos(int n) {
    return 'アルバムに $n 枚保存しました';
  }

  @override
  String savedToPhotosFailed(int saved, int failed) {
    return '$saved 枚保存・$failed 枚失敗';
  }

  @override
  String get selectAll => 'すべて選択';

  @override
  String get deselectAll => 'すべての選択を解除';

  @override
  String get addImages => '画像を追加';

  @override
  String get metadataToolIntro => '生成設定を確認し、メタデータを一括削除または上書き';

  @override
  String get overwritePromptHint => '画像に書き込むプロンプト…';

  @override
  String get clearMeta => '削除';

  @override
  String get overwrite => '上書き';

  @override
  String saveToPhotosN(int n) {
    return 'アルバムに保存（$n）';
  }

  @override
  String get imageInfo => '画像情報';

  @override
  String noMetadataFor(String name) {
    return '$name・メタデータを認識できませんでした';
  }

  @override
  String get promptImported => 'プロンプトをインポートしました';

  @override
  String get stripLora => 'LoRA を除去';

  @override
  String get convert => '変換';

  @override
  String get importPrompt => 'プロンプトをインポート';

  @override
  String get copyResult => '結果をコピー';

  @override
  String get genNotify => '生成通知';

  @override
  String get streamingGen => 'ストリーミング生成';

  @override
  String get straightAlpha => '透明画像にストレートアルファを使用';

  @override
  String get keepImageFormat => '画像形式を維持';

  @override
  String get autoRetry => 'レート制限後に自動で再試行';

  @override
  String get retryDelay => '再試行間隔';

  @override
  String secondsN(int n) {
    return '$n 秒';
  }

  @override
  String get immediately => '即時';

  @override
  String get unitSeconds => '秒';

  @override
  String get retryCount => '再試行回数';

  @override
  String timesN(int n) {
    return '$n 回';
  }

  @override
  String get unitTimes => '回';

  @override
  String get galleryDefaultSave => 'ギャラリーの既定保存設定';

  @override
  String get createPageModules => '作成画面のモジュール';

  @override
  String modulesOn(int on, int total) {
    return '有効 $on/$total';
  }

  @override
  String get pngLossless => 'PNG（可逆）';

  @override
  String get jpgLossy => 'JPG（非可逆）';

  @override
  String get rawMetadata => '元のメタデータ';

  @override
  String get compressQuality => '圧縮品質';

  @override
  String get compressQualityDialog => '圧縮品質（10～100）';

  @override
  String get customPrompt => 'カスタムプロンプト';

  @override
  String get customMetadata => 'カスタムメタデータ';

  @override
  String get toolboxMetadataSource =>
      '「ツールボックス → 画像メタデータ → 書き出しテンプレート」で選択したテンプレートを使用';

  @override
  String get customPromptHint => '画像に書き込むプロンプト（その他の設定は削除）…';

  @override
  String get notSet => '未設定';

  @override
  String get catCache => 'キャッシュファイル';

  @override
  String get catVibeEnc => 'Vibe エンコードキャッシュ';

  @override
  String get catModels => '旧超解像モデル';

  @override
  String get catTagPrev => 'ひらめきのプレビュー画像';

  @override
  String get catGallery => 'ギャラリー作品';

  @override
  String get catCharLib => '精密参照ライブラリ';

  @override
  String get actClean => 'クリーンアップ';

  @override
  String freedSize(String size) {
    return '$size 解放しました';
  }

  @override
  String get nothingToClean => 'クリーンアップ対象はありません';

  @override
  String cleanFailed(String error) {
    return 'クリーンアップに失敗しました：$error';
  }

  @override
  String get clearTagPreviews => 'ひらめきのプレビュー画像をすべて削除';

  @override
  String get clearTagPreviewsBody =>
      'この端末で生成したプレビュー画像を削除し、項目から参照を外します。項目とプロンプトは保持します。プレビューは再生成が必要です。';

  @override
  String clearTagPreviewsBodyN(int n) {
    return 'この端末で生成したプレビュー画像 $n 枚を削除し、項目から参照を外します。項目とプロンプトは保持します。プレビューは再生成が必要です。';
  }

  @override
  String get clearAllAlbums => 'すべてのアルバムデータを削除';

  @override
  String get clearAllAlbumsBody =>
      'すべての作品、設定スナップショット、自作アルバムとカバーを削除します。復元できません。システムのアルバムに保存済みの画像は保持されます。';

  @override
  String clearAllAlbumsBodyN(int n) {
    return '作品 $n 枚、設定スナップショット、自作アルバムとカバーをすべて削除します。復元できません。システムのアルバムに保存済みの画像は保持されます。';
  }

  @override
  String get clearEncodingCache => 'エンコードキャッシュをクリア';

  @override
  String get clearEncodingCacheBody =>
      '次にこれらの画像を使用するときに再エンコードします。直接接続では1枚あたり約 2 Anlas が必要です。Vibe ライブラリのファイルは保持されます。';

  @override
  String get clearVibeLib => 'Vibe ライブラリを空にする';

  @override
  String get clearVibeLibBody => 'ライブラリ内のすべての元画像・サムネイル・エンコードを削除します。復元できません。';

  @override
  String clearVibeLibBodyN(int n) {
    return 'ライブラリ内の $n 件の元画像・サムネイル・エンコードを削除します。復元できません。';
  }

  @override
  String get clearCharRefLib => '精密参照ライブラリを空にする';

  @override
  String get clearCharRefLibBody =>
      'ライブラリ内の全ファイルを削除します。復元できません。作品の設定スナップショットは保持されます。';

  @override
  String clearCharRefLibBodyN(int n) {
    return 'ライブラリ内の $n 個のファイルを削除します。復元できません。作品の設定スナップショットは保持されます。';
  }

  @override
  String get deleteUpscaleModels => '超解像モデルを削除';

  @override
  String deleteUpscaleModelsBody(String size) {
    return 'ローカル超解像機能は廃止されました。不要になったモデルファイル（$size）を削除しても機能に影響はありません。';
  }

  @override
  String get rescan => '再スキャン';

  @override
  String get autoCleanLimits => '自動クリーンアップの上限';

  @override
  String get cleanable => '解放可能';

  @override
  String get totalUsage => '合計使用量';

  @override
  String otherSize(String size) {
    return 'その他 $size';
  }

  @override
  String get unitImages => '枚';

  @override
  String get unitItems => '件';

  @override
  String capOf(String label) {
    return '$labelの上限';
  }

  @override
  String get noLimit => '上限なし';

  @override
  String accountsCount(int n) {
    return '$n アカウント';
  }

  @override
  String get tokenNeededHint =>
      '直接接続にはご自身の NovelAI トークンが必要です。トークンはこの端末に暗号化して保存されます。';

  @override
  String tokensNoneJoined(int n) {
    return 'トークンを $n 個保存していますが、生成に使うトークンが有効になっていません';
  }

  @override
  String get manageTokens => 'トークンを管理';

  @override
  String get naiProxy => 'NovelAI にプロキシ経由で接続';

  @override
  String get naiProxyHint => 'Cloudflare 経由で接続します。公式サイトに接続できない場合に有効にしてください';

  @override
  String get queryingAccount => 'アカウントを確認中';

  @override
  String quotaPct(int pct) {
    return '残り $pct%';
  }

  @override
  String get statusSaved => '保存済み';

  @override
  String get genMethod => '生成方法';

  @override
  String get directToken => 'API Token';

  @override
  String get useBotAccount => 'Bot アカウントを使用';

  @override
  String get tokenMissing => '生成するにはトークンを保存してください。';

  @override
  String get useOwnAccount => 'ご自身の NovelAI アカウントで画像を生成します。';

  @override
  String get notSubscribed => '未契約';

  @override
  String get tokenCopied => 'トークンをコピーしました';

  @override
  String get deleteToken => 'トークンを削除';

  @override
  String deleteTokenBody(String name) {
    return '「$name」をこの端末から削除します。直接接続で同時に生成できる数が1件減ります。';
  }

  @override
  String get tokenManage => 'トークン管理';

  @override
  String maxTokens(int n) {
    return '最大 $n 個';
  }

  @override
  String get addToken => 'トークンを追加';

  @override
  String get noTokensYet => 'トークンはまだありません';

  @override
  String get multiTokenHint =>
      '複数のトークンを登録すると並列生成できます。NAI の制限により、1アカウントで同時に生成できるのは1件です';

  @override
  String get primaryAccount => 'メインアカウント';

  @override
  String get copyToken => 'トークンをコピー';

  @override
  String get primaryAlwaysOn => '生成とポイント決済で使用するため無効にできません';

  @override
  String get joinFree => '無料生成に使用';

  @override
  String get joinPaid => 'ポイントを使う生成に使用';

  @override
  String get thirdPartyNoStatus => 'サードパーティー API はアカウント状態を返していません';

  @override
  String get tokenExpired => 'トークンの有効期限が切れました';

  @override
  String get statusQueryFailedRetry => '状態を取得できませんでした。タップして再試行';

  @override
  String maxTokensSaved(int n) {
    return '保存できるトークンは最大 $n 個です';
  }

  @override
  String loginFailed(String error) {
    return 'ログインに失敗しました：$error';
  }

  @override
  String get urlNeedsHttp => 'http:// または https:// で始まる接続先を入力してください';

  @override
  String get pasteToken => 'トークンを貼り付け';

  @override
  String get emailLogin => 'メールでログイン';

  @override
  String get thirdParty => 'サードパーティー';

  @override
  String get thirdPartyApi => 'サードパーティー API';

  @override
  String get loginAndAdd => 'ログインして追加';

  @override
  String get tokenWhere =>
      'NovelAI のウェブサイトで User Settings → Account → Get Persistent API Token を開きます。';

  @override
  String get needNaiAccess => '直接接続で生成するには NovelAI 公式サイトへの接続が必要です。';

  @override
  String get sentenceJoin => '';

  @override
  String get pasteTokenHint => 'pst-… トークンまたはウェブ版の eyJ… JWT を貼り付け';

  @override
  String get paste => '貼り付け';

  @override
  String get show => '表示';

  @override
  String get hide => '非表示';

  @override
  String get storedEncryptedLocal => '暗号化してこの端末にのみ保存';

  @override
  String get apiKey => 'API キー';

  @override
  String get passwordLocalHint =>
      'パスワードは端末上の鍵の計算にのみ使用し、送信・保存しません。ログイン後のトークンは30日間有効で、アプリが期限前に自動更新します。';

  @override
  String get email => 'メールアドレス';

  @override
  String get password => 'パスワード';

  @override
  String get formatNai => 'NovelAI 形式';

  @override
  String get formatNaiHint => 'NovelAI API 形式：/ai/generate-image';

  @override
  String get formatOpenai => 'OpenAI 形式';

  @override
  String get formatOpenaiHint => 'OpenAI API 形式：/v1/chat/completions';

  @override
  String get naiAccountLogin => 'NovelAI アカウントでログイン';

  @override
  String get login => 'ログイン';

  @override
  String get tokenInvalid => '無効なトークン';

  @override
  String get accountQueryFailedRetry => 'アカウント状態を取得できませんでした。タップして再試行';

  @override
  String networkError(String error) {
    return 'ネットワークエラー：$error';
  }

  @override
  String get wrongCredentials => 'メールアドレスまたはパスワードが違います';

  @override
  String loginHttpFailed(int code) {
    return 'ログインに失敗しました（HTTP $code）';
  }

  @override
  String get loginNoToken => 'ログイン応答に accessToken がありません';

  @override
  String get getStarted => '利用を開始';

  @override
  String get enableNotifications => '通知を有効にする';

  @override
  String get next => '次へ';

  @override
  String get notNow => '今は有効にしない';

  @override
  String get skipForNow => '今はスキップ';

  @override
  String get welcomeTitle => 'Plana へようこそ';

  @override
  String get featEditor => '全画面プロンプトエディター';

  @override
  String get featGallery => '設定をギャラリーに保存していつでも再現';

  @override
  String get featTools => 'Vibe・参照・再描画・超解像';

  @override
  String get appearanceColors => 'テーマと配色';

  @override
  String get accessMethod => '画像生成の接続方法';

  @override
  String get subscriptionRequired => '生成には公式または中継サービスのサブスクリプションが必要です';

  @override
  String get directNaiToken => '公式サブスクリプション';

  @override
  String get official => '公式';

  @override
  String get noTokenUseLogin => 'トークンがない場合はメールとパスワードでログイン';

  @override
  String get notifyTitle => '生成の進行状況を通知';

  @override
  String get notifyDesc => '生成の進行状況と完了を通知します。Android 16 以降ではライブ通知に対応します';

  @override
  String get allDone => '設定完了';

  @override
  String get channelProgress => '生成の進行状況';

  @override
  String get channelProgressDesc => '生成中に進行状況を常時表示します（音なし）';

  @override
  String get channelDone => '生成完了';

  @override
  String get channelDoneDesc => '画像・キュー・ループの完了時に1回通知します';

  @override
  String get cloudBackup => 'Plana クラウド';

  @override
  String get backupToCloud => 'Plana クラウドにバックアップ';

  @override
  String get restoreFromCloud => 'Plana クラウドから復元';

  @override
  String get selectBackupFile => 'バックアップファイルを選択';

  @override
  String get notBackupFile => '認識できるバックアップファイルではありません';

  @override
  String get importComplete => 'インポート完了';

  @override
  String importCompleteFailed(int n) {
    return 'インポート完了、$n 件失敗';
  }

  @override
  String get notValidJson => '有効な JSON ファイルではありません';

  @override
  String importFailed(String error) {
    return 'インポートに失敗しました：$error';
  }

  @override
  String get webBackupEmpty => 'このウェブ版バックアップにはインポート可能な内容がありません';

  @override
  String get customCatMissing => 'ファイル内のカスタム分類はこの端末に存在しません';

  @override
  String get fileNoEntries => 'ファイルに項目がありません';

  @override
  String inspirationOf(String cat) {
    return 'ひらめきライブラリ・$cat';
  }

  @override
  String get chooseImportContent => 'インポートする内容を選択';

  @override
  String itemsN(int n) {
    return '$n 件';
  }

  @override
  String addedUpdated(int a, int u) {
    return '追加 $a・上書き $u';
  }

  @override
  String exportedNOf(int n, String cat) {
    return '$cat を $n 件書き出しました';
  }

  @override
  String get processing => '処理中…';

  @override
  String get importResult => 'インポート結果';

  @override
  String get dupImagesSkipped => '重複画像を自動でスキップ';

  @override
  String get embeddedPreviewsSkipped => '埋め込みプレビューはインポートしません';

  @override
  String vibeImportFailed(String error) {
    return 'Vibe のインポートに失敗しました：$error';
  }

  @override
  String charRefImportFailed(String name, String error) {
    return '精密参照「$name」に失敗しました：$error';
  }

  @override
  String inspirationImportFailed(String error) {
    return 'ひらめきライブラリのインポートに失敗しました：$error';
  }

  @override
  String presetImportFailed(String error) {
    return 'プリセットのインポートに失敗しました：$error';
  }

  @override
  String get notValidBackup => '有効なバックアップファイルではありません';

  @override
  String get backupIdMismatch => 'ファイル識別子が一致しないため、バックアップファイルが無効です';

  @override
  String backupVersionUnsupported(String ver, String supported) {
    return '未対応のバックアップバージョンです：$ver（対応：v$supported）';
  }

  @override
  String get backupIncomplete => 'データ構造が不完全なため、バックアップファイルが無効です';

  @override
  String get fileReadFailed => 'ファイルの読み込みに失敗しました';

  @override
  String get fileEmpty => 'ファイルが空です';

  @override
  String get genCancelled => '生成をキャンセルしました';

  @override
  String streamBadFrame(String len) {
    return 'ストリームのデータ形式が正しくありません（フレーム長 $len）';
  }

  @override
  String genFailedCode(String code) {
    return '生成に失敗しました（コード $code）';
  }

  @override
  String noImageFrame(int bytes) {
    return '画像フレームを受信できませんでした（受信 $bytes バイト）';
  }

  @override
  String noImageFrameParse(int bytes, int fails, String err) {
    return '画像フレームを受信できませんでした（受信 $bytes バイト、$fails フレームの解析に失敗：$err）';
  }

  @override
  String get genTimeout => '生成がタイムアウトしました。再試行してください';

  @override
  String cantConnect(String host, String msg) {
    return '$host に接続できません：$msg';
  }

  @override
  String tlsFailed(String host) {
    return 'TLS ハンドシェイクに失敗しました。ネットワークが $host への通信を遮断している可能性があります';
  }

  @override
  String streamGenFailed(String error) {
    return 'ストリーミング生成に失敗しました：$error';
  }

  @override
  String unzipFailed(String error) {
    return '結果の展開に失敗しました：$error';
  }

  @override
  String get noImageInResult => '結果に画像がありません';

  @override
  String get apiNoUpscale => 'この API は超解像に対応していません';

  @override
  String get apiNoAccountStatus => 'この API はアカウント状態を提供しません';

  @override
  String get apiNoVibe => 'この API は Vibe のエンコードに対応していません';

  @override
  String vibeEncodeFailed(String error) {
    return '参照画像のエンコードに失敗しました：$error';
  }

  @override
  String get http401 => 'トークンが無効か期限切れです';

  @override
  String get http402 => 'サブスクリプションまたはポイントが不足しています';

  @override
  String get http429 => '同時実行数またはレート制限に達しました。しばらくしてから再試行してください';

  @override
  String httpFailed(int code) {
    return 'リクエストに失敗しました（HTTP $code）';
  }

  @override
  String get notJsonResponse => 'API の応答が JSON ではありません';

  @override
  String get noImageData => '画像データを受信できませんでした';

  @override
  String get helpCanvasTitle => 'キャンバス';

  @override
  String get helpCanvasBody =>
      'キャンバスごとにプロンプトと生成設定を保存し、いつでも切り替えられます。\n枚数とループ設定は全キャンバスで共通です。\n切り替えても進行中の生成は続きます。「履歴」から直近50回の生成設定を復元できます。';

  @override
  String get helpResolutionTitle => '画像サイズ';

  @override
  String get helpResolutionBody =>
      '合計画素数（幅×高さ）によって区分します。\n無料：緑線までの 1024×1024 以下。Opus 契約、28 ステップ以下が条件です。\nポイント消費：緑線を超えるサイズ。大きいほど料金が増えます。\n上限超過：赤線の 1024×3072 を超える画像は生成できません。';

  @override
  String get helpImg2imgStrengthTitle => 'img2img の強度（Strength）';

  @override
  String get helpImg2imgStrengthBody =>
      '元画像をどの程度描き直すかを調整します。低いほど元の絵を維持し、高いほど大きく変化します。\n0.01 ではほとんど変化しません。Noise も最小にすると元画像をほぼ再現します。プロンプトが反映されにくいときは Prompt Guidance を上げてみてください。';

  @override
  String get helpImg2imgNoiseTitle => 'ノイズ（Noise）';

  @override
  String get helpImg2imgNoiseBody =>
      '元画像にランダムな変化を加えます。0 は元画像に忠実で、高いほど新しい要素が加わります。\n広い空白に詳細を描き加えたいときに上げてみてください。高い値で繰り返し生成すると乱れが出ることがあります。';

  @override
  String get helpVibeStrengthTitle => 'スタイル強度（Reference Strength）';

  @override
  String get helpVibeStrengthBody =>
      'Vibe の画風や配色が絵に与える影響を調整します。高いほど参照に近づき、低いほど軽い手がかりとして使います。\n複数の Vibe を使う場合は合計 1 以下が目安です。強すぎるとテキストプロンプトが反映されにくくなります。';

  @override
  String get helpNormalizeVibeTitle => '強度を正規化（Normalize）';

  @override
  String get helpNormalizeVibeBody =>
      'オンにすると各 Vibe の強度を比率に応じて縮小し、合計を 1 以下にします。オフでは各強度をそのまま加算します。';

  @override
  String get helpInfoExtractedTitle => '情報抽出量（Information Extracted）';

  @override
  String get helpInfoExtractedBody =>
      '元画像から取り出す情報の量です。低いと質感や画風の細部が先に失われ、構図が残ります。高いと構図と細部の両方を保持します。\n新しい値でエンコードすると 2 ポイントを消費します。以前の値の再利用は無料です。元画像がない場合は変更できません。';

  @override
  String get helpCharRefStrengthTitle => '参照強度（Strength）';

  @override
  String get helpCharRefStrengthBody =>
      'キャラクター・画風の参照が画像に与える影響を調整します。高いほど参照に忠実で、低いほど緩やかに反映されます。\n参照画像1枚につき 5 Anlas を追加で消費します。強すぎると表情や角度、姿勢まで参照に似る場合があります。';

  @override
  String get helpFidelityTitle => '再現度（Fidelity）';

  @override
  String get helpFidelityBody =>
      'プロンプトと参照画像のどちらを優先するかを調整します。高いほど参照画像が優先され、低いほどプロンプトによる変更がしやすくなります。効果は画像ごとに異なります。';

  @override
  String get helpStepsTitle => 'サンプリングステップ数（Steps）';

  @override
  String get helpStepsBody =>
      'ノイズ除去の反復回数です。増やすと細部を描き込みますが、生成に時間がかかります。増やしすぎると効果が薄れたり、結果が悪化する場合もあります。\n28 ステップ以下ではステップ数による追加の Anlas はかかりません。';

  @override
  String get helpCfgTitle => 'プロンプトガイダンス（CFG Scale）';

  @override
  String get helpCfgBody =>
      'プロンプトに従う強さです。低いほど柔らかく自由な絵になり、高いほど記述に忠実で輪郭が鮮明になります。\nV3 以降の推奨値は 5～6 です。高すぎると彩度が上がりすぎたり、絵が崩れる場合があります。';

  @override
  String get helpVarietyPlusTitle => '多様性を高める（Variety+）';

  @override
  String get helpVarietyPlusBody =>
      'サンプリングを少し変え、構図やポーズに変化を付けます。オフでは絵が安定しやすくなります。Prompt Guidance が低いときに効果が分かりやすくなります。';

  @override
  String get helpSamplerTitle => 'サンプラー（Sampler）';

  @override
  String get helpSamplerBody =>
      'ノイズ除去の手順を選びます。\nEuler Ancestral は汎用的で変化が大きく、Euler は決定的で構図が安定します。DPM++ 2S Ancestral は精細、2M SDE は高品質でランダム性があり、2M は高品質な決定的サンプリング、SDE は細部と多様性を両立します。\n既定値、DPM++ 2M、Euler Ancestral が目安です。少ないステップ数では方式の差が出やすくなります。';

  @override
  String get helpNoiseScheduleTitle => 'ノイズスケジュール（Noise Schedule）';

  @override
  String get helpNoiseScheduleBody =>
      '各ステップでのノイズの減らし方を決めます。karras は安定して細部が出やすく、exponential は指数的に減衰してコントラストが強くなります。polyexponential は滑らかに変化します。通常は既定の karras を使用します。';

  @override
  String get helpSeedTitle => 'ランダムシード（Seed）';

  @override
  String get helpSeedBody =>
      '初期ノイズを決めます。同じ設定とシードでほぼ同じ構図を再現でき、空欄なら毎回ランダムです。\nサンプラーによっては微差が出ます。NAI、Anima、Krea および外部の Stable Diffusion のシードは相互に再現できません。';

  @override
  String get helpCfgRescaleTitle => 'CFG 補正（Rescale）';

  @override
  String get helpCfgRescaleBody =>
      '強いガイダンスによる彩度の上がりすぎや色のにじみを抑えます。0 は補正なしで、大きいほど強く補正します。\n通常は 0、Guidance が 7 を超える場合は 0.1～0.3 が目安です。輪郭の色が強すぎる場合などに調整してください。';

  @override
  String get allAlbumsName => 'すべてのアルバム';

  @override
  String get trashName => 'ごみ箱';

  @override
  String get albumNameInvalid => 'アルバム名は 1～40 文字で入力してください';

  @override
  String get albumNameExists => '同じ名前のアルバムがあります';

  @override
  String cantRenameFav(String name) {
    return '「$name」の名前は変更できません';
  }

  @override
  String cantDeleteFav(String name) {
    return '「$name」は削除できません';
  }

  @override
  String cantBrowseFav(String name) {
    return '「$name」を閲覧先アルバムに設定できません';
  }

  @override
  String cantSaveFav(String name) {
    return '「$name」を保存先アルバムに設定できません';
  }

  @override
  String get albumDeleted => 'アルバムは削除されました';

  @override
  String get imageWasDeleted => '画像は削除されました';

  @override
  String get galleryGone => 'ギャラリーが存在しません。もう一度選択してください';

  @override
  String get chooseDifferentAlbums => '移動元と移動先に異なるギャラリーを選択してください';

  @override
  String get albumsRestored => '最新のバックアップからアルバムデータを復元しました';

  @override
  String get albumsUnreadable =>
      'アルバムへの所属情報を読み込めません。元ファイルは保持しています。「すべてのアルバム」で閲覧できます';

  @override
  String get albumsReadOnly => 'アルバムデータの復元が必要なため、現在は変更できません';

  @override
  String get favorited => 'お気に入りに追加しました';

  @override
  String get unfavoritedSnack => 'お気に入りから外しました';

  @override
  String get saveTo => '保存先';

  @override
  String get chooseAlbum => 'アルバムを選択';

  @override
  String get moveTo => '移動先';

  @override
  String get newAlbum => '新しいアルバム';

  @override
  String get renameAlbum => 'アルバム名を変更';

  @override
  String get albumName => 'アルバム名';

  @override
  String get setAsSaveAlbum => '保存先アルバムに設定';

  @override
  String get dateLabel => '日付';

  @override
  String get today => '今日';

  @override
  String get yesterday => '昨日';

  @override
  String get earlier => 'それ以前';

  @override
  String get last7Days => '過去7日間';

  @override
  String get last30Days => '過去30日間';

  @override
  String dayMonthDay(String month, int day) {
    return '$month月$day日';
  }

  @override
  String dayYearMonthDay(int year, String month, int day) {
    return '$year年$month月$day日';
  }

  @override
  String get groupByTime => '時刻順';

  @override
  String get groupByCharacter => 'キャラクター別';

  @override
  String get groupByStyle => '画風別';

  @override
  String get ungrouped => '未分類';

  @override
  String get hintSaveLongPress => '「保存」を長押しするとダウンロード設定を開けます';

  @override
  String get hintStripSwipe => '下部のフィルムストリップで画像を上にスワイプすると、共有・お気に入り登録・削除ができます';

  @override
  String get nothingToShare => '共有できる画像がありません';

  @override
  String get backToHistory => '履歴に戻る';

  @override
  String savedToNamed(String name) {
    return '$name に保存しました';
  }

  @override
  String get browseAlbums => 'アルバムを閲覧';

  @override
  String get movedToTrash => 'ごみ箱に移動しました';

  @override
  String get albumEmpty => 'このアルバムにはまだ写真がありません';

  @override
  String get noWorksYet => '作品はまだありません';

  @override
  String get viewTrash => 'ごみ箱を表示';

  @override
  String get goCreateFirst => '「作成」で最初の画像を生成';

  @override
  String get savedAllAlbumFailed =>
      '画像はすべての作品に保存しました。保存先のギャラリーが利用できないか、分類に失敗しました';

  @override
  String get deletedAlbumCleanupFailed => '画像は削除しましたが、ギャラリーの所属情報を整理できませんでした';

  @override
  String get upscaleV5 => 'V5 超解像';

  @override
  String get redrawUpscale => '再描画で拡大';

  @override
  String get encodingImage => '画像をエンコード中…';

  @override
  String get uploadingNai => 'NAI にアップロード中…';

  @override
  String get noPaidToken => '有料処理に使用できる NAI トークンがありません';

  @override
  String get receivingResult => '結果を受信中…';

  @override
  String get saveToPhoneAlbum => '端末のアルバムに保存';

  @override
  String saveToPhoneAlbumBody(int n, String album) {
    return 'システムのアルバム「$album」に $n 枚保存します。アルバムがなければ作成します。';
  }

  @override
  String get albumNameExample => '例：Plana お気に入り';

  @override
  String get dropToDelete => 'ここにドラッグして削除';

  @override
  String get releaseToDelete => '離すと削除';

  @override
  String get dropToUnfav => 'ここにドラッグしてお気に入りを解除';

  @override
  String get dropToFav => 'ここにドラッグしてお気に入りに追加';

  @override
  String get releaseToUnfav => '離すとお気に入りを解除';

  @override
  String get releaseToFav => '離すとお気に入りに追加';

  @override
  String get dropToShare => 'ここにドラッグして共有';

  @override
  String get releaseToShare => '離すと共有';

  @override
  String get selectDate => '日付を選択';

  @override
  String get applyLabel => '適用';

  @override
  String get dateFieldHint => '年/月/日';

  @override
  String get filterByDate => '日付で絞り込み';

  @override
  String get reset => 'リセット';

  @override
  String get specificDate => '日付を指定';

  @override
  String get pickADay => '日を選択';

  @override
  String get dateRange => '期間';

  @override
  String dateRangeValue(String start, String end) {
    return '$start～$end';
  }

  @override
  String get pickStartEnd => '開始日と終了日を選択';

  @override
  String get hintLongPressPreview =>
      '「すべてのアルバム」を開き、画像を長押しするとプレビュー、インポート、保存、削除ができます';

  @override
  String get restoreAll => 'すべて復元';

  @override
  String get emptyTrash => 'ごみ箱を空にする';

  @override
  String get deleteAlbum => 'アルバムを削除';

  @override
  String get reorderAlbums => '並べ替え';

  @override
  String restoredN(int n) {
    return '$n 枚復元しました';
  }

  @override
  String get emptyTrashQ => 'ごみ箱を空にしますか？';

  @override
  String deletedForeverN(int n) {
    return '$n 枚を完全に削除しました';
  }

  @override
  String deleteAlbumQ(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get deleteAlbumBody => 'アルバムのみ削除します。画像は「すべてのアルバム」に残ります。';

  @override
  String newImagesSaveTo(String name) {
    return '新しい画像の保存先を「$name」に設定します';
  }

  @override
  String get backToTop => '先頭に戻る';

  @override
  String get filterByModel => 'モデルで絞り込み';

  @override
  String get unknown => '不明';

  @override
  String get groupMode => 'グループ化';

  @override
  String savingProgress(int done, int total) {
    return '保存中 $done/$total';
  }

  @override
  String get zipping => 'ZIP 作成中';

  @override
  String get packZip => 'ZIP にまとめる';

  @override
  String restoreN(int n) {
    return '復元（$n）';
  }

  @override
  String deleteForeverN(int n) {
    return '完全に削除（$n）';
  }

  @override
  String get photosAlbum => 'アルバム';

  @override
  String quotedName(String name) {
    return '「$name」';
  }

  @override
  String savedNTo(int n, String where) {
    return '$where に $n 枚保存しました';
  }

  @override
  String savedNToFailed(int n, String where, int failed) {
    return '$where に $n 枚保存、$failed 枚失敗';
  }

  @override
  String get albumsNoImages => '選択したアルバムにはまだ画像がありません';

  @override
  String savedAlbumsN(int albums, int n) {
    return '$albums 個のアルバムから計 $n 枚保存しました';
  }

  @override
  String savedNFailed(int n, int failed) {
    return '$n 枚保存、$failed 枚失敗';
  }

  @override
  String deleteNAlbumsQ(int n) {
    return '$n 個のアルバムを削除しますか？';
  }

  @override
  String deletedNAlbums(int n) {
    return '$n 個のアルバムを削除しました';
  }

  @override
  String get packFailed => 'ZIP の作成に失敗しました';

  @override
  String packedN(int n) {
    return '$n 枚を ZIP にまとめました';
  }

  @override
  String packedNFailed(int n, int failed) {
    return '$n 枚を ZIP にまとめ、$failed 枚は失敗しました';
  }

  @override
  String saveFailedWith(String error) {
    return '保存に失敗しました：$error';
  }

  @override
  String get restore => '復元';

  @override
  String get deleteForever => '完全に削除';

  @override
  String get unfavorite => 'お気に入りから外す';

  @override
  String get favoriteAction => 'お気に入り';

  @override
  String get removeCover => 'カバーを解除';

  @override
  String get setAsCover => 'カバーに設定';

  @override
  String get restored => '復元しました';

  @override
  String get deleteForeverQ => 'この作品を完全に削除しますか？';

  @override
  String get deletedForever => '完全に削除しました';

  @override
  String coverRemoved(String name) {
    return '「$name」のカバーを解除しました';
  }

  @override
  String coverSet(String name) {
    return '「$name」のカバーに設定しました';
  }

  @override
  String get imageNotReady => '画像の準備ができていません';

  @override
  String unreadableSkipped(int n) {
    return '読み込めない $n 枚をスキップしました';
  }

  @override
  String movedNToTrash(int n) {
    return '$n 枚をごみ箱に移動しました';
  }

  @override
  String deleteNForeverQ(int n) {
    return '作品 $n 枚を完全に削除しますか？';
  }

  @override
  String get cantUndo => '削除後は復元できません。';

  @override
  String deleteNImagesQ(int n) {
    return '作品 $n 枚を削除しますか？';
  }

  @override
  String alreadyInAlbum(String name) {
    return '画像はすでに「$name」にあります';
  }

  @override
  String movedNTo(int n, String name) {
    return '$n 枚を「$name」に移動しました';
  }

  @override
  String deletesInDays(int n) {
    return '$n 日後に削除';
  }

  @override
  String selectedNAlbums(int n) {
    return '$n 個のアルバムを選択中';
  }

  @override
  String selectedNImages(int n) {
    return '$n 枚選択中';
  }

  @override
  String get selectNone => 'すべての選択を解除';

  @override
  String get done => '完了';

  @override
  String get backToAll => 'すべての画像に戻る';

  @override
  String get backToAlbums => 'アルバムに戻る';

  @override
  String nAlbums(int n) {
    return 'アルバム $n 個';
  }

  @override
  String filteredOfTotal(int n, int total) {
    return '$n/$total 枚';
  }

  @override
  String get multiSelect => '複数選択';

  @override
  String get searchPromptTags => 'プロンプトのタグを検索';

  @override
  String get searchPromptTagsHint => 'プロンプトのタグを検索…';

  @override
  String indexingProgress(int done, int total) {
    return 'インデックス作成中 $done/$total';
  }

  @override
  String get grouping => 'グループ化中';

  @override
  String get noMatchingWorks => '条件に一致する画像はありません';

  @override
  String get trashEmpty => 'ごみ箱は空です';

  @override
  String get galleryEmpty => 'ギャラリーは空です';

  @override
  String get albumNoImages => 'このアルバムにはまだ画像がありません';

  @override
  String saveN(int n) {
    return '保存（$n）';
  }

  @override
  String deleteN(int n) {
    return '削除（$n）';
  }

  @override
  String preparingProgress(int done, int total) {
    return '準備中 $done/$total';
  }

  @override
  String get share => '共有';

  @override
  String get customAlbum => 'カスタムアルバム';

  @override
  String get finishing => '仕上げ中';

  @override
  String get preparing => '準備中';

  @override
  String get upscale => '拡大';

  @override
  String get savedLabel => '保存済み';

  @override
  String get compare => '比較';

  @override
  String get regenerate => '再生成';

  @override
  String get inpaintInProgress => '再描画中です。しばらくお待ちください';

  @override
  String get noPixelData => 'この画像には画素データがありません';

  @override
  String get redrawNoSnapshot =>
      'この画像には設定スナップショットがないため、再描画による拡大を使用できません。スナップショットはこの端末で生成した画像に含まれます';

  @override
  String redrawModelUnsupported(String model) {
    return '$model は img2img に対応していません。再描画による拡大には NAI モデルに切り替えてください';
  }

  @override
  String redrawTooLarge(int w, int h) {
    return '元画像 $w×$h は NAI の画素数上限を超えているため、再描画で拡大できません';
  }

  @override
  String get preparingEllipsis => '準備中…';

  @override
  String upscaleDone(String method, int w, int h) {
    return '$method 完了・$w×$h、ギャラリーに保存しました';
  }

  @override
  String upscaleFailed(String error) {
    return '超解像に失敗しました：$error';
  }

  @override
  String get redrawNoSnapshotShort => '設定スナップショットがないため再描画で拡大できません';

  @override
  String redrawStartMax(int w, int h, String model) {
    return '最大サイズでの再描画を開始 約 $w×$h・$model';
  }

  @override
  String redrawStart(String scale, int w, int h, String model) {
    return '$scale での再描画を開始 $w×$h・$model';
  }

  @override
  String get savedToPhotos1 => 'アルバムに保存しました';

  @override
  String get saveFailed => '保存に失敗しました';

  @override
  String saveFailedSpace(String error) {
    return '保存に失敗しました：$error';
  }

  @override
  String get regenNoSnapshot => '設定スナップショットがないため再生成できません';

  @override
  String saveToNamed(String name) {
    return '$name に保存';
  }

  @override
  String get cantReadImage => 'この画像を読み込めません';

  @override
  String upscaleNote(int price) {
    return 'V5 拡散超解像・2倍固定・$price ポイント';
  }

  @override
  String upscaleTooLarge(int w, int h) {
    return '元画像 $w×$h は 3,145,728 画素を超えているため超解像を使用できません';
  }

  @override
  String get scaleNoteX1 => '同じサイズで再生成し、拡大せずに細部を整えます';

  @override
  String get scaleNoteMax => '元のサイズを送信し、NovelAI で最大サイズに拡大して再描画します';

  @override
  String scaleNoteScale(String scale) {
    return '解像度 $scale で再生成するため、画像の内容も変化します';
  }

  @override
  String maxOnlyV5(String model) {
    return 'Max は V5 専用です。現在のモデルは $model で、再描画にも同じモデルを使用します';
  }

  @override
  String maxTooLarge(int w, int h) {
    return 'Max では元画像を 2,516,582 画素未満にしてください。この画像（$w×$h）は大きすぎます';
  }

  @override
  String get upscaleResolution => '超解像';

  @override
  String get img2imgUpscale => 'img2img で拡大';

  @override
  String get scaleLabel => '倍率';

  @override
  String get magnitudeLabel => 'レベル';

  @override
  String magnitudeN(String n) {
    return 'レベル $n';
  }

  @override
  String get strengthStrength => '強度';

  @override
  String get noiseNoise => 'ノイズ';

  @override
  String get startUpscale => '拡大を開始';

  @override
  String savedToPhotosSize(String size) {
    return 'アルバムに保存しました・$size';
  }

  @override
  String get setAsDefaultSave => '既定の保存方法に設定しました';

  @override
  String estimatedSize(String size) {
    return '推定サイズ $size';
  }

  @override
  String get calculating => '計算中…';

  @override
  String get jpgNoParams => 'JPG には生成設定が保存されません';

  @override
  String get keepOriginalMeta => '元のメタデータを保持';

  @override
  String get clearGenInfo => '生成情報を削除';

  @override
  String get saveOnce => '今回のみ保存';

  @override
  String get setAsDefault => '既定に設定';

  @override
  String get newImagesSaveHere => '新しい画像をここに保存';

  @override
  String get zipName => 'アーカイブ名';

  @override
  String get zipPassword => 'パスワード（任意）';

  @override
  String get stopping => '停止中';

  @override
  String get pack => 'ZIP にまとめる';

  @override
  String get selectDateRange => '期間を選択';

  @override
  String get backToCalendar => 'カレンダーに戻る';

  @override
  String get startDate => '開始日';

  @override
  String get endDate => '終了日';

  @override
  String get dragToAdjustDate => 'ドラッグして日付を調整';

  @override
  String get zipTooLarge => 'ファイルが ZIP のサイズ上限を超えています';

  @override
  String get zipInterrupted => 'ZIP の作成が中断されました';

  @override
  String get enterNameFirst => '先に名前を入力してください';

  @override
  String get enterPromptFirst => '先にプロンプトを入力してください';

  @override
  String deleteNamedQ(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get localOnlyDeleteBody => 'ローカルの項目のみ削除します。復元できません。';

  @override
  String get deletedLabel => '削除しました';

  @override
  String get numbersExhausted => '使用できる番号がありません';

  @override
  String get importCharPrompt => 'キャラクタープロンプトをインポート';

  @override
  String get importMainPrompt => 'メインプロンプトをインポート';

  @override
  String get galleryNoImages => 'ギャラリーに画像がありません';

  @override
  String get pickFromGallery => 'ギャラリーから選択';

  @override
  String totalImagesN(int n) {
    return '全 $n 枚';
  }

  @override
  String get readImageFailed => '画像の読み込みに失敗しました';

  @override
  String get enterPositiveFirst => '先に正のプロンプトを入力してください';

  @override
  String editInCat(String cat) {
    return '$catを編集';
  }

  @override
  String newInCat(String cat) {
    return '$catを新規作成';
  }

  @override
  String get aliasLabel => '別名';

  @override
  String get enterAlias => '別名を入力…';

  @override
  String get numberLabel => '番号';

  @override
  String get upload => 'アップロード';

  @override
  String get generating => '生成中';

  @override
  String get exampleArtists => '例：wlop, rurudo';

  @override
  String get negativePromptAlt => '負のプロンプト';

  @override
  String get exampleNegative => '例：bad anatomy, worst quality';

  @override
  String get applicableModels => '対象モデル';

  @override
  String get recommendedParams => '推奨設定';

  @override
  String get importToCreatePage => '作成画面にインポート';

  @override
  String get tapToUpload => 'クリックしてアップロード';

  @override
  String get modelsNoneMeansAll => '選択しない場合はすべてのモデルで表示します。';

  @override
  String selectedNCount(int n) {
    return '$n 件選択中';
  }

  @override
  String get unknownModelOtherVersion => '不明なモデル（別のバージョンのデータ）';

  @override
  String get useCurrent => '現在のモデルに変更';

  @override
  String get saveLocal => 'ローカルに保存';

  @override
  String get saveAndPublish => '保存して公開';

  @override
  String get saveChanges => '変更を保存';

  @override
  String get saveTagChanges => 'タグの変更を保存';

  @override
  String get storeIn => '保存先';

  @override
  String maxSelectN(int n) {
    return '最大 $n 件まで選択できます';
  }

  @override
  String charsFullN(int n) {
    return 'キャラクター数が上限の $n に達しました';
  }

  @override
  String addedCharsTruncated(int added, int cap) {
    return 'キャラクターを $added 件追加しました（上限 $cap 件まで）';
  }

  @override
  String addedChars(int n) {
    return 'キャラクターを $n 件追加しました';
  }

  @override
  String get addedToPrompt => 'プロンプトに追加しました';

  @override
  String taggedN(int n, String tag) {
    return '$n 件に「$tag」を付けました';
  }

  @override
  String deleteNItemsQ(int n) {
    return '$n 件を削除しますか？';
  }

  @override
  String localOnlyNLine(int n) {
    return 'この端末から $n 件を削除します。';
  }

  @override
  String get cantUndoShort => 'この操作は元に戻せません。';

  @override
  String deletedNFailed(int done, int failed) {
    return '$done 件削除、$failed 件失敗';
  }

  @override
  String deletedNItems(int n) {
    return '$n 件削除しました';
  }

  @override
  String addN(int n) {
    return '追加（$n）';
  }

  @override
  String get filter => '絞り込み';

  @override
  String noMatchingInCat(String cat) {
    return '「$cat」に一致する項目はありません';
  }

  @override
  String noneYetInCat(String cat) {
    return '$cat はまだありません';
  }

  @override
  String myInCat(String cat) {
    return 'マイ$cat';
  }

  @override
  String savedInCat(String cat) {
    return 'お気に入りの$cat';
  }

  @override
  String get publicLibUnavailable => '公開ライブラリはまだ利用できません';

  @override
  String get viewPrompt => 'プロンプトを表示';

  @override
  String get copyPrompt => 'プロンプトをコピー';

  @override
  String get promptCopied => 'プロンプトをコピーしました';

  @override
  String get catCharacter => 'キャラクター';

  @override
  String get catStyle => '画風';

  @override
  String get catScene => 'シーン';

  @override
  String get catOther => 'その他';

  @override
  String get searchCharHint => 'キャラクター名・別名を検索…';

  @override
  String get searchStyleHint => '名前・プロンプト・タグを検索…';

  @override
  String get searchSceneHint => 'シーンを検索…';

  @override
  String get searchNamePromptHint => '名前・プロンプトを検索…';

  @override
  String get layoutPortrait => '縦型';

  @override
  String get layoutLandscape => '横型';

  @override
  String get layoutSquare => '正方形';

  @override
  String get layoutNoImage => '画像なし';

  @override
  String get sortNumber => '番号';

  @override
  String get sortLatest => '新着順';

  @override
  String get sortAuthor => '作者';

  @override
  String get notTagBackup => 'タグマネージャーのバックアップではありません';

  @override
  String get backupCatUnknown => 'バックアップの分類を認識できません';

  @override
  String get noPreviewForCat => 'この分類ではプレビューを生成できません';

  @override
  String get copySuffix => '（コピー）';

  @override
  String get codexTypeDict => '辞書';

  @override
  String get codexTypeComposition => '構図';

  @override
  String get codexTypePack => 'コレクション';

  @override
  String codexNotFound(String id) {
    return '法典が見つかりません：$id';
  }

  @override
  String get codexBadImageHost => '画像ホスティング設定の形式が正しくありません';

  @override
  String get codexBadIndex => '法典インデックスの形式が正しくありません';

  @override
  String get codexBadData => '法典データの形式が正しくありません';

  @override
  String get codexOriginalImage => '法典の元画像';

  @override
  String get originalNotDownloaded => '元画像をダウンロードできませんでした。接続を確認してください';

  @override
  String get shuffleAnother => '別の項目を表示';

  @override
  String addedToPromptCharsDropped(int added, int dropped) {
    return 'プロンプトに追加・キャラクター $added 件（上限超過 $dropped 件）';
  }

  @override
  String addedToPromptChars(int added) {
    return 'プロンプトに追加・キャラクター $added 件';
  }

  @override
  String get goCreate => '作成画面へ';

  @override
  String get addToPrompt => 'プロンプトに追加';

  @override
  String favoritesFull(int n) {
    return 'お気に入りが上限（$n 件）に達しました。先に一部を解除してください';
  }

  @override
  String get random => 'ランダム';

  @override
  String get tapToFlip => 'クリックして裏面のプロンプトを表示';

  @override
  String charNNegative(int n) {
    return 'キャラクター $n・負のプロンプト';
  }

  @override
  String get selectCodex => '法典を選択';

  @override
  String get clearFavorites => 'お気に入りをすべて解除';

  @override
  String clearFavoritesBody(int n) {
    return 'お気に入り $n 件をすべて解除します。復元できません。法典の項目自体は保持されます。';
  }

  @override
  String get noFavoritesYet => 'お気に入りはまだありません';

  @override
  String get favoriteHowTo => '項目を開いて左下の星を押すと、お気に入りに追加できます';

  @override
  String allIn(String name) {
    return '「$name」をすべて表示';
  }

  @override
  String get unblock => 'ブロック解除';

  @override
  String get block => 'ブロック';

  @override
  String get unblockAll => 'すべて解除';

  @override
  String get upLevel => '上の階層へ';

  @override
  String get categories => '分類';

  @override
  String get author => '作者';

  @override
  String get contributors => '協力者';

  @override
  String get codexCopyright => '内容・サンプル画像の著作権は各法典の作者に帰属します。このページは閲覧用インデックスです。';

  @override
  String get codexSiteLink => '法典図鑑・元サイト';

  @override
  String get codexIndexFailed => '法典インデックスを読み込めませんでした';

  @override
  String get noCodex => '法典はまだありません';

  @override
  String get codexAbout =>
      '項目とサンプル画像の提供元\nhttps://novelai.quicktagcloud.com/\n\nこのアプリでは表示と検索を提供しています。著作権は各法典の作者に帰属します。\n\n整理・公開にご協力いただいたすべての作者と協力者に感謝します。';

  @override
  String get sourcesThanks => '出典と謝辞';

  @override
  String get gotIt => '閉じる';

  @override
  String loadingEntries(int n) {
    return '$n 件の項目を読み込み中…';
  }

  @override
  String get codexLoadFailed => '法典を読み込めませんでした';

  @override
  String get noMatchingEntries => '一致する項目はありません';

  @override
  String get noEntries => '項目がありません';

  @override
  String get searchTitlePromptHint => 'タイトル・プロンプトを検索…';

  @override
  String get allCategories => 'すべての分類';

  @override
  String get nothingToDraw => '現在抽選できる項目がありません';

  @override
  String get retry => '再試行';

  @override
  String get categoryLabel => 'カテゴリ';

  @override
  String get newCategory => 'カテゴリを作成';

  @override
  String get renameShort => '名前を変更';

  @override
  String get categoryExists => '同名のカテゴリがあります';

  @override
  String get categoryEmpty => 'このカテゴリにはまだ項目がありません。';

  @override
  String categoryDeleteN(int n) {
    return 'カテゴリ内の $n 件の項目も削除します。復元できません。';
  }

  @override
  String categoryReAdd(String name) {
    return '後から「$name」というカテゴリを作成すると再追加できます。';
  }

  @override
  String get editCategory => 'カテゴリを編集';

  @override
  String get categoryName => 'カテゴリ名';

  @override
  String get manageInspirationCategories => 'インスピレーションのカテゴリ管理';

  @override
  String get categoryManageHint => 'ドラッグまたは矢印でタブを並べ替え、カテゴリをクリックして編集できます。';

  @override
  String categoryManagerCount(int total, int removable) {
    return '全 $total カテゴリ · $removable 件削除可能';
  }

  @override
  String get categoryMoveUp => '上へ移動';

  @override
  String get categoryMoveDown => '下へ移動';

  @override
  String get categoryEditHint => 'カテゴリ名、アイコン、カードの比率を設定します。';

  @override
  String get categoryNameHint => 'カテゴリ名を入力（例：衣装、動き、光）';

  @override
  String categoryIconCount(int count) {
    return '内蔵アイコン $count 個';
  }

  @override
  String get categoryCoverRatio => 'カードの画像比率';

  @override
  String get categoryRatioHint => 'このカテゴリのカードに使う画像の形';

  @override
  String get categoryTextOnly => 'テキストのみ';

  @override
  String get categoryBackToManager => '管理に戻る';

  @override
  String get categoryCreateAction => 'カテゴリを作成';

  @override
  String temporaryBatchCanvas(int count) {
    return '一時ギャラリーの一括操作 · このキャンバスの画像 $count 枚';
  }

  @override
  String temporaryBatchMoveTo(String name) {
    return '「$name」に一括登録';
  }

  @override
  String temporaryUnfiledCount(int count) {
    return '未登録 $count 枚';
  }

  @override
  String get temporaryBatchMoveHint => '標準ギャラリーに保存し、終了時の削除対象から外します。';

  @override
  String get temporaryBatchPickHint => '画像を選んでアルバムに登録するか、ZIP に保存できます。';

  @override
  String get icon => 'アイコン';

  @override
  String get previewImage => 'プレビュー画像';

  @override
  String get create => '作成';

  @override
  String get manageCategories => 'カテゴリ管理';

  @override
  String addLibN(int n) {
    return '制作に追加（$n）';
  }

  @override
  String addCharsN(int n) {
    return 'キャラクターを追加（$n）';
  }

  @override
  String get scopeMine => 'マイライブラリ';

  @override
  String scopeMineN(int n) {
    return 'マイライブラリ・$n';
  }

  @override
  String scopePublicShortN(int n) {
    return '公開 $n';
  }

  @override
  String get scopePublicShort => '公開';

  @override
  String scopePublicN(int n) {
    return '公開ライブラリ・$n';
  }

  @override
  String get manageTagPool => 'タグプール管理';

  @override
  String get sort => '並べ替え';

  @override
  String get nicknameOrQq => 'ニックネームまたは QQ 番号';

  @override
  String get noSignedEntries => '作者名の付いた項目がありません';

  @override
  String get noMatchingAuthors => '一致する作者はいません';

  @override
  String get genericModel => '汎用';

  @override
  String genericUnlabeled(String label) {
    return '$label（未指定）';
  }

  @override
  String authorNamed(String name) {
    return '作者 $name';
  }

  @override
  String get positiveLabel => '正のプロンプト';

  @override
  String get negativeLabel => '負のプロンプト';

  @override
  String get tagExistsShort => 'タグはすでに存在します';

  @override
  String catTagPool(String cat) {
    return '$catのタグプール';
  }

  @override
  String get newTagEllipsis => '新規タグ…';

  @override
  String get noTags => 'タグなし';

  @override
  String deleteTagQ(String tag) {
    return 'タグ「$tag」を削除しますか？';
  }

  @override
  String deleteTagEntriesBody(int n) {
    return '$n 件の項目からタグを外します。項目自体は保持します。';
  }

  @override
  String get addTag => 'タグを追加';

  @override
  String get use => '使用';

  @override
  String charRangeLabel(String n) {
    return 'キャラクター $n';
  }

  @override
  String imagesScopeSuffix(String scope) {
    return '枚・$scopeの生成';
  }

  @override
  String costPts(String n) {
    return '$n ポイント消費';
  }

  @override
  String selectedLabel(String name) {
    return '$name を選択中';
  }

  @override
  String get peakSlot => '最多の時間帯';

  @override
  String get peakDay => '最多の日';

  @override
  String get unitTxns => '件';

  @override
  String get genDetails => '生成の詳細';

  @override
  String get pointsDetails => 'ポイントの詳細';

  @override
  String get activeSlots => 'アクティブな時間帯';

  @override
  String get activeDays => '利用日数';

  @override
  String get avgPerSlot => '期間あたりの平均生成数';

  @override
  String get avgPerDay => '1日あたりの平均生成数';

  @override
  String get v5Gens => 'V5 生成';

  @override
  String get v5Anlas => 'V5 ポイント';

  @override
  String get estimatedSpend => '推定消費量';

  @override
  String get vsPrevSlot => '前の時間帯と比較';

  @override
  String get vsPrevDay => '前日比';

  @override
  String get unchanged => '変化なし';

  @override
  String todayRange(String from, String to) {
    return '今日 $from～$to';
  }

  @override
  String todayHour(String h) {
    return '今日 $h:00';
  }

  @override
  String get dataSource => 'データソース';

  @override
  String get directKey => '直接接続キー';

  @override
  String get botAuth => 'Bot 認証';

  @override
  String get rangeToday => '今日';

  @override
  String get rangeWeek => '今週';

  @override
  String get rangeMonth => '今月';

  @override
  String minusPts(String n) {
    return '−$n ポイント';
  }

  @override
  String genSize(int w, int h) {
    return '画像生成 $w×$h';
  }

  @override
  String get upscale4x => '4倍超解像';

  @override
  String get vibeEncoding => 'Vibe エンコード';

  @override
  String get dayGens => '当日の画像生成';

  @override
  String freeN(int n) {
    return '無料 $n';
  }

  @override
  String get perItemSpend => '消費履歴';

  @override
  String get perItemGens => '生成履歴';

  @override
  String get detailsRolledOff => 'この日の明細は保存期間を過ぎました。集計のみ表示します';

  @override
  String get noRecordsDay => 'この日の記録はありません';

  @override
  String get noData => 'データはまだありません';

  @override
  String get modeNone => 'なし';

  @override
  String get modeComic => '漫画モード';

  @override
  String get modeNatural => '自然言語のみ';

  @override
  String get toolCharLib => 'キャラクターライブラリ';

  @override
  String get toolStyleLib => '画風ライブラリ';

  @override
  String get toolTagWiki => 'タグ事典';

  @override
  String get toolSafeMode => 'セーフモード';

  @override
  String get toolOcLib => 'OC ライブラリ';

  @override
  String get assistantTools => 'ツール';

  @override
  String get assistantToolsDesc => 'AI が調査に使えるツール';

  @override
  String toolsEnabledN(int n) {
    return '$n 件有効';
  }

  @override
  String get imageModelField => '画像生成モデル';

  @override
  String get drawingImage => '画像を生成中';

  @override
  String get imagePromptEmpty => '描きたいものや変更点を入力';

  @override
  String get aspectLabel => 'アスペクト比';

  @override
  String resolutionChip(String v) {
    return 'サイズ $v';
  }

  @override
  String aspectChip(String v) {
    return '比率 $v';
  }

  @override
  String get imageAuto => '自動';

  @override
  String get quoteImage => '引用';

  @override
  String imagesMax(int n) {
    return '画像は $n 枚まで添付できます';
  }

  @override
  String get imageGenNoModel => 'この画像モデルは現在使用できません';

  @override
  String get imageGenNoImage => '画像が生成されませんでした';

  @override
  String get toolSearchArtist => '画風ライブラリを使用';

  @override
  String get toolSearchOc => 'キャラクターライブラリを使用';

  @override
  String get toolSearchCharacter => 'キャラクターを検索';

  @override
  String get toolLookupTag => 'タグを検索';

  @override
  String randomN(int n) {
    return 'ランダムに $n 件';
  }

  @override
  String lookedUpN(int n) {
    return '$n 件の資料を参照';
  }

  @override
  String get untitledChat => '無題の会話';

  @override
  String get thinkOff => '閉じる';

  @override
  String get thinkAuto => '自動';

  @override
  String get thinkLow => '低';

  @override
  String get thinkMedium => '中';

  @override
  String get thinkHigh => '高';

  @override
  String get thinkUltra => '最高';

  @override
  String get importReplaceMain => 'メインプロンプトを置き換え';

  @override
  String get importClearSections => 'セクションをクリア';

  @override
  String get assistantNoModal =>
      'AI アシスタントは Anima と Krea に未対応です。作成画面で NAI に切り替えてください';

  @override
  String get builtinModelUnavailable => '内蔵モデルはまだ使えません。上部でカスタム API を選択してください';

  @override
  String get thinking => '思考中';

  @override
  String get lookingUp => '資料を検索中';

  @override
  String get turnInterrupted => '応答の途中で接続が切れました。もう一度お試しください';

  @override
  String get replyDoneFallback => '直したにゃ～';

  @override
  String get replyEmptyFallback => '今回は特に伝えることはないにゃ…';

  @override
  String get epNoModels => '取得しましたが、モデルがありません';

  @override
  String get modelEmptyReply => 'モデルの応答が空でした';

  @override
  String get backendUnset => 'バックエンドのアドレスが未設定です';

  @override
  String noDataIn(String secs) {
    return '$secs 秒間データを受信できませんでした';
  }

  @override
  String get channelEndedEarly => '結果を受け取る前に接続が終了しました';

  @override
  String modelBadDraw(String count) {
    return '画像生成ブロックを $count 回書き直しましたが、形式が正しくありません。モデルの最終出力';
  }

  @override
  String assistantRefused(String count, String keyword) {
    return 'モデルにリクエストを拒否されました（$count 回再試行しても「$keyword」に一致）';
  }

  @override
  String modelNoReplyIn(String secs) {
    return '$secs 秒以内にモデルから応答がありませんでした';
  }

  @override
  String get thinkNoOffFormat => 'この形式は「オフ」に未対応です。最低レベルで送信します';

  @override
  String get thinkNoUltraFormat => 'この形式は「最高」に未対応です。「高」で送信します';

  @override
  String get thinkNoOffModel => 'このモデルは思考をオフにできません。「低」で送信します';

  @override
  String get thinkNoUltraModel => 'このモデルは「最高」に未対応です。「高」で送信します';

  @override
  String get replyUnreadable => 'API は応答しましたが本文を読み取れませんでした。形式を確認してください';

  @override
  String get suggest1 => '桜の木の下に立つ、白髪で赤い瞳の猫娘を描いて';

  @override
  String get suggest2 => '似合う画風をひとつ選んで';

  @override
  String get suggest3 => 'ブルーアーカイブのキャラクターをランダムに描いて';

  @override
  String get suggest4 => '今のタグに問題がないか見て';

  @override
  String get aiAssistant => 'AI アシスタント';

  @override
  String get selectModel => 'モデルを選択';

  @override
  String get assistantSettings => 'アシスタント設定';

  @override
  String get chatHistory => '会話履歴';

  @override
  String get newChat => '新しい会話';

  @override
  String get askAnything => '描きたいものを入力してください';

  @override
  String get copyContent => '内容をコピー';

  @override
  String get editMessage => 'メッセージを編集';

  @override
  String get regenerateFromHere => 'ここから再生成';

  @override
  String get cancelSend => '送信をキャンセル';

  @override
  String get discardAfterQ => 'これ以降の会話を削除しますか？';

  @override
  String get discardAfterBody => 'このメッセージ以降の会話を削除します。作成画面に書き込んだ内容は保持されます。';

  @override
  String get discard => '破棄';

  @override
  String get createPageShort => '作成画面';

  @override
  String get quoteCreatePage => '作成画面を参照';

  @override
  String get quoteCanvas => 'キャンバスを参照';

  @override
  String get quoteCanvasPrompts => '現在のキャンバスのプロンプトを参照';

  @override
  String get removeCanvasPrompts => 'このメッセージからキャンバスのプロンプトを外す';

  @override
  String thinkingLevelTooltip(String level) {
    return '思考レベル：$level';
  }

  @override
  String get createPageEmpty => '作成画面に入力がありません';

  @override
  String get modeLabel => 'モード';

  @override
  String rulesNoMode(String mode) {
    return '現在のルールプリセットは「$mode」に対応していません';
  }

  @override
  String thinkChip(String level) {
    return '思考 $level';
  }

  @override
  String get attachImage => '画像付き';

  @override
  String get systemAlbum => 'システムの写真ライブラリ';

  @override
  String get inputHint => '何を描く、または変更しますか…';

  @override
  String get stop => '停止';

  @override
  String get send => '送信';

  @override
  String get assistantModelUnsupported => 'このモデルは AI アシスタントに対応していません';

  @override
  String get assistantModelUnsupportedBody =>
      'Anima と Krea は NAI とは異なるプロンプト形式を使用します。作成画面で NAI 4.5 または 5 に切り替えてください。';

  @override
  String get goChangeModel => 'モデルを変更';

  @override
  String get pickEndpointFirst => '利用できるモデルがありません';

  @override
  String get builtinUnavailableBody => '先にモデルの API を追加してください';

  @override
  String get selectEndpoint => '接続先を選択';

  @override
  String get queued => '待機中';

  @override
  String get quotedCreatePage => '作成画面を参照中';

  @override
  String durSecs(int s) {
    return '$s 秒';
  }

  @override
  String durMinSecs(int m, String s) {
    return '$m 分 $s 秒';
  }

  @override
  String get discardChangesQ => '変更を破棄しますか？';

  @override
  String get unsavedLost => '保存していない変更は失われます。';

  @override
  String get unsavedLost2 => '未保存の変更は失われます。';

  @override
  String get discardAction => '破棄';

  @override
  String savedNamed(String name) {
    return '「$name」を保存しました';
  }

  @override
  String get deleteEndpointQ => 'この API を削除しますか？';

  @override
  String get deleteEndpointBody =>
      'アドレスと API キーをこの端末から削除します。これまでの会話は引き続き閲覧できます。';

  @override
  String get myEndpoints => 'マイ API';

  @override
  String get addEndpoint => 'API を追加';

  @override
  String get notComplete => '未入力の項目があります';

  @override
  String formatOf(String format) {
    return '$format 形式';
  }

  @override
  String get inUse => '使用中';

  @override
  String get pickServiceOrUrl => 'サービスを選択するか API アドレスを入力してください';

  @override
  String get urlMustHttp => 'API アドレスは http:// または https:// で始めてください';

  @override
  String get noApiKeyYet => 'API キーを入力してください';

  @override
  String get noModelYet => 'モデルを追加してください';

  @override
  String headerLineBad(int n) {
    return 'リクエストヘッダーの $n 行目は半角英数字で「名前: 値」と入力してください';
  }

  @override
  String linkCopied(String url) {
    return 'リンクをコピーしました：$url';
  }

  @override
  String modelConnOk(String model, String secs) {
    return '$model に接続できました · $secs 秒';
  }

  @override
  String connOk(String secs) {
    return '接続できました · $secs 秒';
  }

  @override
  String get formatField => '形式';

  @override
  String get urlField => 'アドレス';

  @override
  String get getKey => 'キーを取得';

  @override
  String get modelField => 'AIモデル';

  @override
  String get modelIdHint => 'モデル ID';

  @override
  String get addAnotherModel => 'モデルをもうひとつ追加';

  @override
  String get modelList => 'モデル一覧';

  @override
  String get pathField => 'パス';

  @override
  String get headersField => 'リクエストヘッダー';

  @override
  String get headersHint => '1 行に 1 件。例：X-Title: Plana';

  @override
  String headersN(int n) {
    return 'リクエストヘッダー $n';
  }

  @override
  String get test => 'テスト';

  @override
  String searchNModels(int n) {
    return '$n 個のモデルを検索';
  }

  @override
  String doneSelectedN(int n) {
    return '完了 · $n 個選択中';
  }

  @override
  String get rulePresets => 'ルールプリセット';

  @override
  String sectionsN(int n) {
    return '$n セクション';
  }

  @override
  String get notUtf8 => 'ファイルを読み込めません。UTF-8 のテキストか確認してください';

  @override
  String importedNamed(String name) {
    return '「$name」をインポートしました';
  }

  @override
  String savedAsNamed(String name) {
    return '「$name」の名前で保存しました';
  }

  @override
  String exportedNamed(String name) {
    return '「$name」をエクスポートしました';
  }

  @override
  String get deletePresetQ => 'プリセットを削除しますか？';

  @override
  String deleteRulePresetBody(String name) {
    return '「$name」を削除します。使用中のモデルはデフォルトのルールに切り替わります。';
  }

  @override
  String get listSep => '、';

  @override
  String get importRulePreset => 'ルールプリセットをインポート';

  @override
  String totalSectionsN(int n) {
    return '全 $n セクション';
  }

  @override
  String get hasConditional => '条件付きセクションを含む';

  @override
  String get ruleSecRole => '役割の定義';

  @override
  String get ruleSecModelTraits => 'モデルの特性';

  @override
  String get ruleSecPromptConstruction => 'プロンプトの構築';

  @override
  String get ruleSecNaturalConstruction => '自然言語のみで構築';

  @override
  String get ruleSecWeightControl => '重みの制御';

  @override
  String get ruleSecCharacters => 'キャラクターの扱い';

  @override
  String get ruleSecMultiCharacter => '複数キャラクターの描画';

  @override
  String get ruleSecComic => '漫画・絵コンテ';

  @override
  String get ruleSecCustomTags => 'カスタムタグ';

  @override
  String get ruleSecTextRendering => '画像内の文字';

  @override
  String get ruleSecAlpha => 'アルファチャンネル';

  @override
  String get ruleSecOutput => '描画出力';

  @override
  String get ruleSecModeComic => '現在のモード：漫画';

  @override
  String get ruleSecModeNatural => '現在のモード：自然言語のみ';

  @override
  String get enabledModels => '有効なモデル';

  @override
  String get notEnabled => '無効';

  @override
  String get duplicatePreset => '複製';

  @override
  String get ruleSectionsLabel => 'セクション';

  @override
  String whenOffTag(String mode) {
    return '$modeでは送信しない';
  }

  @override
  String charsN(int n) {
    return '$n 文字';
  }

  @override
  String get fullTextEdit => '全文を編集';

  @override
  String get addRuleSection => 'セクションを追加';

  @override
  String get ruleSectionName => 'タイトル';

  @override
  String get deleteRuleSectionQ => 'このセクションを削除しますか？';

  @override
  String deleteRuleSectionBody(String name) {
    return '「$name」の内容も削除されます。';
  }

  @override
  String get ruleSectionEmpty => '内容を入力してください';

  @override
  String get ruleSectionNameReserved => 'このセクション名はツール用に予約されています。別の名前を入力してください';

  @override
  String get supportedModels => '対応モデル';

  @override
  String get missingPresetName => 'プリセット名（name）がありません';

  @override
  String get missingModels => '対応モデルがありません（models に nai45、nai5 を指定）';

  @override
  String rulesTooManySections(int n) {
    return 'ルールのセクション数が多すぎます（上限 $n 件）';
  }

  @override
  String rulesTooLong(int n) {
    return 'ルールが長すぎます（上限 $n 文字）';
  }

  @override
  String get rulesHeader1 => '# Plana AI アシスタント用ルールプリセット';

  @override
  String get rulesHeader2 =>
      '# 各セクションには name と content を指定します。when は送信条件です。例：when: comic は漫画を描くときだけ送信します。';

  @override
  String get rulesHeader3 =>
      '# when が mode: で始まるものはモード条件です。例：when: \"mode:comic\" は漫画モード選択時だけ送信します。';

  @override
  String get rulesHeader4 =>
      '# when の先頭に ! を付けると未選択時だけ送信します。例：when: \"!mode:natural\" は自然言語のみのモードでは送信しません。';

  @override
  String badFileFormat(String detail) {
    return 'ファイル形式が正しくありません：$detail';
  }

  @override
  String badFileFormatLine(int line, String detail) {
    return 'ファイル形式が正しくありません（$line 行目）：$detail';
  }

  @override
  String get noSections => 'ファイル形式が正しくありません：sections が見つかりません';

  @override
  String get noUsableRules => 'ファイルに有効なルールセクションがありません';

  @override
  String get clearHistoryQ => '会話履歴をすべて削除しますか？';

  @override
  String clearHistoryBody(int n) {
    return '$n 件の会話を削除します。作成画面に適用済みの変更は残ります。';
  }

  @override
  String get noArchivedChats =>
      'アーカイブした会話はありません。\n右上の「新しい会話」を押すと、現在の会話がここに保存されます。';

  @override
  String turnsN(int n) {
    return '$n 往復';
  }

  @override
  String get justNow => 'たった今';

  @override
  String get libraryScope => 'ライブラリの範囲';

  @override
  String get usageHabits => '使い方の設定';

  @override
  String get autoDraw => '自動生成';

  @override
  String get autoDrawDesc => 'プロンプトの生成後すぐに画像を生成';

  @override
  String get inlineImages => '会話内に画像を表示';

  @override
  String get inlineImagesDesc => '生成画像を会話に表示し、ギャラリーにも保存';

  @override
  String get autoWrite => '自動書き込み';

  @override
  String get autoWriteDesc => '生成したプロンプトを作成画面に自動で反映';

  @override
  String get startUsingAssistant => 'AI アシスタントを使い始める';

  @override
  String get previous => '戻る';

  @override
  String get chatMode => '会話モード';

  @override
  String get planaBackend => 'Plana バックエンド';

  @override
  String get freeModels => '無料モデル';

  @override
  String get incompleteTapToFix => '未入力の項目があります。タップして入力';

  @override
  String get writtenToCreate => '作成画面に書き込みました';

  @override
  String get undoImportQ => '今回のインポートを取り消しますか？';

  @override
  String get undoImportBody => 'インポート後に編集したプロンプトも取り消され、インポート前の状態に戻ります。';

  @override
  String get undoAnyway => '取り消す';

  @override
  String get undone => '取り消しました';

  @override
  String get imported => 'インポート済み';

  @override
  String get added => '追加';

  @override
  String proposalAddedCount(int count) {
    return '追加 $count 件';
  }

  @override
  String proposalRemovedCount(int count) {
    return '削除 $count 件';
  }

  @override
  String get anlasEstimateRelayHint =>
      '画像生成に使う Anlas の目安です。中継料金はウォレットの明細で確認できます。';

  @override
  String get fullPrompt => 'プロンプト全文';

  @override
  String get sameAsLastTurn => '前回と同じプロンプトです';

  @override
  String generatedNTags(int n) {
    return 'タグ $n 個';
  }

  @override
  String writtenNChars(int n) {
    return '適用済み · キャラクター $n 人';
  }

  @override
  String aiGaveNChars(int n) {
    return 'AI がキャラクターを $n 人生成しました';
  }

  @override
  String get aiWroteFull => 'AI がプロンプト全体を作成しました';

  @override
  String get sameAsYours => '現在のプロンプトと同じです';

  @override
  String get aiChanges => 'AI による変更';

  @override
  String get settingMessageSize => 'メッセージの文字サイズ';

  @override
  String get settingMessageSizeDesc => '会話メッセージの文字サイズ';

  @override
  String get streamOutput => 'ストリーミング出力';

  @override
  String get streamOutputDesc => '返信を順次表示します';

  @override
  String get settingDraw => '生成';

  @override
  String get plainTextFormat => 'テキストのみ';

  @override
  String get plainTextFormatDesc => 'プロンプトをテキストで表示します。インポートや画像生成は行いません';

  @override
  String get importModeDesc => 'プロンプトを作成画面のメインプロンプトに反映します';

  @override
  String get settingAuto => '自動';

  @override
  String get settingChat => '会話';

  @override
  String get contextTurns => '会話のターン数';

  @override
  String get contextTurnsDesc => '送信時に直近のやり取りを含めます。';

  @override
  String get failRetries => '失敗時の再試行';

  @override
  String get failRetriesDesc => 'リクエストに失敗したときの再試行回数';

  @override
  String get refusalRetries => '拒否時の再試行';

  @override
  String get refusalRetriesDesc => '拒否と判定した場合の再試行回数';

  @override
  String get refusalKeywords => '拒否を検出するキーワード';

  @override
  String get refusalKeywordsDesc => 'これらの語句で拒否を検出します';

  @override
  String get addRefusalKeyword => 'キーワードを追加。複数の場合はカンマで区切ります';

  @override
  String get restoreDefaultKeywordsQ => 'デフォルトのキーワードに戻しますか？';

  @override
  String get restoreDefaultKeywordsBody => '追加または削除したキーワードを初期状態に戻します';

  @override
  String keywordsN(int n) {
    return '$n 件';
  }

  @override
  String get settingLibrary => 'ライブラリ';

  @override
  String get ocPlaceholder => 'OC プレースホルダー';

  @override
  String get ocPlaceholderDesc =>
      'AI には OC の代わりにプレースホルダーを渡し、生成時に元に戻します。キャラクターの外見を編集する場合はオフにしてください。';

  @override
  String get modelUnsupported => '未対応のモデル';

  @override
  String get settingRules => 'ルール';

  @override
  String get rulePresetsDesc => 'プロンプトの作成に使用するルール';

  @override
  String get settingDebug => 'デバッグ';

  @override
  String get exportChatLog => '会話ログを書き出す';

  @override
  String get exportChatLogDesc => 'この会話で AI に送信した内容と各応答';

  @override
  String get chatEmpty => '会話が空です';

  @override
  String get chatLogExported => '会話ログを書き出しました';

  @override
  String get adjustThinkDepth => 'モデルの思考レベルを調整';

  @override
  String get thinkDepthNote => '思考レベルの調整に対応しているかは、モデルとプロバイダーのドキュメントを確認してください。';

  @override
  String naiStatusLine(String state) {
    return 'NovelAI 公式：画像生成は$state';
  }

  @override
  String get naiStateDown => 'サービス停止';

  @override
  String get naiStatePartial => '一部停止';

  @override
  String get naiStateDegraded => 'パフォーマンス低下';

  @override
  String get naiStateMaintenance => 'メンテナンス中';

  @override
  String get naiStateSecurity => 'セキュリティインシデント';

  @override
  String get naiStateIssue => '異常';

  @override
  String get naiStatusDetails => '詳細';

  @override
  String get desktopDriveImportConfig => 'デスクトップ用 OAuth クライアント設定をインポート';

  @override
  String get desktopDriveConfigSaved => 'デスクトップ用クライアント設定を保存しました';

  @override
  String get desktopDriveConfigInvalid =>
      'Google Cloud からエクスポートしたデスクトップアプリ用 OAuth クライアントの JSON を選択してください。';

  @override
  String get desktopDriveDisconnectFirst => 'アカウント連携を解除すると変更できます';

  @override
  String get desktopPreviousImage => '前の画像';

  @override
  String get desktopPreviousImageLabel => '前の画像 (←)';

  @override
  String get desktopPreviousImageLabelLabel => '前の画像（←）';

  @override
  String get desktopNextImage => '次の画像';

  @override
  String get desktopNextImageLabel => '次の画像 (→)';

  @override
  String get desktopNextImageLabelLabel => '次の画像（→）';

  @override
  String get desktopClearTagFilter => 'タグで絞り込まない';

  @override
  String get desktopClearMetadataOnly => 'メタデータのみ削除';

  @override
  String get desktopImagesWereKeptBecauseGenerationIsStillRunning =>
      '生成中のタスクがあるため、作品をすべて残しました';

  @override
  String get desktopChooseFromHistory => '履歴から選択';

  @override
  String get desktopImageDetails => '作品情報';

  @override
  String get desktopGettingStarted => '使い方ガイド';

  @override
  String get desktopCloseEsc => '閉じる (Esc)';

  @override
  String get desktopWriteMetadataAndExport => 'メタデータを書き込んで書き出す';

  @override
  String get desktopSwitchGallery => 'ギャラリーを切り替え';

  @override
  String get desktopCreateAResultsSubfolderRecommended => '結果用のサブフォルダーを作成（推奨）';

  @override
  String get desktopDeleteCurrentCanvas => '現在のキャンバスを削除';

  @override
  String get desktopRefreshImages => '画像一覧を更新';

  @override
  String get desktopCouldNotLoadModelsClickToRetry => 'モデル一覧を読み込めません。クリックして再試行';

  @override
  String get desktopSingleImage => '単一画像';

  @override
  String get desktopCancelProcessing => '処理をキャンセル';

  @override
  String get desktopRightSidebar => '右サイドバー';

  @override
  String get desktopScrollTagsRight => '右へスクロールしてタグを表示';

  @override
  String get desktopScrollTagsLeft => '左へスクロールしてタグを表示';

  @override
  String get desktopCouldNotDecodeImage => '画像をデコードできませんでした';

  @override
  String get desktopCopyTo => 'コピー先';

  @override
  String get desktopDuplicateCurrentCanvas => '現在のキャンバスを複製';

  @override
  String get desktopCopySeed => 'シードをコピー';

  @override
  String get desktopOpenFullScreenPromptEditor => 'プロンプトを大画面で編集';

  @override
  String get desktopViewDetailsAndImport => '詳細を表示してインポート';

  @override
  String get desktopExportAPNGCopyAndKeepTheOriginal =>
      'PNG のコピーを書き出します。元の画像は保持されます。';

  @override
  String get desktopExportPNGCopiesDuplicateFilenamesAreNumberedAutomatically =>
      'PNG のコピーを書き出します。同名ファイルには自動で連番を付けます。';

  @override
  String get desktopLeftSidebar => '左サイドバー';

  @override
  String get desktopCanvasDeleted => 'キャンバスを削除しました';

  @override
  String get desktopExportedFiles => '書き出したファイル';

  @override
  String get desktopAuthorized => '認証済み';

  @override
  String get desktopImageSettingsReloaded => '画像の生成設定を再読み込みしました';

  @override
  String get desktopNewImagesAreSavedToTheGalleryYou =>
      'このギャラリーで作品を閲覧し、新しい画像もここに保存します。';

  @override
  String get desktopOpenOutputFolder => '出力フォルダーを開く';

  @override
  String get desktopExtensions => '拡張機能';

  @override
  String get desktopBatchProcessing => '一括処理';

  @override
  String get desktopFilterByTag => 'タグで絞り込み';

  @override
  String get desktopSearchGalleries => 'ギャラリー名を検索…';

  @override
  String get desktopSearchTags => 'タグを検索…';

  @override
  String get desktopNewGallery => 'ギャラリーを作成';

  @override
  String get desktopNewCanvasCtrlShiftN => '新規キャンバス (Ctrl+Shift+N)';

  @override
  String get desktopCouldNotLoadTheImageItsFileMay =>
      '画像を読み込めませんでした。ファイルの場所を確認してください。';

  @override
  String get desktopMoreSettings => '詳細設定';

  @override
  String get desktopViewAndEditMetadata => 'メタデータを表示・編集';

  @override
  String get desktopLoadingEndpoints => 'API 設定を読み込み中…';

  @override
  String get desktopPositivePrompt => 'ポジティブプロンプト';

  @override
  String get desktopNoMatchingTags => '一致するタグがありません';

  @override
  String get desktopNoMatchingGalleries => '条件に合うギャラリーがありません';

  @override
  String get desktopClearAllImages => '作品をすべて消去しますか？';

  @override
  String get desktopClearSearch => '検索をリセット';

  @override
  String get desktopRemoveMetadataAndExport => 'メタデータを削除して書き出す';

  @override
  String get desktopClearSearchLabel => '検索をクリア';

  @override
  String get desktopClickToCopyOrDragToAnotherApp => 'クリックで画像をコピー、ドラッグで他のアプリへ';

  @override
  String get desktopGenerateWithABotAccount => 'Bot アカウントで生成';

  @override
  String get desktopCanvasesAndReferences => 'キャンバスと参照画像';

  @override
  String get desktopCanvasHistory => 'キャンバス履歴';

  @override
  String get desktopConnectWithANovelAIToken => 'NovelAI トークンで直接接続';

  @override
  String get desktopGotIt => 'OK';

  @override
  String get desktopPreviewCardSizesAndAspectRatiosImportImages =>
      'サンプルでカードの大きさと縦横比を確認できます。素材をインポートすると自分の画像が表示されます。';

  @override
  String get desktopRemoveThisCanvasAndItsSettingsGeneratedImages =>
      'このキャンバスのプロンプトとパラメーターを削除します。生成済みの画像は残ります。';

  @override
  String get desktopYouCanAddATokenOrACustom =>
      '後から「マイページ → アカウントと接続」で公式トークンやサードパーティー API を追加できます。';

  @override
  String get desktopFinishInpaintingToSwitchGalleries =>
      '再描画を終了するとギャラリーを切り替えられます';

  @override
  String get desktopEditEndpoints => 'API 設定を編集';

  @override
  String get desktopCustomCover => 'カスタムカバー';

  @override
  String get desktopSettingsCategories => '設定カテゴリー';

  @override
  String get desktopSetupComplete => '設定完了';

  @override
  String get desktopWaitForGenerationToFinishBeforeDeletingThis =>
      'このギャラリーで生成中のタスクがあります。完了後に削除してください';

  @override
  String get desktopCheckTheHighlightedGenerationSettings =>
      '強調表示された生成設定を確認してください';

  @override
  String get desktopReadAndEditGenerationSettingsThenExportThe =>
      '生成パラメーターを読み込み・編集して、処理後の画像をエクスポート';

  @override
  String get desktopCouldNotReadEndpointsClickToReload =>
      'API 設定を読み込めません。再読み込みしてください';

  @override
  String get desktopAccountsCreationPreferencesAndAppSettings =>
      'アカウント、作成時の設定、アプリ設定';

  @override
  String get desktopBack => '戻る';

  @override
  String get desktopFitToWindow => 'ウィンドウに合わせる';

  @override
  String get desktopChooseGallery => 'ギャラリーを選択';

  @override
  String get desktopReloadMetadata => 'メタデータを再読み込み';

  @override
  String get desktopBotAccountsRequireAnInvitationYouCanAlso =>
      '先に Bot の認証が必要です。現在は招待制です。招待がない場合は直接接続用トークンをお使いください';

  @override
  String get desktopAccountsAndServices => 'アカウントとサービス';

  @override
  String get desktopCreationPreferences => '作成時の設定';

  @override
  String get desktopApplication => 'アプリ';

  @override
  String get desktopNetworkAndProxy => 'ネットワークとプロキシ';

  @override
  String get desktopBackupAndImport => 'バックアップとインポート';

  @override
  String get desktopAppearanceAndExperience => '外観と操作';

  @override
  String get desktopAboutPlana => 'Plana について';

  @override
  String get desktopReloadEndpoints => 'API 設定を再読み込み';

  @override
  String get desktopRemoveReference => '参照画像を外す';

  @override
  String get desktopEachCanvasKeepsItsOwnPromptsCharactersPresets =>
      'キャンバスごとにプロンプト、キャラクター、プリセット、サンプリング設定を保存します。\n\nVibe、精密参照、i2i、再描画、LoRA はキャンバス間で共通です。';

  @override
  String get skipStep => 'スキップ';

  @override
  String get desktopCreationControls => '生成パラメーター';

  @override
  String get desktopRightPanelTabs => 'アシスタント・インスピレーション・コーデックス';

  @override
  String get desktopImagesAndHistory => '画像と履歴';

  @override
  String get desktopExpandLeft => '左サイドバーを開く';

  @override
  String get desktopCollapseLeft => '左サイドバーを閉じる';

  @override
  String get desktopExpandRight => '右サイドバーを開く';

  @override
  String get desktopCollapseRight => '右サイドバーを閉じる';

  @override
  String get desktopAllImages => 'すべての作品';

  @override
  String desktopGalleryCount(int count) {
    return 'ギャラリー $count 件';
  }

  @override
  String desktopImageCount(int count) {
    return '作品 $count 枚';
  }

  @override
  String get desktopCouldNotDragThisImageTryAgainOr =>
      'この画像をドラッグできません。再試行するか、画像をコピーしてください';

  @override
  String get desktopTips => '💡 使い方のヒント';

  @override
  String get desktopCouldNotQueueThisMessageYourDraftAnd =>
      'メッセージをキューに追加できませんでした。下書きと添付画像は保持されています。';

  @override
  String get desktopCouldNotReadTheImageSelectItAgain =>
      '画像を読み込めませんでした。もう一度選択してください。';

  @override
  String get desktopCouldNotLoadTheOriginalImageFromHistory =>
      '履歴から元画像を読み込めませんでした。';

  @override
  String get desktopCouldNotAddTheOriginalImageFromHistory =>
      '履歴から元画像を追加できませんでした。';

  @override
  String get desktopTheClipboardHasNoImage => 'クリップボードに画像がありません';

  @override
  String get desktopAddImagesToChat => '会話に画像を追加';

  @override
  String get desktopTemporaryChatsDisappearWhenYouLeaveImageJobs =>
      '一時チャットは閉じると消えます。画像生成タスクは継続します。';

  @override
  String get desktopFinishAddingOrRemovingTheAttachmentsInYour =>
      '下書きの添付画像の変更を完了してください。';

  @override
  String get desktopThisChatIsExcludedFromConversationHistory =>
      'この会話は履歴に追加されません。';

  @override
  String get desktopTemporaryChat => '一時チャット';

  @override
  String get desktopAddOneOrMoreImages => '画像を1枚以上追加';

  @override
  String get desktopOlderServersCombineMultipleImagesIntoANumbered =>
      '旧サーバーでは複数の画像を番号付きの1枚の画像にまとめます。';

  @override
  String get desktopChooseAModelEndpointFirst => '先にモデルの接続先を選択してください。';

  @override
  String get desktopWithoutBotAuthorizationChooseAnAvailableFreeModel =>
      'Bot を認証しない場合は、利用可能な無料モデルを選択してください。';

  @override
  String get desktopAuthorizeBot => 'Bot を認証';

  @override
  String get desktopEditMessage => 'メッセージを編集';

  @override
  String get desktopMessageActions => 'メッセージの操作';

  @override
  String get desktopScrollToBottom => '末尾に戻る';

  @override
  String get desktopChatNavigation => '会話ナビゲーション';

  @override
  String get desktopEnterAnAPIKeyToLoadModels => 'モデル一覧を取得するには API キーを入力してください';

  @override
  String get desktopNoModelConfigured => 'モデルを入力してください';

  @override
  String get desktopClearConversationHistory => '会話履歴を消去';

  @override
  String get desktopSearchConversations => '会話を検索';

  @override
  String get desktopConversationActions => '会話の操作';

  @override
  String get desktopRenameConversation => '会話名を変更';

  @override
  String get desktopConversationName => '会話名';

  @override
  String get desktopOpenFullImage => '拡大表示';

  @override
  String get desktopCopyImage => '画像をコピー';

  @override
  String get desktopTheOriginalImageIsTemporarilyUnavailable => '元画像を読み込めません';

  @override
  String get desktopAIAssistantImage => 'AI アシスタントの画像';

  @override
  String get desktopImageTemporarilyUnavailable => '画像を読み込めません';

  @override
  String get desktopViewOriginal => '元画像を表示';

  @override
  String get desktopChatAndCreationPreferences => '会話と作成の設定';

  @override
  String get desktopCloseAssistantSettings => 'アシスタント設定を閉じる';

  @override
  String get desktopPasteFromClipboard => 'クリップボードから貼り付け';

  @override
  String get desktopPlainTextIsOnAutomaticImportAndGeneration =>
      'テキスト表示中のため、自動インポートと自動生成は停止しています。';

  @override
  String get desktopSourcesUsedToLookUpArtistPromptsAnd =>
      '画風プロンプトやキャラクターの検索に使う資料です。';

  @override
  String get desktopChangesAreSavedAutomatically => '変更は自動で保存されます。';

  @override
  String get desktopImportCharacterReferenceImages => '精密参照ライブラリにインポート';

  @override
  String get desktopSelectImagesToAddAsCharacterReferences => '画像を選んで精密参照に追加';

  @override
  String get desktopCouldNotSaveCheckFolderPermissionsAndAvailable =>
      '保存できません。フォルダーの権限と空き容量を確認してください';

  @override
  String get desktopBackToCreate => '作成に戻る';

  @override
  String get desktopDirectorTools => 'ディレクターツール';

  @override
  String get desktopInputImages => '処理待ちの画像';

  @override
  String get desktopResultAndHistoryPreview => '結果・履歴プレビュー';

  @override
  String get desktopRetrySave => '保存を再試行';

  @override
  String get desktopAddToInputImages => '処理待ちに追加';

  @override
  String get desktopPasteImage => '画像を貼り付け';

  @override
  String get desktopRemoveInputImage => '処理待ちから外す';

  @override
  String get desktopAddAsInput => '処理待ちに追加';

  @override
  String get desktopUsesYourGallerySaveSettingsJPGFillsTransparent =>
      'ギャラリーの保存設定を使用します。JPG の透明部分は白になります';

  @override
  String get desktopPaletteSize2256 => '色数 2～256';

  @override
  String get desktopAvoidOverRefining => '過度な細密化を避ける';

  @override
  String get desktopUpscaleOutput => '出力を拡大';

  @override
  String get desktopPromptOptional => 'プロンプト（任意）';

  @override
  String get desktopTheResultIsStillInMemoryFreeSome =>
      '保存できませんでした。結果はメモリにあります。空き容量を確保し、保存を再試行してください。';

  @override
  String get desktopConversionFinishedRetrySavingTheResultWithoutRunning =>
      '変換は完了しましたが、保存できませんでした。保存を再試行できます。再変換は不要です。';

  @override
  String get desktopClickTextToEditItTheControlsBelow =>
      'テキストをクリックして編集できます。下の操作はブロック全体に適用されます。';

  @override
  String get desktopFavoriteTag => 'お気に入りタグ';

  @override
  String get desktopRemoveFromFavorites => 'お気に入りから外す';

  @override
  String get desktopRemovedFromFavorites => 'お気に入りから外しました';

  @override
  String get desktopMediumUsesAFixedNegativePresetYourOriginal =>
      'Medium では固定の負プロンプトを使用します。元の負プロンプトは保存されています。';

  @override
  String get desktopSwitchPreset => 'プリセットを切り替え';

  @override
  String get desktopUseThisImageAsTheCover => 'この画像をカバーに使う';

  @override
  String get desktopChooseFromThisGallery => 'このギャラリーから選択';

  @override
  String get desktopThisGalleryHasNoImagesYet => 'このギャラリーにはまだ作品がありません';

  @override
  String get desktopChooseFromHistoryLabel => '履歴から選択';

  @override
  String get desktopNoImagesInHistoryYet => '履歴に作品がありません';

  @override
  String get desktopUploadAnImageFromDisk => '端末から画像をアップロード';

  @override
  String get desktopRestoreAutomaticCover => '自動カバーに戻す';

  @override
  String get desktopAutomaticCoverRestored => '自動カバーに戻しました';

  @override
  String get desktopCoverUpdated => 'カバーを更新しました';

  @override
  String get desktopAdjustCover => 'カバーを調整';

  @override
  String get desktopHorizontalPosition => '水平位置';

  @override
  String get desktopVerticalPosition => '垂直位置';

  @override
  String get desktopOrganizeIntoGalleries => 'ギャラリーに整理';

  @override
  String get desktopRemoveFromWhichGalleries => '移動元のギャラリー';

  @override
  String get desktopOnlyMoveImagesFromTheSelectedSourceGalleries =>
      '選択したギャラリーに属する画像だけを移動します。他の所属先はそのままです';

  @override
  String get desktopTheseImagesHaveNoGalleryYetUseAdd =>
      'これらの画像はどのギャラリーにも属していません。「追加」を使用してください';

  @override
  String get desktopKeepMembershipsInOtherGalleries => '他のギャラリーにも引き続き表示されます';

  @override
  String get desktopCreateAGalleryFirst => '先にギャラリーを作成してください';

  @override
  String get desktopBrowse => '閲覧';

  @override
  String get desktopNewImages => '新しい画像';

  @override
  String get desktopGalleryName => 'ギャラリー名';

  @override
  String get desktopImagesRemainInAllImagesAndAnyOther =>
      'このギャラリーを削除します。画像は「すべての作品」と他の所属ギャラリーに残ります。';

  @override
  String get desktopDeleteGallery => 'ギャラリーを削除';

  @override
  String get desktopChooseFromThisGalleryLabel => 'このギャラリーから選択';

  @override
  String get desktopChooseFromAllImages => 'すべての作品から選択';

  @override
  String get desktopChooseFromDevicePhotos => '端末の写真から選択';

  @override
  String get desktopSetAsGalleryCover => 'ギャラリーのカバーに設定';

  @override
  String get desktopAddFromAllImages => 'すべての作品から追加';

  @override
  String get desktopChangeCover => 'カバーを変更';

  @override
  String get desktopAlsoSaveNewImagesHere => '新しい画像もここに保存';

  @override
  String get desktopFinishEditingToSwitchGalleries => '編集を終了するとギャラリーを切り替えられます';

  @override
  String get desktopSearchPrompts => 'プロンプトを検索';

  @override
  String get desktopNoPhotosMatchTheseFilters => '条件に合う写真がありません';

  @override
  String get desktopImagePreview => '画像プレビュー';

  @override
  String get desktopThisImageIsTemporarilyUnavailable => 'この画像を読み込めません';

  @override
  String get desktopCreateAnotherGalleryFirst =>
      '他のギャラリーがありません。新しいギャラリーを作成できます';

  @override
  String get desktopSwitchToTheImageSGallery => '画像の所属ギャラリーに切り替え';

  @override
  String get desktopChooseAGalleryOrKeepUsingTheCurrent =>
      'ギャラリーを選択。未選択の場合は現在のギャラリーを使用します';

  @override
  String get desktopAlsoSaveNewImagesToThisGallery => '新しい画像もこのギャラリーに保存';

  @override
  String get desktopBrowseGallery => 'ギャラリーを閲覧';

  @override
  String get desktopReadyToCreate => 'インスピレーションを待っています';

  @override
  String get desktopEnterAPromptToCreateYourFirstImage =>
      'プロンプトを書いて最初の作品を作りましょう';

  @override
  String get desktopChooseOrCreateAGallery => 'ギャラリーを選択・作成';

  @override
  String get desktopSaveNewImagesHere => '新しい画像をここに保存';

  @override
  String get desktopCouldNotPrepareTheImageForCopyingTry =>
      'コピーする画像を準備できません。もう一度お試しください';

  @override
  String get desktopConfirmExport => 'エクスポートを確認';

  @override
  String get desktopConfirmAndExport => 'エクスポートして実行';

  @override
  String get desktopExportImages => '画像を書き出す';

  @override
  String get desktopExportFolder => 'エクスポート先のフォルダー';

  @override
  String get desktopChooseASaveLocation => '保存先を選択';

  @override
  String get desktopCreateSubfolder => 'サブフォルダーを作成';

  @override
  String get desktopAfterExport => 'エクスポート後';

  @override
  String get desktopAllImagesIsTheDefaultGalleryThisAction =>
      '「すべての作品」は常に残る基本ギャラリーです。ここでは画像のみを消去します。';

  @override
  String get desktopItemsMovedToTrashCanBeRestoredFor =>
      'ごみ箱では 30 日間保存され、その間は復元や取り消しができます。';

  @override
  String get desktopQuickBrowseAndBatchExport => 'クイックビューと一括エクスポート';

  @override
  String get desktopCloseQuickBrowse => 'クイックビューを閉じる';

  @override
  String get desktopSearchPromptsSeedsOrImageIDs => 'プロンプト、シード、画像番号を検索…';

  @override
  String get desktopClearFilters => '絞り込みを解除';

  @override
  String get desktopSomeOlderImagesAreStillInTheirOriginal =>
      '一部の古い作品を移行できなかったため、元のフォルダーに残しています。ギャラリー履歴は引き続き利用できます';

  @override
  String get desktopOpeningTheImagesFolderTimedOutTryAgain =>
      '作品フォルダーを開く処理がタイムアウトしました。後でもう一度お試しください';

  @override
  String get desktopEnterDate => '日付を入力';

  @override
  String get desktopChooseADateRangeIncludingTheEndDate => '終了日を含む期間を選択してください';

  @override
  String get desktopCloseCalendar => 'カレンダーを閉じる';

  @override
  String get desktopPermanentlyDeleteTheOriginalsGenerationSettingsAndApp =>
      '元画像、生成パラメーター、アプリが管理する作品ファイルを完全に削除します。この操作は取り消せません。';

  @override
  String get desktopCleanupIsIncompleteCheckYourDiskAndTry =>
      'クリーンアップが完了していません。ディスクを確認して再試行してください';

  @override
  String get desktopCouldNotSaveFavoritesCheckYourDiskAnd =>
      'お気に入りの変更を保存できませんでした。ディスクを確認して再試行してください';

  @override
  String get desktopTrashPreview => 'ごみ箱のプレビュー';

  @override
  String get desktopBackToGallery => 'ギャラリーに戻る';

  @override
  String get desktopTrashIsEmpty => 'ごみ箱は空です';

  @override
  String get desktopCouldNotReadImage => '画像を読み込めません';

  @override
  String get desktopImportIntoCreate => '作成画面にインポート';

  @override
  String get desktopOriginal => '以前の画像';

  @override
  String get desktopSaveToTheSelectedFolderRightClickOr =>
      '指定フォルダーに保存。右クリックまたは長押しで保存設定を開く';

  @override
  String get desktopFolder => 'フォルダー';

  @override
  String get desktopCurrentImageSetAsTheBaseImage => '現在の画像をベース画像に設定しました';

  @override
  String get desktopHoldToSeeTheMaskedAreaBeforeInpainting =>
      '押している間は再描画前のマスク範囲を表示し、離すと結果に戻ります';

  @override
  String get desktopHoldToSeeTheOriginalInpaintArea => '押している間は以前の再描画範囲を表示';

  @override
  String get desktopNoOriginalInpaintDataIsAvailableForThis =>
      'この作品には再描画前のデータがありません';

  @override
  String get desktopCouldNotReadThisImageSOriginalInpaint => '再描画前のデータを読み込めません';

  @override
  String get desktopInvalidImageDimensions => '画像サイズが無効です';

  @override
  String get desktopImageSaved => '作品を保存しました';

  @override
  String get desktopImageResolution => '画像の解像度';

  @override
  String get desktopApplyAndCopySeed => 'シードを適用してコピー';

  @override
  String get desktopImportPresetsJSON => 'プリセットをインポート（JSON）';

  @override
  String get desktopClosePresets => 'プリセットのウィンドウを閉じる';

  @override
  String get desktopNaturalLanguage => '自然言語';

  @override
  String get desktopAdded => '適用済み';

  @override
  String get desktopOptionalInstructionsEGEmphasizeTheRainSoaked =>
      '追加の要望（任意） 例：雨に濡れた質感を強調';

  @override
  String get desktopWritingWithAI => 'AI が文章を作成中…';

  @override
  String get desktopClickToAddOrRemoveFromThePositive =>
      'クリックでポジティブプロンプトに追加・削除';

  @override
  String get desktopRewriteFromAnotherAngle => '別の視点から書き直す';

  @override
  String get desktopClearResultsAndKeepSentencesAlreadyInThe =>
      '結果をクリア（適用済みの文章は残ります）';

  @override
  String get desktopMyNAI5Quota => '自分の NAI 5 利用枠';

  @override
  String get desktopIneligible => '対象外';

  @override
  String get desktopCouldNotSaveThisSettingTryAgainLater =>
      '設定できませんでした。後でもう一度お試しください';

  @override
  String get desktopRelayGeneration => 'リレー経由で生成';

  @override
  String get desktopTemporarilyUnavailable => '現在利用できません';

  @override
  String get desktopCouldNotLoadCanvasHistoryTheOriginalHistory =>
      'キャンバス履歴を読み込めませんでした。元の記録は残っています';

  @override
  String get desktopCouldNotLoadTheHistoryOrReferencesThe =>
      '履歴または参照画像を読み込めず、現在のキャンバスを置き換えられませんでした';

  @override
  String get desktopAddCharacterReference => '精密参照に追加';

  @override
  String get desktopDisabled => '無効';

  @override
  String get desktopDoubleClickToEnlarge => 'ダブルクリックで拡大';

  @override
  String get desktopUpscaleFactor => '拡大率（Scale）';

  @override
  String get desktopUpscalingMethod => '拡大方法';

  @override
  String get desktopUpscaleThenInpaint => '超解像の後に再描画';

  @override
  String get desktopInpaintDirectly => '直接再描画';

  @override
  String get desktopUpscaleModel => '超解像モデル';

  @override
  String get desktopDenoisingStrength => '再描画の強さ（Denoise）';

  @override
  String get desktopHiresSteps => '2 段階目のステップ数（Hires Steps）';

  @override
  String get desktopUseAsImageToImageInput => 'i2i のベース画像に使う';

  @override
  String get desktopReplaced => '置換済み';

  @override
  String get desktopOptionalInstructionsEGUseWarmEveningLight =>
      '追加の要望（任意） 例：夕暮れの暖かい光に変更';

  @override
  String get desktopAIIsRevising => 'AI が整理中…';

  @override
  String get desktopReviseAgain => 'もう一度整理';

  @override
  String get desktopClearTheResultAndKeepTheTextIn => '結果をクリア（プロンプト欄の内容は残ります）';

  @override
  String get desktopRestorePreviousPrompt => '置換前に戻す';

  @override
  String get desktopReplacePositivePrompt => 'ポジティブプロンプトを置換';

  @override
  String get desktopStyleReference => 'スタイル参照';

  @override
  String get desktopSwitchToTurbo => 'Turbo に切り替え';

  @override
  String get desktopAddStyleReference => 'スタイル参照に追加';

  @override
  String get desktopCustomImageCount => '枚数を指定';

  @override
  String get desktopSaveAsLoRAStack => 'LoRA スタックとして保存';

  @override
  String get desktopLoRAManager => 'LoRA マネージャー';

  @override
  String get desktopWeight => '重み（Weight）';

  @override
  String get desktopThisLoRAHasNoTrainedTextEncoderCLIP =>
      'この LoRA はテキストエンコーダーで学習されていないため、CLIP 強度は適用されません';

  @override
  String get desktopLinkCLIPToWeight => 'CLIP を重みに連動';

  @override
  String get desktopCLIPStrength => 'CLIP の強度';

  @override
  String get desktopTriggerWordsClickToAddOrRemoveFrom =>
      'トリガーワード · クリックでポジティブプロンプトに追加・削除';

  @override
  String get desktopDisabledLabel => '無効';

  @override
  String get desktopClosePreview => 'プレビューを閉じる';

  @override
  String get desktopLoadingImage => '画像を読み込み中…';

  @override
  String get desktopScrollToZoomDragToPanDoubleClick =>
      'ホイールでズーム、ドラッグで移動、ダブルクリックでリセットまたは拡大、Esc で閉じる';

  @override
  String get desktopComputeAndCosts => '計算リソースと料金';

  @override
  String get desktopAnimaAndKrea2ShareAnInstance =>
      'Anima と Krea 2 は同じインスタンスを共有します';

  @override
  String get desktopSharedQueue => '共有キュー';

  @override
  String get desktopNoCharge => '無料';

  @override
  String get desktopTheFreePublicComputePoolCanBeSlow =>
      '無料の共有計算リソースです。稼働状況は変動し、生成に時間がかかります。';

  @override
  String get desktopShutDownWhenIdle => 'アイドル時に自動シャットダウン';

  @override
  String get desktopInstances => '台数';

  @override
  String get desktopStopThisInstance => 'このインスタンスを停止';

  @override
  String get desktopShutDown => 'シャットダウン';

  @override
  String get desktopStopThisInstanceOnly => 'この 1 台のみ停止';

  @override
  String get desktopTheInstanceWasAutomaticallyRemovedThereWasNo =>
      'インスタンスは自動的に破棄されました。料金は発生していません。';

  @override
  String get desktopDedicatedInstancesRequireBotAuthorizationConnectInProfile =>
      '専用インスタンスには Bot 認証が必要です。「マイページ → アカウントと接続」で認証できます。';

  @override
  String get desktopCouldNotSaveTheSizePresetCheckYour =>
      'サイズプリセットを保存できません。ディスクを確認して再試行してください';

  @override
  String get desktopCouldNotSaveTheDeletionCheckYourDisk =>
      '削除を保存できません。ディスクを確認して再試行してください';

  @override
  String get desktopSaveSizePreset => 'サイズプリセットを保存';

  @override
  String get desktopFreeTier105MPOpusCoversA =>
      '無料枠（1.05 MP 以下）：Opus は 28 ステップ以下で 1 枚ずつ無料。より大きな画像は枚数に応じて Anlas を消費します。';

  @override
  String get desktopEnterWidthAndHeightDecimalsAreTruncatedAnd =>
      '幅と高さを手入力できます。小数点以下は切り捨て、サイズは自動で 64 ピクセル単位になります。';

  @override
  String get desktopDeleteSizePreset => 'サイズプリセットを削除';

  @override
  String get desktopGenerationTier => '生成品質';

  @override
  String get desktopMedium14FixedStepsEulerAncestral =>
      'Medium · 14 ステップ固定 · Euler Ancestral';

  @override
  String get desktopAuthorizeYourBotAccountInProfileUnderAccounts =>
      '「マイページ → アカウントと接続」で Bot を認証すると切り替えられます';

  @override
  String get desktopAddVibeReference => 'Vibe 参照に追加';

  @override
  String get desktopExtractPrompt => '画像からプロンプトを推定';

  @override
  String get desktopExtractedPrompt => '推定結果';

  @override
  String get desktopClaiming => '取得中…';

  @override
  String get desktopPromptImportMode => 'プロンプトのインポート方法';

  @override
  String get desktopAIImageCaptioning => 'AI でプロンプトを推定';

  @override
  String get desktopChooseACaptioningModel => '推定モデルを選択';

  @override
  String get desktopExtractingPrompt => '推定中です。しばらくお待ちください…';

  @override
  String get desktopExtractPromptLabel => '推定を開始';

  @override
  String get desktopAddPixelsAroundTheCurrentCanvas => '現在のキャンバスの周囲にピクセルを追加';

  @override
  String get desktopExtendCanvas => 'キャンバスを拡張';

  @override
  String get desktopThisImageIsTooSmallForAFocused => '画像が小さすぎて再描画範囲を選択できません';

  @override
  String get desktopFullImageMask => '画像全体をマスク';

  @override
  String get desktopContextMargin => 'コンテキストの余白';

  @override
  String get desktopExtendEdges => '端を拡張';

  @override
  String get desktopLoadingPreview => 'プレビューを読み込み中…';

  @override
  String get desktopCouldNotDownloadTheOriginalCheckYourConnection =>
      '元画像をダウンロードできません。ネットワークを確認してください';

  @override
  String get desktopCouldNotSaveTheRandomDrawTryAgain =>
      '抽選結果を保存できません。もう一度お試しください';

  @override
  String get desktopDeleteDrawHistory => '抽選履歴を削除しますか？';

  @override
  String get desktopCouldNotDeleteHistoryTryAgain => '履歴を削除できません。もう一度お試しください';

  @override
  String get desktopBackToCodex => 'コーデックスの閲覧に戻る';

  @override
  String get desktopDrawAtRandom => 'ランダム抽選';

  @override
  String get desktopDeleteHistory => '履歴を削除';

  @override
  String get desktopCouldNotLoadDrawHistoryClickToRetry =>
      '抽選履歴を読み込めません。クリックして再試行';

  @override
  String get desktopNoDrawsYetDrawsWillAppearHereIn =>
      '抽選履歴はまだありません\n抽選結果は時系列でここに保存されます';

  @override
  String get desktopFavoritesAreFull => 'お気に入りがいっぱいです';

  @override
  String get desktopPreviousEntry => '前の項目';

  @override
  String get desktopNextEntry => '次の項目';

  @override
  String get desktopPreviousExample => '前のサンプル画像';

  @override
  String get desktopNextExample => '次のサンプル画像';

  @override
  String get desktopImportIntoANewSection => 'セクションを作成してインポート';

  @override
  String get desktopAppendedToTheMainPrompt => 'メインプロンプトに追加しました';

  @override
  String get desktopSearchCodicesByNameOrAuthor => 'コーデックス名・作者を検索…';

  @override
  String get desktopClearCodexSearch => 'コーデックスの検索をクリア';

  @override
  String get desktopNoMatchingCodices => '一致するコーデックスがありません';

  @override
  String get desktopRandomInspiration => 'ランダムインスピレーション';

  @override
  String get codexAllEntries => 'すべての項目';

  @override
  String get desktopBrowseCategories => 'カテゴリーを閲覧';

  @override
  String get desktopCouldNotSaveThePreviewSampleTryAgain =>
      'プレビュー用サンプルを保存できません。もう一度お試しください';

  @override
  String get desktopSearchNamesTagsOrPrompts => '名前・タグ・プロンプトを検索…';

  @override
  String get desktopAddPreviewSample => 'プレビュー用サンプルを追加';

  @override
  String get desktopDataBackup => 'データのバックアップ';

  @override
  String get desktopRefreshPublicLibrary => '公開ライブラリを更新';

  @override
  String get desktopManageCategories => 'カテゴリーを管理';

  @override
  String get desktopOnline => 'オンライン';

  @override
  String get desktopSwitchCategory => 'カテゴリーを切り替え';

  @override
  String get desktopMainPrompt => 'メインプロンプト';

  @override
  String get desktopAddCharacter => 'キャラクターに追加';

  @override
  String get desktopBatchActionsOrRightClickACard => '一括操作（カードの右クリックも可）';

  @override
  String get desktopMoreActions => 'その他の操作';

  @override
  String get desktopClickToShowOriginal => 'クリックして元画像を表示';

  @override
  String get desktopViewDetails => '詳細を表示';

  @override
  String get desktopPublishingRequiresBotAuthorization => '公開するには Bot 認証が必要です';

  @override
  String get desktopAddAPreviewImageBeforePublishing =>
      '公開するにはプレビュー画像が 1 枚必要です';

  @override
  String get desktopPublishedToThePublicLibrary => '公開ライブラリに公開しました';

  @override
  String get desktopSyncRequiresBotAuthorization => '同期するには Bot 認証が必要です';

  @override
  String get desktopSavedAndSynced => '保存して同期しました';

  @override
  String tagSavedLocallySyncFailed(String reason) {
    return 'この端末に保存しました。公開ライブラリとの同期に失敗しました（$reason）。';
  }

  @override
  String get desktopSavedAsALocalCopy => 'ローカルコピーを保存しました';

  @override
  String get desktopUnpublishFromThePublicLibrary => '公開ライブラリから取り下げる';

  @override
  String get desktopBotAuthorizationRequired => 'Bot 認証が必要です';

  @override
  String get desktopUnpublishedTheLocalCopyIsSaved => '公開を取り下げました。ローカル版は残ります';

  @override
  String get desktopTransferOwnership => '所有権を譲渡';

  @override
  String get desktopNewOwnerIDQQNumber => '新しい所有者の ID（QQ 番号）';

  @override
  String get desktopConfirmTransfer => '譲渡を確定';

  @override
  String get desktopOwnershipTransferred => '譲渡しました';

  @override
  String get desktopPublished => '公開済み';

  @override
  String get desktopCloseEditor => 'エディターを閉じる';

  @override
  String get desktopCompleteTheRequiredFieldsMarkedInRed =>
      '赤で表示されている必須項目を入力してください';

  @override
  String get desktopRequired => '必須';

  @override
  String get desktopImportPreviewImage => 'プレビュー画像をインポート';

  @override
  String get desktopCover => 'カバー';

  @override
  String get desktopReplaceThisPreview => 'このプレビュー画像を差し替え';

  @override
  String get desktopOfferToApplyTheseSettingsWhenTheStyle =>
      'この画風を使う際、モデルが一致すると設定を適用するか確認します';

  @override
  String get desktopUnpublish => '公開を取り消す';

  @override
  String get desktopTransfer => '譲渡';

  @override
  String get desktopSaveAsALocalCopy => 'ローカルコピーとして別名保存';

  @override
  String get desktopSaveLocalCopy => 'ローカルコピーとして保存';

  @override
  String get desktopSaveAndSync => '保存して同期';

  @override
  String get desktopCloseFilters => 'フィルターを閉じる';

  @override
  String get desktopDragToReorderTags => 'ドラッグでタグの順序を変更';

  @override
  String get desktopDataBackupRequiresBotAuthorization =>
      'データのバックアップには Bot 認証が必要です';

  @override
  String get desktopUploadBackup => 'バックアップをアップロードしますか？';

  @override
  String get desktopNoCloudBackupsYet => 'クラウドにバックアップはありません';

  @override
  String get desktopLocalFiles => 'ローカルファイル';

  @override
  String get desktopImportOrExportJSONByCategoryFilesAre =>
      'カテゴリー別に JSON を入出力。ウェブ版と共通です';

  @override
  String get desktopSignInWithABotAccount => 'Bot アカウントでの認証が必要です';

  @override
  String get desktopRemovedFromMyLibrary => 'マイライブラリから外しました';

  @override
  String get desktopAddedToMyLibrary => 'マイライブラリに追加しました';

  @override
  String get desktopDownloading => 'ダウンロード中…';

  @override
  String get desktopBrowseOnlineDownloads => 'オンラインでダウンロード →';

  @override
  String get desktopRetrySendingToTheGenerationServer => 'データセンターへの送信を再試行';

  @override
  String get desktopRemoveFromMyLibrary => '削除（マイライブラリから外す）';

  @override
  String get desktopUploadMyLoRASafetensors => '自分の LoRA をアップロード（.safetensors）';

  @override
  String get desktopCouldNotSaveTheUndoCheckYourDisk =>
      '取り消しを保存できません。ディスクを確認して再試行してください';

  @override
  String get desktopAnime => 'アニメ';

  @override
  String get desktopLoadMore => 'さらに読み込む';

  @override
  String get desktopInMyLibrary => 'マイライブラリに登録済み';

  @override
  String get desktopAlreadyInLibrary => 'ライブラリに登録済み';

  @override
  String get desktopTriggerWords => 'トリガーワード';

  @override
  String get desktopViewOnCivitai => 'Civitai で表示';

  @override
  String get desktopPrivate => '非公開';

  @override
  String get desktopViewSource => '出典を表示';

  @override
  String get desktopDescription => '概要';

  @override
  String get desktopLoading => '読み込み中…';

  @override
  String get desktopNoDescription => '（概要なし）';

  @override
  String get desktopCouldNotSaveTheLoRAStackCheckYour =>
      'LoRA の組み合わせを保存できません。保存データを確認して再試行してください';

  @override
  String get desktopSavingWillReplaceTheLoRAStackWithThe =>
      '同じ名前の LoRA スタックがあります。保存すると上書きします';

  @override
  String get desktopChooseASafetensorsFile => '.safetensors ファイルのみ対応しています';

  @override
  String get desktopCouldNotReadTheFileTryAnotherLocation =>
      'ファイルを読み込めません。別の場所に移して再試行してください';

  @override
  String get desktopInvalidSafetensorsFile => '有効な safetensors ファイルではありません';

  @override
  String get desktopUploadLoRA => 'LoRA をアップロード';

  @override
  String get desktopAddThisSet => 'この組み合わせを追加';

  @override
  String get desktopVisibility => '公開範囲';

  @override
  String get desktopPublic => '公開';

  @override
  String get desktopStartUpload => 'アップロードを開始';

  @override
  String get desktopChooseAgain => '選び直す';

  @override
  String get desktopStillSendingToTheGenerationServerCheckThe =>
      'データセンターに送信中です。後でマネージャーで確認してください';

  @override
  String get desktopImportWebBackup => 'ウェブ版のバックアップをインポート';

  @override
  String get desktopThisBackupContainsNoDataTheAppCan =>
      'このバックアップにはアプリに取り込めるデータがありません。';

  @override
  String get desktopEnterTheBackendURLFirst => '先にバックエンドのアドレスを入力してください';

  @override
  String get desktopBotAuthorizationComplete => 'Bot の認証が完了しました';

  @override
  String get desktopGetACodeThenCopyTheCommandAnd =>
      '認証コードを取得し、コマンドをコピーして Bot に送ると認証が完了します';

  @override
  String get desktopBackendURL => 'バックエンドのアドレス';

  @override
  String get desktopGetAuthorizationCode => '認証コードを取得';

  @override
  String get desktopCopiedPasteTheCommandIntoYourBotChat =>
      'コピーしました。Bot に貼り付けて送信してください';

  @override
  String get desktopCopyTheCommandAndSendItToThe => 'コマンドをコピーして Bot に送信';

  @override
  String get desktopCopyCommand => 'コマンドをコピー';

  @override
  String get desktopDisconnectBotAuthorization => 'Bot の認証を解除しますか？';

  @override
  String get desktopTheSessionWillBeRemovedFromThisDevice =>
      'この端末のセッションを削除します。このバックエンドで生成するには再認証してください。';

  @override
  String get desktopAuthorizationRemoved => '認証を解除しました';

  @override
  String get desktopAPIKeys => 'API キー';

  @override
  String get desktopGenerateWithYourNovelAIClientAndPayFrom =>
      'NovelAI クライアントで生成し、ウォレットから支払います。';

  @override
  String get desktopDirectToken => 'トークンで直接接続';

  @override
  String get desktopTagCompletion => 'タグ補完';

  @override
  String get desktopEnhancedCompletion => '拡張補完';

  @override
  String get desktopOfflineTagLibrary => 'オフラインタグ辞書';

  @override
  String get desktopReauthorize => '再認証';

  @override
  String get desktopDisconnect => '接続解除';

  @override
  String get desktopAuthorize => '認証する';

  @override
  String get desktopCreateKey => 'キーを作成';

  @override
  String get desktopNameOptional => '名前（任意）';

  @override
  String get desktopForExampleTheClientThatWillUseThis => '使用先のクライアント名など';

  @override
  String get desktopKeyCreated => 'キーを作成しました';

  @override
  String get desktopCopyTheKeyIntoYourClientNowThe =>
      '完全なキーを確認できるのは一度だけです。閉じる前にコピーしてクライアントに設定してください。紛失した場合は失効させて再発行してください。';

  @override
  String get desktopISavedTheKey => '保存しました';

  @override
  String get desktopRevokeKey => 'キーを失効';

  @override
  String get desktopGenerateWithYourNovelAIClient => '自分の NovelAI クライアントで画像を生成';

  @override
  String get desktopCopyAddress => 'アドレスをコピー';

  @override
  String get desktopNoKeysYet => 'キーがありません';

  @override
  String get desktopAdjustTextSizeThroughoutTheAppTheDefault =>
      'アプリ全体の文字サイズを調整します。既定値は 100% です。';

  @override
  String get desktopSetTheHorizontalAlignmentOfTheProfileContent =>
      'マイページの内容を横方向に配置します。';

  @override
  String get desktopCenter => '中央揃え';

  @override
  String get desktopLeft => '左揃え';

  @override
  String get desktopShowToolbox => 'ツールボックスを表示';

  @override
  String get desktopShowToolboxInTheTopNavigationOrAccess =>
      'オンにすると上部ナビゲーションに表示します。オフのときはマイページから開けます。';

  @override
  String get desktopCodexHoverPreview => '法典の画像をホバーで拡大';

  @override
  String get desktopCodexImageHoverHint =>
      '項目の画像に約0.4秒カーソルを合わせると拡大します。クリック、スクロール、またはカーソルを外すと閉じます。';

  @override
  String get desktopNoLocalContentToBackUp => 'バックアップできるローカルデータがありません';

  @override
  String get desktopChooseContentToBackUp => 'バックアップする内容を選択';

  @override
  String get desktopChooseContentToRestore => '復元する内容を選択';

  @override
  String get desktopCanceled => 'キャンセル済み';

  @override
  String get desktopDisconnectGoogleAccount => 'Google アカウントの連携を解除';

  @override
  String get desktopYourDriveBackupsAreRetainedReconnectTheSame =>
      'Google ドライブのバックアップは残ります。同じアカウントを再接続すると復元できます。';

  @override
  String get desktopNoBackupsInGoogleDriveYet => 'Google ドライブにバックアップはありません';

  @override
  String get desktopNoLocalContentToExport => 'エクスポートできるローカルデータがありません';

  @override
  String get desktopChooseContentToExport => 'エクスポートする内容を選択';

  @override
  String get desktopExported => 'エクスポートしました';

  @override
  String get desktopAccount => 'アカウント';

  @override
  String get desktopBackUpToGoogleDrive => 'Google ドライブにバックアップ';

  @override
  String get desktopRestoreFromGoogleDrive => 'Google ドライブから復元';

  @override
  String get desktopExportToFile => 'ファイルにエクスポート';

  @override
  String get desktopRestorePreviews => '復元内容のプレビュー';

  @override
  String get desktopRestoreVibes => 'Vibe を復元';

  @override
  String get desktopSavingCopyingAndDraggingImagesToOtherApps =>
      '画像の保存・コピー・他のアプリへのドラッグに共通の設定です。';

  @override
  String get desktopImportPreviews => 'インポート内容のプレビュー';

  @override
  String get desktopImportVibes => 'Vibe をインポート';

  @override
  String get desktopChooseADetectedProxyAddress => '検出されたプロキシアドレスを選択';

  @override
  String get desktopReadProxySettingsFromAScreenshot =>
      'スクリーンショットからプロキシ設定を読み取る';

  @override
  String get desktopLocalProxy => 'ローカルプロキシ';

  @override
  String get desktopConnectThroughClashOrAnotherProxyAppStart =>
      'Clash などのプロキシアプリを起動し、HTTP または Mixed ポートを指定します。';

  @override
  String get desktopUseLocalHTTPProxy => 'ローカル HTTP プロキシを使用';

  @override
  String get desktopTakesEffectImmediatelyUsingTheSavedAddress =>
      '保存したアドレスですぐに有効になります。';

  @override
  String get desktopRetrySavingProxyToggle => 'プロキシ設定の保存を再試行';

  @override
  String get desktopHTTPOrMixedProxyAddress => 'HTTP / Mixed プロキシアドレス';

  @override
  String get desktop7890IsAnExampleUseYourProxyApp =>
      '7890 は例です。お使いのプロキシアプリの HTTP または Mixed ポートを入力してください。';

  @override
  String get desktopUnsavedChangesExpandToSave => '未保存の変更があります。展開して保存してください。';

  @override
  String get desktopSelectScreenshot => 'スクリーンショットを選択';

  @override
  String get desktopCopyAScreenshotOrAddressThenChoosePaste =>
      'スクリーンショットまたはアドレスをコピーして「貼り付けて検出」を選択します。';

  @override
  String get desktopAppNameForTheConnectionPath => '接続経路に表示するアプリ名';

  @override
  String get desktopProxyApplication => 'プロキシ';

  @override
  String get desktopConnectDirectlyToLocalNetworkAddresses =>
      'ローカルネットワークには直接接続';

  @override
  String get desktopBypassLocalhostLocalNamesAndPrivateIPAddresses =>
      'localhost、ローカル名、プライベート IP アドレスは直接接続します。';

  @override
  String get desktopUnappliedChanges => '未適用の変更';

  @override
  String get desktopSaveAndApplyUpdatesTheAddressAppName =>
      '「保存して適用」でアドレス、アプリ名、LAN の直接接続設定を更新します。オン・オフは個別に設定できます。';

  @override
  String get desktopTestTheEnteredProxyWithNovelAITestingDoes =>
      '入力したプロキシで NovelAI への接続をテストします。テストで設定は変更されません。';

  @override
  String get desktopActiveConnectionPath => '現在の接続経路';

  @override
  String get desktopDetectAgain => '再検出';

  @override
  String get desktopTheLocalProxyAppliesToPlanaNetworkRequests =>
      'ローカルプロキシは NovelAI、AI アシスタント、ダウンロードなどの通信に適用されます。クラウド中継は NovelAI 公式エンドポイントへの接続にのみ適用されます。';

  @override
  String get desktopThePathAboveIsForOfficialNovelAIRequests =>
      '上の経路は Plana の公式 NovelAI 接続設定です。外部の TUN 設定は検出しません。両方有効な場合はローカルプロキシ、中継の順に接続します。';

  @override
  String get desktopClearAllGalleryData => 'すべてのギャラリーデータを消去';

  @override
  String get desktopCleanUpOriginalInpaintImagesAndMasks => '履歴の再描画元画像とマスクを消去';

  @override
  String get desktopAppStorageUsage => 'アプリのデータ使用量';

  @override
  String get desktopIncludesPlanaDataCacheAndAutomaticallySavedImages =>
      'Plana のデータ、キャッシュ、自動保存した作品の合計です。プログラム本体は含みません';

  @override
  String get desktopWalletInformationIsTemporarilyUnavailable =>
      '現在ウォレットの情報を取得できません';

  @override
  String get desktopTransactionsForThisDayAreTemporarilyUnavailable =>
      'この日の取引明細を取得できません。後でもう一度お試しください';

  @override
  String get desktopIndividualTransactions => '取引ごとの明細';

  @override
  String get desktopNoWalletTransactionsOnThisDay => 'この日の取引はありません';

  @override
  String get desktopPointsSpent => 'ポイント消費';

  @override
  String get desktopFreeImages => '無料生成枚数';

  @override
  String get desktopAverageSteps => '平均ステップ数';

  @override
  String get desktopDailyDetailsAreUnavailableTheSessionMayHave =>
      'この日の明細を取得できません。セッションの期限切れまたはバックエンドが未対応の可能性があります';

  @override
  String get desktopNoGenerationsOnThisDay => 'この日の生成履歴はありません';

  @override
  String get desktopNoChargesOnThisDay => 'この日の請求履歴はありません';

  @override
  String get desktopComputeBill => '計算リソースの請求';

  @override
  String get desktopCouldNotLoadTheBillPullToRetry => '請求情報を読み込めません。下に引いて再試行';

  @override
  String get desktopSharedImageGenerationIsFreeDedicatedInstancesAnd =>
      '共有リソースでの画像生成は無料です。専用インスタンスと動画生成のみ課金されます。';

  @override
  String get desktopGPURentalForImageGeneration => '画像生成用 GPU のレンタル';

  @override
  String get desktopVideoGeneration => '動画生成';

  @override
  String get desktopSharedImageGenerationIsFree => '共有リソースでの画像生成は無料です';

  @override
  String get desktopPreviousBill => '前回の請求';

  @override
  String get desktopBillingInProgress => '課金中';

  @override
  String get desktopChargeDetails => '利用明細';

  @override
  String get desktopBilling => '請求';

  @override
  String get desktopDailyTransactions => '取引明細・日別';

  @override
  String get desktopCouldNotLoadTheBillReopenThePage =>
      '請求情報を読み込めません。開き直すか、後で再試行してください';

  @override
  String get desktopNoPaymentDueThisPeriod => '今期の支払いはありません';

  @override
  String get desktopTotal => '累計';

  @override
  String get desktopNoGenerationsThisMonth => '今月の画像生成履歴はありません';

  @override
  String get desktopLocalBilling => 'この端末の請求';

  @override
  String get desktopTransactions => '取引履歴';

  @override
  String get desktopLocalEstimatesMayDifferFromActualNovelAICharges =>
      '端末の記録に基づく推定値です。実際の NAI の請求額と差が出る場合があります';

  @override
  String get desktopNoRecordsYetNewDirectModeGenerationsWill =>
      'まだ記録がありません。今後の直接接続による生成はここに記録されます。';

  @override
  String get desktopPlatformStatistics => 'プラットフォーム全体の統計';

  @override
  String get desktopAuthorizeABotAccountInProfileUnderAccounts =>
      '全体の統計を表示するには「マイページ → アカウントと接続」で Bot を認証してください。';

  @override
  String get desktopDailyLoadPeriods => '時間帯別の負荷';

  @override
  String get desktopUserActivityPeriods => 'ユーザーの利用時間帯';

  @override
  String get desktopAverageGenerationTime => '平均生成時間';

  @override
  String get desktopImageGenerations => '画像生成回数';

  @override
  String get desktopAIChats => 'AI チャット';

  @override
  String get desktopActiveUsers => 'アクティブユーザー';

  @override
  String get desktopAllTimePlatformTotals => '全期間の統計';

  @override
  String get desktopAuthorizeABotAccountInProfileUnderAccountsLabel =>
      'Bot は未認証です。「マイページ → アカウントと接続」で認証すると、サーバーの統計とウォレットを確認できます。';

  @override
  String get desktopWallet => 'ウォレット';

  @override
  String get desktopCurrentPeriodLoadPeriodsAverageGenerationTime =>
      '今期の指標・負荷の時間帯・平均所要時間';

  @override
  String get desktopLow => '低 ';

  @override
  String get desktopHigh => ' 高';

  @override
  String get desktopAuthorizeABotAccountToViewYourWallet =>
      'ウォレットを表示するには、先に Bot を認証してください。';

  @override
  String get desktopThisBackendUsesSeparateNovelAIAndComputeBills =>
      'このバックエンドは従来の請求方式を使用しています。NAI と計算リソースの料金は個別に確認できます。';

  @override
  String get desktopNovelAIBill => 'NAI の請求';

  @override
  String get desktopRefreshWallet => 'ウォレットを更新';

  @override
  String get desktopTransactionsAreTemporarilyUnavailable => '取引明細を取得できません';

  @override
  String get desktopMoreTransactionsCouldNotBeLoadedRefreshTo =>
      '続きの明細を取得できないため、読み込み済みの記録だけを表示しています。更新して再試行できます。';

  @override
  String get desktopBalance => '残高';

  @override
  String get desktopBalanceTemporarilyUnavailableRefreshToRetry =>
      '残高を取得できません。更新して再試行してください';

  @override
  String get desktopYourBalanceIsNegativeTopItUpTo => '残高がマイナスです。チャージしてください';

  @override
  String get desktopTotalCharges => '引き落とし総額';

  @override
  String get desktopTotalTopUps => 'チャージ総額';

  @override
  String get desktopPaymentQRCodeSaved => '支払い用 QR コードを保存しました';

  @override
  String get desktopTheAccountOrBackendHasChangedReopenThe =>
      'アカウントまたはバックエンドが変わりました。チャージ画面を開き直してください。';

  @override
  String get desktopTopUp => 'チャージ';

  @override
  String get desktopWeChatPay => 'WeChat Pay';

  @override
  String get desktopAlipay => 'Alipay';

  @override
  String get desktopPaymentQRCodeNotConfigured => '支払い用 QR コードは未設定です';

  @override
  String get desktopScanToTransferThenContactTheAdministratorTo =>
      'コードをスキャンして送金後、管理者に残高への反映を依頼してください';

  @override
  String get desktopClearInput => '入力をクリア';

  @override
  String get desktopTheConvertedResultWillAppearHere => '変換結果がここに表示されます';

  @override
  String get desktopRemoveLoRA => 'LoRA を除去';

  @override
  String get desktopScanStopped => 'スキャンを停止しました';

  @override
  String get desktopCouldNotReadTheFolderCheckItsPath =>
      'フォルダーを読み込めません。パスを確認して再試行してください';

  @override
  String get desktopUnlinkAndKeepTheOriginalFiles => 'リンクを解除（元ファイルは保持）';

  @override
  String get desktopAllModels => 'すべてのモデル';

  @override
  String get desktopClearSelection => '選択を解除';

  @override
  String get desktopSupportsNaiv4vibeNaiv4vibebundleAndJson =>
      '.naiv4vibe、.naiv4vibebundle、.json に対応';

  @override
  String get desktopReadTheSelectedFolderOnlySubfoldersAreExcluded =>
      '選択したフォルダー直下のファイルを読み込みます。';

  @override
  String get desktopAssetActions => '素材の操作';

  @override
  String get desktopPinForThisSession => '今回のみ先頭に固定';

  @override
  String get desktopHideForThisSessionAndKeepTheOriginal => '今回のみ非表示（元ファイルは保持）';

  @override
  String get desktopAddTheSelectionToCreateKeepTheOriginal =>
      '選択後に作成画面に追加します。元ファイルと既存のエンコードは保持されます。';

  @override
  String get desktopVibeCloudBackupRequiresBotAuthorization =>
      'Vibe のクラウドバックアップには Bot 認証が必要です';

  @override
  String get desktopNoLocalVibesToBackUp => 'バックアップできるローカルの Vibe がありません';

  @override
  String get desktopBackUpToTheCloud => 'クラウドにバックアップしますか？';

  @override
  String get desktopTheLocalLibraryIsInSync => 'ローカルとクラウドの内容は一致しています';

  @override
  String get desktopRestoreFromTheCloud => 'クラウドから復元しますか？';

  @override
  String get desktopVibeCloudBackup => 'Vibe のクラウドバックアップ';

  @override
  String get desktopRestoreFromCloud => 'クラウドから復元';

  @override
  String get desktopBackUpToCloud => 'クラウドにバックアップ';

  @override
  String get desktopPublishingToThePublicLibraryRequiresBotAuthorization =>
      '公開ライブラリに公開するには Bot 認証が必要です';

  @override
  String get desktopCouldNotReadTheOriginalPublishingWasCanceled =>
      '元画像を読み込めなかったため、公開を取り消しました';

  @override
  String get desktopAlreadyInTheLocalLibrary => 'ローカルライブラリに登録済み';

  @override
  String get desktopAddedToLocalFavorites => 'ローカルのお気に入りに追加しました';

  @override
  String get desktopNoContentAvailableToPack => '利用できる内容がないため、パッケージ化できません';

  @override
  String get desktopImportVibeLibrary => 'Vibe 素材ライブラリにインポート';

  @override
  String get desktopCloudBackup => 'クラウドバックアップ';

  @override
  String get desktopVibeLibrary => 'Vibe 素材ライブラリ';

  @override
  String get desktopImportFiles => 'ファイルをインポート';

  @override
  String get desktopClickToRetry => 'クリックして再試行';

  @override
  String get desktopPublishToPublicLibrary => '公開ライブラリに公開';

  @override
  String get desktopAllBotUsersWillBeAbleToView =>
      '公開すると、すべての Bot ユーザーが公開ライブラリでこの Vibe（元画像とエンコードを含む）を閲覧・使用できます。';

  @override
  String get desktopPrimaryName => 'メインの名前';

  @override
  String get desktopNameThisVibe => 'この Vibe の名前を入力';

  @override
  String get desktopEncodingModel => 'エンコードモデル';

  @override
  String get desktopRequiredAbout2AnlasPerUncachedEncoding =>
      '選択必須 · キャッシュのないモデルは 1 件あたり約 2 Anlas';

  @override
  String get desktopThisVibeHasNoOriginalImageItsExisting =>
      'この Vibe には元画像がないため、付属のエンコードを使用して公開します。';

  @override
  String get backupDriveName => 'Google ドライブ';

  @override
  String get backupConnecting => '接続中…';

  @override
  String get backupNotConnected => '未接続';

  @override
  String get backupUnchanged => '変更なし';

  @override
  String get backupUpToDate => '同期済み';

  @override
  String get backupReadFailed => '読み込み失敗';

  @override
  String get backupNoneYet => 'バックアップなし';

  @override
  String get backupComparing => '比較中…';

  @override
  String get backupCloudReadFailed => 'クラウドを読み込めません';

  @override
  String get backupNothingToRestore => '復元する内容がありません';

  @override
  String get backupCodexFavorites => 'コーデックスのお気に入り';

  @override
  String backupPreviewSize(String size) {
    return 'プレビュー $size';
  }

  @override
  String backupReplaceCloudItems(int count) {
    return 'クラウドの既存 $count 件を上書き';
  }

  @override
  String backupPreviewLimit(String limit) {
    return '上限 $limit を超えています';
  }

  @override
  String backupUploadSize(String size) {
    return 'アップロード対象 $size';
  }

  @override
  String backupUploadPreviews(String size) {
    return 'アップロードするプレビュー $size';
  }

  @override
  String backupGoogleSignInFailed(String error) {
    return 'Google ログインに失敗しました：$error';
  }

  @override
  String backupComparingPercent(int percent) {
    return '比較中 $percent%';
  }

  @override
  String backupDriveReadFailed(String error) {
    return 'Google ドライブの読み込みに失敗しました：$error';
  }

  @override
  String backupDriveInsufficient(String free) {
    return 'Google ドライブの空き容量は $free です。容量が足りません';
  }

  @override
  String backupDriveRemaining(String free, String need) {
    return 'Google ドライブの空き容量は $free、アップロードするサイズは $need です';
  }

  @override
  String backupFavoritesAdded(int n) {
    return '新規 $n 件';
  }

  @override
  String backupMinutesAgo(int n) {
    return '$n 分前';
  }

  @override
  String backupHoursAgo(int n) {
    return '$n 時間前';
  }

  @override
  String backupDaysAgo(int n) {
    return '$n 日前';
  }

  @override
  String get signInGoogleDrive => 'Google アカウントでログイン';

  @override
  String get driveClientNotConfigured =>
      'このバージョンでは Google ログインが未設定です。詳細設定で自分のデスクトップ用クライアント設定をインポートできます。';

  @override
  String get useBundledDriveClient => 'アプリ内蔵の Google クライアントを使用';

  @override
  String get sidebarEntryMenu => 'メニュー';

  @override
  String get sidebarPickEntry => '創作用に選択';

  @override
  String get sidebarSelectAndReturn => '選択して戻る';

  @override
  String get sidebarDeselectAndReturn => '選択を解除して戻る';

  @override
  String get sidebarPreviousEntry => '前の項目';

  @override
  String get sidebarNextEntry => '次の項目';

  @override
  String get temporaryInspirationBlocks => '一時インスピレーションブロック';

  @override
  String get semanticPromptGrouping => '意味ごとのプロンプト分類';

  @override
  String get semanticPromptGroupingLite => '意味ごとのプロンプト分類 · 軽量版';

  @override
  String get saveSelectionAsInspiration => 'インスピレーションのブロックとして保存';

  @override
  String get editInspirationBlock => 'インスピレーションを編集';

  @override
  String get blockEditorPlacement => 'ブロック編集の表示位置';

  @override
  String get blockEditorPlacementHint =>
      '名前付きブロックをクリックすると、ブロックの近くかプロンプトのサイドバー脇に編集パネルを開きます。';

  @override
  String get completionPlacement => 'プロンプト補完の表示位置';

  @override
  String get studioCompletionPlacement => '全画面編集のプロンプト補完位置';

  @override
  String get studioCompletionPlacementHint =>
      '補完候補をカーソル付近か、全画面エディター右側のインスペクターの下に表示します。';

  @override
  String get completionPlacementHint => '補完候補をカーソル付近またはプロンプトカードの横に表示します。';

  @override
  String get completionFollow => '追従';

  @override
  String get completionSide => '側面に固定';

  @override
  String get increaseTagWeight => 'ウェイトを上げる';

  @override
  String get decreaseTagWeight => 'ウェイトを下げる';

  @override
  String get danbooruWiki => 'Danbooru Wiki';

  @override
  String get deleteWholeBlock => 'ブロックを削除';

  @override
  String get wholeBlock => 'ブロック';

  @override
  String get disableBlock => 'ブロックを無効化';

  @override
  String get enableBlock => 'ブロックを有効化';

  @override
  String get unpackBlock => 'ブロックを展開';

  @override
  String get selectBlockTag => '編集するタグを選択してください。';

  @override
  String get pairedPromptBlock => '正負ペア';

  @override
  String get vibeOriginalPreview => '参照元画像';

  @override
  String get vibePreviewFull => '画像全体を表示';

  @override
  String get vibePreviewFill => 'プレビューを埋める';

  @override
  String get vibeDetailStrength => '既定の強度';

  @override
  String get vibeDetailExtracted => '既定の情報抽出量';

  @override
  String get vibeEncodeOnGenerate => '未エンコード（生成時に自動エンコード）';

  @override
  String get vibeRemoveFromPanel => '生成パネルから外す';

  @override
  String get materialLibrarySamples => 'サンプル';

  @override
  String get materialLibraryMyAssets => '自分の素材';

  @override
  String get materialLibraryLocalFolder => 'ローカルフォルダー';

  @override
  String get publicVibeSearchHint => '公開 Vibe を名前で検索…';

  @override
  String get publicVibeSelectHint => '公開 Vibe を選び、確定するとダウンロードしてキャンバスに追加します。';

  @override
  String get libraryCollectLocally => 'ローカルライブラリに保存';

  @override
  String get foldLibraryImports => 'インポート時にブロックにまとめる';

  @override
  String get foldLibraryImportsHint =>
      'ひらめき・外部ライブラリ・法典と AI アシスタントの基本プリセットで取り込むライブラリのタグをまとめます。オフにすると個別に編集できます。意味ブロック対応プリセットでは引き続きブロックを作成します。';

  @override
  String get foldAfterInspirationSave => '保存後にブロックにまとめる';

  @override
  String get foldAfterInspirationSaveHint =>
      '選択したプロンプトをライブラリに保存すると、元の位置で名前付きブロックにまとめます。';

  @override
  String get savedWithoutFolding =>
      'ライブラリに保存しました。選択範囲が変わったか、別のブロックと重みを共有するため、元のプロンプトを保持しました。';

  @override
  String sidebarLocalEntries(int n) {
    return 'ローカル項目 $n 件';
  }

  @override
  String codexDeckCandidates(int count) {
    return '$count 件の候補';
  }

  @override
  String get codexDeckSeen => '閲覧済み';

  @override
  String get codexDeckNoRepeat => '重複なし';

  @override
  String get codexDeckReshuffle => 'シャッフル';

  @override
  String get codexDeckRecent => '最近の抽選';

  @override
  String get codexDeckHistory => '抽選履歴';

  @override
  String get codexDeckBack => 'ランダムインスピレーションに戻る';

  @override
  String get codexDeckFirst => '最初の1枚を引く';

  @override
  String get codexDeckDayBefore => '一昨日';

  @override
  String get codexDeckDates => '日付に移動';

  @override
  String get codexDeckClear => '履歴を消去';

  @override
  String codexDeckClearMessage(int count) {
    return 'すべての辞典の抽選履歴 $count 件を消去しますか？';
  }

  @override
  String get codexCloseDrawDesk => 'ランダムインスピレーションを閉じる';

  @override
  String get codexMyFavorites => 'お気に入り';

  @override
  String get codexRecentAdditions => '今回の追加';

  @override
  String get codexGalleryView => 'ギャラリー';

  @override
  String get codexGroupNavigation => '画風グループのナビゲーション';

  @override
  String get codexGroupNavigationHint =>
      'クリックまたはドラッグでグループに移動します。ホイールと上下キーで切り替え、Home と End で先頭と末尾に移動できます。';

  @override
  String get codexGroupedView => '画風別に表示';

  @override
  String get codexListView => 'コンパクトリスト';

  @override
  String get codexDensityCompact => 'コンパクト';

  @override
  String get codexDensityNormal => '標準';

  @override
  String get codexDensityLarge => '大きめ';

  @override
  String get codexCardDensity => 'カードの大きさを変更';

  @override
  String get codexEntryDetails => '項目の詳細';

  @override
  String get codexCollapseTree => 'すべて折りたたむ';

  @override
  String get codexExpandTree => '目次を展開';

  @override
  String get codexEnterCategory => 'カテゴリを開く';

  @override
  String get codexDrawCategory => 'このカテゴリから抽選';

  @override
  String get codexResetFilters => '絞り込みをリセット';

  @override
  String get codexCategoryless => '未分類';

  @override
  String get codexOnlyFavorites => 'お気に入りのみ';

  @override
  String get codexEmptyFavorites => '該当するお気に入りがありません';

  @override
  String get codexFullDetails => '詳細を広げる';

  @override
  String get codexAppendMain => 'メインプロンプトに追加';

  @override
  String get codexNewSection => '新しいセクションに追加';

  @override
  String get codexDrawScope => '抽選範囲';

  @override
  String get codexWideOriginal => '元画像を取り込む';

  @override
  String get codexWideSingle => '1 枚表示';

  @override
  String get codexWideTrio => '3 枚から選ぶ';

  @override
  String get codexWideReshuffle => '山札をシャッフル';

  @override
  String get codexWideSameCategory => 'このカテゴリからもう一度引く';

  @override
  String get codexWideBrowseCategory => '図鑑で一覧を見る';

  @override
  String get codexWideNext => '次の 1 枚を引く';

  @override
  String get codexWideDeal => '引き直す';

  @override
  String get codexWideHistory => '履歴を見る';

  @override
  String get codexWideHideHistory => '履歴を閉じる';

  @override
  String rulesDropUnsupported(String file) {
    return '$file：YAML または JSON 形式のルールプリセットを選んでください';
  }

  @override
  String rulesDropUnreadable(String file) {
    return '$file を読み込めませんでした';
  }

  @override
  String metadataRemoveBatchImage(String name) {
    return 'このバッチから $name を外す';
  }

  @override
  String get proxyExpandDetails => 'プロキシの詳細設定を開く';

  @override
  String get proxyCollapseDetails => 'プロキシの詳細設定を閉じる';

  @override
  String get modelPresetMemory => 'モデル別に選択を記憶';

  @override
  String get modelPresetOfficial => '公式プリセット';

  @override
  String get modelPresetCustom => 'カスタム';

  @override
  String get modelPresetNew => 'カスタムを作成';

  @override
  String get modelPresetNone => 'プリセットなし';

  @override
  String get modelPresetOff => 'なし';

  @override
  String get modelPresetEnabled => '有効';

  @override
  String get modelPresetUsingCustom => 'カスタムを使用中';

  @override
  String get modelPresetIdle => '無効（追加なし）';

  @override
  String get modelPresetOriginal => 'キャンバスの元のプロンプトをそのまま使用します。';

  @override
  String get modelPresetQuality => '正の品質タグ';

  @override
  String get modelPresetNegative => '負のプリセット';

  @override
  String get modelPresetView => '全文を表示';

  @override
  String get modelPresetCopy => 'カスタムとして保存';

  @override
  String get modelPresetShared => 'カスタムプリセット（全モデル共通）';

  @override
  String get modelPresetImportSort => 'JSON をドロップして読み込み、カードをドラッグして並べ替えます';

  @override
  String get modelPresetEmpty => 'カスタムプリセットはまだありません';

  @override
  String get modelPresetBound => '設定済み';

  @override
  String get modelPresetTemporary => 'このキャンバスのみ';

  @override
  String modelPresetReset(String model) {
    return '$model を「なし」に';
  }

  @override
  String get modelPresetMedium => 'Medium での生成には固定の Heavy ネガティブプリセットを使用します。';

  @override
  String get modelPresetHuman => 'Human Focus 人物';

  @override
  String get modelPresetFurry => 'Furry Focus 獣人';

  @override
  String get modelPresetQualityTier => 'Quality 品質タグ';

  @override
  String get promptPresetDesktopImportHint =>
      '複数の JSON ファイルをドロップまたは選択して読み込めます。ドラッグするとプリセットを並べ替えられます。';

  @override
  String get promptPresetTouchImportHint =>
      '複数の JSON ファイルを選択して読み込めます。プリセットは長押しで並べ替えられます。';

  @override
  String get promptPresetSelectJson => 'JSON 形式のプリセットファイルを選択してください';

  @override
  String get promptPresetFileTooLarge => 'プリセットファイルの上限は 1 件あたり 5 MB です';

  @override
  String promptPresetsImported(int count) {
    return 'プリセットを $count 件読み込みました。同じ ID の項目は更新しました。';
  }

  @override
  String get promptPresetSaveFailed =>
      'プリセットを保存できませんでした。空き容量とファイルの権限を確認してから、もう一度お試しください。';

  @override
  String emptyTemporaryPrompt(String side) {
    return 'このブロックの$sideプロンプトは空です。ここに入力して追加できます。';
  }

  @override
  String releaseToAction(String action) {
    return 'ドロップして$action';
  }

  @override
  String codexWideRelated(String category, int count) {
    return '$category · $count 件';
  }

  @override
  String get savedEndpoints => '保存した接続先';

  @override
  String get endpointService => 'プロバイダー';

  @override
  String get endpointConnection => '接続設定';

  @override
  String get endpointName => '接続名';

  @override
  String get endpointPath => 'リクエストパス';

  @override
  String get chatModelField => 'チャットモデル';

  @override
  String get galleryDragFeel => 'ドラッグの動き';

  @override
  String get galleryDragFeelHint =>
      'アルバムをドラッグしたときに隣のカードが移動する動きと、手を離したときの収まり方を調整します。';

  @override
  String get galleryDragCrisp => 'きびきび';

  @override
  String get galleryDragSmooth => 'なめらか';

  @override
  String get galleryDragBouncy => '軽く弾む';

  @override
  String galleryMovedTo(String name, int position) {
    return '「$name」を $position 番目に移動しました';
  }

  @override
  String get noImageModelsAvailable => '利用できる画像生成モデルはありません';

  @override
  String get noModelsInGroup => '該当するモデルがありません。モデル ID は手入力できます。';

  @override
  String get endpointModelTypeMismatch => 'このモデルは対応する欄に入力してください。';

  @override
  String get diagnosticLogs => '診断ログ';

  @override
  String get writeDiagnosticLogs => 'ログをファイルに記録';

  @override
  String get writeDiagnosticLogsHint =>
      '起動、画面切り替え、エラーを記録します。テキストログにはプロンプト、API キー、ログイン情報は含まれません。';

  @override
  String get diagnosticDirectory => 'ログフォルダー';

  @override
  String get diagnosticDirectoryHint => 'このユーザーのログをエクスプローラーで開きます。';

  @override
  String get diagnosticOpen => '開く';

  @override
  String get copyDiagnostics => '診断情報をコピー';

  @override
  String get copyDiagnosticsHint => 'バージョン、OS、GPU、サービスの設定状態をコピーして報告に使えます。';

  @override
  String get diagnosticWriteFailed =>
      'ログ設定を変更できません。ユーザーデータフォルダーへの書き込み権限を確認してください。';

  @override
  String get diagnosticOpenFailed => 'ログフォルダーを開けません。アクセス権を確認してください。';

  @override
  String get diagnosticCopyFailed => '診断情報をコピーできませんでした。もう一度お試しください。';

  @override
  String get diagnosticTimestamp => '記録日時 (UTC)';

  @override
  String get diagnosticOperatingSystem => 'OS';

  @override
  String get diagnosticDisplayAdapters => 'GPU';

  @override
  String get diagnosticAccountMode => 'アカウント接続方式';

  @override
  String get diagnosticNaiAccount => 'NovelAI 直接接続設定';

  @override
  String get diagnosticBotSession => 'Bot のローカル認証';

  @override
  String get diagnosticEnabledEndpoints => '有効な AI エンドポイント数';

  @override
  String get diagnosticHttpProxy => 'ローカル HTTP プロキシ';

  @override
  String get diagnosticConfigured => '設定済み';

  @override
  String get diagnosticExpired => '期限切れ';

  @override
  String get compareImages => '画像比較';

  @override
  String get swapAB => 'A と B を入れ替え';

  @override
  String get onlyInA => 'A のみ';

  @override
  String get onlyInB => 'B のみ';

  @override
  String get weightChanged => '重みの違い';

  @override
  String get orderChanged => '位置の違い';

  @override
  String get identical => '同じ';

  @override
  String identicalN(int n) {
    return '$n 件一致';
  }

  @override
  String differentN(int n) {
    return '$n 件異なる';
  }

  @override
  String get retryStripImage => '再試行時に画像を外す';

  @override
  String get retryStripImageDesc => '再試行時は添付画像を除いて送信します';

  @override
  String get compareSideBySide => '並べて比較';

  @override
  String get compareContain => '全体';

  @override
  String get compareCover => '枠に合わせる';

  @override
  String get compareResetView => '表示をリセット';

  @override
  String get compareClear => '両方をクリア';

  @override
  String get compareOpenFile => 'ファイルを開く';

  @override
  String get comparePickGallery => 'ギャラリーから選択';

  @override
  String compareDrop(String slot) {
    return '画像を $slot にドロップ';
  }

  @override
  String get comparePairHint => '2 枚選択すると A と B に配置されます';

  @override
  String compareEmptySlot(String slot) {
    return '$slot は未選択';
  }

  @override
  String get compareEmpty => '生成情報を含む画像を 2 枚選択してください';

  @override
  String get compareInspectHint => '生成パラメータ、プロンプト、重み、キャラクター座標を比較できます。';

  @override
  String get compareAllChanges => 'すべての変更';

  @override
  String get compareDiffOnly => '変更タグのみ';

  @override
  String get compareNoMatches => '該当する差分はありません';

  @override
  String compareUseSide(String slot) {
    return '$slot の設定を読み込む';
  }

  @override
  String get compareCopyReport => '差分をコピー';

  @override
  String get compareOriginals => 'A / B の原文を表示';

  @override
  String get compareReady => '2 枚の画像を読み込み済み';

  @override
  String get compareZoomIn => '拡大';

  @override
  String get compareZoomOut => '縮小';

  @override
  String get compareTagPosition => '位置';

  @override
  String get compareMetadataHint => '生成情報を含む元画像ならプロンプトも比較できます';

  @override
  String get studioSearchLibrary => '名前・ピンイン・タグで検索…';

  @override
  String get studioNoMatches => '一致する項目がありません';

  @override
  String get studioOriginalWeights => '元の重み';

  @override
  String get studioBlockWeight => 'ブロックの重み';

  @override
  String get studioIndependentWeights => 'タグごとの重みを保持';

  @override
  String get studioCopyBlock => 'ブロックをコピー';

  @override
  String get studioParent => '親に戻る';

  @override
  String get temporaryBatchPick => '画像を複数選択…';

  @override
  String get temporaryBatchTarget => '保存先ギャラリー';

  @override
  String get temporaryBatchFile => 'ギャラリーに収録';

  @override
  String get temporaryBatchZip => '選択した画像を ZIP に保存';

  @override
  String temporaryBatchAll(int count, String name) {
    return '未収録の $count 枚を「$name」に収録';
  }

  @override
  String temporaryBatchCount(int count, int total) {
    return '$total 枚中 $count 枚選択';
  }

  @override
  String temporaryBatchFiled(int count) {
    return '$count 枚を収録しました';
  }

  @override
  String get studioMain => 'メインプロンプト';

  @override
  String get studioSections => 'メインプロンプトとセクション';

  @override
  String get studioPosOnly => '正のみ';

  @override
  String get studioNegOnly => '負のみ';

  @override
  String get studioGlobal => '全体';

  @override
  String get studioWritePositive => '入力先：正';

  @override
  String get studioWriteNegative => '入力先：負';

  @override
  String get studioSection => 'セクション';

  @override
  String get studioFocusHere => 'この欄に入力';

  @override
  String get studioPack => 'ブロックにまとめる';

  @override
  String get studioBoth => '両方';

  @override
  String get studioExpand => '中央で展開して編集';

  @override
  String get studioBlock => 'ブロック編集';

  @override
  String get studioCopyComplete => 'プロンプト全文をコピー';

  @override
  String get studioFocused => '入力中';

  @override
  String get studioOutline => 'プロンプト構成';

  @override
  String get studioNoLocal => '挿入できるローカル素材はありません';

  @override
  String get studioTranslateFailed => '翻訳できませんでした。原文を挿入できます。';

  @override
  String get studioLoading => '素材を読み込み中…';

  @override
  String get studioNoPositive => 'このブロックには正のプロンプトがありません';

  @override
  String get studioNoNegative => 'このブロックには負のプロンプトがありません';

  @override
  String get studioLibrary => '素材から挿入';

  @override
  String get studioInspectHint => 'タグを選んで重みを調整し、ブロックをダブルクリックして編集します。';

  @override
  String get studioPosition => 'キャンバス上の位置';

  @override
  String get studioRemoveBlock => 'ブロックを削除';

  @override
  String get studioInspector => 'タグとブロックの詳細';

  @override
  String get studioNegative => 'ネガティブプロンプト';

  @override
  String get studioAddTags => '英語または中国語でタグを入力';

  @override
  String get studioUp => '親に戻る';

  @override
  String get studioRedo => 'やり直す';

  @override
  String get studioResetWeight => '重みをリセット';

  @override
  String get studioManual => '手動';

  @override
  String get studioCopyTag => 'タグをコピー';

  @override
  String get studioDisableTag => '一時無効化';

  @override
  String get studioDeleteTag => 'タグを削除';

  @override
  String get studioCompleting => '補完中';

  @override
  String get studioReturnInspector => '検査に戻る';

  @override
  String get temporaryName => '一時ギャラリー';

  @override
  String get temporaryScope => '現在のキャンバス・終了時に整理';

  @override
  String get temporaryCollectSaved => 'ダウンロードした画像を「保存済み」に追加';

  @override
  String get temporaryCollectHint => '画像をフォルダーに個別保存すると、Plana の「保存済み」にも登録します。';

  @override
  String get temporaryExitPolicy => '終了時の一時ギャラリーの整理';

  @override
  String get temporaryPolicyHint =>
      'キャンバスごとに未収録の一時画像を整理します。お気に入りとギャラリーに保存した作品は保持します。';

  @override
  String get temporaryClearAll => 'すべて消去';

  @override
  String get temporaryKeepLatest => '最新分を保持';

  @override
  String get temporaryKeepCount => '各キャンバスで残す最新の未収録画像';

  @override
  String get temporaryKeepHint => '各キャンバスに残す一時画像の枚数です。';

  @override
  String get temporaryConfirmExit => '終了時の処理';

  @override
  String get temporaryConfirmHint => '未収録画像を整理する前に確認します。キャンバスごとに ZIP に保存できます。';

  @override
  String get temporaryDirectHint => '終了時に、上のルールに従って未収録の一時画像を整理します。';

  @override
  String get temporaryArchiveHint =>
      '終了時に各キャンバスを個別保存先に ZIP で保存し、成功後に上のルールで整理します。';

  @override
  String get temporaryHistoryCount => '履歴バーの初期読み込み枚数';

  @override
  String get temporaryHistoryHint =>
      'ギャラリーを開く・切り替える際にすべての履歴を読み込み、新しい画像は随時追加します。';

  @override
  String get temporaryHistoryHelp => '0 ですべて読み込みます。作成画面の履歴バーに適用されます。';

  @override
  String get temporaryFolder => '個別保存のフォルダーを選択';

  @override
  String get temporaryPacking => 'ZIP を作成中';

  @override
  String get temporaryCancelPack => '書き出しをキャンセル';

  @override
  String get temporaryDeleteQuestion => 'キャンバスと一時画像を削除しますか？';

  @override
  String get temporaryExitQuestion => '終了前に一時ギャラリーを整理';

  @override
  String get temporarySkipPrompt => 'この選択を記憶し、次回から確認しない';

  @override
  String get temporaryZipDelete => 'ZIP に書き出してキャンバスを削除';

  @override
  String get temporaryZipExit => 'キャンバス別に ZIP を書き出して終了';

  @override
  String get temporaryCleanDelete => '整理してキャンバスを削除';

  @override
  String get temporaryCleanExit => '整理して終了';

  @override
  String get temporaryStar => 'お気に入りに追加';

  @override
  String get temporaryFile => '通常のギャラリーに追加';

  @override
  String get temporaryFiled => '選択したギャラリーに追加しました';

  @override
  String get temporaryRecoveryQuestion => '前回の異常終了時に残った一時画像を消去しますか？';

  @override
  String get temporaryRecoveryHint => '登録済みの作品はギャラリーに残ります。';

  @override
  String get temporaryLoadError => '一時ギャラリーを読み込めません・再試行';

  @override
  String temporaryCount(int n) {
    return '$n 枚';
  }

  @override
  String temporaryMore(int n) {
    return 'さらに読み込む（+$n）';
  }

  @override
  String temporaryCloseCounts(int total, int collected, int kept, int removed) {
    return '合計 $total 枚のうち、ギャラリー登録済みが $collected 枚、次回まで保持する画像が $kept 枚、消去する画像が $removed 枚です。';
  }

  @override
  String temporaryRecovered(int n) {
    return '前回の異常終了後に一時画像が $n 枚見つかりました';
  }

  @override
  String temporaryPacked(int n) {
    return 'キャンバス別に $n 個の ZIP を書き出しました';
  }

  @override
  String get temporaryBusy =>
      '一時ギャラリーで生成、待機、保存中の処理があります。完了またはキャンセルしてからお試しください。';

  @override
  String temporaryOpenFailed(String error) {
    return '一時ギャラリーを開けません：$error';
  }

  @override
  String temporaryActionFailed(String error) {
    return '操作に失敗しました：$error';
  }

  @override
  String temporarySavedPath(String path) {
    return '$path に保存しました';
  }

  @override
  String temporaryCleanupFailed(String error) {
    return '一時ギャラリーの処理が完了しませんでした：$error';
  }

  @override
  String get temporaryAsk => '毎回確認';

  @override
  String get temporaryDirectClean => 'すぐに整理';

  @override
  String get temporaryArchiveThenClean => 'ZIP 保存後に整理';

  @override
  String get temporaryInitialCountLabel => 'ギャラリーを開くときの読み込み枚数';

  @override
  String temporaryLimitedHistory(int n) {
    return 'ギャラリーを開く・切り替える際に最新の $n 枚を読み込み、新しい画像は随時追加します。';
  }

  @override
  String temporarySingleLead(String quantity) {
    return '未収録の一時画像を $quantity 削除します。';
  }

  @override
  String temporaryMultiLead(int canvases, String quantity) {
    return '$canvases 個のキャンバスで、未収録の一時画像を計 $quantity 削除します。';
  }

  @override
  String temporaryCleanStat(int n) {
    return '$n 枚を削除';
  }

  @override
  String temporaryCollectedStat(int n) {
    return '$n 枚は収録済み';
  }

  @override
  String temporaryKeptStat(int n) {
    return '$n 枚を次回まで保持';
  }

  @override
  String temporarySingleDetail(String name) {
    return '対象キャンバス：$name。お気に入りとギャラリーに保存した作品は保持されます。';
  }

  @override
  String temporaryMultiDetail(String details) {
    return 'キャンバス別：$details。ZIP は各キャンバスの名前で個別に保存されます。';
  }

  @override
  String temporaryCanvasCountDetail(String name, String status) {
    return '$name（$status）';
  }

  @override
  String get temporaryRememberHint =>
      '「ZIP に保存して終了」で「ZIP 保存後に整理」、「整理して終了」で「すぐに整理」が記憶されます。';

  @override
  String get temporarySingleZipExit => 'ZIP に保存して終了';

  @override
  String get guideBrowseManual => '使い方ガイドを開く';

  @override
  String get guideBanner => '初めてお使いですか？画像生成の接続方法と保存先を設定できます。';

  @override
  String get guideOpen => '初期設定を開く';

  @override
  String get guideWelcome => 'ようこそ';

  @override
  String get guideAppearance => '外観';

  @override
  String get guideGeneration => '画像生成の接続';

  @override
  String get guideBotStep => 'Bot 認証と拡張';

  @override
  String get guideStorage => '保存とギャラリー';

  @override
  String get guideFinish => '完了とクイックガイド';

  @override
  String get guideWelcomeSub => 'ワークスペースを知る';

  @override
  String get guideAppearanceSub => 'テーマと配色';

  @override
  String get guideAccessSub => 'アカウントと接続先';

  @override
  String get guideBotSub => '生成または拡張機能';

  @override
  String get guideStorageSub => '保存先・ギャラリー・形式';

  @override
  String get guideFinishSub => '設定を確認';

  @override
  String guideProgress(int step, int total, String title) {
    return 'ステップ $step / $total · $title';
  }

  @override
  String get guideLater => '後から「マイページ」で設定を変更できます。';

  @override
  String get guideCompleteBack => '完了して戻る';

  @override
  String get guideStart => '創作を始める';

  @override
  String get guideSkipExtensions => '拡張機能をスキップ';

  @override
  String get guideNeedAccess => 'トークンを保存するか、接続設定をスキップしてください。';

  @override
  String get guideNeedBot => 'Bot で生成するには認証してください。';

  @override
  String get guideIntroLead => '外観、画像生成の接続方法、保存先を設定できます。';

  @override
  String get guideWrite => 'プロンプトを書く';

  @override
  String get guideWriteBody =>
      '3 ペインでセクションとキャラクターを編集し、補完やライブラリからの挿入を使えます。AI アシスタントは API または ChatGPT サブスクリプションで下書きできます。';

  @override
  String get guideCanvases => '複数のキャンバスを使う';

  @override
  String get guideCanvasesBody =>
      '＋でキャンバスを追加し、タブのダブルクリックで名前を変更できます。プロンプト、サイズ、一時画像はキャンバスごとに保持されます。';

  @override
  String get guideContinueImage => '画像から創作を続ける';

  @override
  String get guideImageBody =>
      '生成情報のある画像をドロップし、取り込むプロンプト、キャラクター、パラメーターを選べます。その他の画像は参照画像や元画像に使えます。';

  @override
  String get guideThemeLead => 'キャンバスプレビューでテーマと配色を確認できます。';

  @override
  String get guideThemePreview => 'キャンバスプレビュー';

  @override
  String get guideOfficial => '公式トークン';

  @override
  String get guideOfficialHint => 'NovelAI のアクセストークンを使用';

  @override
  String get guideEmailHint => 'NovelAI アカウントでログイン';

  @override
  String get guideThirdHint => 'NovelAI または OpenAI 互換形式';

  @override
  String get guideBotHint => '招待済みのアカウントを次のステップで認証';

  @override
  String get guideAccessLead => '画像生成の接続方法を選びます。スキップして先にワークスペースを使うこともできます。';

  @override
  String get guideLocalProxy => 'ローカルプロキシを設定';

  @override
  String get guideAuthorize => '画像生成に使う Bot を認証';

  @override
  String get guideOptional => '任意の拡張機能';

  @override
  String get guideOptionalBody =>
      '招待済みのアカウントで拡張機能を利用できます。公式・サードパーティ接続で生成する場合はスキップできます。';

  @override
  String get guidePerks =>
      'Anima・Krea 2 などの追加モデル、公開 Vibe・絵師リスト・キャラクター OC、WD Tagger の画像タグ付け。';

  @override
  String get guideBackupOptions =>
      'Plana クラウドは Bot 認証でアイデアと Vibe を同期します。Google ドライブは Google ログイン、ローカルバックアップはログインなしで利用できます。';

  @override
  String get guideStorageLead => '書き出し先、現在のキャンバスのギャラリー、画像形式を選びます。';

  @override
  String get guideDirectory => '個別保存先';

  @override
  String get guideDirectoryHint => '画像の個別保存と一時ギャラリーの ZIP はこのフォルダーを使います。';

  @override
  String get guideUnset => '初回保存時に選択';

  @override
  String get guidePickFolder => 'フォルダーを選択';

  @override
  String get guideClearFolder => '未指定に戻す';

  @override
  String get guideCurrentGallery => '現在のキャンバスのギャラリー';

  @override
  String get guideStandard => '標準ギャラリー';

  @override
  String get guideStandardHint => '生成した画像とパラメーターを自動で保存します。';

  @override
  String get guideTempHint =>
      'キャンバスごとに一時保存します。終了時の整理前にギャラリーへ登録するか ZIP に書き出せます。';

  @override
  String get guideNewTemp => '新規キャンバスも一時ギャラリーで開始';

  @override
  String get guideFormat => '個別保存の既定形式';

  @override
  String get guideJpgHint =>
      'JPG は生成情報を保持しません。復元したい場合は PNG または WebP と「元のメタデータを保持」を選んでください。';

  @override
  String get guideReady => '画像生成の接続を設定しました。';

  @override
  String get guideNotReady => '設定を保存しました。生成を始めるときに「マイページ → アカウントと接続」で登録できます。';

  @override
  String get guideNoAccess => '未設定';

  @override
  String get guideSavedOfficial => '公式トークン · 保存済み';

  @override
  String get guideBotReady => 'Bot アカウント · 認証済み';

  @override
  String get guideNoBot => '未認証 · 必要時に有効化';

  @override
  String get guideSaveFormat => '保存先と形式';

  @override
  String get guideMode => 'ギャラリーモード';

  @override
  String get guideTips => 'デスクトップのヒント';

  @override
  String get guideImportTip => '生成情報をキャンバスに取り込む';

  @override
  String get guideImportTipBody => '原画像を創作ページにドロップし、プレビューで取り込む項目を選びます。';

  @override
  String get guideStudioTip => 'プロンプトワークベンチを開く';

  @override
  String get guideStudioTipBody =>
      'プロンプトカードを展開すると 3 ペイン画面が開きます。名前付きブロックを選ぶと全体や個々のタグを編集できます。';

  @override
  String get guideTempTip => '一時画像を選択して登録・書き出し';

  @override
  String get guideTempTipBody =>
      '一時ギャラリーの「一括処理」から、選択した画像を標準ギャラリーに登録するか ZIP に保存できます。';

  @override
  String get guideToolsTip => '画像を比較して生成情報を確認';

  @override
  String get guideToolsTipBody =>
      '画像比較で原画像を A・B に置きます。画像メタデータでは情報の確認・編集とコピーの一括出力ができます。';

  @override
  String get temporaryNewCanvas => '新規キャンバスは一時ギャラリーで開始';

  @override
  String get temporaryNewCanvasHint =>
      '新規作成・複製・復元したキャンバスを一時ギャラリーで開始します。既存のキャンバスは変わりません。';

  @override
  String get guideTempDetail =>
      'お気に入りや通常ギャラリーへ移した画像は残ります。個別保存と ZIP は選んだフォルダーへ書き出され、「保存済みに追加」が有効な場合は個別保存も Plana に残ります。ZIP 書き出し後も終了時の整理は適用されます。';

  @override
  String get guideNewTempShort => '新規キャンバスも一時ギャラリー';

  @override
  String get captureCrashDumps => 'ネイティブクラッシュダンプを保存';

  @override
  String get captureCrashDumpsHint =>
      'Windows の異常終了時に小さなメモリダンプを端末に保存します。レポートへの添付は書き出し時に選べます。';

  @override
  String get interruptedSessionNotice =>
      '前回のセッションは正常に終了しませんでした。その診断レポートを書き出しますか？';

  @override
  String get cleanDiagnosticLogs => '診断履歴を消去';

  @override
  String get cleanDiagnosticLogsBody =>
      '終了したセッションの診断履歴、詳細ログ、クラッシュダンプを削除します。必要なレポートは先に書き出してください。実行中のウィンドウは記録を続けます。';

  @override
  String diagnosticStorageHint(String size) {
    return '合計 $size。右側は終了したセッションから解放できる容量です。';
  }

  @override
  String get diagnosticCleanupPartial => '一部の診断ファイルを削除できませんでした。後でもう一度お試しください。';

  @override
  String get rulesSettingsTabHint => '参照資料・ルール・プリセット';

  @override
  String get imageImportExtractWithAi => 'AI でプロンプトを抽出';

  @override
  String get galleryExportNoFilename => '画像に使える新しいファイル名が見つかりませんでした。';

  @override
  String get galleryExportOutsideTemporary => '一時ギャラリーの外にある保存先を選択してください。';

  @override
  String get imageImportPromptsOnly => 'プロンプトのみ';

  @override
  String get imageImportWithCharacters => 'キャラも含める';

  @override
  String get imageImportFullSetup => 'すべて再現';

  @override
  String get imageImportReplaceAll => 'すべて置換';

  @override
  String get imageImportReplaceAllHint => 'すべてのセクションを消去し、選択したプロンプトをメインに書き込みます。';

  @override
  String get imageImportAddSectionHint =>
      'メインと既存のセクションを残し、番号付きの「画像インポート」セクションを追加します。';

  @override
  String get imageImportReplaceMainHint => 'メインで選択したプロンプトだけを置き換え、他のセクションは残します。';

  @override
  String imageImportSectionName(int n) {
    return '画像インポート$n';
  }

  @override
  String get imageImportAlbumUnavailable => '元のギャラリーが変更されたため、現在のギャラリーを使用します。';

  @override
  String get imageImportAlbumAfter => 'インポート完了後に切り替えます。';

  @override
  String get imageImportAlbumKeep => '現在のギャラリーを使用します。';

  @override
  String get imageImportAlbumEditing => '編集中のため、現在のギャラリーを使用しました。編集後に切り替えられます。';

  @override
  String imageImportBrowseGallery(String name) {
    return '表示中のギャラリー：$name';
  }

  @override
  String get imageImportSaveHere => '新しい画像もここに保存します';

  @override
  String get imageImportSummary => 'インポート内容';

  @override
  String get imageImportUseAsReference => '参照画像として使う';

  @override
  String get imageImportCopyMetadata => 'すべてのメタデータをコピー';

  @override
  String imageImportPositiveSections(int n) {
    return '正のプロンプト $n セクション';
  }

  @override
  String imageImportParameterCount(int n) {
    return '設定 $n 件';
  }

  @override
  String imageImportLoraCount(int n) {
    return 'LoRA $n 件';
  }

  @override
  String get imageImportApplyPreset => 'プリセットを読み込む';

  @override
  String get imageImportStripPreset => 'プリセットを除去';

  @override
  String get imageImportStrip => '除去';

  @override
  String imageImportPresetRemoved(String name) {
    return 'プリセット「$name」を除去';
  }

  @override
  String get imageImportStripAndSwitch => '埋め込みテキストを除き、このプリセットに切り替えます';

  @override
  String get imageImportStripAndKeep => '埋め込みテキストを除き、現在のプリセットを使います';

  @override
  String imageImportSwitchAlbum(String name) {
    return '「$name」に切り替え';
  }

  @override
  String get imageImportReading => '画像を読み込み中…';

  @override
  String get imageImportReferenceImage => '参照画像';

  @override
  String get imageImportNoSettings =>
      'この画像には生成設定がありません。参照画像として使うか、AI でプロンプトを抽出できます。';

  @override
  String imageImportSelectedCount(int n) {
    return '選択した $n 件をインポート';
  }

  @override
  String get imageImportExtracted => '抽出したタグを正のプロンプトに追加しました。';

  @override
  String get imageImportExtractTitle => 'AI プロンプト抽出結果';

  @override
  String get imageImportExtractAction => '抽出したプロンプトをインポート';

  @override
  String get imageImportNegativeIncluded => 'ネガティブプロンプトあり';

  @override
  String get imageImportSelectCharacters => 'すべてのキャラを選択';

  @override
  String get imageImportUpscaling => 'アップスケール中…';

  @override
  String get imageImportUpscaleHint => 'NAI で 2 倍に拡大 · 1～4 ポイント · 選択中のギャラリーに保存';

  @override
  String imageImportSwitchModel(String model) {
    return '$model に切り替え';
  }

  @override
  String imageImportModelNeedsBot(String model) {
    return '$model に切り替えるには Bot でログインしてください。';
  }

  @override
  String imageImportSupportedRange(String min, String max) {
    return '対応範囲：$min～$max';
  }

  @override
  String get imageImportUnsupportedSampler => '非対応のサンプラー';

  @override
  String get imageImportUnsupportedScheduler => '非対応のスケジューラー';

  @override
  String imageImportVibeName(int n) {
    return 'インポートした Vibe $n';
  }

  @override
  String get imageImportLoraMatching => '照合中…';

  @override
  String get imageImportLoraUnmatched => '未照合';

  @override
  String get imageImportLoraNameMatch => '名前が一致しました。バージョンが異なる場合があります。';

  @override
  String get imageImportLoraInLibrary => 'ライブラリに登録済み';

  @override
  String imageImportCivitaiBase(String model) {
    return 'Civitai · ベースモデル：$model';
  }

  @override
  String get imageImportCivitaiDownload => 'Civitai · インポート後にダウンロード';

  @override
  String get imageImportLoraNotFound => 'ライブラリと Civitai に見つかりません';

  @override
  String get imageImportLoraNoHash => 'ハッシュがないため、名前でのみ照合します。';

  @override
  String get imageImportExtractNeedsBot =>
      'AI でプロンプトを抽出するには、マイページで Bot にログインしてください。';

  @override
  String get imageImportExtractFailed => 'プロンプトを抽出できませんでした。しばらくしてから再試行してください。';

  @override
  String get imageImportTaggerHint => 'Danbooru のタグでキャラ・画風・一般タグを識別します。';

  @override
  String get galleryExportSampleRule =>
      '各グループでは選択した画像、お気に入り、その他の順に優先し、同じ優先度なら最新の 1 枚を残します。シードはグループ分けに使いません。';

  @override
  String get galleryExportKeep => 'ギャラリーの画像を残す';

  @override
  String get galleryExportDeleteSelected => '選択した画像を削除';

  @override
  String get galleryExportKeepSamples => '各グループに 1 枚残す';

  @override
  String get galleryExportRemoveOthers => '各グループに 1 枚残して他の画像を削除';

  @override
  String get galleryExportClearAll => '「すべての作品」を空にする';

  @override
  String get galleryExportClearDefault => '「すべての作品」を空にして、標準ギャラリーを残す';

  @override
  String get galleryExportDeleteAlbum => '画像とギャラリーを削除';

  @override
  String get galleryExportDirectoryPicker => '画像のエクスポート先を選択';

  @override
  String galleryExportConfirmQuestion(String operation) {
    return '画像をエクスポートして「$operation」を実行しますか？';
  }

  @override
  String galleryExportCounts(int exported, String name, int deleted) {
    return '選択した $exported 枚をエクスポートし、「$name」から $deleted 枚を削除します。';
  }

  @override
  String galleryExportUnselected(int n) {
    return 'エクスポート対象に含まれない $n 枚も削除されます。';
  }

  @override
  String galleryExportShared(int n) {
    return '他のギャラリーにも登録されている $n 枚は、そちらからも削除されます。';
  }

  @override
  String galleryExportSamplesRetained(int n) {
    return 'サンプルを $n 枚残します。';
  }

  @override
  String galleryExportMissingMetadata(int n) {
    return '生成情報が不足している $n 枚は個別に残します。';
  }

  @override
  String get galleryExportDeleteSuccessful =>
      '選択した画像のうち、エクスポートに成功したものだけを削除します。';

  @override
  String get galleryExportWaitForSuccess =>
      '選択した画像がすべて書き出された後に整理します。失敗または停止した場合、ギャラリーはそのままです。';

  @override
  String get galleryExportFixedScope => 'この標準ビューでは選択した画像だけ削除できます。';

  @override
  String get galleryExportStoppedClean => '停止しました。ギャラリーはそのままです。';

  @override
  String get galleryExportIncomplete => '一部の画像を書き出せなかったため、ギャラリーの整理を中止しました。';

  @override
  String get galleryExportGalleryChanged =>
      'ギャラリーが変更されました。選択内容を確認してから、もう一度整理してください。';

  @override
  String get galleryExportGenerationActive =>
      'このギャラリーには生成中の画像があるため、ギャラリーを残しました。';

  @override
  String galleryExportPartialDelete(int deleted, int remaining) {
    return '$deleted 枚を削除しました。$remaining 枚は削除できなかったため、残りの画像とギャラリーを残しました。後でもう一度お試しください。';
  }

  @override
  String galleryExportKeptChanged(int n) {
    return '$n 枚を削除しました。新しい画像または生成タスクがあるため、ギャラリーを残しました。';
  }

  @override
  String get galleryExportClearedDefault => '「すべての作品」を空にし、標準ギャラリーを残しました。';

  @override
  String galleryExportDeletedNamed(String name) {
    return '「$name」を空にして削除しました。';
  }

  @override
  String galleryExportDeletedKept(int deleted, int kept) {
    return '$deleted 枚を削除し、サンプルを $kept 枚残しました。';
  }

  @override
  String galleryExportDeletedExported(int n) {
    return 'エクスポート済みの画像を $n 枚削除しました。';
  }

  @override
  String get galleryExportChooseDirectory => '先にエクスポート先のフォルダーを選択してください。';

  @override
  String get galleryExportPreparing => 'エクスポートの準備中';

  @override
  String get galleryExportMissingDirectory =>
      'エクスポート先のフォルダーが見つかりません。選び直してください。';

  @override
  String get galleryExportChangedSelection => '選択した画像が変更されました。画面を閉じて選び直してください。';

  @override
  String get galleryExportWaitBeforeClear => '生成が終わってから「すべての作品」を空にしてください。';

  @override
  String get galleryExportWaitBeforeDelete => 'このギャラリーの生成タスクが完了してから削除してください。';

  @override
  String get galleryExportRunning => 'エクスポート中';

  @override
  String get galleryExportFinishing => 'エクスポートを完了しています';

  @override
  String get galleryExportStopped => '停止しました';

  @override
  String galleryExportCleanupError(int n, String error) {
    return '$n 枚をエクスポートしましたが、ギャラリーの整理が完了しませんでした：$error';
  }

  @override
  String galleryExportSelection(String name, int n) {
    return '「$name」· $n 枚選択中';
  }

  @override
  String get galleryExportFolderDate => 'エクスポート日を使う';

  @override
  String get galleryExportFolderGallery => 'ギャラリー名を使う';

  @override
  String get galleryExportOnlyHint => 'どれも選ばなければ、画像の書き出しだけを行います。';

  @override
  String get galleryExportSelectedHint => 'エクスポートに成功した選択画像を削除します。';

  @override
  String get galleryExportGroupHint => 'このギャラリーでエクスポート対象に選んでいない画像も整理されます。';

  @override
  String get galleryExportClearDefaultHint =>
      '選択していない画像も含めてすべての画像を消去し、標準ギャラリーを残します。';

  @override
  String get galleryExportClearGalleryHint =>
      '選択していない画像も含めて、このギャラリーのすべての画像とギャラリー自体を削除します。';

  @override
  String get galleryExportStopping => '停止中…';

  @override
  String get galleryExportStop => 'エクスポートを停止';

  @override
  String galleryExportSubmit(int n) {
    return '$n 枚をエクスポート';
  }

  @override
  String get galleryExportMissingImage => '元の画像ファイルが見つからないか、空です。';

  @override
  String get galleryExportWriteFailed => '書き出したファイルを検証できませんでした。';

  @override
  String get galleryExportOutsideDirectory => 'サブフォルダーは選択したフォルダー内に指定してください。';

  @override
  String get gallerySaveNewTo => '新しい画像の保存先';

  @override
  String galleryBrowseNamed(String name) {
    return 'ギャラリーを開く：$name';
  }

  @override
  String get galleryEmptyPhotos => 'このギャラリーにはまだ画像がありません';

  @override
  String get galleryDeleted => 'このギャラリーは削除されました';

  @override
  String get galleryBrowsing => '閲覧中';

  @override
  String get galleryLoad => 'ギャラリーを開く';

  @override
  String galleryChooseFrom(String name) {
    return '$nameから選択';
  }

  @override
  String get galleryUseCover => 'このカバーを使う';

  @override
  String get galleryCoverError => 'カバーを作成できませんでした。別の画像を選んでください。';

  @override
  String get galleryRemoveHere => 'このギャラリーから外す';

  @override
  String gallerySourceName(String name) {
    return '移動元：$name';
  }

  @override
  String get galleryAddToMany => '追加先（複数選択可）';

  @override
  String galleryAffected(int n) {
    return '対象：$n 枚';
  }

  @override
  String galleryOutsideSource(int n) {
    return '移動元に含まれない画像：$n 枚';
  }

  @override
  String get galleryAlreadyAtTarget => '選択した画像はすでに対象のギャラリーにあります。';

  @override
  String galleryCopiedCount(int n) {
    return '$n 枚をコピーしました';
  }

  @override
  String galleryMovedCount(int n) {
    return '$n 枚を移動しました';
  }

  @override
  String get galleryCopyTo => 'ギャラリーにコピー';

  @override
  String get galleryMoveTo => 'ギャラリーに移動';

  @override
  String get galleryCopyHint => '各ギャラリーに個別のコピーを保存します。コピーは「すべての画像」にも表示されます。';

  @override
  String get galleryMoveAllHint => '元のギャラリーから移動先に移します。「すべての画像」には引き続き表示されます。';

  @override
  String get galleryMoveHereHint => 'このギャラリーから選択した移動先に移します。他のギャラリーのコピーは残ります。';

  @override
  String galleryCopySelection(int n, int total) {
    return 'コピー（$n 枚 × $total か所）';
  }

  @override
  String galleryHistoryPick(int total) {
    return '全 $total 枚 · クリックして選択';
  }

  @override
  String galleryHistoryMulti(int total, int n) {
    return '全 $total 枚中 $n 枚を選択 · クリックまたはドラッグで選択';
  }

  @override
  String get galleryHistoryEmpty => '生成した画像はここに表示されます。';

  @override
  String galleryAddImages(int n) {
    return '追加（$n 枚）';
  }

  @override
  String galleryTrashRetention(int days) {
    return '$days 日後に完全に削除されます。復元すると元の位置と現存するギャラリーに戻ります。';
  }

  @override
  String galleryTrashDay(String day, int days) {
    return '$dayに削除 · 残り $days 日';
  }

  @override
  String get galleryDeleteFailedKept => '削除できませんでした。画像は残っています。';

  @override
  String galleryPurged(int n) {
    return '$n 枚を完全に削除しました';
  }

  @override
  String get galleryRestInTrash => '残りの画像はごみ箱にあります。';

  @override
  String get galleryTrashRestoreFailed => '復元結果を保存できませんでした。ディスクを確認して再試行してください。';

  @override
  String galleryFavoriteRestoreFailed(String error) {
    return 'お気に入りを復元できませんでした：$error';
  }

  @override
  String galleryClearedCount(int n) {
    return '$n 枚を削除しました。ギャラリーは残っています。';
  }

  @override
  String galleryClearFailed(int n, int remaining) {
    return '$n 枚を削除しました。削除できなかった $remaining 枚は残っています。';
  }

  @override
  String galleryDeleteContents(int n) {
    return 'このギャラリー（画像 $n 枚）を削除しますか？';
  }

  @override
  String galleryDeleteExclusive(int n) {
    return 'このギャラリーだけにある $n 枚は「すべての画像」からも削除されます。';
  }

  @override
  String galleryKeepShared(int n) {
    return '他のギャラリーにもある $n 枚は残ります。';
  }

  @override
  String get galleryDeleteEmpty => '空のギャラリーだけを削除します。';

  @override
  String get galleryDeleteBusy => '画像を生成中のためギャラリーを残しました。';

  @override
  String get galleryDeleteChanged => '内容が変わったためギャラリーを残しました。確認して再試行してください。';

  @override
  String get galleryDeleteFilesRemain =>
      '一部の画像を削除できませんでした。画像とギャラリーは残っています。再試行してください。';

  @override
  String galleryDeletedReason(int n, String reason) {
    return '$n 枚を削除しました。$reason';
  }

  @override
  String get galleryReadingParams => '画像の設定を読み込み中…';

  @override
  String get galleryMissingSettings => '設定の記録がありません。画像をインポートするとメタデータを読み取れます。';

  @override
  String get galleryNoPositive => '正のプロンプトなし';

  @override
  String get galleryNoSettings => '生成設定の記録なし';

  @override
  String galleryModelSteps(int steps, String model) {
    return '$steps ステップ · $model';
  }

  @override
  String get galleryTimeUnknown => '生成日時不明';

  @override
  String galleryImageInLibrary(String name, String id) {
    return '$name · 画像 $id';
  }

  @override
  String get galleryClickAgain => 'もう一度クリックして削除';

  @override
  String get galleryDoubleDelete => '削除（2 回クリック）';

  @override
  String galleryJobIn(String name) {
    return 'ジョブ · $name';
  }

  @override
  String galleryDeleteError(String error) {
    return '削除できませんでした：$error';
  }

  @override
  String get galleryCopiedImage => 'ギャラリーの保存設定で画像をコピーしました。';

  @override
  String get galleryClipboardBusy => 'クリップボードを使用できません。もう一度コピーしてください。';

  @override
  String galleryBaseLoadFailed(String error) {
    return '元画像を読み込めませんでした：$error';
  }

  @override
  String galleryFolderFailed(String error) {
    return 'フォルダーを選択できませんでした：$error';
  }

  @override
  String get galleryJpgDate => 'JPEG は生成設定を除き、生成日時を保持します。';

  @override
  String get galleryStripKeepDate => '生成情報を削除し、生成日時を保持';

  @override
  String galleryClearAllBody(int n) {
    return '全 $n 枚の画像と設定、ギャラリーへの登録を完全に削除します。「すべての画像」や他のギャラリー、エクスポート済みのファイルは残ります。';
  }

  @override
  String galleryDeletedWithImages(int n) {
    return 'ギャラリーと画像 $n 枚を削除しました。';
  }

  @override
  String galleryInputTooLarge(int w, int h) {
    return '$w×$h の画像は画像変換の上限（3,145,728 画素）を超えています。拡大前の画像か小さな画像を使ってください。下の設定は変更できます。';
  }

  @override
  String get createKreaSchedule =>
      'Krea 2 では通常、Karras より Simple のほうが良い結果になります。';

  @override
  String get createRandomSeedHint => 'シードを消去し、生成ごとにランダム化';

  @override
  String createTapToSet(String label, String value) {
    return '$label：$value · クリックして変更';
  }

  @override
  String createLoopRange(int limit) {
    return '1～$limit の整数を入力';
  }

  @override
  String get createLoopEstimate => '枚数を入力すると見積もりを表示します';

  @override
  String get createLoopNeedCount => '生成枚数を入力';

  @override
  String get createSizePaid => '有料';

  @override
  String get createSizeOverLimit => '上限超過';

  @override
  String get createBotAccount => 'Bot アカウント';

  @override
  String createRestoredVersion(String time) {
    return '$time の版を復元しました';
  }

  @override
  String createCloseCanvas(String name) {
    return 'キャンバス「$name」を閉じる';
  }

  @override
  String get createDisableHires => '高解像度再描画を無効にする';

  @override
  String get createEnableHires => '高解像度再描画を有効にする';

  @override
  String get createFollowSteps => 'メインのステップ数を使用';

  @override
  String createImageSizeAdjusted(int w, int h) {
    return '元画像に合わせて解像度を $w×$h に変更しました';
  }

  @override
  String get createPositiveReplaced => '正のプロンプトを置き換えました';

  @override
  String get createOrganizedPrompt => '整理したプロンプト';

  @override
  String createRefLimitDropped(int limit, int n) {
    return '参照画像は $limit 枚までです。$n 枚をスキップしました。';
  }

  @override
  String createRefLimit(int limit) {
    return '上限は $limit 枚です。先に 1 枚削除してください。';
  }

  @override
  String get createImportStyleRef => 'スタイル参照画像を読み込む';

  @override
  String get createStyleRefTurbo =>
      '公式のスタイル LoRA は Turbo で学習しています。Raw ではにじみや遠近感の崩れが生じることがあります。';

  @override
  String createDragLabel(String label) {
    return '$label · ドラッグで並べ替え';
  }

  @override
  String get createVibePreview => 'Vibe 参照画像';

  @override
  String get createSavedInpaint => 'インペイント用に保存しました';

  @override
  String createInpaintSaveError(String error) {
    return '選択範囲を保存できませんでした：$error';
  }

  @override
  String get createCfgNegativeHint =>
      'CFG が 1 のとき負のプロンプトは反映されません。使用するには CFG を 1 より大きくしてください。';

  @override
  String get createOneStyleHint =>
      '複数の参照画像を使うと、画像内の物体まで反映される場合があります。画風だけを反映するには 1 枚を使ってください。';

  @override
  String createTokensMedium(int pos) {
    return '正：$pos · Medium の負のプロンプトは固定です';
  }

  @override
  String createTokens(int pos, int neg) {
    return '正：$pos · 負：$neg';
  }

  @override
  String get createClickRename => 'クリックして名前を変更';

  @override
  String get createDragOrder => 'ドラッグで並べ替え';

  @override
  String get createReferencePreview => '参照画像のプレビュー';

  @override
  String get createWalletBalance => 'ウォレット残高';

  @override
  String get createWalletRelay => 'ウォレットと中継';

  @override
  String get createWalletQuota => 'ウォレットと利用枠';

  @override
  String get createLegacyBilling => '旧請求明細';

  @override
  String get createViewBill => '明細を見る';

  @override
  String get createUnavailable => '取得できません';

  @override
  String get createPointBalance => 'ポイント残高';

  @override
  String createImagesPerDay(String value) {
    return '$value 枚／日';
  }

  @override
  String get createPlatformQuota => '全体の利用枠';

  @override
  String createQuotaBonus(String value) {
    return '特典 +$value';
  }

  @override
  String get createQuotaUnlimited => '現在は利用枠を消費しません。';

  @override
  String get createQuotaAdmin => '管理者には利用枠の制限がありません。';

  @override
  String createDurationMinutes(int minutes) {
    return '$minutes 分';
  }

  @override
  String createDurationHours(String value) {
    return '$value 時間';
  }

  @override
  String createDurationDays(String value) {
    return '$value 日';
  }

  @override
  String createLoraFavorited(String name) {
    return '「$name」はライブラリにあるため、お気に入りに追加しました。';
  }

  @override
  String createLoraUploaded(String name) {
    return '「$name」をアップロードしました。LoRA 管理から追加できます。';
  }

  @override
  String get createDownloadFailed => 'ダウンロード失敗';

  @override
  String createLoraDownloadError(String name, String error) {
    return '「$name」をダウンロードできませんでした：$error';
  }

  @override
  String createLoraReady(String name) {
    return '「$name」をダウンロードしました。使用できます。';
  }

  @override
  String createLoraAdd(String name) {
    return '「$name」をダウンロードしました。LoRA 管理から追加できます。';
  }

  @override
  String createLoraUploading(String name, String progress) {
    return 'LoRA · $name をアップロード中 $progress';
  }

  @override
  String createLoraQueued(int n) {
    return 'LoRA · 待機中 $n 件';
  }

  @override
  String createDownloading(String progress) {
    return 'ダウンロード中 $progress';
  }

  @override
  String get createLoraWaitHint => 'ダウンロード後に変更できます。メタデータの値は保存されています。';

  @override
  String createInspirationExists(String name) {
    return '「$name」はすでにインスピレーションにあります。';
  }

  @override
  String createPixelCount(int n) {
    return '$n ピクセル';
  }

  @override
  String createResizePane(String name, String dimension) {
    return 'ドラッグで「$name」の$dimensionを変更。ダブルクリックで元に戻す。';
  }

  @override
  String get createV5QuotaHelp =>
      'V5 の利用枠は以前から Bot で生成していたユーザー向けです。利用申請は管理者に連絡してください。他のモデルは通常どおり使えます。';

  @override
  String createRefillTime(String value, String duration) {
    return '1 日 $value 枚回復 · 満回復まで約 $duration';
  }

  @override
  String createLoraPending(int n) {
    return 'ダウンロード中の LoRA：$n 件。完了後に自動で適用されます。';
  }

  @override
  String get unknownErrorLabel => '原因不明';

  @override
  String get createInstanceStarting => '起動中';

  @override
  String get createInstanceStopping => '停止中';

  @override
  String get createInstanceStartFailed => '起動失敗';

  @override
  String get createDedicatedStopped => '専用 · 停止中';

  @override
  String get createFreeShared => '共有（無料）';

  @override
  String get createInstanceOffline => '未起動';

  @override
  String get createDedicatedCompute => '専用 GPU';

  @override
  String get createDedicatedInstance => '専用インスタンス';

  @override
  String createHourlyRate(String price) {
    return '$price 元／時';
  }

  @override
  String createStartInstances(int n, String price) {
    return '$n 台起動 · $price 元／時';
  }

  @override
  String get createStartInstance => 'インスタンスを起動';

  @override
  String createUptimeLimit(int hours) {
    return '最長稼働時間：$hours 時間';
  }

  @override
  String get createInstanceRunning => '稼働中';

  @override
  String createInstanceCount(int n) {
    return '$n 台';
  }

  @override
  String get createBilledTime => '課金時間';

  @override
  String get createInstanceCost => '料金';

  @override
  String createStatusError(String error) {
    return '状態を更新できませんでした：$error';
  }

  @override
  String get createStopFailed => '停止できませんでした。後でもう一度お試しください。';

  @override
  String createStoppedCharge(String duration, String price) {
    return '停止しました · $duration 分 · $price';
  }

  @override
  String createStopAllCount(int n) {
    return '全 $n 台を停止して精算';
  }

  @override
  String get createStopPay => '停止して精算';

  @override
  String createStopNamed(String name) {
    return '「$name」を停止しますか？';
  }

  @override
  String createStoppedName(String name, String price) {
    return '$name を停止しました · $price';
  }

  @override
  String get createStopAllPay => 'すべて停止して精算';

  @override
  String createStartAnother(String name) {
    return 'もう 1 台起動 · $name';
  }

  @override
  String get createComputeSource => '計算リソース';

  @override
  String createVram(int n) {
    return 'VRAM $n GB';
  }

  @override
  String createCpuCores(int n) {
    return 'CPU $n コア';
  }

  @override
  String get createNoAutoStop => '自動停止しない';

  @override
  String get createFailedDestroyed => '起動に失敗し、インスタンスは自動削除されました。';

  @override
  String get createRouteDisconnected =>
      '生成は無料の共有キューを使用中です。このインスタンスを起動すると、使われなくても料金が発生します。';

  @override
  String createBootTime(int a, int b) {
    return '起動には約 $a 秒、最初の画像ではモデル読み込みにさらに約 $b 秒かかります。';
  }

  @override
  String get createBootBilling => '起動時間も課金対象です。準備ができるまで生成は無料キューを使います。';

  @override
  String createStopOneBody(String duration, String price, int n) {
    return '利用時間 $duration、料金 $price で精算します。他の $n 台は稼働を続けます。このインスタンスとデータは削除されます。';
  }

  @override
  String createStopBody(String duration, String price, int n) {
    return '利用時間 $duration、料金 $price で精算します。インスタンスとデータは削除されます。次の起動には約 $n 秒かかります。';
  }

  @override
  String createStopAllNotice(int n) {
    return 'すべてのインスタンス（$n 台）を停止します。';
  }

  @override
  String get createAnimaTurbo => '蒸留版 · 12 ステップ · 下描き向け';

  @override
  String get createAnimaAesthetic => '画風調整版 · 36 ステップ · スタイルの試作向け';

  @override
  String get createAnimaBase => 'ベースモデル · 36 ステップ';

  @override
  String get createAnimaBeta => 'コミュニティ拡張版 · 7 月までのデータ · LoRA の効果は弱め';

  @override
  String get createKreaTurbo => '蒸留版 · 8 ステップ · 最速 · 負のプロンプト無効';

  @override
  String get createKreaRaw => 'ベースモデル · 36 ステップ · 負のプロンプト対応';

  @override
  String get galleryNameLength => 'ギャラリー名は 1～40 文字で入力してください。';

  @override
  String get galleryNameExists => '同じ名前のギャラリーがあります。';

  @override
  String get galleryFixedRename => '標準ギャラリーの名前は変更できません。';

  @override
  String get galleryFixedDelete => '標準ギャラリーは削除できません。';

  @override
  String get gallerySelectTarget => '移動先のギャラリーを選んでください。';

  @override
  String get galleryCopyChanged => '画像またはコピー先が変わりました。画像を選び直してください。';

  @override
  String get galleryCopiesRemain => '一部のコピーを削除できませんでした。後で再試行してください。';

  @override
  String get galleryFixedCover => '標準ギャラリーのカバーはアイコンです。';

  @override
  String get galleryReadOnly => 'ギャラリーを復旧するまで編集できません。';

  @override
  String get galleryMarkDisk =>
      '画像は保存されましたが、ギャラリーの状態を書き込めませんでした。空き容量を確認してください。';

  @override
  String get galleryUnfavoriteError => 'お気に入りから外せませんでした。再試行してください。';

  @override
  String get galleryTempSourceMissing => '一時画像または生成設定を読み込めませんでした。';

  @override
  String get galleryAutoExportFailed =>
      '画像はアプリ内に保存しました。出力先への書き出しに失敗したため、ギャラリーから再度エクスポートしてください。';

  @override
  String get gallerySelectionMissing => '選択した画像はありません。選び直してください。';

  @override
  String get galleryCopyReadFailed => '画像または設定を読み込めなかったため、コピーを中止しました。';

  @override
  String get galleryTrashSaveFailed =>
      'ごみ箱の変更を保存できませんでした。画像は残っています。ディスクを確認してください。';

  @override
  String get galleryRestoreMissing =>
      '元画像がないため復元できません。項目を削除するには完全削除を再試行してください。';

  @override
  String get galleryExpiredPending => '期限切れ画像の削除が完了しませんでした。後で再試行してください。';

  @override
  String get galleryCleanupBusy => '生成と保存が終わってから画像を整理してください。';

  @override
  String get createRandomCharacter => 'この作品からキャラクターをランダムに選択';

  @override
  String get createKeepInserting => '連続挿入';

  @override
  String gallerySaveNamed(String name) {
    return '新しい画像の保存先：$name';
  }

  @override
  String get galleryEmptyScope => 'このギャラリーには画像がありません';

  @override
  String galleryDeletedWithShared(int n, int remaining) {
    return 'ギャラリーと画像 $n 枚を削除しました。他のギャラリーでも使う $remaining 枚は残っています。';
  }

  @override
  String get createRefReadError => 'この参照画像を読み込めませんでした。';

  @override
  String get createNoCharacterToPick => '選択できるキャラクターがいません。';

  @override
  String createTranslateSuggestion(String q) {
    return '「$q」を英語のタグに翻訳して挿入';
  }

  @override
  String createInsertSuggestion(String q) {
    return '「$q」をそのまま挿入';
  }

  @override
  String get createSuggestKeysEmpty => '↑↓ 選択    Enter 挿入    Esc 閉じる';

  @override
  String get createSuggestKeys =>
      '↑↓ 選択    Enter 置換    Shift+Enter 連続挿入    Tab 分類切替    Esc 閉じる';

  @override
  String get createSortByPopularity => '人気順';

  @override
  String get createSortAlphabetically => '名前順';

  @override
  String get createUpscaleSessionMissing => 'アップスケールするには Bot アカウントにログインしてください。';

  @override
  String get createSubmittingToBackend => 'リクエストを送信中…';

  @override
  String get createNaiUpscaleFailed => 'NAI のアップスケールに失敗しました';

  @override
  String get galleryZipFolderMissing => '保存先のフォルダーが見つかりません。';

  @override
  String galleryZipIncomplete(String name) {
    return '「$name」の ZIP を作成できませんでした。一時画像は保持されています。';
  }

  @override
  String get galleryZipSelection => '選択分';

  @override
  String get createPngConvertFailed => '画像を PNG に変換できませんでした。';

  @override
  String get createUpscaleMinimum => 'アップスケールには縦横ともに 16 ピクセル以上の画像が必要です。';

  @override
  String get preferSameOutfit => '衣装も参照する';

  @override
  String get cantReachUpdateServer => '接続できません。ネットワークを確認してください。';

  @override
  String get newAlbumGroup => 'グループを作成';

  @override
  String get renameAlbumGroup => 'グループ名を変更';

  @override
  String get albumGroupName => 'グループ名';

  @override
  String get albumGroupNameInvalid => 'グループ名は1～40文字で入力してください';

  @override
  String get albumGroupNameExists => 'このグループ名はすでに使われています';

  @override
  String get albumGroupDeleted => 'グループは削除されました';

  @override
  String get ungroupedAlbums => '未分類';

  @override
  String get albumGroup => 'グループ';

  @override
  String get moveToGroup => 'グループに移動';

  @override
  String get removeFromGroup => 'グループから外す';

  @override
  String ungroupQ(String name) {
    return '「$name」を解除しますか？';
  }

  @override
  String get ungroupBody => 'アルバムと画像はすべて残ります。';

  @override
  String get ungroupAction => 'グループを解除';

  @override
  String groupUngrouped(String name) {
    return '「$name」を解除しました';
  }

  @override
  String movedAlbumsToGroup(int n, String name) {
    return '$n 件のアルバムを「$name」に移動しました';
  }

  @override
  String removedAlbumsFromGroup(int n) {
    return '$n 件のアルバムをグループから外しました';
  }

  @override
  String albumsAlreadyInGroup(String name) {
    return '選択したアルバムはすでに「$name」にあります';
  }

  @override
  String get albumsAlreadyUngrouped => '選択したアルバムは未分類です';

  @override
  String get noAlbumsInGroup => 'アルバムがありません';

  @override
  String get newAlbumInGroup => 'このグループにアルバムを作成';

  @override
  String get moveUp => '上に移動';

  @override
  String get moveDown => '下に移動';

  @override
  String get assistantQueueFull => '送信待ちのメッセージまたは添付画像が上限に達しました';

  @override
  String modelCharCapTruncated(int cap, int dropped) {
    return 'このモデルの上限は $cap 人です。$dropped 人を除外しました。';
  }

  @override
  String get trashRetention => 'ゴミ箱の保存期間';

  @override
  String get trashRetentionHint => 'ゴミ箱に移した画像は、指定した期間が過ぎると完全に削除されます。';

  @override
  String daysN(int n) {
    return '$n 日';
  }

  @override
  String get neverAutoClean => '自動削除しない';

  @override
  String get savePublicWithTag => 'タグを付けて保存';

  @override
  String get showTagWiki => '作例と Wiki';

  @override
  String get randomWorkCharacter => 'ランダムなキャラクター';

  @override
  String get sortAlbumGroups => 'グループの並べ替え';
}
