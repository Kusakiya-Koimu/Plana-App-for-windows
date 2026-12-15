// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get vaultSetupPassword => 'Backup passphrase (at least 12 characters)';

  @override
  String get vaultSetupRepeat => 'Confirm passphrase';

  @override
  String get vaultSetupTitle => 'Set up encrypted backup';

  @override
  String get vaultFirstSetup => 'New vault';

  @override
  String get vaultSetupSubtitle => 'Choose a passphrase for your cloud vault';

  @override
  String get vaultFirstTitle => 'You can start without a recovery file';

  @override
  String get vaultFirstBody =>
      'The next step generates a recovery code and lets you save an offline recovery file. Keep both in case you forget your passphrase or lose the cloud key file.';

  @override
  String get vaultSetupAction => 'Create recovery code';

  @override
  String get vaultMissingBadge => 'Missing key';

  @override
  String get vaultMissingSubtitle =>
      'The cloud vault could not be unlocked automatically';

  @override
  String get vaultMissingTitle => 'Cloud key file missing (evault.json)';

  @override
  String get vaultMissingBody =>
      'Choose the offline recovery file you saved and enter its recovery code to regain access to your existing backups.';

  @override
  String get vaultNoFile => 'Don’t have the recovery file handy?';

  @override
  String get vaultContinueCompatible => 'Continue in compatible mode';

  @override
  String get vaultRecoverTitle => 'Recover offline and reset passphrase';

  @override
  String get vaultRecoverSubtitle =>
      'Verify the recovery file and choose a new passphrase for your existing backups';

  @override
  String get vaultRecoveryStep => 'Open your recovery file and enter its code';

  @override
  String get vaultNewPassStep => 'Choose a new vault passphrase';

  @override
  String get vaultRecoveryFileHint =>
      'Choose your exported plana-recovery-*.json';

  @override
  String get vaultCodeHint =>
      'Enter the 40 hexadecimal characters. Hyphens are optional.';

  @override
  String get vaultPasswordHint => 'Enter a memorable passphrase';

  @override
  String get vaultRepeatHint => 'Enter the same passphrase again';

  @override
  String get vaultMatch => 'Passphrases match';

  @override
  String get vaultMismatch => 'Passphrases differ';

  @override
  String get vaultResetAction => 'Recover and reset';

  @override
  String get backupChooseSections => 'Select content to sync';

  @override
  String backupSelection(int count, int total) {
    return '$count of $total selected';
  }

  @override
  String backupApproximate(String size) {
    return 'about $size';
  }

  @override
  String get backupSelectOne => 'Select at least one item';

  @override
  String get backupPlanaUploadHint =>
      'Upload the selected categories to Plana Cloud in the background';

  @override
  String get backupPlanaRestoreHint =>
      'Merge data from Plana Cloud with this device by ID';

  @override
  String get backupDriveUploadHint =>
      'Compare local and cloud changes and upload new or changed content';

  @override
  String get backupDriveRestoreHint =>
      'Restore the latest Google Drive backup to this computer';

  @override
  String get backupReplaceSubtitle =>
      'Replace the selected Google Drive categories with this computer’s records';

  @override
  String get backupMergeTitle => 'How two-way merge works';

  @override
  String get backupReplaceWarning => 'Overwrite cloud data';

  @override
  String get backupCloudOnlyRemoved => 'Cloud-only items will be removed';

  @override
  String get backupWillReplace => 'Local data will replace the cloud list';

  @override
  String get backupStartAction => 'Start backup';

  @override
  String get backupRestoreAction => 'Start restore';

  @override
  String get backupReplaceAction => 'Overwrite cloud data';

  @override
  String get vaultImportCompatible => 'Import a compatible backup';

  @override
  String get vaultImportHint =>
      'Merge your older phone backup into this device. Then use Back up to Google Drive to add it to the encrypted vault.';

  @override
  String get vaultTitle => 'Encrypted backups';

  @override
  String get vaultOff => 'Compatible mode';

  @override
  String get vaultOn => 'Encryption on';

  @override
  String get vaultIntro =>
      'Encrypt inspirations, previews and Vibes. Older phones use compatible backups. Each mode keeps its own history.';

  @override
  String get vaultCreate => 'Create encrypted vault';

  @override
  String get vaultUnlock => 'Unlock vault';

  @override
  String get vaultPassword => 'Backup passphrase';

  @override
  String get vaultNewPassword => 'New passphrase (at least 12 characters)';

  @override
  String get vaultRepeat => 'Confirm new passphrase';

  @override
  String get vaultPassHint =>
      'Use at least 12 characters and enter the same passphrase twice.';

  @override
  String get vaultCode => 'Recovery code';

  @override
  String get vaultKeepCode =>
      'Keep this code somewhere safe offline. Save the recovery file as well to restore your backup if the cloud key file is lost.';

  @override
  String get vaultSaveRecovery => 'Save recovery file';

  @override
  String get vaultSavedRecovery => 'Recovery file saved';

  @override
  String get vaultSavedCode => 'I have saved the recovery code';

  @override
  String get vaultEnable => 'Enable encrypted backups';

  @override
  String get vaultSwitch => 'Switch to compatible mode';

  @override
  String get vaultSwitchHint =>
      'Your next backup will be written to the compatible history in plaintext. Existing encrypted backups are kept.';

  @override
  String get vaultChange => 'Change passphrase';

  @override
  String get vaultChangeHint =>
      'Verify with the current passphrase or recovery code, then set a new passphrase. Your files stay in place.';

  @override
  String get vaultRecover => 'Use offline recovery file';

  @override
  String get vaultChooseFile => 'Choose offline recovery file';

  @override
  String get vaultRepairHint =>
      'Choose this vault’s recovery file, enter its recovery code and set a new passphrase for the existing backups.';

  @override
  String get vaultDeviceHint =>
      'This device remembers the key in system secure storage.';

  @override
  String get vaultUnlockFailed =>
      'Verification failed. Check the passphrase, recovery code or backup file integrity.';

  @override
  String get vaultLockedHint => 'Open Encrypted backups to unlock this device.';

  @override
  String get vaultMissing =>
      'The cloud key file is missing. Use this vault’s offline recovery file.';

  @override
  String get vaultAmbiguous =>
      'Several key files were found. Use the matching recovery file to select the vault.';

  @override
  String get vaultWrong =>
      'The recovery file or key does not match a vault in this account.';

  @override
  String get vaultInvalid =>
      'The encrypted file failed its format, integrity or version check. Verify the file and try again.';

  @override
  String get quickInspirationButton => 'Quick inspiration picker buttons';

  @override
  String get quickInspirationButtonHint =>
      'Show a library button beside the main and character prompts.';

  @override
  String get removeCurrentImage => 'Remove current image';

  @override
  String get selectInspiration => 'Choose inspiration';

  @override
  String get selectCharacter => 'Choose a character';

  @override
  String get replaceCharacter => 'Replace character';

  @override
  String replaceFromInspiration(String name) {
    return 'Replace this character’s prompts with those from “$name”?';
  }

  @override
  String get quickAvatarHint =>
      'Click to preview, right-click to replace the character';

  @override
  String get promptTabPositive => 'Prompt';

  @override
  String get promptTabNegative => 'Exclude';

  @override
  String get enterPromptHint => 'Enter a prompt…';

  @override
  String get expandPrompt => 'Expand prompt';

  @override
  String get collapsePrompt => 'Collapse prompt';

  @override
  String get tapExpandPrompt => 'Click to expand and edit the prompt…';

  @override
  String get selectSection => 'Select section';

  @override
  String get sectionPrompt => 'Section prompt';

  @override
  String get expandSectionPrompt => 'Expand section prompt';

  @override
  String get collapseSectionPrompt => 'Collapse section prompt';

  @override
  String get disableSection => 'Disable section';

  @override
  String get enableSection => 'Enable section';

  @override
  String get expandCharacterPrompt => 'Expand character prompt';

  @override
  String get collapseCharacterPrompt => 'Collapse character prompt';

  @override
  String get avatarUnavailable => 'Could not load the character image';

  @override
  String get chooseSaveFolder => 'Choose a save folder';

  @override
  String get continueProcessing => 'Continue editing';

  @override
  String get useImageAsInput => 'Use the current image for image-to-image';

  @override
  String get noImg2img => 'This model does not support image-to-image';

  @override
  String get loadingImageUi => 'Loading';

  @override
  String get baseImageAction => 'Use as base image';

  @override
  String get canvasDirectorLabel => 'Director';

  @override
  String get canvasBaseImageLabel => 'Base image';

  @override
  String get saveArtworkUi => 'Save artwork';

  @override
  String get allTimeUi => 'All time';

  @override
  String get noGroupUi => 'Ungrouped';

  @override
  String get groupUi => 'Group';

  @override
  String get backToGalleryList => 'Back to galleries';

  @override
  String get autoByDate => 'By date';

  @override
  String get viewEveryImage => 'View all images';

  @override
  String get browseSaveHere => 'Browse and save here';

  @override
  String get selectedDateUi => 'Selected date';

  @override
  String get pleaseChoose => 'Select…';

  @override
  String get roundBrushUi => 'Round brush';

  @override
  String get squareBrushUi => 'Square brush';

  @override
  String get rectSelectUi => 'Rectangle selection';

  @override
  String get edgeTopUi => 'Top';

  @override
  String get edgeBottomUi => 'Bottom';

  @override
  String get edgeLeftUi => 'Left';

  @override
  String get edgeRightUi => 'Right';

  @override
  String get edgeInteger => 'Enter a non-negative integer';

  @override
  String get edgeHelp =>
      'Each edge rounds up to 64 pixels. Added areas are masked automatically. Reopen to extend further.';

  @override
  String get globalTextSize => 'App text size';

  @override
  String get pageAlignUi => 'Page alignment';

  @override
  String get navBarUi => 'Navigation bar';

  @override
  String get hideAiTopHint =>
      'Turn off to hide AI Assistant from the top navigation.';

  @override
  String get collapsePromptOption => 'Collapsible prompt cards';

  @override
  String get compactSizePresets => 'Compact size presets';

  @override
  String get compactSizePresetsHint =>
      'Use two columns of compact cards in Choose Aspect Ratio → Mine. Turn off for the classic three-column layout.';

  @override
  String get collapsePromptOptionHint =>
      'Allow the main, section and character prompt cards to collapse.';

  @override
  String get compactRolesHint =>
      'Hide portraits and show names, positions and prompts.';

  @override
  String get botUnauthorizedUi => 'Not authorized';

  @override
  String get expiresOnUi => 'Expires on';

  @override
  String get backendUi => 'Backend';

  @override
  String get revokeUi => 'Disconnect';

  @override
  String get noBotHint => 'Authorize a Bot account to start generating.';

  @override
  String get useBotGeneration =>
      'Generate with your Bot account. Usage is billed monthly.';

  @override
  String get relayUiTitle => 'NovelAI cloud relay';

  @override
  String get relayUiHint =>
      'If a direct connection to NovelAI fails and you have no local proxy, you can use Plana’s Cloudflare relay. Your account token and request pass through the relay. You can usually leave this off when using a local proxy such as Clash.';

  @override
  String get relayActiveUi =>
      'Connected to the NovelAI API via the Cloudflare relay.';

  @override
  String get systemProxyUi => 'Using the system proxy.';

  @override
  String get directActiveUi =>
      'Connected directly. The in-app proxy and cloud relay are off.';

  @override
  String get rulesSettingsTab => 'Rules';

  @override
  String get chatReadingUi => 'Reading and replies';

  @override
  String get chatTextSizeHint => 'Text size for chat messages';

  @override
  String get saveInlineHint =>
      'Generated images are also saved to the gallery.';

  @override
  String get sidebarImagesUi => 'Sidebar image buttons';

  @override
  String get sidebarFilesHint =>
      'Show a file picker in the Create sidebar. You can choose multiple files.';

  @override
  String get sidebarHistHint =>
      'Show an image history button in the Create sidebar.';

  @override
  String get sidebarPasteHint =>
      'Show a paste image button in the Create sidebar.';

  @override
  String get ocReferenceUi => 'Character references';

  @override
  String get chatMemoryUi => 'Conversation memory';

  @override
  String get promptResultUi => 'Prompt results';

  @override
  String get promptTextOnlyHint =>
      'Display prompts as text only. Import and image generation are skipped.';

  @override
  String get autoActionsUi => 'Automatic actions';

  @override
  String get autoWriteHint => 'Write generated prompts to the Create page.';

  @override
  String get autoDrawHint =>
      'Generate an image as soon as the prompt is ready.';

  @override
  String get referenceDataUi => 'Reference material';

  @override
  String get creationRulesUi => 'Creation rules';

  @override
  String get recordUi => 'Logs';

  @override
  String get saveChatLogHint =>
      'Save requests and replies from this conversation.';

  @override
  String get autoDisablePreviousSection => 'Disable the previous AI section';

  @override
  String get autoDisablePreviousSectionHint =>
      'When creating a new section, turn off the previous AI-created section without deleting its contents.';

  @override
  String get allowAiNegative => 'Allow AI to edit the negative prompt';

  @override
  String get allowAiNegativeHint =>
      'Use the AI’s global negative prompt for imports and direct generation.';

  @override
  String get importDestHint =>
      'Manual imports and automatic writes use the same destination.';

  @override
  String get closeTempChat => 'Close temporary chat';

  @override
  String get sendShortcutUi => 'Enter to send · Shift + Enter for a new line';

  @override
  String get preparingImages => 'Preparing images…';

  @override
  String get emptyHistoryFilter => 'No matching conversations';

  @override
  String get historyEmptyHint => 'No conversations yet. New chats appear here.';

  @override
  String get unpinUi => 'Unpin';

  @override
  String get pinUi => 'Pin';

  @override
  String get emptyRequired => 'Required';

  @override
  String get optionalParen => '(optional)';

  @override
  String get exampleCharacter => 'e.g. 1girl, cat ears, white hair';

  @override
  String get exampleScene => 'e.g. cherry blossoms, garden, sunlight';

  @override
  String get ocPreviewHint =>
      'Use a portrait image (832×1216) to show the full character.';

  @override
  String get stylePreviewHint => '1216×832 · 4 previews (first is the cover)';

  @override
  String get portraitHint => 'Suggested portrait size: 832×1216';

  @override
  String get landscapeHint => 'Suggested landscape size: 1216×832';

  @override
  String get sceneSizeHint =>
      'Use a square image (1024×1024) to show the mood of the scene.';

  @override
  String get linkBotHint =>
      'Authorize a Bot account to use the public library.';

  @override
  String get publicUnavailable => 'Could not load the public library';

  @override
  String get emptyPublic => 'The public library is empty';

  @override
  String noneInCategory(String category) {
    return 'No entries in $category yet';
  }

  @override
  String noCategoryMatches(String category) {
    return 'No matches in $category';
  }

  @override
  String newInCategory(String category) {
    return 'New entry in $category';
  }

  @override
  String editInCategory(String category) {
    return 'Edit entry in $category';
  }

  @override
  String nameInCategory(String category) {
    return 'Name ($category)';
  }

  @override
  String sortModeTip(String mode) {
    return 'Sort: $mode';
  }

  @override
  String aliasesAdded(int n) {
    return '($n added)';
  }

  @override
  String movePickedUi(int n) {
    return 'Move ($n)';
  }

  @override
  String copyPickedUi(int n) {
    return 'Copy ($n)';
  }

  @override
  String pasteImageShortcut(String shortcut) {
    return 'Paste image from clipboard ($shortcut)';
  }

  @override
  String imageSizeUi(int width, int height) {
    return 'Size $width×$height';
  }

  @override
  String get expandHistoryUi => 'Expand history';

  @override
  String historyCountUi(int n) {
    return 'History · $n';
  }

  @override
  String historyPartUi(int n, int total) {
    return 'History · $n / $total';
  }

  @override
  String expandEdgeMore(String edge) {
    return 'Extend $edge by 64 pixels';
  }

  @override
  String expandEdgeLess(String edge) {
    return 'Reduce $edge by 64 pixels';
  }

  @override
  String get aiSectionTarget => 'AI section';

  @override
  String get appendMainTarget => 'Append to main prompt';

  @override
  String get bothLibrariesUi => 'Local and public libraries';

  @override
  String get unusedLibrariesHint => 'Do not use inspiration library entries.';

  @override
  String get localLibraryHint => 'Use your own entries and favorites.';

  @override
  String get bothLibrariesHint =>
      'Use entries from the local and public libraries.';

  @override
  String get desktopDragPhotoHint =>
      'Hold for 0.2 seconds to select multiple images. Right-click an image to preview, reuse settings, save or delete.';

  @override
  String get mobilePhotoHint =>
      'Hold an image to preview, import, save or delete it.';

  @override
  String emptyCategoryNew(String category) {
    return 'No entries in $category. Use + to add one.';
  }

  @override
  String localCategoryTitle(String category) {
    return 'My $category';
  }

  @override
  String publicCategoryTitle(String category) {
    return 'Public $category';
  }

  @override
  String favoriteCategoryTitle(String category) {
    return 'Favorite $category';
  }

  @override
  String visibleEntriesCount(int n) {
    return '$n entries';
  }

  @override
  String visibleCharCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n characters',
      one: '1 character',
    );
    return '$_temp0';
  }

  @override
  String localProxyAddress(String address) {
    return 'Local proxy: $address';
  }

  @override
  String saveFolderStatus(String folder) {
    return 'Save to: $folder';
  }

  @override
  String get clickFolderHint => 'Click to change folder';

  @override
  String get chooseAssetName => 'Choose artwork save folder';

  @override
  String selectionMetaReadFail(String error) {
    return 'Could not read image: $error';
  }

  @override
  String historyImageReadFail(String error) {
    return 'Could not read image from history: $error';
  }

  @override
  String readMetaFail(String error) {
    return 'Could not read metadata: $error';
  }

  @override
  String get chooseIncidentSession => 'Choose a session to export';

  @override
  String assistantImageLimit(int n) {
    return 'Attach up to $n images per message';
  }

  @override
  String assistantImageNumber(int n) {
    return 'Image $n';
  }

  @override
  String assistantAttachedCount(int n) {
    return '$n images attached';
  }

  @override
  String assistantImageName(int n, String name) {
    return 'Image $n: $name';
  }

  @override
  String assistantAttachmentTitle(int n, int total) {
    return 'Attachment $n / $total';
  }

  @override
  String removeNamedImage(String label) {
    return 'Remove $label';
  }

  @override
  String get chooseImageUpdate =>
      'This version cannot open the file picker. Update the app and try again.';

  @override
  String get chooseImageRetry => 'Could not open the image picker. Try again.';

  @override
  String get clipboardImageFailed =>
      'Could not read the image from the clipboard';

  @override
  String get editAskLaterHint =>
      'Saving regenerates the answer and replaces the following conversation. Content already imported into Create is kept.';

  @override
  String get editAskHint => 'Saving generates a new answer to this question.';

  @override
  String get editAnswerHint =>
      'Future messages in this conversation use the edited reply.';

  @override
  String get editAskLabel => 'Question';

  @override
  String get editAnswerLabel => 'Reply';

  @override
  String get saveAndAnswer => 'Save and regenerate';

  @override
  String get proxyOcrLength =>
      'The text is too long. Capture just the proxy port settings.';

  @override
  String get proxyImageAddress => 'Address in screenshot or text';

  @override
  String get proxyHostPort => 'Host and port';

  @override
  String get proxyLocalMixed => 'Local HTTP / Mixed port';

  @override
  String get proxyMaxScreenshot =>
      'Use one proxy settings screenshot up to 32 MB.';

  @override
  String get proxyNoOcr =>
      'Screenshot recognition is unavailable on this platform. Paste a proxy address instead.';

  @override
  String get proxyCropScreenshot =>
      'Screenshot too large. Capture just the port settings and try again.';

  @override
  String get proxyOcrBusy => 'Recognition in progress. Try again shortly.';

  @override
  String get proxyOcrUnavailable =>
      'Windows text recognition is unavailable. Check your OCR language pack or paste the address as text.';

  @override
  String get proxyOcrFailed =>
      'Could not recognize the screenshot. Take another or paste the address.';

  @override
  String get proxyClipReadFailed =>
      'Could not read the clipboard. Copy the screenshot again.';

  @override
  String get proxyOneScreenshot =>
      'Copy one proxy settings screenshot at a time.';

  @override
  String get proxyImageTooLarge => 'Screenshot must be 32 MB or smaller.';

  @override
  String get proxyHttpAddress =>
      'Enter http://host:port using the HTTP or Mixed port in Clash.';

  @override
  String get proxyInvalidPort =>
      'Enter a host and a port from 1 to 65535. Omit paths and credentials.';

  @override
  String get proxyAuthRequired =>
      'This proxy requires authentication. Use a local HTTP or Mixed port that accepts connections without credentials.';

  @override
  String proxyProbeResponse(int status) {
    return 'The target responded through the proxy (HTTP $status). This test only checks connectivity.';
  }

  @override
  String get proxyProbeTimeout =>
      'Connection timed out. Check that Clash is running and its port and node are available.';

  @override
  String get proxyProbeOffline =>
      'Could not connect. Check whether Clash is running and the HTTP or Mixed address and port are correct.';

  @override
  String get proxyProbeTls =>
      'Secure connection failed. Check the node and certificate. Certificate validation is enabled.';

  @override
  String get proxyProbeFailed =>
      'Could not establish a proxy connection. Check the HTTP or Mixed port, node, and authentication settings.';

  @override
  String get codexCreatedSection => 'Imported into a new section';

  @override
  String codexOverflowCharacters(int count) {
    return '$count more exceed the limit';
  }

  @override
  String get clipboardCopyUi => 'Copy to clipboard';

  @override
  String organizedImagesUi(int count) {
    return 'Organized $count images';
  }

  @override
  String get phoneAlbumUi => 'Device photos';

  @override
  String get superSourceLimit =>
      'Super-resolution supports source images up to 3,145,728 pixels';

  @override
  String superCostFolder(int cost) {
    return 'Fixed 2× · $cost points · saves to the selected gallery';
  }

  @override
  String get cannotEnlargeUi => 'This image cannot be upscaled';

  @override
  String get noMagnificationUi => 'No available scale';

  @override
  String seedAppliedUi(String seed) {
    return 'Applied seed $seed';
  }

  @override
  String seedAppliedCopiedUi(String seed) {
    return 'Applied and copied seed $seed';
  }

  @override
  String get proxyToggleUnsaved =>
      'The switch took effect for this session but could not be saved. Check your disk and try again.';

  @override
  String get proxyOptionsSaved =>
      'Saved and applied. New requests use these settings. Active tasks and connections continue.';

  @override
  String get proxyOptionsUnsaved =>
      'Applied for this session, but could not save the changes. Check your disk and save again.';

  @override
  String get proxyAddressNotFound =>
      'No HTTP or Mixed proxy address was found. Capture the port settings or paste the full address.';

  @override
  String proxyAddressFilled(String address) {
    return 'Filled in $address. Check it, then choose Save and apply.';
  }

  @override
  String get proxyReadAgain =>
      'Could not read the proxy. Copy the screenshot or address and try again.';

  @override
  String get proxyClipboardEmpty =>
      'Copy a proxy settings screenshot or an address to the clipboard first.';

  @override
  String get proxyTestIncomplete =>
      'The test did not finish. Check the proxy address and try again.';

  @override
  String get proxyPasteLabel => 'Detect from clipboard';

  @override
  String get proxySaveApply => 'Save and apply';

  @override
  String get proxyTestBusy => 'Testing…';

  @override
  String get proxyTestButton => 'Test proxy';

  @override
  String get proxyNameManual => 'Display name set manually';

  @override
  String get proxyNameGeneric =>
      'Proxy app not recognized. Using a generic name.';

  @override
  String proxyNameDetected(String name) {
    return 'Detected $name';
  }

  @override
  String get relayContinuousTitle => 'Continuous generation';

  @override
  String relayContinuousCharge(String price) {
    return 'Each image costs $price. Generation continues until stopped.';
  }

  @override
  String relayPricesShared(String v5, String earlier) {
    return 'Per image · V5 $v5 · V4.5 and earlier $earlier';
  }

  @override
  String relayPricesSeparate(String v5, String v45, String earlier) {
    return 'Per image · V5 $v5 · V4.5 $v45 · Earlier $earlier';
  }

  @override
  String get artworkFolder => 'Artwork folder';

  @override
  String get openingFolder => 'Opening…';

  @override
  String autoSavePath(String path) {
    return 'Auto-save: $path';
  }

  @override
  String cannotOpenArtFolder(String path) {
    return 'Could not open the artwork folder. Check the path: $path';
  }

  @override
  String get promptTokenPriceQuery => 'Checking price…';

  @override
  String get noQuote => 'Price unavailable';

  @override
  String get relayUnavailableUi => 'Relay unavailable';

  @override
  String get relayDisabledUi => 'Relay disabled';

  @override
  String get metaChooseImage => 'Choose an image to process';

  @override
  String get metaInFolder => 'Choose input folder';

  @override
  String get metaOutFolder => 'Choose output folder';

  @override
  String metaFolderError(String error) {
    return 'Could not choose folder: $error';
  }

  @override
  String metaReadFolderError(String error) {
    return 'Could not read input folder: $error';
  }

  @override
  String get metaStripping => 'Removing metadata…';

  @override
  String get metaWriting => 'Writing metadata…';

  @override
  String get metaOneExported => 'Exported one image';

  @override
  String metaExportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get metaPreparing => 'Preparing…';

  @override
  String metaFailed(String error) {
    return 'Processing failed: $error';
  }

  @override
  String get metaCopyPath =>
      'Copy the output path and open it in File Explorer.';

  @override
  String metaOpenFolderError(String error) {
    return 'Could not open folder: $error';
  }

  @override
  String get metaReadImage => 'Read image metadata';

  @override
  String get metaAddBatch => 'Add to batch';

  @override
  String get metaCurrentImage => 'Current image';

  @override
  String get metaNoImage => 'No image selected · PNG / JPEG / WebP';

  @override
  String get metaPreviewHint => 'Choose an image to preview it.';

  @override
  String get metaNoParams =>
      'No generation settings found. You can enter new values.';

  @override
  String metaReadSource(String source) {
    return 'Loaded generation settings from $source.';
  }

  @override
  String get metaGuidance => 'Guidance';

  @override
  String get metaNoise => 'Noise strength';

  @override
  String get metaInputFolder => 'Input folder';

  @override
  String get metaOutputFolder => 'Output folder';

  @override
  String get metaFolderHint => 'Choose or paste a folder path';

  @override
  String get metaDefaultFolder => 'Leave empty to use the input folder';

  @override
  String get metaSaveLocation => 'Choose save location';

  @override
  String get metaInputImages => 'Input images';

  @override
  String get metaOutputDir => 'Output directory';

  @override
  String get metaProcessMode => 'Operation';

  @override
  String get metaStripHint => 'Remove generation settings and hidden metadata.';

  @override
  String get metaExportTemplate => 'Export template';

  @override
  String get metaActiveTemplate => 'Active template';

  @override
  String get metaDefaultTemplate => 'Default template';

  @override
  String get metaNewTemplate => 'New template';

  @override
  String get metaRenameTemplate => 'Rename template';

  @override
  String get metaDeleteTemplate => 'Delete template';

  @override
  String get metaTemplateName => 'Template name';

  @override
  String get metaDuplicateTemplate =>
      'A template with this name already exists.';

  @override
  String metaDeleteTemplateQ(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get metaTemplateUse =>
      'Changes are saved automatically. The gallery and batch processor use the active template when writing custom metadata.';

  @override
  String get metaApplyTemplate => 'Apply export template';

  @override
  String get metaSaveAsTemplate => 'Save as export template';

  @override
  String metaAppliedTemplate(String name) {
    return 'Applied “$name”.';
  }

  @override
  String metaTemplateActivated(String name) {
    return '“$name” is now the active export template.';
  }

  @override
  String metaWriteTemplateHint(String name) {
    return 'Write the active export template “$name” to the selected images.';
  }

  @override
  String get metaFieldRequired => 'Enter a value.';

  @override
  String metaIntegerMinimum(int min) {
    return 'Enter an integer of $min or greater.';
  }

  @override
  String get metaNonnegativeNumber => 'Enter a number of 0 or greater.';

  @override
  String metaInvalidFields(String fields) {
    return 'Check these fields: $fields';
  }

  @override
  String get metaPreviewEmpty =>
      'Choose an input folder or images from history to preview them here.';

  @override
  String get metaPreviewNoFiles =>
      'No images found. Check the path and refresh. Subfolders are excluded.';

  @override
  String get metaResults => 'Results';

  @override
  String get metaCancelling => 'Finishing the current image before cancelling…';

  @override
  String metaDestination(String folder) {
    return 'Output path: $folder';
  }

  @override
  String get metaChooseFolderFirst => 'Choose a folder first';

  @override
  String get metaStartBatch => 'Start batch';

  @override
  String metaBatchSelected(int total, int n) {
    return 'Preview · $total images · $n selected';
  }

  @override
  String metaSavedAt(String folder) {
    return 'Saved to: $folder';
  }

  @override
  String metaFailureDetails(int n) {
    return 'Error details ($n)';
  }

  @override
  String metaExportCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return 'Exported $_temp0';
  }

  @override
  String metaFailures(int n) {
    return '$n failed';
  }

  @override
  String get weightSdPrompt => 'SD prompt';

  @override
  String get weightNaiPrompt => 'NAI prompt';

  @override
  String get weightSdResult => 'SD result';

  @override
  String get weightNaiResult => 'NAI result';

  @override
  String get weightMacShortcut => '⌘Enter to convert';

  @override
  String get weightWinShortcut => 'Ctrl+Enter to convert';

  @override
  String get editAsText => 'Switch to text editing';

  @override
  String get editAsTags => 'Switch to tag view';

  @override
  String get routeDirect => 'Direct: Plana → NovelAI';

  @override
  String get routeEnvironment => 'System proxy';

  @override
  String get routeCloudflare => 'Cloudflare relay';

  @override
  String get recentSessionHistory => 'Keep a brief session history';

  @override
  String get recentSessionHistoryHint =>
      'Keep navigation, generation, window state and slow gallery operations locally for support.';

  @override
  String get exportIncidentReport => 'Export diagnostic report';

  @override
  String get exportIncidentReportHint =>
      'Save a ZIP of this run or one of the last four ended sessions, including available actions and environment details from that session.';

  @override
  String get noPreviousSession => 'No session is available to export.';

  @override
  String get currentDiagnosticSession => 'Current run';

  @override
  String get incompleteDiagnosticSession => 'Incomplete exit';

  @override
  String get endedDiagnosticSession => 'Ended session';

  @override
  String get incidentDumpTitle => 'Include the process memory dump?';

  @override
  String get incidentDumpHint =>
      'A memory dump is available for this incident. It may contain prompts, images or credentials. A text report is suitable for routine feedback.';

  @override
  String get incidentWithDump => 'Include memory dump';

  @override
  String get incidentTextOnly => 'Export text only';

  @override
  String get incidentExported => 'Diagnostic report saved';

  @override
  String get incidentExportFailed =>
      'Could not save the report. Check the destination and try again.';

  @override
  String get updateReleaseNotes => 'What’s new';

  @override
  String get updateNotesUnavailable => 'No release notes were provided.';

  @override
  String get updateReleasePage => 'View release';

  @override
  String get updateDownload => 'Download update';

  @override
  String get updateDownloading => 'Downloading and verifying the update';

  @override
  String get updateRunInstaller => 'Open installer';

  @override
  String get updateOpenPackageFolder => 'Show portable package';

  @override
  String get updatePackageMissing =>
      'No verifiable Windows package is available. See the release page for its files.';

  @override
  String get updateIntegrityFailed =>
      'Package verification failed. Download the update again.';

  @override
  String get updateDownloadFailed =>
      'Download did not finish. Check your connection and available disk space, then retry.';

  @override
  String get updateLaunchFailed =>
      'Could not open the downloaded update. Retry or visit the release page.';

  @override
  String get downloadWindowsPackage => 'Download for Windows';

  @override
  String get preciseRefUsesHigh =>
      'Precise references switched the effort to High.';

  @override
  String get mediumPausesPreciseRefs =>
      'Medium paused your precise references.';

  @override
  String get catalogAll => 'Show all types';

  @override
  String get catalogBoth => 'Chat and image generation';

  @override
  String get catalogEmbedding => 'Embeddings';

  @override
  String get catalogTranscription => 'Speech recognition';

  @override
  String get catalogSpeech => 'Speech synthesis';

  @override
  String get catalogAuto => 'Use automatic classification';

  @override
  String get catalogOther => 'Other uses';

  @override
  String get catalogAssign => 'Assign model use';

  @override
  String get planHub => 'Endpoints & subscriptions';

  @override
  String get planManageHub => 'Manage endpoints and subscriptions';

  @override
  String get planSources => 'Subscriptions';

  @override
  String get planQuickSwitch => 'Switch subscription account';

  @override
  String get planMenuPreview => 'Assistant model menu preview';

  @override
  String get planWorkspaces => 'Accounts and workspaces';

  @override
  String get planActive => 'Active';

  @override
  String get planUsageShort => 'Manage usage';

  @override
  String get planSelectedModels => 'Selected models';

  @override
  String get planNoSelected => 'Use Refresh models to choose your models.';

  @override
  String get planNoAccounts => 'No signed-in subscription accounts';

  @override
  String get planCachedModels => 'Using the last saved model list';

  @override
  String get planSection => 'ChatGPT plan';

  @override
  String get planLogin => 'Continue with ChatGPT';

  @override
  String get planManage => 'Manage accounts and workspaces';

  @override
  String get planAdd => 'Add an account or workspace';

  @override
  String get planNotice => 'Using your ChatGPT plan';

  @override
  String get planDisclosure =>
      'You will sign in on OpenAI’s website, choose an account and workspace, and authorize Plana. OpenAI receives your messages, conversation history, attachments, any canvas you choose to share, and style identifiers and character references matched according to your library settings. Eligible requests use that workspace’s plan allowance or approved credits. Sign-in credentials are encrypted on this device. You can sign out at any time and revoke access in ChatGPT settings.';

  @override
  String get planConduct =>
      'Follow the OpenAI Usage Policies and sign-in terms. Do not use presets or prompts intended to bypass safeguards. Plana sends the active drawing rules to OpenAI as creative preferences and displays model refusals directly. The service selected on the creation canvas generates the image.';

  @override
  String get recoverDrawProposal => 'Use as drawing proposal';

  @override
  String get invalidDrawProposal =>
      'This reply does not contain a complete drawing proposal.';

  @override
  String get planTerms => 'Sign-in terms';

  @override
  String get planPolicy => 'Usage policies';

  @override
  String get planConfirm => 'I have read and understood';

  @override
  String get planUsage => 'Manage ChatGPT usage';

  @override
  String get planWaiting => 'Complete authorization in your browser';

  @override
  String get planReady =>
      'Eligible assistant requests now use the selected ChatGPT workspace’s plan. Review or manage usage in ChatGPT settings.';

  @override
  String get planRelogin => 'Sign in again';

  @override
  String get planLogout => 'Sign out of this workspace';

  @override
  String get planRevocation =>
      'Signed out locally. Remote revocation was not confirmed. Disconnect Plana in ChatGPT settings.';

  @override
  String get planEmpty => 'No selectable models in this workspace';

  @override
  String get planAccountLabel => 'Workspace display name';

  @override
  String get planEditWorkspace => 'Edit workspace';

  @override
  String get planWorkspaceType => 'Workspace type';

  @override
  String get planPersonalWorkspace => 'Personal workspace';

  @override
  String get planTeamWorkspace => 'Team workspace';

  @override
  String get planNotesEmpty => 'Workspace type and plan not labeled';

  @override
  String planLocalNotes(String notes) {
    return 'Local label · $notes';
  }

  @override
  String get planLocalNotesHint =>
      'Enter the workspace type and plan shown in ChatGPT. These labels are saved on this device.';

  @override
  String get planQuotaLink => 'Link Codex usage';

  @override
  String planQuotaConfirm(String name) {
    return 'Link this Codex workspace to “$name” in Plana?';
  }

  @override
  String get planQuotaUnlink => 'Unlink Codex usage';

  @override
  String get planQuotaWeekly => 'Weekly';

  @override
  String get planQuotaBalance => 'Current plan balance';

  @override
  String get planQuotaRefresh => 'Refresh usage';

  @override
  String get planQuotaFiveHours => '5-hour';

  @override
  String planQuotaRemaining(String window, String percent) {
    return '$window: $percent left';
  }

  @override
  String planQuotaResetsIn(String duration) {
    return 'resets in $duration';
  }

  @override
  String planQuotaDaysHours(int days, int hours) {
    return '${days}d ${hours}h';
  }

  @override
  String planQuotaHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get planQuotaResetPending => 'Awaiting updated quota';

  @override
  String get planQuotaNotInstalled => 'Codex wasn’t found on this device';

  @override
  String get planQuotaSignedOut => 'Sign in to ChatGPT in Codex on this device';

  @override
  String get planQuotaUnverified =>
      'Codex didn’t return a verifiable workspace ID';

  @override
  String get planQuotaWrongWorkspace =>
      'The Codex account or workspace doesn’t match';

  @override
  String get planQuotaUnavailable => 'Codex usage is currently unavailable';

  @override
  String get planQuotaOpenWeb => 'View Codex usage online';

  @override
  String get catalogUnknown => 'Unclassified · select to assign this use';

  @override
  String get catalogAssigned => 'Manually assigned';

  @override
  String get catalogRemote => 'Provider metadata';

  @override
  String get catalogDirectory => 'Model directory match';

  @override
  String get catalogRefresh => 'Refresh model catalog';

  @override
  String get language => 'Language';

  @override
  String get uiLanguage => 'UI Language';

  @override
  String get followSystem => 'System';

  @override
  String get cancel => 'Cancel';

  @override
  String get undo => 'Undo';

  @override
  String get clear => 'Clear';

  @override
  String get confirm => 'Confirm';

  @override
  String get generate => 'Generate';

  @override
  String get model => 'Model';

  @override
  String get prompt => 'Prompt';

  @override
  String get positivePrompt => 'Prompt';

  @override
  String get negativePrompt => 'Undesired Content';

  @override
  String get characterPrompts => 'Character Prompts';

  @override
  String get importImage => 'Import Image';

  @override
  String get advanced => 'Advanced';

  @override
  String get advancedSettings => 'Advanced Settings';

  @override
  String get resetSettings => 'Reset Settings';

  @override
  String get resolution => 'Resolution';

  @override
  String get size => 'Size';

  @override
  String get imageCount => 'Images';

  @override
  String get steps => 'Steps';

  @override
  String get seedRandom => 'Random';

  @override
  String get paramSteps => 'Steps';

  @override
  String get paramCfg => 'Prompt Guidance';

  @override
  String get paramSampler => 'Sampler';

  @override
  String get paramScheduler => 'Noise Schedule';

  @override
  String get paramNoiseSchedule => 'Noise Schedule';

  @override
  String get paramSeed => 'Seed';

  @override
  String get cfgRescale => 'CFG Rescale';

  @override
  String get varietyPlus => 'Variety+';

  @override
  String get sizeNormal => 'Normal';

  @override
  String get sizeLarge => 'Large';

  @override
  String get sizeWallpaper => 'Wallpaper';

  @override
  String get sizeCustom => 'Custom';

  @override
  String get sizePortrait => 'Portrait';

  @override
  String get sizeLandscape => 'Landscape';

  @override
  String get sizeSquare => 'Square';

  @override
  String get sizePortraitScreen => 'Portrait';

  @override
  String get sizeLandscapeScreen => 'Landscape';

  @override
  String get width => 'Width';

  @override
  String get height => 'Height';

  @override
  String get swapDimensions => 'Swap width and height';

  @override
  String get img2img => 'Image2Image';

  @override
  String get paramStrength => 'Strength';

  @override
  String get paramNoise => 'Noise';

  @override
  String get strength => 'Strength';

  @override
  String get inpaint => 'Inpaint';

  @override
  String get inpaintStrength => 'Strength';

  @override
  String get inpaintPaint => 'Inpaint';

  @override
  String get removeMask => 'Remove Inpainting Mask';

  @override
  String get draw => 'Draw';

  @override
  String get erase => 'Erase';

  @override
  String get penSize => 'Pen Size';

  @override
  String get penSizeShort => 'Brush';

  @override
  String get holdToCompare => 'Compare with Original';

  @override
  String get presetHeavy => 'Heavy';

  @override
  String get presetLight => 'Light';

  @override
  String get presetStandard => 'Standard';

  @override
  String get presetNone => 'None';

  @override
  String get vibeTransfer => 'Vibe Transfer';

  @override
  String get referenceStrength => 'Reference Strength';

  @override
  String get infoExtracted => 'Information Extracted';

  @override
  String get normalizeStrength => 'Normalize Reference Strength Values';

  @override
  String get preciseReference => 'Precise Reference';

  @override
  String get fidelity => 'Fidelity';

  @override
  String get refCharacter => 'Character';

  @override
  String get refStyle => 'Style';

  @override
  String get v5PreciseReference => 'Precise Reference';

  @override
  String get refOutfit => 'Outfit';

  @override
  String get refPreferSameOutfit => 'Prefer same outfit';

  @override
  String get v5ReferenceInpaint =>
      'Precise Reference is paused during NAI 5 inpainting.';

  @override
  String get outfitNeedsV5 => 'Outfit references require NAI 5.';

  @override
  String get rulesLocalGroup => 'Restricted presets';

  @override
  String get rulesLocalOnly =>
      'When enabled for a model, these notes follow the regular rules on custom APIs only. The Plana backend and subscriptions such as Codex and Antigravity skip this section.';

  @override
  String get refCharacterStyle => 'Char & Style';

  @override
  String get characters => 'Characters';

  @override
  String get addCharacter => 'Add Character';

  @override
  String get position => 'Position';

  @override
  String get aiChoice => 'AI\'s Choice';

  @override
  String get aiChoicePosition => 'AI\'s Choice';

  @override
  String get aiChoiceAll => 'AI\'s Choice';

  @override
  String get savePosition => 'Save';

  @override
  String get importSteps => 'Steps';

  @override
  String get importCfg => 'Prompt Guidance';

  @override
  String get importSampler => 'Sampler';

  @override
  String get importScheduler => 'Noise Schedule';

  @override
  String get importSeed => 'Seed';

  @override
  String get creationLanguage => 'Creation Parameter Language';

  @override
  String get generationSettings => 'Generation Settings';

  @override
  String get desktopPromptGuidance => 'Prompt Guidance';

  @override
  String get desktopSeed => 'Seed';

  @override
  String get seedEmptyRandom => 'Leave blank for random';

  @override
  String get randomSeed => 'Random seed';

  @override
  String get desktopSampler => 'Sampler';

  @override
  String get desktopScheduler => 'Scheduler';

  @override
  String get desktopNoiseSchedule => 'Noise Schedule';

  @override
  String get desktopGuidanceRescale => 'CFG Rescale';

  @override
  String get batchCount => 'Images per Batch';

  @override
  String get chooseRatio => 'Choose Aspect Ratio';

  @override
  String get guidanceShort => 'CFG';

  @override
  String get ratioShort => 'Ratio';

  @override
  String get randomShort => 'Random';

  @override
  String get ok => 'OK';

  @override
  String get add => 'Add';

  @override
  String get remove => 'Remove';

  @override
  String get enable => 'Enable';

  @override
  String get start => 'Start';

  @override
  String get free => 'Free';

  @override
  String get loading => 'Loading';

  @override
  String get notFetched => 'Not fetched';

  @override
  String get commaSep => ', ';

  @override
  String get tapToView => 'Tap to view';

  @override
  String get tapToReturn => 'Tap to return to the app';

  @override
  String get shortDone => 'Done';

  @override
  String get shortStopped => 'Stopped';

  @override
  String get shortPaused => 'Paused';

  @override
  String get shortFailed => 'Failed';

  @override
  String get shortPreparing => 'Prep';

  @override
  String get lpPreparing => 'Preparing…';

  @override
  String get lpGenDone => 'Generation complete';

  @override
  String get lpAssistantThinking => 'AI Assistant is thinking…';

  @override
  String get lpAssistantThinkingShort => 'Think…';

  @override
  String get lpAssistantReplied => 'AI Assistant replied';

  @override
  String get lpAssistantFailed => 'AI Assistant failed to reply';

  @override
  String get loopGenerate => 'Loop Generation';

  @override
  String vibesDisabledNoEncoding(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Vibes have no encoding for this model and were disabled',
      one: '1 Vibe has no encoding for this model and was disabled',
    );
    return '$_temp0';
  }

  @override
  String cancelTrackedJob(int count) {
    return 'Cancel the tracked job ($count running)';
  }

  @override
  String get cancelGeneration => 'Cancel Generation';

  @override
  String stepsFixed(String model, int steps) {
    return '$model always uses $steps steps';
  }

  @override
  String samplerFixed(String model, String sampler) {
    return '$model always uses the $sampler sampler';
  }

  @override
  String noiseScheduleFixed(String model) {
    return '$model always uses the karras noise schedule';
  }

  @override
  String paramUnsupported(String model, String param) {
    return '$model doesn\'t support “$param”';
  }

  @override
  String get batchLockedHires =>
      'Only 1 image while Hires Upscale is on: the second pass reruns at the upscaled size, and a batch won\'t fit in VRAM.';

  @override
  String get refDisable => 'Disable this reference';

  @override
  String refIndex(int index) {
    return 'Ref $index';
  }

  @override
  String switchModelTooltip(String model) {
    return 'Switch model: $model';
  }

  @override
  String switchModelSemantics(String model) {
    return 'Switch model, current: $model';
  }

  @override
  String get descNai5Full => 'Latest flagship · 1471 tokens · NSFW';

  @override
  String get descNai5Medium => 'Flagship, Medium tier · 40% less quota · NSFW';

  @override
  String get descNai5Curated => 'Latest curated · 703 tokens · SFW';

  @override
  String get descNai45Full => 'Legacy V4.5 · NSFW';

  @override
  String get descNai45Curated => 'Legacy V4.5 curated · SFW';

  @override
  String get descNai4Full => 'Legacy V4 · NSFW';

  @override
  String get descNai4Curated => 'Legacy V4 curated · SFW';

  @override
  String positionHint(int w, int h) {
    return '$w×$h · Tap or drag to place characters';
  }

  @override
  String get sizeMine => 'Mine';

  @override
  String get sizePhone => 'Phone';

  @override
  String get savePreset => 'Save Preset';

  @override
  String get overPixelLimit => 'Exceeds Pixel Limit';

  @override
  String confirmSize(int w, int h) {
    return 'Use $w×$h';
  }

  @override
  String get tierCostsAnlas => 'Costs Anlas';

  @override
  String get tierOverLimit => 'Over Limit';

  @override
  String get shrinkToLimit => 'Fit to Limit';

  @override
  String get shrinkToFree => 'Fit to Free';

  @override
  String get promptPresets => 'Prompt Presets';

  @override
  String get promptPresetsHelp =>
      'Added to the prompt and undesired content when generating, without filling the input boxes. V5 and 4.5 each have their own set.';

  @override
  String get sectionSampling => 'Sampling';

  @override
  String get sectionAdjust => 'Adjustments';

  @override
  String get freeUpTo28 => '≤28 Free';

  @override
  String get seedRandomTooltip => 'Random every time · Tap to enter a seed';

  @override
  String get seedManualTooltip => 'Fixed seed · Tap to randomize every time';

  @override
  String get managePresets => 'Manage Presets';

  @override
  String get loopIntro =>
      'Generates image after image with the current settings; leave the seed empty for a random one each time. Stops on errors. You can leave the app — progress continues in the notification bar.';

  @override
  String get estimatedCost => 'Estimated Cost';

  @override
  String costPerImageTotal(int cost, int total) {
    return '$cost/image · $total Anlas total';
  }

  @override
  String costPerImage(int cost) {
    return '$cost Anlas/image';
  }

  @override
  String costEncodeExtra(int fee) {
    return ' + $fee encoding';
  }

  @override
  String get infiniteLoopTitle => 'Infinite loop keeps spending Anlas';

  @override
  String infiniteLoopBody(int cost) {
    return 'About $cost Anlas per image with the current settings, and there\'s no image limit — it keeps generating until you tap Stop, even in the background. Start?';
  }

  @override
  String infiniteLoopBodyFee(int cost, int fee) {
    return 'About $cost Anlas per image with the current settings (plus $fee Anlas Vibe encoding on the first), and there\'s no image limit — it keeps generating until you tap Stop, even in the background. Start?';
  }

  @override
  String get generationBusy => 'A generation is in progress';

  @override
  String startLoop(String count) {
    return 'Start Loop $count';
  }

  @override
  String get loopRunning => 'Looping';

  @override
  String loopImageOf(int n, int total) {
    return 'Image $n / $total';
  }

  @override
  String loopImage(int n) {
    return 'Image $n';
  }

  @override
  String get loopStopping => 'Stopping after this image';

  @override
  String get loopStopAfterThis => 'Stop (after this image)';

  @override
  String get loopDone => 'Loop complete';

  @override
  String get loopAborted => 'Loop stopped';

  @override
  String get generationFailed => 'Generation failed';

  @override
  String loopDoneText(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return '$_temp0 · Tap to view';
  }

  @override
  String get queueDone => 'Queue complete';

  @override
  String get queuePaused => 'Queue paused';

  @override
  String queueDoneText(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images in total',
      one: '1 image in total',
    );
    return '$_temp0 · Tap to view';
  }

  @override
  String queueLeftText(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items left',
      one: '1 item left',
    );
    return '$_temp0';
  }

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get rename => 'Rename';

  @override
  String get disable => 'Disable';

  @override
  String get edit => 'Edit';

  @override
  String get view => 'View';

  @override
  String get close => 'Close';

  @override
  String get name => 'Name';

  @override
  String get on => 'On';

  @override
  String get off => 'Off';

  @override
  String get untitled => 'Untitled';

  @override
  String get sectionMain => 'Main';

  @override
  String get sectionStyle => 'Style';

  @override
  String get sectionCodex => 'Codex';

  @override
  String sectionN(int n) {
    return 'Section $n';
  }

  @override
  String get clearPositivePrompt => 'Clear Prompt';

  @override
  String get clearPromptAndSections => 'Clear Prompt and Sections';

  @override
  String get inspirationTagMatch => 'Inspiration tag matching';

  @override
  String get inspirationTagMatchHint =>
      'Favorites always limits results to starred entries.';

  @override
  String get tagIntersection => 'Match all';

  @override
  String get tagUnion => 'Match any';

  @override
  String get librarySelectionOff => 'Do not use libraries';

  @override
  String get librarySourcePriority =>
      'Drag to reorder. Sources at the top take priority.';

  @override
  String get allExternalLibraries => 'All external libraries';

  @override
  String get selectLibrarySource => 'Switch libraries';

  @override
  String get externalOcResetTags =>
      'Remove your local tag changes and show the tags from the source again.';

  @override
  String get externalOcLibraries => 'External libraries';

  @override
  String get externalOcImportHint =>
      'Add a character library from a URL or a local JSON file';

  @override
  String get externalOcUrl => 'Library URL';

  @override
  String get externalOcFile => 'Local JSON file';

  @override
  String get externalOcName => 'Display name (optional)';

  @override
  String get externalOcPassword => 'Visitor password (if required)';

  @override
  String get externalOcConnect => 'Connect';

  @override
  String get externalOcRefresh => 'Update connection';

  @override
  String get externalOcRemove => 'Remove source';

  @override
  String get externalOcSearch => 'Search characters, authors, forms or tags';

  @override
  String get externalOcImages => 'Form images';

  @override
  String get inspirationLibraryBlocklist => 'Inspiration library blocklist';

  @override
  String blocklistCount(int n) {
    return 'Blocked items: $n';
  }

  @override
  String get blocklistBlocked => 'Blocked';

  @override
  String get ocBlocklistHint =>
      'External OC library · Select characters to hide';

  @override
  String get blocklistUnavailable => 'No longer in the catalog';

  @override
  String get blocklistUncredited => 'Uncredited';

  @override
  String get deletePublishedBody =>
      'The public entry and its local copy will be permanently deleted.';

  @override
  String get deleteFavoriteCopyTitle => 'Remove favorite?';

  @override
  String deleteFavoriteCopyBody(String name) {
    return 'The local copy of “$name” will be removed. The public original will be kept.';
  }

  @override
  String deletePublishedNLine(int n) {
    return 'Published entries to remove from the public and local libraries: $n.';
  }

  @override
  String deleteFavoritesNLine(int n) {
    return 'Local copies of favorites to remove: $n. The public originals will be kept.';
  }

  @override
  String get inspirationLibraryBlocklistHint =>
      'Block public authors or entries, or block characters and authors in a specific external library.';

  @override
  String get blockOcCharacter => 'Block this character';

  @override
  String driveCounts(int local, int cloud) {
    return 'On device $local · In Drive $cloud';
  }

  @override
  String get driveSmartBackup => 'Merge and back up';

  @override
  String get driveMergeHint =>
      'New items from both devices are kept. New or updated cloud items are imported here. If both devices edited the same item, the desktop version wins.';

  @override
  String get driveReplaceTitle =>
      'Replace selected cloud data with this device';

  @override
  String get driveReplaceHint =>
      'The next snapshot will use only this computer’s content for the selected sections. Cloud-only items will be removed from those sections.';

  @override
  String get driveSyncChanged =>
      'The library changed during backup. Please retry.';

  @override
  String get driveSyncInvalid =>
      'A backup file is missing or could not be verified. Check the files and retry.';

  @override
  String get blockPublicStyle => 'Block this style';

  @override
  String get blockOcAuthor => 'Block this author';

  @override
  String get publicLibraryBlocklist => 'Public library blocklist';

  @override
  String get publicLibraryBlocklistHint =>
      'Block characters and styles separately, by author or individual entry.';

  @override
  String get blockPublicAuthor => 'Block all entries by this author';

  @override
  String get searchPublicEntries => 'Search authors, names or IDs';

  @override
  String get inspirationLibrary => 'Inspiration Library';

  @override
  String get addSection => 'Add Section';

  @override
  String get tapToEditPositive => 'Tap to edit the prompt…';

  @override
  String get tapToEditNegative => 'Tap to edit undesired content…';

  @override
  String get tapToEdit => 'Tap to edit…';

  @override
  String get exitMultiSelect => 'Exit Selection';

  @override
  String selectedCount(int n) {
    return '$n selected';
  }

  @override
  String get saveToInspiration => 'Save to Inspiration Library';

  @override
  String get merge => 'Merge';

  @override
  String sectionsDeleted(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sections',
      one: '1 section',
    );
    return 'Deleted $_temp0';
  }

  @override
  String mergedInto(String name) {
    return 'Merged into “$name”';
  }

  @override
  String get inspirationAllExist => 'All already in the Inspiration Library';

  @override
  String inspirationSavedSkipped(int saved, int skipped) {
    return 'Saved $saved to the Inspiration Library; $skipped already there';
  }

  @override
  String inspirationSaved(int saved) {
    return 'Saved $saved to the Inspiration Library';
  }

  @override
  String inspirationAlreadyHas(String name) {
    return '“$name” is already in the Inspiration Library';
  }

  @override
  String get clearedPositivePrompt => 'Prompt cleared';

  @override
  String get clearedPromptAndSections => 'Prompt and sections cleared';

  @override
  String charactersFull(int cap, int dropped) {
    return 'Character limit ($cap) reached; $dropped not added';
  }

  @override
  String get disableKeepConfig => 'Disable (keep settings)';

  @override
  String get deleteSection => 'Delete Section';

  @override
  String deletedNamed(String name) {
    return 'Deleted “$name”';
  }

  @override
  String get deletePreset => 'Delete Preset';

  @override
  String deletePresetBody(String name) {
    return '“$name” will be deleted. If it\'s active, it falls back to “None”.';
  }

  @override
  String get newPreset => 'New Preset';

  @override
  String get viewPreset => 'View Preset';

  @override
  String get editPreset => 'Edit Preset';

  @override
  String get presetPageIntro =>
      'Generation adds the active preset’s positive and negative prompts at the chosen positions. Built-in presets are read-only. Create a preset at the top right.';

  @override
  String get presetGroupLegacy => '4.5 and earlier';

  @override
  String get presetGroupDefault => 'Default';

  @override
  String get noPrefix => 'No prefix';

  @override
  String get placement => 'Placement';

  @override
  String get placementStart => 'Start';

  @override
  String get placementEnd => 'End';

  @override
  String get emptyHint => 'Empty…';

  @override
  String get presetName => 'Preset name';

  @override
  String get defaultPresetReadOnly =>
      'Default presets can\'t be changed; create a custom preset instead.';

  @override
  String get positivePrefix => 'Prompt Prefix';

  @override
  String get positiveSuffix => 'Prompt Suffix';

  @override
  String get negativePrefix => 'Undesired Content Prefix';

  @override
  String stepsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get sampler => 'Sampler';

  @override
  String get noiseSchedule => 'Noise Schedule';

  @override
  String get scheduler => 'Scheduler';

  @override
  String applyRecipeTitle(String name) {
    return 'Apply the recommended settings from “$name”?';
  }

  @override
  String get apply => 'Apply';

  @override
  String get dontApply => 'Skip';

  @override
  String recipeApplied(String name) {
    return 'Applied the recommended settings from “$name”';
  }

  @override
  String get more => 'More';

  @override
  String get refDefaultName => 'Reference';

  @override
  String get refMutexVibePaused =>
      'Can\'t be combined with Vibe Transfer; Vibe Transfer paused';

  @override
  String get refMutexCharRefPaused =>
      'Can\'t be combined with Precise Reference; Precise Reference paused';

  @override
  String get refLibrary => 'Reference Library';

  @override
  String get importCharRef => 'Import Reference Image';

  @override
  String filesImportFailed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n files couldn\'t be imported',
      one: '1 file couldn\'t be imported',
    );
    return '$_temp0';
  }

  @override
  String get nothingToImport => 'Nothing to import';

  @override
  String get inactiveWhenInpainting => 'Not used when inpainting';

  @override
  String get vibeLibrary => 'Vibe Library';

  @override
  String get importVibe => 'Import Vibe Image';

  @override
  String get infoExtractedFixed => 'Information Extracted (fixed by encoding)';

  @override
  String resolutionMatchedBase(int w, int h) {
    return 'Resolution set to $w×$h to match the base image';
  }

  @override
  String get removeBaseImage => 'Remove Base Image';

  @override
  String get changeBaseImage => 'Change Base Image';

  @override
  String get selectBaseImage => 'Select Base Image';

  @override
  String get cantReadRef => 'Couldn\'t read this reference image';

  @override
  String get deleteRefImage => 'Delete Reference Image';

  @override
  String deleteRefsBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The $n selected images',
      one: 'The selected image',
    );
    return '$_temp0 will be deleted from the library along with files and thumbnails. This can\'t be undone.';
  }

  @override
  String get refImageName => 'Reference name';

  @override
  String deleteRefBody(String name) {
    return '“$name” will be removed from the library (copies already on the Create page stay). This can\'t be undone.';
  }

  @override
  String refsAdded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Added $n reference images',
      one: 'Added 1 reference image',
    );
    return '$_temp0';
  }

  @override
  String get charRefLibrary => 'Precise Reference Library';

  @override
  String get searchName => 'Search names…';

  @override
  String get noCharRefs => 'No reference images yet';

  @override
  String get noMatchingRefs => 'No matching reference images';

  @override
  String get charRefLibraryHint =>
      'Reference images you import on the Create page are saved here automatically';

  @override
  String confirmSelectionN(int n) {
    return 'Confirm ($n)';
  }

  @override
  String get confirmSelection => 'Confirm';

  @override
  String get defaultCanvas => 'Default Canvas';

  @override
  String canvasN(int n) {
    return 'Canvas $n';
  }

  @override
  String get canvasCopySuffix => ' · Copy';

  @override
  String characterN(int n) {
    return 'Character $n';
  }

  @override
  String get switchCanvas => 'Switch Canvas';

  @override
  String currentCanvasSemantics(String name, int count) {
    return 'Current canvas: $name, $count in total';
  }

  @override
  String get renameCanvas => 'Rename Canvas';

  @override
  String get canvasName => 'Canvas name';

  @override
  String get canvases => 'Canvases';

  @override
  String get newCanvas => 'New Canvas';

  @override
  String get duplicateCurrent => 'Duplicate';

  @override
  String get history => 'History';

  @override
  String get defaultCanvasLocked =>
      'Default canvas — pinned to the top; can\'t be deleted or renamed';

  @override
  String get noPromptYet => 'No prompt yet';

  @override
  String get noCharacters => 'No characters';

  @override
  String get previewOnlyNoImage =>
      'No final image received, only a preview frame';

  @override
  String poolFull(int n) {
    return 'Up to $n jobs at a time; wait for earlier ones to finish';
  }

  @override
  String get jobWaiting => 'Waiting';

  @override
  String get jobSaving => 'Saving';

  @override
  String get noEligibleToken =>
      'No token can take this job (check each token\'s participation settings)';

  @override
  String get naiTokenNotSet => 'NovelAI token not set';

  @override
  String generationFailedWith(String error) {
    return 'Generation failed: $error';
  }

  @override
  String rateLimitedRetryIn(int secs, int n, int total) {
    return 'Rate limited · retrying in ${secs}s ($n/$total)';
  }

  @override
  String rateLimitedRetryNow(int n, int total) {
    return 'Rate limited · retrying now ($n/$total)';
  }

  @override
  String get shortRateLimited => 'Limited';

  @override
  String notifyImageOf(int n, int total) {
    return 'Image $n/$total';
  }

  @override
  String notifyQueueOf(int n, int total) {
    return 'Queue $n/$total';
  }

  @override
  String shortImages(int n) {
    return '$n imgs';
  }

  @override
  String generatingCount(int n) {
    return 'Generating · $n images';
  }

  @override
  String get generatingEllipsis => 'Generating…';

  @override
  String generatingCountStep(int n, int step, int total) {
    return 'Generating · $n images ($step/$total)';
  }

  @override
  String generatingStep(int step, int total) {
    return 'Generating $step/$total';
  }

  @override
  String get noTokenCantEncode => 'No token set; can\'t encode';

  @override
  String get anlasAndQuota => 'Anlas & Quota';

  @override
  String get refresh => 'Refresh';

  @override
  String get subscriptionTier => 'Subscription';

  @override
  String get anlasPoints => 'Anlas';

  @override
  String get refillRate => 'Refill Rate';

  @override
  String imagesPerHour(String n) {
    return '$n images / hr';
  }

  @override
  String get timeToFull => 'Until Full';

  @override
  String get nai5Quota => 'NAI 5 Quota';

  @override
  String nai5QuotaAccounts(int n) {
    return 'NAI 5 Quota · $n accounts';
  }

  @override
  String get notProvided => 'Not provided';

  @override
  String get opusOnly => 'Opus only';

  @override
  String aboutImages(String n) {
    return '~$n images';
  }

  @override
  String get quotaExhausted => 'Used up · free sizes now cost Anlas';

  @override
  String get quotaFull => 'Full';

  @override
  String quotaIn24h(String pct) {
    return '$pct% in 24 h';
  }

  @override
  String aboutHours(int n) {
    return '~$n h';
  }

  @override
  String aboutDays(String n) {
    return '~$n days';
  }

  @override
  String switchedToModel(String model) {
    return 'Switched to $model';
  }

  @override
  String moduleOfProvider(String module, String provider) {
    return '“$module” is a $provider feature';
  }

  @override
  String moduleHidden(String module) {
    return '“$module” is hidden in the Create page modules';
  }

  @override
  String importedPreset(String name) {
    return 'Preset $name';
  }

  @override
  String vibesEncodingOnly(int n, String model) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Vibes are',
      one: '1 Vibe is',
    );
    return '$_temp0 encoding-only and usable with $model only';
  }

  @override
  String get importedToCreate => 'Imported to the Create page';

  @override
  String importedWith(String details) {
    return 'Imported · $details';
  }

  @override
  String setAsBaseImageRes(int w, int h) {
    return 'Set as the Image2Image base · resolution $w×$h';
  }

  @override
  String get setAsBaseImage => 'Set as the Image2Image base';

  @override
  String get addedVibeMutex =>
      'Added to Vibe Transfer · Precise Reference paused (can\'t be combined)';

  @override
  String get addedVibe => 'Added to Vibe Transfer';

  @override
  String get addedCharRefMutex =>
      'Added to Precise Reference · Vibe Transfer paused (can\'t be combined)';

  @override
  String get addedCharRef => 'Added to Precise Reference';

  @override
  String get importReplace => 'Replace';

  @override
  String get importNewSection => 'New Section';

  @override
  String get importAppend => 'Append';

  @override
  String get noParamsUseAsRef =>
      'No generation settings found in this image; you can still use it as a reference.';

  @override
  String get useImageAs => 'Use this image as';

  @override
  String get importToCreate => 'Import to Create Page';

  @override
  String promptOnlyCrossModel(String image, String current) {
    return 'This image was made with $image; the current model is $current, so only prompts can be imported.';
  }

  @override
  String promptOnlyUnknown(String source) {
    return 'There\'s no matching model here for $source images, so only prompts can be imported.';
  }

  @override
  String partialCrossModel(String other, String current) {
    return 'This image used a $other model and the current model is $current; only some settings can be imported';
  }

  @override
  String get partialUnknown =>
      'This image\'s model isn\'t available here; only some settings can be imported';

  @override
  String foreignModel(String other) {
    return 'This image used a $other model';
  }

  @override
  String get notLocalModel => 'Not a model supported here';

  @override
  String get presetNeedPrompt => 'Select the prompt or undesired content first';

  @override
  String presetStripSwitch(String name) {
    return 'The text above will be removed from the prompt and the preset switched to “$name”.';
  }

  @override
  String get presetStripKeep =>
      'The text above will be removed from the prompt; the preset stays the same.';

  @override
  String get presetNoPositive => '(This preset adds no prompt text)';

  @override
  String get autoConvertPrompt => 'Convert Prompt Syntax';

  @override
  String get autoConvertPromptHint =>
      'Turns (tag:1.2) into NovelAI\'s 1.2::tag::';

  @override
  String noParamsSize(String size) {
    return 'No generation settings · $size';
  }

  @override
  String charactersBadge(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n characters',
      one: '1 character',
    );
    return '$_temp0';
  }

  @override
  String copyWhat(String what) {
    return 'Copy $what';
  }

  @override
  String copiedWhat(String what) {
    return 'Copied $what';
  }

  @override
  String get seed => 'Seed';

  @override
  String copiedSeed(String value) {
    return 'Copied seed $value';
  }

  @override
  String vibeParams(String strength, String ie) {
    return 'Strength $strength · IE $ie';
  }

  @override
  String encodingOnlyParams(String params) {
    return 'Encoding only · $params';
  }

  @override
  String get encodingOnlyUnknown =>
      'Encoding only · unknown source model; can\'t import';

  @override
  String get paramsOnlyCantImport => 'Settings only; can\'t import';

  @override
  String get genSettings => 'Generation Settings';

  @override
  String unsupportedParams(String params) {
    return 'Contains settings this version doesn\'t support ($params); generation settings can\'t be imported.';
  }

  @override
  String get importMode => 'Import Mode';

  @override
  String get emptyParen => '(empty)';

  @override
  String get importSelected => 'Import Selected';

  @override
  String get useAsReference => 'Reference';

  @override
  String get unknownSource => 'Unknown Source';

  @override
  String get fullMetadataTwoLine => 'Full\nMetadata';

  @override
  String get fullMetadata => 'Full Metadata';

  @override
  String get closeImport => 'Close Import';

  @override
  String get goToImportPanel =>
      'Open Import Panel (settings / use as reference)';

  @override
  String get fileSize => 'File Size';

  @override
  String get format => 'Format';

  @override
  String get source => 'Source';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get transparentBg => 'Transparent Background';

  @override
  String get transparentBgHint =>
      'Add transparent background to the request without editing your prompt. Manually entered tags still apply when off.';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get alphaStraight => 'Straight';

  @override
  String get alphaPremultiplied => 'Premultiplied';

  @override
  String get genParams => 'Generation Parameters';

  @override
  String vibeStrengthLabel(String v) {
    return 'Strength: $v';
  }

  @override
  String vibeExtractedLabel(String v) {
    return 'Extracted: $v';
  }

  @override
  String get rawData => 'Raw Data';

  @override
  String get genInProgressWait => 'Generation in progress, please wait';

  @override
  String get notAligned64Expand =>
      'Image size isn\'t a multiple of 64; can\'t expand';

  @override
  String get expandTooLarge =>
      'Expanded size is too large; reduce the expansion';

  @override
  String get savedToInpaint => 'Saved to Inpaint';

  @override
  String get censorNothingFound => 'No areas to censor were detected';

  @override
  String censorDetected(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Detected $n areas',
      one: 'Detected 1 area',
    );
    return '$_temp0, pre-filled';
  }

  @override
  String censorDetectFailed(String error) {
    return 'Auto-detect failed: $error';
  }

  @override
  String get censorColor => 'Censor Color';

  @override
  String get paintCensorFirst => 'Paint the areas to censor first';

  @override
  String get censoredSaved => 'Censored and saved to the gallery';

  @override
  String censorFailed(String error) {
    return 'Censoring failed: $error';
  }

  @override
  String inpaintNeedNai(String model) {
    return '$model doesn\'t support inpainting; switch back to a NovelAI model';
  }

  @override
  String get dragEdgesFirst => 'Drag the edges to expand the canvas first';

  @override
  String get paintInpaintFirst => 'Paint the areas to inpaint first';

  @override
  String get noPaintInBox => 'Nothing painted inside the yellow box';

  @override
  String get paintOutsideBox =>
      'There\'s paint outside the yellow box; enlarge the box or inpaint in two passes';

  @override
  String get sendTooLarge =>
      'Send size is too large; turn on “Region” to narrow it';

  @override
  String get notAligned64UseRegion =>
      'Image size isn\'t a multiple of 64; use “Region” mode';

  @override
  String get tabExpand => 'Expand';

  @override
  String get tabCensor => 'Censor';

  @override
  String get toolOffset => 'Offset';

  @override
  String get toolRegion => 'Region';

  @override
  String get censorBlock => 'Block';

  @override
  String get censorColorShort => 'Color';

  @override
  String get saveMask => 'Save';

  @override
  String get saveExpand => 'Save Expansion';

  @override
  String get autoDetect => 'Detect';

  @override
  String get detecting => 'Detecting…';

  @override
  String get savingEllipsis => 'Saving…';

  @override
  String get mosaicBlock => 'Mosaic Block';

  @override
  String get expandSize => 'Expansion Size';

  @override
  String get widthShort => 'Width';

  @override
  String get heightShort => 'Height';

  @override
  String expandHint(int w, int h) {
    return 'Original $w×$h; added space is split evenly on both sides (64-aligned)';
  }

  @override
  String get censorMosaic => 'Mosaic';

  @override
  String get censorSolid => 'Solid';

  @override
  String get colorBlack => 'Black';

  @override
  String get colorDarkGray => 'Dark Gray';

  @override
  String get colorLightGray => 'Light Gray';

  @override
  String get colorWhite => 'White';

  @override
  String weightGroupInfo(String group, String total) {
    return 'In weight group ×$group · total ×$total';
  }

  @override
  String weightGroupOnly(String group) {
    return 'In weight group ×$group';
  }

  @override
  String get selectWholeGroup => 'Select Group';

  @override
  String get sdWeightConvert =>
      'SD weight syntax · tap to convert to NAI format';

  @override
  String get sdWeightConvertShort => 'SD weight syntax · convert to NAI';

  @override
  String get weight => 'Weight';

  @override
  String get clearWeight => 'Clear Weight';

  @override
  String get clearWeightShort => 'Reset';

  @override
  String get related => 'Related';

  @override
  String get disableTag => 'Disable';

  @override
  String get tagLabel => 'Tag';

  @override
  String get tagCopied => 'Tag copied';

  @override
  String get cantOpenBrowser => 'Couldn\'t open the browser';

  @override
  String get tapPlusToMove => 'Tap + to move';

  @override
  String selectedItems(int n) {
    return '$n selected';
  }

  @override
  String get tapTagsToSelect => 'Tap tags to select';

  @override
  String get extractAsSection => 'Extract as New Section';

  @override
  String foldSegment(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tags',
      one: '1 tag',
    );
    return 'Fold · $_temp0';
  }

  @override
  String get expand => 'Expand';

  @override
  String get collapse => 'Collapse';

  @override
  String get overall => 'Overall';

  @override
  String get move => 'Move';

  @override
  String get editorSettings => 'Editor Settings';

  @override
  String get settingDisplay => 'Display';

  @override
  String get showTranslations => 'Show Translations';

  @override
  String get showTranslationsDesc =>
      'Show the Chinese translation in small text under each tag';

  @override
  String get weightHighlight => 'Weight Highlight';

  @override
  String get weightHighlightDesc =>
      'Color strengthened / weakened tags red / blue by amount';

  @override
  String get textFontSize => 'Text Size';

  @override
  String get textFontSizeDesc => 'Text size in text mode';

  @override
  String get chipFontSize => 'Chip Size';

  @override
  String get chipFontSizeDesc => 'Chip size in chip mode';

  @override
  String get settingCompletion => 'Autocomplete';

  @override
  String get enableCompletion => 'Autocomplete Suggestions';

  @override
  String get enableCompletionDesc => 'Suggest tags at the bottom while typing';

  @override
  String get entitySuggestions => 'Entity Suggestions';

  @override
  String get entitySuggestionsDesc =>
      'Include artists / characters / OCs / works in suggestions';

  @override
  String get autoComma => 'Auto Comma';

  @override
  String get autoCommaDesc =>
      'Add “, ” after picking a suggestion, ready for the next tag';

  @override
  String get settingTagBar => 'Tag Bar';

  @override
  String get enableTagPanel => 'Tag Panel';

  @override
  String get enableTagPanelDesc =>
      'Show weight and actions when the cursor is on a tag';

  @override
  String get weightStep => 'Weight Step';

  @override
  String get weightStepDesc => 'How much each +/− step changes the value';

  @override
  String get kindArtist => 'Artists';

  @override
  String get kindWork => 'Works';

  @override
  String get kindTag => 'Tags';

  @override
  String get completionResults => 'Suggestions';

  @override
  String itemsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get byHeat => 'Popular';

  @override
  String get wikiMissing =>
      'Couldn\'t get the Wiki summary. Tap again or view it on Danbooru.';

  @override
  String get loadingWiki => 'Loading Wiki…';

  @override
  String aliases(String list) {
    return 'Aliases: $list';
  }

  @override
  String wikiLinkCopied(String url) {
    return 'Copied Wiki link: $url';
  }

  @override
  String unfavorited(String tag) {
    return 'Removed “$tag” from favorites';
  }

  @override
  String get noFavorites => 'No favorites';

  @override
  String get modeText => 'Text';

  @override
  String get modeChips => 'Chips';

  @override
  String get positiveShort => 'Positive';

  @override
  String get negativeShort => 'Negative';

  @override
  String get translateFailed => 'Translation failed; try again later';

  @override
  String copiedItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return 'Copied $_temp0';
  }

  @override
  String get cantExtractFold =>
      'The selection is joined to a fold and can\'t be extracted';

  @override
  String extractedTo(String name) {
    return 'Extracted to “$name”';
  }

  @override
  String get editorInputHint =>
      'Tap to enter tags; typing Chinese brings up translations and suggestions';

  @override
  String get translating => 'Translating…';

  @override
  String querying(String q) {
    return 'Looking up “$q”…';
  }

  @override
  String noMatchAddTag(String q) {
    return 'No match · tap to add “$q” as a new tag';
  }

  @override
  String get workNote => 'Tap the die for a random character';

  @override
  String get translateToEnglish => 'Translate to English';

  @override
  String get chipInputHint => 'Enter tags; Chinese is translated automatically';

  @override
  String get addMore => 'Add more…';

  @override
  String get saveAndBack => 'Save and Return';

  @override
  String get localLibrary => 'Local';

  @override
  String get untitledVibe => 'Untitled Vibe';

  @override
  String get favorites => 'Favorites';

  @override
  String get vibeNoEncodingForModel =>
      'This Vibe has no encoding for the current model and can\'t be used';

  @override
  String get cantReadVibe => 'Couldn\'t read this Vibe file';

  @override
  String ingestVibes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Vibes',
      one: '1 Vibe',
    );
    return '$_temp0';
  }

  @override
  String ingestImages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return '$_temp0';
  }

  @override
  String ingestFailed(int n) {
    return '$n failed';
  }

  @override
  String importDone(String details) {
    return 'Import complete: $details';
  }

  @override
  String get deleteVibe => 'Delete Vibe';

  @override
  String deleteVibesBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The $n selected Vibes',
      one: 'The selected Vibe',
    );
    return '$_temp0 will be deleted from the library along with files and thumbnails. This can\'t be undone.';
  }

  @override
  String deleteVibeBody(String name) {
    return '“$name” will be deleted from the library along with its file and thumbnail. This can\'t be undone.';
  }

  @override
  String vibesExported(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Vibes',
      one: '1 Vibe',
    );
    return 'Exported $_temp0';
  }

  @override
  String exportedName(String name) {
    return 'Exported $name';
  }

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get batchAddTag => 'Add Tag to Selected';

  @override
  String get tagNameHint => 'Tag name, e.g. landscape';

  @override
  String tagAddedToN(int n, String tag) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Vibes',
      one: '1 Vibe',
    );
    return 'Added tag “$tag” to $_temp0';
  }

  @override
  String get addedToGenerate => 'Added to the Create page';

  @override
  String get alreadyInGenerate => 'Already on the Create page';

  @override
  String get notAvailableYet => 'Not available yet';

  @override
  String get vibeManager => 'Vibe Manager';

  @override
  String get importLabel => 'Import';

  @override
  String get importVibeFile => 'Import Vibe File';

  @override
  String get searchNameOrTag => 'Search names or tags…';

  @override
  String localCount(int n) {
    return 'Local · $n';
  }

  @override
  String get publicLibrary => 'Public';

  @override
  String get all => 'All';

  @override
  String get manageTags => 'Manage Tags';

  @override
  String get noLocalVibes => 'No local Vibes';

  @override
  String get noMatchingVibes => 'No matching Vibes';

  @override
  String get tapPlusToImport => 'Tap + at the top right to import';

  @override
  String get publicVibeUnavailable =>
      'The public Vibe library isn\'t available yet';

  @override
  String get bundle => 'Bundle';

  @override
  String get notEncoded => 'Not encoded';

  @override
  String needsModels(String models) {
    return 'Needs $models';
  }

  @override
  String get detailsAndParams => 'Details & Settings';

  @override
  String get editTags => 'Edit Tags';

  @override
  String get publishToPublic => 'Publish to Public';

  @override
  String get export => 'Export';

  @override
  String get noTagsYetBelow => 'No tags yet. Type below to create one.';

  @override
  String get newTagHint => 'New tag, e.g. landscape';

  @override
  String tagExists(String name) {
    return 'Tag “$name” already exists';
  }

  @override
  String get renameTag => 'Rename Tag';

  @override
  String get deleteTag => 'Delete Tag';

  @override
  String deleteTagBody(String tag) {
    return 'Tag “$tag” will be removed from all Vibes (the Vibes themselves stay).';
  }

  @override
  String get newLabel => 'New';

  @override
  String get noTagsYetHint =>
      'No tags yet\nCreate one in the box above, or from a Vibe\'s “Edit Tags”';

  @override
  String get vibeNoImageOrEncoding =>
      'This Vibe has no usable image or encoding';

  @override
  String get encodingOnlyNoImage => 'Encoding only (no original image)';

  @override
  String get defaultStrength => 'Default Reference Strength';

  @override
  String get defaultInfoExtracted => 'Default Information Extracted';

  @override
  String get ieFixedNoImage =>
      'Information Extracted is fixed by the encoding and can\'t be changed without the original image.';

  @override
  String get addToGenerate => 'Add to Create Page';

  @override
  String get encodings => 'Encodings';

  @override
  String get checking => 'Checking…';

  @override
  String encodedN(int n) {
    return 'Encoded $n';
  }

  @override
  String get clearAllCharacters => 'Clear All Characters';

  @override
  String get characterLibrary => 'Character Library';

  @override
  String get clearAllCharactersQ => 'Clear all characters?';

  @override
  String get clearAllCharactersBody =>
      'All characters and their settings will be removed. This can\'t be undone.';

  @override
  String replaceCharQ(String name) {
    return 'Replace “$name”?';
  }

  @override
  String replaceCharBody(String name) {
    return 'Its prompts will be replaced with those of “$name”.';
  }

  @override
  String get replace => 'Replace';

  @override
  String get deleteCharacter => 'Delete Character';

  @override
  String setCharPosition(String pos) {
    return 'Set character position: $pos';
  }

  @override
  String get tapToEditPrompt => 'Tap to edit the prompt…';

  @override
  String get pickFromCharLibrary => 'Pick from Character Library';

  @override
  String get swapCharacter => 'Change Character';

  @override
  String get canvasSingular => 'Canvas';

  @override
  String canvasHistoryTitle(String name) {
    return '$name · History';
  }

  @override
  String get noHistoryYet => 'No images generated on this canvas yet';

  @override
  String get restoreThisVersion => 'Restore This Version';

  @override
  String get duplicateAsNewCanvas => 'Duplicate as New Canvas';

  @override
  String get duplicatedAsNewCanvas => 'Duplicated as a new canvas';

  @override
  String restoredTo(String time) {
    return 'Restored the version from $time';
  }

  @override
  String imagesN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return '$_temp0';
  }

  @override
  String get noPrompt => 'No prompt';

  @override
  String get negChanged => 'Undesired content changed';

  @override
  String charsChange(int a, int b) {
    return 'Characters $a→$b';
  }

  @override
  String get addedBaseImage => 'Base image added';

  @override
  String get removedBaseImage => 'Base image removed';

  @override
  String get addedInpaint => 'Inpaint added';

  @override
  String get removedInpaint => 'Inpaint removed';

  @override
  String stepsChange(int a, int b) {
    return '$a→$b steps';
  }

  @override
  String get paramsChanged => 'Settings changed';

  @override
  String dateYesterday(String time) {
    return 'Yesterday $time';
  }

  @override
  String dateMonthDay(String month, int day, String time) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      '12': 'Dec',
      'other': '$month',
    });
    return '$_temp0 $day $time';
  }

  @override
  String dateYearMonthDay(int year, String month, int day, String time) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      '12': 'Dec',
      'other': '$month',
    });
    return '$_temp0 $day, $year $time';
  }

  @override
  String get tabCreate => 'Create';

  @override
  String get gallery => 'Gallery';

  @override
  String get tabInspiration => 'Ideas';

  @override
  String get tabProfile => 'Profile';

  @override
  String get setTokenFirst =>
      'Set up your NovelAI API Token on the Profile page first';

  @override
  String get goToSettings => 'Go to Settings';

  @override
  String savedToAlbum(String name) {
    return 'New images saved to “$name”';
  }

  @override
  String get viewAfterEditing => 'Finish editing to view the new images';

  @override
  String get imageDeleted => 'This image has been deleted';

  @override
  String get keyWiped =>
      'Your saved key was cleared by the system. Add it again and it will stay.';

  @override
  String get goToAdd => 'Add Key';

  @override
  String get allImages => 'All Images';

  @override
  String get albums => 'Albums';

  @override
  String get noAlbums => 'No albums';

  @override
  String get selectImage => 'Select Image';

  @override
  String get pickFromFiles => 'Pick from Files';

  @override
  String get noImages => 'No images';

  @override
  String okCount(int n) {
    return 'OK ($n)';
  }

  @override
  String get limitedPhotoAccess => 'Access to some photos only';

  @override
  String get adjust => 'Manage';

  @override
  String get needPhotoPermission => 'Photo access needed';

  @override
  String get recheck => 'Check Again';

  @override
  String get enterNumber => 'Enter a number';

  @override
  String outOfRange(String range) {
    return 'Out of range $range';
  }

  @override
  String rangeHint(String range) {
    return 'Range $range';
  }

  @override
  String rangeStepHint(String range, String step) {
    return 'Range $range · step $step';
  }

  @override
  String overwriteConflicts(int n) {
    return '$n will overwrite local items with the same id';
  }

  @override
  String mergeWithConflicts(int n) {
    return 'Merged by id: $n items with the same id are overwritten and the rest added; local-only items are kept.';
  }

  @override
  String get mergeNoLoss => 'Merged by id: nothing already here will be lost.';

  @override
  String get clearSelection => 'Deselect';

  @override
  String get closeMenu => 'Close menu';

  @override
  String floatCardsColor(String color) {
    return 'Floating Cards · $color';
  }

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorGold => 'Gold';

  @override
  String get colorLightBlue => 'Light Blue';

  @override
  String get inspirationCategoryBar => 'Inspiration category bar';

  @override
  String get inspirationCategoryBarHint =>
      'When categories don’t fit, use the More menu or scroll sideways with the wheel and arrows.';

  @override
  String get categoryMoreMenu => 'More menu';

  @override
  String get categoryHorizontalScroll => 'Horizontal scroll';

  @override
  String get categoryScrollBack => 'Scroll to earlier categories';

  @override
  String get categoryScrollForward => 'Scroll to later categories';

  @override
  String get floatingPalette => 'Floating card themes';

  @override
  String get materialPalette => 'Material seed colors';

  @override
  String get colorSakura => 'Sakura pink';

  @override
  String get colorBlush => 'Blush pink';

  @override
  String get colorPeachApricot => 'Peach apricot';

  @override
  String get colorPeachPink => 'Peach pink';

  @override
  String get colorIceCyan => 'Icy cyan';

  @override
  String get colorIceBlue => 'Misty blue';

  @override
  String get colorCreamGold => 'Cream gold';

  @override
  String get colorLilac => 'Pale lilac';

  @override
  String get colorMint => 'Mint green';

  @override
  String get colorLatte => 'Apricot latte';

  @override
  String get colorSeedRed => 'Red';

  @override
  String get colorSeedPlum => 'Plum';

  @override
  String get colorSeedIndigo => 'Indigo';

  @override
  String get colorSeedBrown => 'Brown';

  @override
  String get colorSeedGrey => 'Grey';

  @override
  String get colorTeal => 'Teal';

  @override
  String get switchedToFloat =>
      'Switched to Floating Cards; you can switch back in Appearance & Haptics';

  @override
  String get switchBack => 'Switch Back';

  @override
  String get tryNewTheme => 'Try the new theme?';

  @override
  String get newThemeBody =>
      'A fresh new look is here! Cleaner cards — pick a color you like~';

  @override
  String get later => 'Later';

  @override
  String get tryIt => 'Try It';

  @override
  String get backup => 'Backup';

  @override
  String get about => 'About';

  @override
  String get accountAccess => 'Account & Access';

  @override
  String get extendedAccessTitle => 'Extended access';

  @override
  String get extendedAccessEnabled =>
      'Extended access is visible. Link your account under Accounts & Access.';

  @override
  String get hideExtendedAccess => 'Hide extended access';

  @override
  String get hideExtendedAccessBody =>
      'Generation will use a direct connection. Your saved authorization will be available when you enable extended access again.';

  @override
  String get directAccountSummary => 'NovelAI tokens and completion sources';

  @override
  String get chooseFreeOrCustomEndpoint =>
      'Choose an available free model or add your own model endpoint.';

  @override
  String get modelUnavailableOnRoute =>
      'This model is unavailable with the current generation method.';

  @override
  String get noExternalLibrariesToManage => 'No external libraries to manage';

  @override
  String get accountAccessSub => 'Token & Bot authorization';

  @override
  String get stats => 'Statistics';

  @override
  String get statsSub => 'Usage · Wallet · Platform stats';

  @override
  String get promptPresetsSub => 'Prompt & undesired content templates';

  @override
  String get genSettingsSub => 'Auto-retry · Modules · Saving';

  @override
  String get toolbox => 'Toolbox';

  @override
  String get toolboxSub => 'Weight converter · Image metadata';

  @override
  String get appearanceHaptics => 'Appearance & Haptics';

  @override
  String get appearanceSub => 'Theme colors · Haptic feedback';

  @override
  String get storage => 'Storage';

  @override
  String get storageSub => 'Space usage & cleanup';

  @override
  String get themeMode => 'Dark Mode';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeColor => 'Theme Color';

  @override
  String get bottomNav => 'Bottom Navigation';

  @override
  String get showAssistant => 'Show AI Assistant';

  @override
  String get showAssistantSub =>
      'When off, the AI tab is hidden from the bottom bar';

  @override
  String get createPage => 'Create Page';

  @override
  String get compactCharCards => 'Compact Character Cards';

  @override
  String get haptics => 'Haptics';

  @override
  String get hapticFeedback => 'Haptic Feedback';

  @override
  String get galleryPicker => 'Image Picker';

  @override
  String get inApp => 'In-App';

  @override
  String get system => 'System';

  @override
  String get beta => 'Beta';

  @override
  String get version => 'Version';

  @override
  String get dataResources => 'Data & Resources';

  @override
  String get codexSource => 'Codex';

  @override
  String get offlineDict => 'Offline Tag Dictionary';

  @override
  String get zhSearch => 'Chinese Search & Translations';

  @override
  String get imageGen => 'Image Generation';

  @override
  String get censorModel => 'Auto-censor Model';

  @override
  String get community => 'Community';

  @override
  String get qqGroup => 'QQ Group';

  @override
  String get guide => 'Guide';

  @override
  String get userManual => 'User Manual';

  @override
  String get reviewGuide => 'View the Guide Again';

  @override
  String get legal => 'Legal';

  @override
  String get sourceCode => 'Source Code';

  @override
  String get license => 'License';

  @override
  String get thirdPartyLicenses => 'Third-party Licenses';

  @override
  String disclaimer(String app) {
    return '$app is a third-party client and isn\'t affiliated with NovelAI. Images are generated by NovelAI; you\'re responsible for your account and everything you generate.';
  }

  @override
  String qqCopied(String id) {
    return 'Group number $id copied';
  }

  @override
  String get cantOpenBrowserShort => 'Couldn\'t open the browser';

  @override
  String get appTagline => 'A mobile client for NovelAI';

  @override
  String get desktopAppTagline => 'A desktop client for NovelAI';

  @override
  String get quickPickerHint =>
      'Click or drag to select in order. Right-click to view prompts.';

  @override
  String get quickPickerWheelHint =>
      'Hold Shift and scroll to browse selected entries';

  @override
  String get quickPickerCodexHint => 'Choose from your favorite Codex entries';

  @override
  String legaleseBody(String app) {
    return 'This program is free software, distributed under the GNU GPL v3 or later. It is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY.\n\n$app is a third-party client and isn\'t affiliated with NovelAI.';
  }

  @override
  String get noUpdateInfo => 'No update info';

  @override
  String get onLatestVersion => 'You\'re on the latest version';

  @override
  String get checkFailed => 'Check failed';

  @override
  String newVersion(String v) {
    return 'New version $v';
  }

  @override
  String get upToDate => 'Up to date';

  @override
  String get checkUpdates => 'Check for Updates';

  @override
  String currentVersion(String v) {
    return 'Current $v';
  }

  @override
  String get downloadOnGithub => 'Download on GitHub';

  @override
  String get ghRateLimited => 'GitHub request limit reached; try again later';

  @override
  String updateHttpFailed(int code) {
    return 'Update check failed (HTTP $code)';
  }

  @override
  String get updateBadFormat => 'Unexpected update info format';

  @override
  String get updateTimeout =>
      'Update check timed out; check your network and try again';

  @override
  String get cantReachGithub =>
      'Can\'t reach GitHub; check your network and try again';

  @override
  String get updateFailed => 'Update check failed; try again later';

  @override
  String get weightConverter => 'Convert Weights';

  @override
  String get imageMetadata => 'Image Metadata';

  @override
  String get enterOverwritePrompt => 'Enter the prompt to write first';

  @override
  String get noPhotoPermission => 'No photo access';

  @override
  String savedToPhotos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return 'Saved $_temp0 to Photos';
  }

  @override
  String savedToPhotosFailed(int saved, int failed) {
    return 'Saved $saved · $failed failed';
  }

  @override
  String get selectAll => 'Select All';

  @override
  String get deselectAll => 'Deselect All';

  @override
  String get addImages => 'Add Images';

  @override
  String get metadataToolIntro =>
      'View generation settings · Clear or overwrite metadata in bulk';

  @override
  String get overwritePromptHint => 'Prompt to write into the images…';

  @override
  String get clearMeta => 'Clear';

  @override
  String get overwrite => 'Overwrite';

  @override
  String saveToPhotosN(int n) {
    return 'Save ($n)';
  }

  @override
  String get imageInfo => 'Image Info';

  @override
  String noMetadataFor(String name) {
    return '$name · No metadata found';
  }

  @override
  String get promptImported => 'Prompt imported';

  @override
  String get stripLora => 'Strip LoRA';

  @override
  String get convert => 'Convert';

  @override
  String get importPrompt => 'Import Prompt';

  @override
  String get copyResult => 'Copy Result';

  @override
  String get genNotify => 'Generation Notifications';

  @override
  String get streamingGen => 'Streaming Preview';

  @override
  String get straightAlpha => 'Straight Alpha for Transparency';

  @override
  String get keepImageFormat => 'Keep Image Format';

  @override
  String get autoRetry => 'Auto-retry When Rate Limited';

  @override
  String get retryDelay => 'Retry Delay';

  @override
  String secondsN(int n) {
    return '$n s';
  }

  @override
  String get immediately => 'Immediately';

  @override
  String get unitSeconds => 's';

  @override
  String get retryCount => 'Retries';

  @override
  String timesN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      one: '1 time',
    );
    return '$_temp0';
  }

  @override
  String get unitTimes => 'times';

  @override
  String get galleryDefaultSave => 'Gallery Save Defaults';

  @override
  String get createPageModules => 'Create Page Modules';

  @override
  String modulesOn(int on, int total) {
    return '$on/$total on';
  }

  @override
  String get pngLossless => 'PNG Lossless';

  @override
  String get jpgLossy => 'JPG Lossy';

  @override
  String get rawMetadata => 'Original';

  @override
  String get compressQuality => 'Quality';

  @override
  String get compressQualityDialog => 'Quality (10–100)';

  @override
  String get customPrompt => 'Custom Prompt';

  @override
  String get customMetadata => 'Custom metadata';

  @override
  String get toolboxMetadataSource =>
      'Use the active template in Toolbox → Image Metadata → Export template';

  @override
  String get customPromptHint =>
      'Prompt to write into images (other settings are cleared)…';

  @override
  String get notSet => 'Not set';

  @override
  String get catCache => 'Cache Files';

  @override
  String get catVibeEnc => 'Vibe Encoding Cache';

  @override
  String get catModels => 'Upscale Models (legacy)';

  @override
  String get catTagPrev => 'Inspiration Previews';

  @override
  String get catGallery => 'Gallery Images';

  @override
  String get catCharLib => 'Reference Library';

  @override
  String get actClean => 'Clean';

  @override
  String freedSize(String size) {
    return 'Freed $size';
  }

  @override
  String get nothingToClean => 'Nothing to clean up';

  @override
  String cleanFailed(String error) {
    return 'Cleanup failed: $error';
  }

  @override
  String get clearTagPreviews => 'Clear Inspiration Previews';

  @override
  String get clearTagPreviewsBody =>
      'Deletes the entry previews generated on this device and unlinks them from their entries. Entries and prompts stay; previews will need to be regenerated.';

  @override
  String clearTagPreviewsBodyN(int n) {
    return 'Deletes the $n entry previews generated on this device and unlinks them from their entries. Entries and prompts stay; previews will need to be regenerated.';
  }

  @override
  String get clearAllAlbums => 'Clear All Gallery Data';

  @override
  String get clearAllAlbumsBody =>
      'Deletes all images, settings snapshots, and your albums and covers. This can\'t be undone. Images already saved to your device\'s photos stay.';

  @override
  String clearAllAlbumsBodyN(int n) {
    return 'Deletes all $n images, settings snapshots, and your albums and covers. This can\'t be undone. Images already saved to your device\'s photos stay.';
  }

  @override
  String get clearEncodingCache => 'Clear Encoding Cache';

  @override
  String get clearEncodingCacheBody =>
      'These images will need re-encoding the next time you use them; on a direct connection that costs about 2 Anlas each. Vibe library files themselves stay.';

  @override
  String get clearVibeLib => 'Clear Vibe Library';

  @override
  String get clearVibeLibBody =>
      'Deletes all files in the library (originals / thumbnails / saved encodings). This can\'t be undone.';

  @override
  String clearVibeLibBodyN(int n) {
    return 'Deletes all $n files in the library (originals / thumbnails / saved encodings). This can\'t be undone.';
  }

  @override
  String get clearCharRefLib => 'Clear Reference Library';

  @override
  String get clearCharRefLibBody =>
      'Deletes all files in the library. This can\'t be undone. Settings snapshots in the gallery stay.';

  @override
  String clearCharRefLibBodyN(int n) {
    return 'Deletes all $n files in the library. This can\'t be undone. Settings snapshots in the gallery stay.';
  }

  @override
  String get deleteUpscaleModels => 'Delete Upscale Models';

  @override
  String deleteUpscaleModelsBody(String size) {
    return 'Local upscaling has been retired; these $size of model files are no longer used, and deleting them removes nothing.';
  }

  @override
  String get rescan => 'Rescan';

  @override
  String get autoCleanLimits => 'Auto-cleanup Limits';

  @override
  String get cleanable => 'Can Be Cleaned';

  @override
  String get totalUsage => 'Total';

  @override
  String otherSize(String size) {
    return 'Other $size';
  }

  @override
  String get unitImages => 'images';

  @override
  String get unitItems => 'items';

  @override
  String capOf(String label) {
    return '$label Limit';
  }

  @override
  String get noLimit => 'No limit';

  @override
  String accountsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n accounts',
      one: '1 account',
    );
    return '$_temp0';
  }

  @override
  String get tokenNeededHint =>
      'Direct generation needs your own NovelAI token; it\'s stored encrypted on this device only';

  @override
  String tokensNoneJoined(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tokens saved, but none are used',
      one: '1 token saved, but it isn\'t used',
    );
    return '$_temp0 for generation';
  }

  @override
  String get manageTokens => 'Manage Tokens';

  @override
  String get naiProxy => 'Proxy for NovelAI';

  @override
  String get naiProxyHint =>
      'Routes through Cloudflare; turn on if NovelAI is unreachable';

  @override
  String get queryingAccount => 'Checking account…';

  @override
  String quotaPct(int pct) {
    return 'Quota $pct%';
  }

  @override
  String get statusSaved => 'Saved';

  @override
  String get genMethod => 'Generation Method';

  @override
  String get directToken => 'API Token';

  @override
  String get useBotAccount => 'Bot Account';

  @override
  String get tokenMissing => 'No token saved yet; can\'t generate';

  @override
  String get useOwnAccount => 'Generate with your own NovelAI account';

  @override
  String get notSubscribed => 'None';

  @override
  String get tokenCopied => 'Token copied';

  @override
  String get deleteToken => 'Delete Token';

  @override
  String deleteTokenBody(String name) {
    return '“$name” will be removed from this device, and you\'ll be able to generate one fewer image at a time.';
  }

  @override
  String get tokenManage => 'Token Management';

  @override
  String maxTokens(int n) {
    return 'Up to $n tokens';
  }

  @override
  String get addToken => 'Add Token';

  @override
  String get noTokensYet => 'No tokens yet';

  @override
  String get multiTokenHint =>
      'Save several to generate several images at once — NAI limits each account to one job at a time';

  @override
  String get primaryAccount => 'Primary';

  @override
  String get copyToken => 'Copy Token';

  @override
  String get primaryAlwaysOn =>
      'Used for generation and Anlas; can\'t be turned off';

  @override
  String get joinFree => 'Free gens';

  @override
  String get joinPaid => 'Anlas gens';

  @override
  String get thirdPartyNoStatus =>
      'Third-party API doesn\'t report account status';

  @override
  String get tokenExpired => 'Token is no longer valid';

  @override
  String get statusQueryFailedRetry => 'Status check failed; tap to retry';

  @override
  String maxTokensSaved(int n) {
    return 'You can save up to $n tokens';
  }

  @override
  String loginFailed(String error) {
    return 'Login failed: $error';
  }

  @override
  String get urlNeedsHttp =>
      'Enter an API URL starting with http:// or https://';

  @override
  String get pasteToken => 'Paste Token';

  @override
  String get emailLogin => 'Email Login';

  @override
  String get thirdParty => 'Third-party';

  @override
  String get thirdPartyApi => 'Third-party API';

  @override
  String get loginAndAdd => 'Log In & Add';

  @override
  String get tokenWhere =>
      'NovelAI website → User Settings → Account → Get Persistent API Token.';

  @override
  String get needNaiAccess =>
      'Direct generation needs your network to reach NovelAI.';

  @override
  String get sentenceJoin => ' ';

  @override
  String get pasteTokenHint => 'Paste a pst-… token or a web eyJ… JWT';

  @override
  String get paste => 'Paste';

  @override
  String get show => 'Show';

  @override
  String get hide => 'Hide';

  @override
  String get storedEncryptedLocal => 'Stored encrypted on this device only';

  @override
  String get apiKey => 'API key';

  @override
  String get passwordLocalHint =>
      'Your password is only used on this device to derive the key — never uploaded or saved. Logging in gives a token valid for 30 days, which the app renews before it expires.';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get formatNai => 'NovelAI Format';

  @override
  String get formatNaiHint => 'NovelAI API format: /ai/generate-image';

  @override
  String get formatOpenai => 'OpenAI Format';

  @override
  String get formatOpenaiHint => 'OpenAI API format: /v1/chat/completions';

  @override
  String get naiAccountLogin => 'NovelAI Account Login';

  @override
  String get login => 'Log In';

  @override
  String get tokenInvalid => 'Invalid token';

  @override
  String get accountQueryFailedRetry => 'Account check failed; tap to retry';

  @override
  String networkError(String error) {
    return 'Network error: $error';
  }

  @override
  String get wrongCredentials => 'Wrong email or password';

  @override
  String loginHttpFailed(int code) {
    return 'Login failed (HTTP $code)';
  }

  @override
  String get loginNoToken => 'Login response is missing accessToken';

  @override
  String get getStarted => 'Get Started';

  @override
  String get enableNotifications => 'Enable Notifications';

  @override
  String get next => 'Next';

  @override
  String get notNow => 'Not Now';

  @override
  String get skipForNow => 'Skip for Now';

  @override
  String get welcomeTitle => 'Welcome to Plana';

  @override
  String get featEditor => 'Full-screen prompt editor';

  @override
  String get featGallery => 'Gallery keeps settings for easy reruns';

  @override
  String get featTools => 'Vibe · Reference · Inpaint · Upscale';

  @override
  String get appearanceColors => 'Appearance';

  @override
  String get accessMethod => 'How to Generate';

  @override
  String get subscriptionRequired =>
      'An official or relay subscription is required to generate';

  @override
  String get directNaiToken => 'Official Subscription';

  @override
  String get official => 'Official';

  @override
  String get noTokenUseLogin => 'No token? Log in with email and password';

  @override
  String get notifyTitle => 'Progress Notifications';

  @override
  String get notifyDesc =>
      'Get generation progress and completion notifications. On Android 16+, progress also shows as a Live Update.';

  @override
  String get allDone => 'All Done';

  @override
  String get channelProgress => 'Generation Progress';

  @override
  String get channelProgressDesc =>
      'Ongoing progress bar while generating (silent)';

  @override
  String get channelDone => 'Generation Complete';

  @override
  String get channelDoneDesc =>
      'One alert when an image, queue, or loop finishes';

  @override
  String get cloudBackup => 'Plana Cloud';

  @override
  String get backupToCloud => 'Back Up to Plana Cloud';

  @override
  String get restoreFromCloud => 'Restore from Plana Cloud';

  @override
  String get selectBackupFile => 'Choose Backup File';

  @override
  String get notBackupFile => 'Not a recognized backup file';

  @override
  String get importComplete => 'Import complete';

  @override
  String importCompleteFailed(int n) {
    return 'Import complete; $n failed';
  }

  @override
  String get notValidJson => 'Not a valid JSON file';

  @override
  String importFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get webBackupEmpty => 'This web backup has nothing to import';

  @override
  String get customCatMissing =>
      'The custom category in this file doesn\'t exist here';

  @override
  String get fileNoEntries => 'The file has no entries';

  @override
  String inspirationOf(String cat) {
    return 'Inspiration · $cat';
  }

  @override
  String get chooseImportContent => 'Choose What to Import';

  @override
  String itemsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String addedUpdated(int a, int u) {
    return '$a added · $u overwritten';
  }

  @override
  String exportedNOf(int n, String cat) {
    return 'Exported $n from $cat';
  }

  @override
  String get processing => 'Processing…';

  @override
  String get importResult => 'Import Results';

  @override
  String get dupImagesSkipped => 'Duplicate images are skipped';

  @override
  String get embeddedPreviewsSkipped => 'Embedded previews aren\'t imported';

  @override
  String vibeImportFailed(String error) {
    return 'Vibe import failed: $error';
  }

  @override
  String charRefImportFailed(String name, String error) {
    return 'Reference “$name” failed: $error';
  }

  @override
  String inspirationImportFailed(String error) {
    return 'Inspiration import failed: $error';
  }

  @override
  String presetImportFailed(String error) {
    return 'Preset import failed: $error';
  }

  @override
  String get notValidBackup => 'Not a valid backup file';

  @override
  String get backupIdMismatch =>
      'Invalid backup file: identifier doesn\'t match';

  @override
  String backupVersionUnsupported(String ver, String supported) {
    return 'Unsupported backup version: $ver (this app supports v$supported)';
  }

  @override
  String get backupIncomplete => 'Invalid backup file: incomplete data';

  @override
  String get fileReadFailed => 'Couldn\'t read the file';

  @override
  String get fileEmpty => 'The file is empty';

  @override
  String get genCancelled => 'Generation cancelled';

  @override
  String streamBadFrame(String len) {
    return 'Malformed stream data (frame length $len)';
  }

  @override
  String genFailedCode(String code) {
    return 'Generation failed (code $code)';
  }

  @override
  String noImageFrame(int bytes) {
    return 'No image frame received ($bytes bytes received)';
  }

  @override
  String noImageFrameParse(int bytes, int fails, String err) {
    return 'No image frame received ($bytes bytes received, $fails frames failed to parse: $err)';
  }

  @override
  String get genTimeout => 'Generation timed out; try again';

  @override
  String cantConnect(String host, String msg) {
    return 'Can\'t connect to $host: $msg';
  }

  @override
  String tlsFailed(String host) {
    return 'TLS handshake failed; your network may be blocking $host';
  }

  @override
  String streamGenFailed(String error) {
    return 'Streaming generation failed: $error';
  }

  @override
  String unzipFailed(String error) {
    return 'Failed to unpack the result: $error';
  }

  @override
  String get noImageInResult => 'No image found in the result';

  @override
  String get apiNoUpscale => 'This API doesn\'t offer upscaling';

  @override
  String get apiNoAccountStatus => 'This API doesn\'t provide account status';

  @override
  String get apiNoVibe => 'This API doesn\'t offer Vibe encoding';

  @override
  String vibeEncodeFailed(String error) {
    return 'Failed to encode the reference image: $error';
  }

  @override
  String get http401 => 'Token invalid or expired';

  @override
  String get http402 => 'Subscription or Anlas insufficient';

  @override
  String get http429 =>
      'Too many concurrent requests or rate limited; try again later';

  @override
  String httpFailed(int code) {
    return 'Request failed (HTTP $code)';
  }

  @override
  String get notJsonResponse => 'The API didn\'t return JSON';

  @override
  String get noImageData => 'No image data received';

  @override
  String get helpCanvasTitle => 'Canvases';

  @override
  String get helpCanvasBody =>
      'Each canvas keeps its own prompts and generation settings; switch anytime.\n· Only the image count and loop setting are shared across canvases\n💡 Switching canvases doesn\'t affect generations in progress\n💡 “History” keeps the last 50 generations and can restore them';

  @override
  String get helpResolutionTitle => 'Resolution';

  @override
  String get helpResolutionBody =>
      'Tiers by total pixels (width × height):\n· Free → up to 1024×1024, inside the green line; needs Opus and ≤28 steps\n· Costs Anlas → beyond the green line; larger sizes cost more\n· Over the limit → beyond 1024×3072 (red line); can\'t generate';

  @override
  String get helpImg2imgStrengthTitle => 'Strength';

  @override
  String get helpImg2imgStrengthBody =>
      'How much the original image shapes the result.\n· Lower → closer to the original, fewer changes\n· Higher → more freedom, more repainting\n💡 At 0.01 almost nothing is repainted; with Noise also at minimum → an exact copy of the original\n💡 If the AI ignores your prompt too much, try raising Prompt Guidance';

  @override
  String get helpImg2imgNoiseTitle => 'Noise';

  @override
  String get helpImg2imgNoiseBody =>
      'Adds extra random noise on top of the original image.\n· 0 → based entirely on the original; more stable results\n· Higher → more creative freedom and new elements\n💡 For originals with large blank areas, raising it lets the AI fill in detail\n💡 Repeated regenerations at high Noise can introduce visual artifacts';

  @override
  String get helpVibeStrengthTitle => 'Reference Strength';

  @override
  String get helpVibeStrengthBody =>
      'How strongly the Vibe\'s style affects the image.\n· Higher → closer to the reference\'s style, colors, and other visual cues\n· Lower → only a light style hint\n💡 With multiple Vibes, keep the total strength ≤ 1\n💡 Too high and the AI starts ignoring the text prompt';

  @override
  String get helpNormalizeVibeTitle => 'Normalize Reference Strength';

  @override
  String get helpNormalizeVibeBody =>
      'On → all Vibe strengths are scaled down proportionally so the total is ≤ 1\nOff → each Vibe\'s strength adds up independently';

  @override
  String get helpInfoExtractedTitle => 'Information Extracted';

  @override
  String get helpInfoExtractedBody =>
      'How much information is extracted from the original image.\n· Lower → high-frequency detail (texture, style) goes first; composition is kept\n· Higher → keeps both composition and texture / style detail\n💡 Setting a new value costs 2 Anlas; previously used values are free\n💡 Can\'t be changed without the original image';

  @override
  String get helpCharRefStrengthTitle => 'Strength';

  @override
  String get helpCharRefStrengthBody =>
      'Overall influence of the character / style reference.\n· Higher → reproduces the reference\'s features more strictly\n· Lower → the reference is only a weak guide\n💡 Each image costs an extra 5 Anlas; multiple references add up\n💡 Too high and facial expression / angle / pose stick too closely to the reference';

  @override
  String get helpFidelityTitle => 'Fidelity';

  @override
  String get helpFidelityBody =>
      'Whether the prompt can override the reference.\n· Higher → the reference dominates; the prompt can hardly change it\n· Lower → the prompt dominates; easier to adjust the image\n💡 Results vary by image, so experiment';

  @override
  String get helpStepsTitle => 'Steps';

  @override
  String get helpStepsBody =>
      'Number of sampling steps, i.e. denoising iterations.\nMore steps give finer detail but take longer.\nToo many steps bring diminishing returns or even make things worse.\n💡 28 steps or fewer cost no extra Anlas';

  @override
  String get helpCfgTitle => 'Prompt Guidance (CFG Scale)';

  @override
  String get helpCfgBody =>
      'How closely the AI follows your prompt.\n· Lower → more freedom; softer, more painterly, dreamy images\n· Higher → follows the description more strictly; finer, sharper detail\n💡 NovelAI recommends 5–6 for V3 and newer models\n💡 Too high backfires: oversaturated colors and broken images';

  @override
  String get helpVarietyPlusTitle => 'Variety+';

  @override
  String get helpVarietyPlusBody =>
      'Slightly adjusts sampling to vary composition and poses more.\nOn → more variation in composition and poses\nOff → more stable, consistent results\n💡 More noticeable at low Prompt Guidance';

  @override
  String get helpSamplerTitle => 'Sampler';

  @override
  String get helpSamplerBody =>
      'Determines the denoising path, affecting style and stability.\n· Euler Ancestral — classic all-rounder, high randomness\n· Euler — deterministic version, more stable composition\n· DPM++ 2S Ancestral — rich detail\n· DPM++ 2M SDE — high quality + randomness\n· DPM++ 2M — high-quality deterministic sampling\n· DPM++ SDE — detail and variety combined\n💡 Keep the default, or try DPM++ 2M / Euler Ancestral\n💡 Differences between samplers are more visible at low Steps';

  @override
  String get helpNoiseScheduleTitle => 'Noise Schedule';

  @override
  String get helpNoiseScheduleBody =>
      'How noise decays at each sampler step, affecting texture.\n· karras — most common; stable with good detail\n· exponential — exponential decay; stronger contrast\n· polyexponential — polynomial decay; smooth transitions\n💡 Keep the default karras';

  @override
  String get helpSeedTitle => 'Seed';

  @override
  String get helpSeedBody =>
      'The random seed that determines the initial noise.\nSame seed + same settings → nearly identical images\nUseful for locking the composition while fine-tuning.\nEmpty → a different random result each time\n💡 Samplers have slight randomness, so the same seed may still differ a little\n💡 Seeds aren\'t interchangeable between NAI / Anima / Krea, or with external Stable Diffusion';

  @override
  String get helpCfgRescaleTitle => 'Prompt Guidance Rescale';

  @override
  String get helpCfgRescaleBody =>
      'Reduces oversaturation and color bleeding from high guidance.\n0 = no correction; higher → stronger correction\nUsually keep 0; with Guidance >7, try 0.1–0.3\n💡 Raise it when edges look over-colored or “deep-fried”';

  @override
  String get allAlbumsName => 'All Photos';

  @override
  String get trashName => 'Trash';

  @override
  String get albumNameInvalid => 'Enter an album name of 1–40 characters';

  @override
  String get albumNameExists => 'An album with this name already exists';

  @override
  String cantRenameFav(String name) {
    return '“$name” can\'t be renamed';
  }

  @override
  String cantDeleteFav(String name) {
    return '“$name” can\'t be deleted';
  }

  @override
  String cantBrowseFav(String name) {
    return '“$name” can\'t be the browsing album';
  }

  @override
  String cantSaveFav(String name) {
    return '“$name” can\'t be the save album';
  }

  @override
  String get albumDeleted => 'The album has been deleted';

  @override
  String get imageWasDeleted => 'The image has been deleted';

  @override
  String get galleryGone => 'That album no longer exists; choose again';

  @override
  String get chooseDifferentAlbums =>
      'Choose different source and target albums';

  @override
  String get albumsRestored => 'Album data was restored from the latest backup';

  @override
  String get albumsUnreadable =>
      'Album data can\'t be read right now; the original file is kept and All Photos is still available';

  @override
  String get albumsReadOnly =>
      'Album data needs recovery and can\'t be changed for now';

  @override
  String get favorited => 'Added to Favorites';

  @override
  String get unfavoritedSnack => 'Removed from Favorites';

  @override
  String get saveTo => 'Save To';

  @override
  String get chooseAlbum => 'Choose Album';

  @override
  String get moveTo => 'Move To';

  @override
  String get newAlbum => 'New Album';

  @override
  String get renameAlbum => 'Rename Album';

  @override
  String get albumName => 'Album name';

  @override
  String get setAsSaveAlbum => 'Use as Save Album';

  @override
  String get dateLabel => 'Date';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get earlier => 'Earlier';

  @override
  String get last7Days => 'Last 7 Days';

  @override
  String get last30Days => 'Last 30 Days';

  @override
  String dayMonthDay(String month, int day) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      '12': 'Dec',
      'other': '$month',
    });
    return '$_temp0 $day';
  }

  @override
  String dayYearMonthDay(int year, String month, int day) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      '12': 'Dec',
      'other': '$month',
    });
    return '$_temp0 $day, $year';
  }

  @override
  String get groupByTime => 'By Date';

  @override
  String get groupByCharacter => 'By Character';

  @override
  String get groupByStyle => 'By Style';

  @override
  String get ungrouped => 'Unsorted';

  @override
  String get hintSaveLongPress => 'Long-press “Save” for download settings';

  @override
  String get hintStripSwipe =>
      'Swipe up on images in the bottom film strip to share, favorite, or delete';

  @override
  String get nothingToShare => 'No images to share';

  @override
  String get backToHistory => 'Back to History';

  @override
  String savedToNamed(String name) {
    return 'Saved to $name';
  }

  @override
  String get browseAlbums => 'Browse Albums';

  @override
  String get movedToTrash => 'Moved to Trash';

  @override
  String get albumEmpty => 'No photos in this album yet';

  @override
  String get noWorksYet => 'No images yet';

  @override
  String get viewTrash => 'View Trash';

  @override
  String get goCreateFirst => 'Go to “Create” to generate your first image';

  @override
  String get savedAllAlbumFailed =>
      'Image saved to All Photos; the target album is unavailable or sorting failed';

  @override
  String get deletedAlbumCleanupFailed =>
      'Image deleted, but cleaning up its album entries failed';

  @override
  String get upscaleV5 => 'V5 Upscale';

  @override
  String get redrawUpscale => 'Enhance';

  @override
  String get encodingImage => 'Encoding image…';

  @override
  String get uploadingNai => 'Uploading to NAI…';

  @override
  String get noPaidToken => 'No NAI token available for paid actions';

  @override
  String get receivingResult => 'Receiving result…';

  @override
  String get saveToPhoneAlbum => 'Save to Phone Album';

  @override
  String saveToPhoneAlbumBody(int n, String album) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return '$_temp0 will be saved to the system album “$album”; it\'s created if it doesn\'t exist.';
  }

  @override
  String get albumNameExample => 'e.g. Plana Picks';

  @override
  String get dropToDelete => 'Drag here to delete';

  @override
  String get releaseToDelete => 'Release to delete';

  @override
  String get dropToUnfav => 'Drag here to unfavorite';

  @override
  String get dropToFav => 'Drag here to favorite';

  @override
  String get releaseToUnfav => 'Release to unfavorite';

  @override
  String get releaseToFav => 'Release to favorite';

  @override
  String get dropToShare => 'Drag here to share';

  @override
  String get releaseToShare => 'Release to share';

  @override
  String get selectDate => 'Select Date';

  @override
  String get applyLabel => 'Apply';

  @override
  String get dateFieldHint => 'mm/dd/yyyy';

  @override
  String get filterByDate => 'Filter by Date';

  @override
  String get reset => 'Reset';

  @override
  String get specificDate => 'Specific Date';

  @override
  String get pickADay => 'Pick a day';

  @override
  String get dateRange => 'Date Range';

  @override
  String dateRangeValue(String start, String end) {
    return '$start – $end';
  }

  @override
  String get pickStartEnd => 'Pick start and end dates';

  @override
  String get hintLongPressPreview =>
      'Open “All Photos”, then long-press an image to preview, import, save, or delete';

  @override
  String get restoreAll => 'Restore All';

  @override
  String get emptyTrash => 'Empty Trash';

  @override
  String get deleteAlbum => 'Delete Album';

  @override
  String get reorderAlbums => 'Reorder';

  @override
  String restoredN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return 'Restored $_temp0';
  }

  @override
  String get emptyTrashQ => 'Empty the Trash?';

  @override
  String deletedForeverN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return 'Permanently deleted $_temp0';
  }

  @override
  String deleteAlbumQ(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteAlbumBody =>
      'Only the album is deleted; its images stay in All Photos.';

  @override
  String newImagesSaveTo(String name) {
    return 'New images will be saved to “$name”';
  }

  @override
  String get backToTop => 'Back to Top';

  @override
  String get filterByModel => 'Filter by Model';

  @override
  String get unknown => 'Unknown';

  @override
  String get groupMode => 'Group By';

  @override
  String savingProgress(int done, int total) {
    return 'Saving $done/$total';
  }

  @override
  String get zipping => 'Packing';

  @override
  String get packZip => 'Pack ZIP';

  @override
  String restoreN(int n) {
    return 'Restore ($n)';
  }

  @override
  String deleteForeverN(int n) {
    return 'Delete Forever ($n)';
  }

  @override
  String get photosAlbum => 'Photos';

  @override
  String quotedName(String name) {
    return '“$name”';
  }

  @override
  String savedNTo(int n, String where) {
    return 'Saved $n to $where';
  }

  @override
  String savedNToFailed(int n, String where, int failed) {
    return 'Saved $n to $where; $failed failed';
  }

  @override
  String get albumsNoImages => 'The selected albums have no images yet';

  @override
  String savedAlbumsN(int albums, int n) {
    return 'Saved $albums albums, $n images in total';
  }

  @override
  String savedNFailed(int n, int failed) {
    return 'Saved $n; $failed failed';
  }

  @override
  String deleteNAlbumsQ(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n albums',
      one: '1 album',
    );
    return 'Delete $_temp0?';
  }

  @override
  String deletedNAlbums(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n albums',
      one: '1 album',
    );
    return 'Deleted $_temp0';
  }

  @override
  String get packFailed => 'Packing failed';

  @override
  String packedN(int n) {
    return 'Packed $n';
  }

  @override
  String packedNFailed(int n, int failed) {
    return 'Packed $n; $failed failed';
  }

  @override
  String saveFailedWith(String error) {
    return 'Save failed: $error';
  }

  @override
  String get restore => 'Restore';

  @override
  String get deleteForever => 'Delete Forever';

  @override
  String get unfavorite => 'Unfavorite';

  @override
  String get favoriteAction => 'Favorite';

  @override
  String get removeCover => 'Remove Cover';

  @override
  String get setAsCover => 'Set as Cover';

  @override
  String get restored => 'Restored';

  @override
  String get deleteForeverQ => 'Permanently delete this image?';

  @override
  String get deletedForever => 'Permanently deleted';

  @override
  String coverRemoved(String name) {
    return 'Removed the cover of “$name”';
  }

  @override
  String coverSet(String name) {
    return 'Set as the cover of “$name”';
  }

  @override
  String get imageNotReady => 'The image isn\'t ready yet';

  @override
  String unreadableSkipped(int n) {
    return '$n couldn\'t be read and were skipped';
  }

  @override
  String movedNToTrash(int n) {
    return 'Moved $n to Trash';
  }

  @override
  String deleteNForeverQ(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return 'Permanently delete $_temp0?';
  }

  @override
  String get cantUndo => 'This can\'t be undone.';

  @override
  String deleteNImagesQ(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return 'Delete $_temp0?';
  }

  @override
  String alreadyInAlbum(String name) {
    return 'The images are already in “$name”';
  }

  @override
  String movedNTo(int n, String name) {
    return 'Moved $n to “$name”';
  }

  @override
  String deletesInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return 'Deleted in $_temp0';
  }

  @override
  String selectedNAlbums(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n albums',
      one: '1 album',
    );
    return '$_temp0 selected';
  }

  @override
  String selectedNImages(int n) {
    return '$n selected';
  }

  @override
  String get selectNone => 'Select None';

  @override
  String get done => 'Done';

  @override
  String get backToAll => 'Back to All';

  @override
  String get backToAlbums => 'Back to Albums';

  @override
  String nAlbums(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n albums',
      one: '1 album',
    );
    return '$_temp0';
  }

  @override
  String filteredOfTotal(int n, int total) {
    return '$n/$total images';
  }

  @override
  String get multiSelect => 'Select';

  @override
  String get searchPromptTags => 'Search Prompt Tags';

  @override
  String get searchPromptTagsHint => 'Search prompt tags…';

  @override
  String indexingProgress(int done, int total) {
    return 'Indexing $done/$total';
  }

  @override
  String get grouping => 'Grouping';

  @override
  String get noMatchingWorks => 'No matching images';

  @override
  String get trashEmpty => 'Trash is empty';

  @override
  String get galleryEmpty => 'The gallery is empty';

  @override
  String get albumNoImages => 'No images in this album yet';

  @override
  String saveN(int n) {
    return 'Save ($n)';
  }

  @override
  String deleteN(int n) {
    return 'Delete ($n)';
  }

  @override
  String preparingProgress(int done, int total) {
    return 'Preparing $done/$total';
  }

  @override
  String get share => 'Share';

  @override
  String get customAlbum => 'Custom Album';

  @override
  String get finishing => 'Finishing';

  @override
  String get preparing => 'Preparing';

  @override
  String get upscale => 'Upscale';

  @override
  String get savedLabel => 'Saved';

  @override
  String get compare => 'Compare';

  @override
  String get regenerate => 'Regenerate';

  @override
  String get inpaintInProgress => 'Inpainting in progress, please wait';

  @override
  String get noPixelData => 'This image has no pixel data';

  @override
  String get redrawNoSnapshot =>
      'This image has no settings snapshot, so Enhance isn\'t available (only images generated on this device have one)';

  @override
  String redrawModelUnsupported(String model) {
    return '$model doesn\'t support Image2Image; switch back to a NAI model to use Enhance';
  }

  @override
  String redrawTooLarge(int w, int h) {
    return 'The source $w×$h already exceeds NAI\'s pixel limit, so no Enhance scale is possible';
  }

  @override
  String get preparingEllipsis => 'Preparing…';

  @override
  String upscaleDone(String method, int w, int h) {
    return '$method done: $w×$h, saved to the gallery';
  }

  @override
  String upscaleFailed(String error) {
    return 'Upscale failed: $error';
  }

  @override
  String get redrawNoSnapshotShort => 'No settings snapshot; can\'t Enhance';

  @override
  String redrawStartMax(int w, int h, String model) {
    return 'Starting Max enhance ≈$w×$h · $model';
  }

  @override
  String redrawStart(String scale, int w, int h, String model) {
    return 'Starting $scale enhance $w×$h · $model';
  }

  @override
  String get savedToPhotos1 => 'Saved to Photos';

  @override
  String get saveFailed => 'Save failed';

  @override
  String saveFailedSpace(String error) {
    return 'Save failed: $error';
  }

  @override
  String get regenNoSnapshot => 'No settings snapshot; can\'t regenerate';

  @override
  String saveToNamed(String name) {
    return 'Save to $name';
  }

  @override
  String get cantReadImage => 'Couldn\'t read this image';

  @override
  String upscaleNote(int price) {
    return 'V5 diffusion upscale · fixed 2× · $price Anlas';
  }

  @override
  String upscaleTooLarge(int w, int h) {
    return 'The source $w×$h exceeds 3,145,728 pixels and can\'t be upscaled';
  }

  @override
  String get scaleNoteX1 =>
      'Regenerates at the same size, refining details without enlarging';

  @override
  String get scaleNoteMax =>
      'Sends the original size; NovelAI enlarges it to the maximum and redraws';

  @override
  String scaleNoteScale(String scale) {
    return 'Regenerates at $scale resolution; the image will change';
  }

  @override
  String maxOnlyV5(String model) {
    return 'Max is V5 only; the current model is $model, which the enhance will use';
  }

  @override
  String maxTooLarge(int w, int h) {
    return 'Max needs a source under 2,516,582 pixels; this $w×$h image is too large';
  }

  @override
  String get upscaleResolution => 'Upscale';

  @override
  String get img2imgUpscale => 'Enhance';

  @override
  String get scaleLabel => 'Scale';

  @override
  String get magnitudeLabel => 'Magnitude';

  @override
  String magnitudeN(String n) {
    return 'Level $n';
  }

  @override
  String get strengthStrength => 'Strength';

  @override
  String get noiseNoise => 'Noise';

  @override
  String get startUpscale => 'Start';

  @override
  String savedToPhotosSize(String size) {
    return 'Saved to Photos · $size';
  }

  @override
  String get setAsDefaultSave => 'Set as the default save method';

  @override
  String estimatedSize(String size) {
    return 'Estimated size $size';
  }

  @override
  String get calculating => 'Calculating…';

  @override
  String get jpgNoParams => 'JPG doesn\'t keep generation settings';

  @override
  String get keepOriginalMeta => 'Keep original metadata';

  @override
  String get clearGenInfo => 'Clear generation info';

  @override
  String get saveOnce => 'Save Once';

  @override
  String get setAsDefault => 'Set as Default';

  @override
  String get newImagesSaveHere => 'New images save here';

  @override
  String get zipName => 'Archive name';

  @override
  String get zipPassword => 'Password (optional)';

  @override
  String get stopping => 'Stopping';

  @override
  String get pack => 'Pack';

  @override
  String get selectDateRange => 'Select Date Range';

  @override
  String get backToCalendar => 'Back to Calendar';

  @override
  String get startDate => 'Start date';

  @override
  String get endDate => 'End date';

  @override
  String get dragToAdjustDate => 'Drag to adjust the dates';

  @override
  String get zipTooLarge => 'The archive is too large for the zip format';

  @override
  String get zipInterrupted => 'Packing was interrupted';

  @override
  String get enterNameFirst => 'Enter a name first';

  @override
  String get enterPromptFirst => 'Enter a prompt first';

  @override
  String deleteNamedQ(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get localOnlyDeleteBody =>
      'Only the local entry is deleted. This can\'t be undone.';

  @override
  String get deletedLabel => 'Deleted';

  @override
  String get numbersExhausted => 'No numbers left';

  @override
  String get importCharPrompt => 'Import Character Prompt';

  @override
  String get importMainPrompt => 'Import Main Prompt';

  @override
  String get galleryNoImages => 'The gallery has no images yet';

  @override
  String get pickFromGallery => 'Pick from Gallery';

  @override
  String totalImagesN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return '$_temp0';
  }

  @override
  String get readImageFailed => 'Couldn\'t read the image';

  @override
  String get enterPositiveFirst => 'Enter the prompt first';

  @override
  String editInCat(String cat) {
    return 'Edit $cat';
  }

  @override
  String newInCat(String cat) {
    return 'New in $cat';
  }

  @override
  String get aliasLabel => 'Alias';

  @override
  String get enterAlias => 'Enter an alias…';

  @override
  String get numberLabel => 'Number';

  @override
  String get upload => 'Upload';

  @override
  String get generating => 'Generating';

  @override
  String get exampleArtists => 'e.g. wlop, rurudo';

  @override
  String get negativePromptAlt => 'Undesired Content';

  @override
  String get exampleNegative => 'e.g. bad anatomy, worst quality';

  @override
  String get applicableModels => 'Models';

  @override
  String get recommendedParams => 'Recommended Settings';

  @override
  String get importToCreatePage => 'From Create';

  @override
  String get tapToUpload => 'Tap to upload';

  @override
  String get modelsNoneMeansAll =>
      'None selected = universal; shows up for every model';

  @override
  String selectedNCount(int n) {
    return '$n selected';
  }

  @override
  String get unknownModelOtherVersion => 'Unknown model (from another version)';

  @override
  String get useCurrent => 'Use Current';

  @override
  String get saveLocal => 'Save Locally';

  @override
  String get saveAndPublish => 'Publish';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get saveTagChanges => 'Save Tag Changes';

  @override
  String get storeIn => 'Save to';

  @override
  String maxSelectN(int n) {
    return 'You can select up to $n';
  }

  @override
  String charsFullN(int n) {
    return 'Character limit ($n) reached';
  }

  @override
  String addedCharsTruncated(int added, int cap) {
    return 'Added $added characters (truncated at $cap)';
  }

  @override
  String addedChars(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n characters',
      one: '1 character',
    );
    return 'Added $_temp0';
  }

  @override
  String get addedToPrompt => 'Added to the prompt';

  @override
  String taggedN(int n, String tag) {
    return 'Tagged $n with “$tag”';
  }

  @override
  String deleteNItemsQ(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return 'Delete $_temp0?';
  }

  @override
  String localOnlyNLine(int n) {
    return 'Local entries to remove: $n.';
  }

  @override
  String get cantUndoShort => 'This can\'t be undone.';

  @override
  String deletedNFailed(int done, int failed) {
    return 'Deleted $done; $failed failed';
  }

  @override
  String deletedNItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return 'Deleted $_temp0';
  }

  @override
  String addN(int n) {
    return 'Add ($n)';
  }

  @override
  String get filter => 'Filter';

  @override
  String noMatchingInCat(String cat) {
    return 'No matching $cat';
  }

  @override
  String noneYetInCat(String cat) {
    return 'No $cat yet';
  }

  @override
  String myInCat(String cat) {
    return 'My $cat';
  }

  @override
  String savedInCat(String cat) {
    return 'Saved $cat';
  }

  @override
  String get publicLibUnavailable => 'The public library isn\'t available yet';

  @override
  String get viewPrompt => 'View Prompt';

  @override
  String get copyPrompt => 'Copy Prompt';

  @override
  String get promptCopied => 'Prompt copied';

  @override
  String get catCharacter => 'Characters';

  @override
  String get catStyle => 'Styles';

  @override
  String get catScene => 'Scenes';

  @override
  String get catOther => 'Other';

  @override
  String get searchCharHint => 'Search characters / aliases…';

  @override
  String get searchStyleHint => 'Search names / prompts / tags…';

  @override
  String get searchSceneHint => 'Search scenes…';

  @override
  String get searchNamePromptHint => 'Search names / prompts…';

  @override
  String get layoutPortrait => 'Portrait';

  @override
  String get layoutLandscape => 'Landscape';

  @override
  String get layoutSquare => 'Square';

  @override
  String get layoutNoImage => 'No Image';

  @override
  String get sortNumber => 'Number';

  @override
  String get sortLatest => 'Latest';

  @override
  String get sortAuthor => 'Author';

  @override
  String get notTagBackup => 'Not a Tag Manager backup file';

  @override
  String get backupCatUnknown =>
      'The backup file\'s category isn\'t recognized';

  @override
  String get noPreviewForCat => 'This category doesn\'t support previews';

  @override
  String get copySuffix => '(copy)';

  @override
  String get codexTypeDict => 'Dictionary';

  @override
  String get codexTypeComposition => 'Composition';

  @override
  String get codexTypePack => 'Pack';

  @override
  String codexNotFound(String id) {
    return 'Codex not found: $id';
  }

  @override
  String get codexBadImageHost => 'Malformed image host config';

  @override
  String get codexBadIndex => 'Malformed codex index';

  @override
  String get codexBadData => 'Malformed codex data';

  @override
  String get codexOriginalImage => 'Codex image';

  @override
  String get originalNotDownloaded =>
      'Couldn\'t download the image; check your network';

  @override
  String get shuffleAnother => 'Another';

  @override
  String addedToPromptCharsDropped(int added, int dropped) {
    return 'Added to the prompt · $added characters ($dropped over the limit)';
  }

  @override
  String addedToPromptChars(int added) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added characters',
      one: '1 character',
    );
    return 'Added to the prompt · $_temp0';
  }

  @override
  String get goCreate => 'Go to Create';

  @override
  String get addToPrompt => 'Add to Prompt';

  @override
  String favoritesFull(int n) {
    return 'Favorites are full ($n); clear some first';
  }

  @override
  String get random => 'Random';

  @override
  String get tapToFlip => 'Tap to flip and see the prompt';

  @override
  String charNNegative(int n) {
    return 'Character $n · Undesired';
  }

  @override
  String get selectCodex => 'Choose Codex';

  @override
  String get clearFavorites => 'Clear Favorites';

  @override
  String clearFavoritesBody(int n) {
    return 'All $n favorites will be removed. This can\'t be undone. The codex entries themselves stay.';
  }

  @override
  String get noFavoritesYet => 'No favorites yet';

  @override
  String get favoriteHowTo =>
      'Open any entry and tap the star at the bottom left to favorite it';

  @override
  String allIn(String name) {
    return 'All “$name”';
  }

  @override
  String get unblock => 'Unblock';

  @override
  String get block => 'Block';

  @override
  String get unblockAll => 'Unblock All';

  @override
  String get upLevel => 'Up';

  @override
  String get categories => 'Categories';

  @override
  String get author => 'Author';

  @override
  String get contributors => 'Contributors';

  @override
  String get codexCopyright =>
      'Content and sample images belong to their codex authors; this page is only a visual index.';

  @override
  String get codexSiteLink => 'Codex · Original site';

  @override
  String get codexIndexFailed => 'Couldn\'t load the codex index';

  @override
  String get noCodex => 'No codex yet';

  @override
  String get codexAbout =>
      'Entries and sample images come from\nhttps://novelai.quicktagcloud.com/\n\nThis app only displays and searches them; all content belongs to the codex authors.\n\nThanks to every codex author and contributor for sharing.';

  @override
  String get sourcesThanks => 'Sources & Thanks';

  @override
  String get gotIt => 'Got It';

  @override
  String loadingEntries(int n) {
    return 'Loading $n entries…';
  }

  @override
  String get codexLoadFailed => 'Couldn\'t load the codex';

  @override
  String get noMatchingEntries => 'No matching entries';

  @override
  String get noEntries => 'No entries yet';

  @override
  String get searchTitlePromptHint => 'Search titles / prompts…';

  @override
  String get allCategories => 'All Categories';

  @override
  String get nothingToDraw => 'No entries to draw from right now';

  @override
  String get retry => 'Retry';

  @override
  String get categoryLabel => 'Categories';

  @override
  String get newCategory => 'New Category';

  @override
  String get renameShort => 'Rename';

  @override
  String get categoryExists => 'A category with this name already exists';

  @override
  String get categoryEmpty => 'This category has no entries yet.';

  @override
  String categoryDeleteN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Its $n entries',
      one: 'Its 1 entry',
    );
    return '$_temp0 will be deleted too. This can\'t be undone.';
  }

  @override
  String categoryReAdd(String name) {
    return 'Create a category named “$name” later to bring it back.';
  }

  @override
  String get editCategory => 'Edit Category';

  @override
  String get categoryName => 'Category name';

  @override
  String get manageInspirationCategories => 'Manage inspiration categories';

  @override
  String get categoryManageHint =>
      'Drag or use the arrows to reorder tabs. Click a category to edit it.';

  @override
  String categoryManagerCount(int total, int removable) {
    return '$total categories · $removable removable';
  }

  @override
  String get categoryMoveUp => 'Move up';

  @override
  String get categoryMoveDown => 'Move down';

  @override
  String get categoryEditHint =>
      'Choose a name, icon and cover shape for this category.';

  @override
  String get categoryNameHint => 'Category name (e.g. Outfits or Lighting)';

  @override
  String categoryIconCount(int count) {
    return '$count built-in icons';
  }

  @override
  String get categoryCoverRatio => 'Card cover ratio';

  @override
  String get categoryRatioHint => 'Cover shape for cards in this category';

  @override
  String get categoryTextOnly => 'Text only';

  @override
  String get categoryBackToManager => 'Back to categories';

  @override
  String get categoryCreateAction => 'Create category';

  @override
  String temporaryBatchCanvas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images',
      one: '1 image',
    );
    return 'Temporary gallery · $_temp0 on this canvas';
  }

  @override
  String temporaryBatchMoveTo(String name) {
    return 'File all in “$name”';
  }

  @override
  String temporaryUnfiledCount(int count) {
    return '$count unfiled';
  }

  @override
  String get temporaryBatchMoveHint =>
      'Keep these images in the standard gallery after you exit.';

  @override
  String get temporaryBatchPickHint =>
      'Select images to file in an album or export as a ZIP.';

  @override
  String get icon => 'Icon';

  @override
  String get previewImage => 'Preview';

  @override
  String get create => 'Create';

  @override
  String get manageCategories => 'Manage Categories';

  @override
  String addLibN(int n) {
    return 'Add to Create ($n)';
  }

  @override
  String addCharsN(int n) {
    return 'Add Characters ($n)';
  }

  @override
  String get scopeMine => 'Mine';

  @override
  String scopeMineN(int n) {
    return 'Mine · $n';
  }

  @override
  String scopePublicShortN(int n) {
    return 'Public $n';
  }

  @override
  String get scopePublicShort => 'Public';

  @override
  String scopePublicN(int n) {
    return 'Public · $n';
  }

  @override
  String get manageTagPool => 'Manage Tag Pool';

  @override
  String get sort => 'Sort';

  @override
  String get nicknameOrQq => 'Nickname or QQ number';

  @override
  String get noSignedEntries => 'No signed entries in the library yet';

  @override
  String get noMatchingAuthors => 'No matching authors';

  @override
  String get genericModel => 'Universal';

  @override
  String genericUnlabeled(String label) {
    return '$label (unlabeled)';
  }

  @override
  String authorNamed(String name) {
    return 'Author $name';
  }

  @override
  String get positiveLabel => 'Prompt';

  @override
  String get negativeLabel => 'Undesired';

  @override
  String get tagExistsShort => 'Tag already exists';

  @override
  String catTagPool(String cat) {
    return '$cat Tag Pool';
  }

  @override
  String get newTagEllipsis => 'New tag…';

  @override
  String get noTags => 'No tags';

  @override
  String deleteTagQ(String tag) {
    return 'Delete tag “$tag”?';
  }

  @override
  String deleteTagEntriesBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n entries',
      one: '1 entry',
    );
    return 'The tag will be removed from $_temp0; the entries stay.';
  }

  @override
  String get addTag => 'Add Tag';

  @override
  String get use => 'Use';

  @override
  String charRangeLabel(String n) {
    return 'Character $n';
  }

  @override
  String imagesScopeSuffix(String scope) {
    return 'images · $scope';
  }

  @override
  String costPts(String n) {
    return '$n Anlas spent';
  }

  @override
  String selectedLabel(String name) {
    return 'Selected: $name';
  }

  @override
  String get peakSlot => 'Peak Slot';

  @override
  String get peakDay => 'Peak Day';

  @override
  String get unitTxns => 'txns';

  @override
  String get genDetails => 'Generation Details';

  @override
  String get pointsDetails => 'Anlas Details';

  @override
  String get activeSlots => 'Active Slots';

  @override
  String get activeDays => 'Active Days';

  @override
  String get avgPerSlot => 'Avg per Slot';

  @override
  String get avgPerDay => 'Avg per Day';

  @override
  String get v5Gens => 'V5 Images';

  @override
  String get v5Anlas => 'V5 Anlas';

  @override
  String get estimatedSpend => 'Estimated Spend';

  @override
  String get vsPrevSlot => 'vs. Previous Slot';

  @override
  String get vsPrevDay => 'vs. Previous Day';

  @override
  String get unchanged => 'No change';

  @override
  String todayRange(String from, String to) {
    return 'Today $from–$to';
  }

  @override
  String todayHour(String h) {
    return 'Today $h:00';
  }

  @override
  String get dataSource => 'Data Source';

  @override
  String get directKey => 'Direct Key';

  @override
  String get botAuth => 'Bot Authorization';

  @override
  String get rangeToday => 'Today';

  @override
  String get rangeWeek => 'This Week';

  @override
  String get rangeMonth => 'This Month';

  @override
  String minusPts(String n) {
    return '-$n Anlas';
  }

  @override
  String genSize(int w, int h) {
    return 'Image $w×$h';
  }

  @override
  String get upscale4x => 'Upscale 4x';

  @override
  String get vibeEncoding => 'Vibe Encoding';

  @override
  String get dayGens => 'Images That Day';

  @override
  String freeN(int n) {
    return '$n free';
  }

  @override
  String get perItemSpend => 'Spending Details';

  @override
  String get perItemGens => 'Generations';

  @override
  String get detailsRolledOff =>
      'Details for this day have expired; only the summary remains';

  @override
  String get noRecordsDay => 'No records for this day';

  @override
  String get noData => 'No data';

  @override
  String get modeNone => 'None';

  @override
  String get modeComic => 'Comic Mode';

  @override
  String get modeNatural => 'Natural Language Only';

  @override
  String get toolCharLib => 'Character Library';

  @override
  String get toolStyleLib => 'Style Library';

  @override
  String get toolTagWiki => 'Tag Wiki';

  @override
  String get toolSafeMode => 'Safe Mode';

  @override
  String get toolOcLib => 'OC Library';

  @override
  String get assistantTools => 'Tools';

  @override
  String get assistantToolsDesc => 'What the AI can use to look things up';

  @override
  String toolsEnabledN(int n) {
    return '$n on';
  }

  @override
  String get imageModelField => 'Image models';

  @override
  String get drawingImage => 'Generating';

  @override
  String get imagePromptEmpty => 'Say what to draw or how to change it';

  @override
  String get aspectLabel => 'Aspect Ratio';

  @override
  String resolutionChip(String v) {
    return 'Size $v';
  }

  @override
  String aspectChip(String v) {
    return 'Ratio $v';
  }

  @override
  String get imageAuto => 'Auto';

  @override
  String get quoteImage => 'Quote';

  @override
  String imagesMax(int n) {
    return 'Up to $n images';
  }

  @override
  String get imageGenNoModel => 'This image model isn\'t available right now';

  @override
  String get imageGenNoImage => 'No image returned';

  @override
  String get toolSearchArtist => 'Use Style Library';

  @override
  String get toolSearchOc => 'Use Character Library';

  @override
  String get toolSearchCharacter => 'Character Search';

  @override
  String get toolLookupTag => 'Tag Search';

  @override
  String randomN(int n) {
    return '$n random';
  }

  @override
  String lookedUpN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sources',
      one: '1 source',
    );
    return 'Looked up $_temp0';
  }

  @override
  String get untitledChat => 'Untitled Chat';

  @override
  String get thinkOff => 'Off';

  @override
  String get thinkAuto => 'Auto';

  @override
  String get thinkLow => 'Low';

  @override
  String get thinkMedium => 'Medium';

  @override
  String get thinkHigh => 'High';

  @override
  String get thinkUltra => 'Ultra';

  @override
  String get importReplaceMain => 'Replace Main';

  @override
  String get importClearSections => 'Clear Sections';

  @override
  String get assistantNoModal =>
      'The AI Assistant doesn\'t support Anima / Krea yet; switch to NAI on the Create page';

  @override
  String get builtinModelUnavailable =>
      'The built-in model isn\'t available yet; pick a custom endpoint at the top first';

  @override
  String get thinking => 'Thinking';

  @override
  String get lookingUp => 'Looking things up';

  @override
  String get turnInterrupted =>
      'The AI stopped before finishing this turn; try again';

  @override
  String get replyDoneFallback => 'All done~';

  @override
  String get replyEmptyFallback => 'Nothing to add this time…';

  @override
  String get epNoModels => 'Got a response, but no models in it';

  @override
  String get modelEmptyReply => 'The model returned an empty reply';

  @override
  String get backendUnset => 'No backend address is set';

  @override
  String noDataIn(String secs) {
    return 'No data received within $secs s';
  }

  @override
  String get channelEndedEarly =>
      'The connection closed before the reply arrived';

  @override
  String modelBadDraw(String count) {
    return 'The draw block was still malformed after $count rewrites. The model\'s last reply:';
  }

  @override
  String assistantRefused(String count, String keyword) {
    return 'The model declined this request (still matched “$keyword” after $count retries)';
  }

  @override
  String modelNoReplyIn(String secs) {
    return 'The model didn\'t reply within $secs s';
  }

  @override
  String get thinkNoOffFormat =>
      'This format has no “Off” level; sending the lowest';

  @override
  String get thinkNoUltraFormat =>
      'This format has no “Ultra” level; sending “High”';

  @override
  String get thinkNoOffModel =>
      'This model can\'t turn thinking off; sending “Low”';

  @override
  String get thinkNoUltraModel =>
      'This model has no “Ultra” level; sending “High”';

  @override
  String get replyUnreadable =>
      'The endpoint responded, but no reply could be read; check that the format is right';

  @override
  String get suggest1 =>
      'Draw a white-haired, red-eyed catgirl standing under a cherry tree';

  @override
  String get suggest2 => 'Pick a nice art style for me';

  @override
  String get suggest3 => 'Draw a random Blue Archive character';

  @override
  String get suggest4 => 'Check what\'s wrong with my current tags';

  @override
  String get aiAssistant => 'Assistant';

  @override
  String get selectModel => 'Select Model';

  @override
  String get assistantSettings => 'Assistant Settings';

  @override
  String get chatHistory => 'Chat History';

  @override
  String get newChat => 'New Chat';

  @override
  String get askAnything => 'Just say what you want to draw';

  @override
  String get copyContent => 'Copy';

  @override
  String get editMessage => 'Edit Message';

  @override
  String get regenerateFromHere => 'Regenerate from Here';

  @override
  String get cancelSend => 'Cancel Send';

  @override
  String get discardAfterQ => 'Discard the rest of the chat?';

  @override
  String get discardAfterBody =>
      'Everything after this message will be discarded. Changes already written to the Create page stay.';

  @override
  String get discard => 'Discard';

  @override
  String get createPageShort => 'Create Page';

  @override
  String get quoteCreatePage => 'Quote Create Page';

  @override
  String get quoteCanvas => 'Quote canvas';

  @override
  String get quoteCanvasPrompts => 'Quote current canvas prompts';

  @override
  String get removeCanvasPrompts => 'Remove canvas prompts from this message';

  @override
  String thinkingLevelTooltip(String level) {
    return 'Thinking: $level';
  }

  @override
  String get createPageEmpty =>
      'The Create page has no prompt yet; nothing to quote';

  @override
  String get modeLabel => 'Mode';

  @override
  String rulesNoMode(String mode) {
    return 'The current rule preset doesn\'t support “$mode”';
  }

  @override
  String thinkChip(String level) {
    return 'Think $level';
  }

  @override
  String get attachImage => 'Attach Images';

  @override
  String get systemAlbum => 'Photos';

  @override
  String get inputHint => 'What to draw or edit…';

  @override
  String get stop => 'Stop';

  @override
  String get send => 'Send';

  @override
  String get assistantModelUnsupported =>
      'The AI Assistant doesn\'t support this model yet';

  @override
  String get assistantModelUnsupportedBody =>
      'Anima and Krea use a different prompt system from NAI.\nSwitch to NAI 4.5 or 5 on the Create page.';

  @override
  String get goChangeModel => 'Change Model';

  @override
  String get pickEndpointFirst => 'No models available yet';

  @override
  String get builtinUnavailableBody => 'Add your own model endpoint first';

  @override
  String get selectEndpoint => 'Select Model Endpoint';

  @override
  String get queued => 'Queued';

  @override
  String get quotedCreatePage => 'Quoted the Create page';

  @override
  String durSecs(int s) {
    return '$s s';
  }

  @override
  String durMinSecs(int m, String s) {
    return '$m min $s s';
  }

  @override
  String get discardChangesQ => 'Discard changes?';

  @override
  String get unsavedLost => 'Unsaved changes will be lost.';

  @override
  String get unsavedLost2 => 'Unsaved changes will be lost.';

  @override
  String get discardAction => 'Discard';

  @override
  String savedNamed(String name) {
    return 'Saved “$name”';
  }

  @override
  String get deleteEndpointQ => 'Delete this endpoint?';

  @override
  String get deleteEndpointBody =>
      'The URL and API key will be removed from this device. Past chats stay.';

  @override
  String get myEndpoints => 'My Endpoints';

  @override
  String get addEndpoint => 'Add Endpoint';

  @override
  String get notComplete => 'Incomplete';

  @override
  String formatOf(String format) {
    return '$format format';
  }

  @override
  String get inUse => 'In Use';

  @override
  String get pickServiceOrUrl =>
      'Pick a service or enter an endpoint URL first';

  @override
  String get urlMustHttp =>
      'The endpoint URL must start with http:// or https://';

  @override
  String get noApiKeyYet => 'API key not entered';

  @override
  String get noModelYet => 'No model added yet';

  @override
  String headerLineBad(int n) {
    return 'Header line $n must look like “Name: value”, using English characters only';
  }

  @override
  String linkCopied(String url) {
    return 'Link copied: $url';
  }

  @override
  String modelConnOk(String model, String secs) {
    return '$model connected · $secs s';
  }

  @override
  String connOk(String secs) {
    return 'Connected · $secs s';
  }

  @override
  String get formatField => 'Format';

  @override
  String get urlField => 'URL';

  @override
  String get getKey => 'Get Key';

  @override
  String get modelField => 'Model';

  @override
  String get modelIdHint => 'Model ID';

  @override
  String get addAnotherModel => 'Add another model';

  @override
  String get modelList => 'Model List';

  @override
  String get pathField => 'Path';

  @override
  String get headersField => 'Headers';

  @override
  String get headersHint => 'One per line, e.g. X-Title: Plana';

  @override
  String headersN(int n) {
    return 'Headers $n';
  }

  @override
  String get test => 'Test';

  @override
  String searchNModels(int n) {
    return 'Search $n models';
  }

  @override
  String doneSelectedN(int n) {
    return 'Done · $n selected';
  }

  @override
  String get rulePresets => 'Rule Presets';

  @override
  String sectionsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sections',
      one: '1 section',
    );
    return '$_temp0';
  }

  @override
  String get notUtf8 => 'Can\'t read this file; make sure it\'s UTF-8 text';

  @override
  String importedNamed(String name) {
    return 'Imported “$name”';
  }

  @override
  String savedAsNamed(String name) {
    return 'Saved as “$name”';
  }

  @override
  String exportedNamed(String name) {
    return 'Exported “$name”';
  }

  @override
  String get deletePresetQ => 'Delete preset?';

  @override
  String deleteRulePresetBody(String name) {
    return '“$name” will be deleted; models using it switch to the default rules.';
  }

  @override
  String get listSep => ', ';

  @override
  String get importRulePreset => 'Import Rule Preset';

  @override
  String totalSectionsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sections',
      one: '1 section',
    );
    return '$_temp0';
  }

  @override
  String get hasConditional => 'Has conditional sections';

  @override
  String get ruleSecRole => 'Role';

  @override
  String get ruleSecModelTraits => 'Model Traits';

  @override
  String get ruleSecPromptConstruction => 'Prompt Construction';

  @override
  String get ruleSecNaturalConstruction => 'Natural-Language Construction';

  @override
  String get ruleSecWeightControl => 'Weight Control';

  @override
  String get ruleSecCharacters => 'Characters';

  @override
  String get ruleSecMultiCharacter => 'Multiple Characters';

  @override
  String get ruleSecComic => 'Comics / Panels';

  @override
  String get ruleSecCustomTags => 'Custom Tags';

  @override
  String get ruleSecTextRendering => 'On-Image Text';

  @override
  String get ruleSecAlpha => 'Alpha Channel';

  @override
  String get ruleSecOutput => 'Draw Output';

  @override
  String get ruleSecModeComic => 'Mode: Comic';

  @override
  String get ruleSecModeNatural => 'Mode: Natural Language Only';

  @override
  String get enabledModels => 'Enabled Models';

  @override
  String get notEnabled => 'Not in use';

  @override
  String get duplicatePreset => 'Duplicate';

  @override
  String get ruleSectionsLabel => 'Sections';

  @override
  String whenOffTag(String mode) {
    return 'Off in $mode';
  }

  @override
  String charsN(int n) {
    return '$n chars';
  }

  @override
  String get fullTextEdit => 'Edit Full Text';

  @override
  String get addRuleSection => 'Add Section';

  @override
  String get ruleSectionName => 'Title';

  @override
  String get deleteRuleSectionQ => 'Delete this section?';

  @override
  String deleteRuleSectionBody(String name) {
    return 'The content of “$name” will be deleted too.';
  }

  @override
  String get ruleSectionEmpty => 'Content can\'t be empty';

  @override
  String get ruleSectionNameReserved =>
      'This name is reserved for the tool layer';

  @override
  String get supportedModels => 'Supported Models';

  @override
  String get missingPresetName => 'Missing preset name (name)';

  @override
  String get missingModels =>
      'Missing supported models (set models to nai45, nai5)';

  @override
  String rulesTooManySections(int n) {
    return 'Too many rule sections (max $n)';
  }

  @override
  String rulesTooLong(int n) {
    return 'Rules are too long (max $n characters)';
  }

  @override
  String get rulesHeader1 => '# Plana AI Assistant rule preset';

  @override
  String get rulesHeader2 =>
      '# Each section has a name and content. Sections with when are conditional, e.g. when: comic is sent only when drawing comics.';

  @override
  String get rulesHeader3 =>
      '# A when starting with mode: is a mode section, e.g. when: \"mode:comic\" is sent only when Comic Mode is selected.';

  @override
  String get rulesHeader4 =>
      '# A leading ! means send only when not selected, e.g. when: \"!mode:natural\" isn\'t sent with Natural Language Only.';

  @override
  String badFileFormat(String detail) {
    return 'Bad file format: $detail';
  }

  @override
  String badFileFormatLine(int line, String detail) {
    return 'Bad file format (line $line): $detail';
  }

  @override
  String get noSections => 'Bad file format: sections not found';

  @override
  String get noUsableRules => 'The file has no usable rule sections';

  @override
  String get clearHistoryQ => 'Clear chat history?';

  @override
  String clearHistoryBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'All $n chats',
      one: '1 chat',
    );
    return '$_temp0 will be deleted. Changes already written to the Create page stay.';
  }

  @override
  String get noArchivedChats =>
      'No archived chats yet.\nTap “New Chat” at the top right to archive the current one.';

  @override
  String turnsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n turns',
      one: '1 turn',
    );
    return '$_temp0';
  }

  @override
  String get justNow => 'Just now';

  @override
  String get libraryScope => 'Library Scope';

  @override
  String get usageHabits => 'Preferences';

  @override
  String get autoDraw => 'Draw After Writing Prompts';

  @override
  String get autoDrawDesc => 'Start generating as soon as the prompt is ready';

  @override
  String get inlineImages => 'Show Images in Chat';

  @override
  String get inlineImagesDesc =>
      'Generated images show in the chat and are saved to the gallery';

  @override
  String get autoWrite => 'Write to Create Page';

  @override
  String get autoWriteDesc =>
      'Generated prompts go straight to the Create page, no manual import';

  @override
  String get startUsingAssistant => 'Get Started with the AI Assistant';

  @override
  String get previous => 'Back';

  @override
  String get chatMode => 'Chat Mode';

  @override
  String get planaBackend => 'Plana backend';

  @override
  String get freeModels => 'Free Models';

  @override
  String get incompleteTapToFix => 'Incomplete; tap to finish';

  @override
  String get writtenToCreate => 'Written to the Create page';

  @override
  String get undoImportQ => 'Undo this import?';

  @override
  String get undoImportBody =>
      'You\'ve edited the prompt since importing. Undoing also discards those edits and goes back to before the import.';

  @override
  String get undoAnyway => 'Undo Anyway';

  @override
  String get undone => 'Undone';

  @override
  String get imported => 'Imported';

  @override
  String get added => 'Added';

  @override
  String proposalAddedCount(int count) {
    return 'Added $count';
  }

  @override
  String proposalRemovedCount(int count) {
    return 'Removed $count';
  }

  @override
  String get anlasEstimateRelayHint =>
      'Estimated Anlas for this image. See your wallet for any relay charges.';

  @override
  String get fullPrompt => 'Full Prompt';

  @override
  String get sameAsLastTurn => 'Same prompt as last turn';

  @override
  String generatedNTags(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tags',
      one: '1 tag',
    );
    return '$_temp0';
  }

  @override
  String writtenNChars(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n characters',
      one: '1 character',
    );
    return 'Written · $_temp0';
  }

  @override
  String aiGaveNChars(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n characters',
      one: '1 character',
    );
    return 'The AI gave $_temp0';
  }

  @override
  String get aiWroteFull => 'The AI wrote a full prompt';

  @override
  String get sameAsYours => 'Same as your current prompt';

  @override
  String get aiChanges => 'AI\'s Changes';

  @override
  String get settingMessageSize => 'Message Text Size';

  @override
  String get settingMessageSizeDesc => 'Text size of chat messages';

  @override
  String get streamOutput => 'Streaming';

  @override
  String get streamOutputDesc => 'Show replies as they\'re written';

  @override
  String get settingDraw => 'Generation';

  @override
  String get plainTextFormat => 'Plain Text';

  @override
  String get plainTextFormatDesc =>
      'Prompts show as text only; no import or generation';

  @override
  String get importModeDesc =>
      'Where prompts go in the Create page\'s main prompt';

  @override
  String get settingAuto => 'Automation';

  @override
  String get settingChat => 'Chat';

  @override
  String get contextTurns => 'Context Turns';

  @override
  String get contextTurnsDesc => 'How many recent turns to include each time';

  @override
  String get failRetries => 'Retry on error';

  @override
  String get failRetriesDesc => 'Resend on errors, without the attached image';

  @override
  String get refusalRetries => 'Retry on refusal';

  @override
  String get refusalRetriesDesc =>
      'Regenerate when the reply looks like a refusal';

  @override
  String get refusalKeywords => 'Refusal keywords';

  @override
  String get refusalKeywordsDesc =>
      'A reply without a prompt that contains any of these counts as a refusal';

  @override
  String get addRefusalKeyword => 'Add keywords, separated by commas';

  @override
  String get restoreDefaultKeywordsQ => 'Restore default keywords?';

  @override
  String get restoreDefaultKeywordsBody =>
      'Keywords you added or removed will be reverted';

  @override
  String keywordsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n keywords',
      one: '1 keyword',
    );
    return '$_temp0';
  }

  @override
  String get settingLibrary => 'Library';

  @override
  String get ocPlaceholder => 'OC Placeholders';

  @override
  String get ocPlaceholderDesc =>
      'The AI only sees placeholders for OCs, restored when drawing; turn off when editing an OC\'s design';

  @override
  String get modelUnsupported => 'Not supported by this model';

  @override
  String get settingRules => 'Rules';

  @override
  String get rulePresetsDesc => 'Rules followed when writing prompts';

  @override
  String get settingDebug => 'Debug';

  @override
  String get exportChatLog => 'Export Chat Log';

  @override
  String get exportChatLogDesc =>
      'What was sent to the AI and returned for each turn of this chat';

  @override
  String get chatEmpty => 'This chat is empty';

  @override
  String get chatLogExported => 'Chat log exported';

  @override
  String get adjustThinkDepth => 'Thinking Depth';

  @override
  String get thinkDepthNote =>
      'Not every model supports adjusting depth; check the model and provider docs.';

  @override
  String naiStatusLine(String state) {
    return 'NovelAI image generation: $state';
  }

  @override
  String get naiStateDown => 'service disruption';

  @override
  String get naiStatePartial => 'partial disruption';

  @override
  String get naiStateDegraded => 'degraded performance';

  @override
  String get naiStateMaintenance => 'maintenance';

  @override
  String get naiStateSecurity => 'security event';

  @override
  String get naiStateIssue => 'issue';

  @override
  String get naiStatusDetails => 'Details';

  @override
  String get desktopDriveImportConfig => 'Import desktop OAuth client';

  @override
  String get desktopDriveConfigSaved => 'Desktop client configuration saved';

  @override
  String get desktopDriveConfigInvalid =>
      'Choose a Desktop app OAuth client JSON from Google Cloud.';

  @override
  String get desktopDriveDisconnectFirst => 'Disconnect to change clients';

  @override
  String get desktopPreviousImage => 'Previous image';

  @override
  String get desktopPreviousImageLabel => 'Previous image (←)';

  @override
  String get desktopPreviousImageLabelLabel => 'Previous image (←)';

  @override
  String get desktopNextImage => 'Next image';

  @override
  String get desktopNextImageLabel => 'Next image (→)';

  @override
  String get desktopNextImageLabelLabel => 'Next image (→)';

  @override
  String get desktopClearTagFilter => 'Clear tag filter';

  @override
  String get desktopClearMetadataOnly => 'Clear metadata only';

  @override
  String get desktopImagesWereKeptBecauseGenerationIsStillRunning =>
      'Images were kept because generation is still running';

  @override
  String get desktopChooseFromHistory => 'Choose from history';

  @override
  String get desktopImageDetails => 'Image details';

  @override
  String get desktopGettingStarted => 'Getting started';

  @override
  String get desktopCloseEsc => 'Close (Esc)';

  @override
  String get desktopWriteMetadataAndExport => 'Write metadata and export';

  @override
  String get desktopSwitchGallery => 'Switch gallery';

  @override
  String get desktopCreateAResultsSubfolderRecommended =>
      'Create a results subfolder (recommended)';

  @override
  String get desktopDeleteCurrentCanvas => 'Delete current canvas';

  @override
  String get desktopRefreshImages => 'Refresh images';

  @override
  String get desktopCouldNotLoadModelsClickToRetry =>
      'Could not load models. Click to retry';

  @override
  String get desktopSingleImage => 'Single image';

  @override
  String get desktopCancelProcessing => 'Cancel processing';

  @override
  String get desktopRightSidebar => 'Right sidebar';

  @override
  String get desktopScrollTagsRight => 'Scroll tags right';

  @override
  String get desktopScrollTagsLeft => 'Scroll tags left';

  @override
  String get desktopCouldNotDecodeImage => 'Could not decode image';

  @override
  String get desktopCopyTo => 'Copy to';

  @override
  String get desktopDuplicateCurrentCanvas => 'Duplicate current canvas';

  @override
  String get desktopCopySeed => 'Copy seed';

  @override
  String get desktopOpenFullScreenPromptEditor =>
      'Open full-screen prompt editor';

  @override
  String get desktopViewDetailsAndImport => 'View details and import';

  @override
  String get desktopExportAPNGCopyAndKeepTheOriginal =>
      'Export a PNG copy and keep the original.';

  @override
  String get desktopExportPNGCopiesDuplicateFilenamesAreNumberedAutomatically =>
      'Export PNG copies. Duplicate filenames are numbered automatically.';

  @override
  String get desktopLeftSidebar => 'Left sidebar';

  @override
  String get desktopCanvasDeleted => 'Canvas deleted';

  @override
  String get desktopExportedFiles => 'Exported files';

  @override
  String get desktopAuthorized => 'Authorized';

  @override
  String get desktopImageSettingsReloaded => 'Image settings reloaded';

  @override
  String get desktopNewImagesAreSavedToTheGalleryYou =>
      'New images are saved to the gallery you are viewing.';

  @override
  String get desktopOpenOutputFolder => 'Open output folder';

  @override
  String get desktopExtensions => 'Extensions';

  @override
  String get desktopBatchProcessing => 'Batch processing';

  @override
  String get desktopFilterByTag => 'Filter by tag';

  @override
  String get desktopSearchGalleries => 'Search galleries…';

  @override
  String get desktopSearchTags => 'Search tags…';

  @override
  String get desktopNewGallery => 'New gallery';

  @override
  String get desktopNewCanvasCtrlShiftN => 'New canvas (Ctrl+Shift+N)';

  @override
  String get desktopCouldNotLoadTheImageItsFileMay =>
      'Could not load the image. Its file may have moved.';

  @override
  String get desktopMoreSettings => 'More settings';

  @override
  String get desktopViewAndEditMetadata => 'View and edit metadata';

  @override
  String get desktopLoadingEndpoints => 'Loading endpoints…';

  @override
  String get desktopPositivePrompt => 'Positive prompt';

  @override
  String get desktopNoMatchingTags => 'No matching tags';

  @override
  String get desktopNoMatchingGalleries => 'No matching galleries';

  @override
  String get desktopClearAllImages => 'Clear all images?';

  @override
  String get desktopClearSearch => 'Clear search';

  @override
  String get desktopRemoveMetadataAndExport => 'Remove metadata and export';

  @override
  String get desktopClearSearchLabel => 'Clear search';

  @override
  String get desktopClickToCopyOrDragToAnotherApp =>
      'Click to copy or drag to another app';

  @override
  String get desktopGenerateWithABotAccount => 'Generate with a Bot account';

  @override
  String get desktopCanvasesAndReferences => 'Canvases and references';

  @override
  String get desktopCanvasHistory => 'Canvas history';

  @override
  String get desktopConnectWithANovelAIToken => 'Connect with a NovelAI token';

  @override
  String get desktopGotIt => 'Got it';

  @override
  String get desktopPreviewCardSizesAndAspectRatiosImportImages =>
      'Preview card sizes and aspect ratios. Import images to see them here.';

  @override
  String get desktopRemoveThisCanvasAndItsSettingsGeneratedImages =>
      'Remove this canvas and its settings. Generated images are kept.';

  @override
  String get desktopYouCanAddATokenOrACustom =>
      'You can add a token or a custom endpoint later in Profile under Accounts.';

  @override
  String get desktopFinishInpaintingToSwitchGalleries =>
      'Finish inpainting to switch galleries';

  @override
  String get desktopEditEndpoints => 'Edit endpoints';

  @override
  String get desktopCustomCover => 'Custom cover';

  @override
  String get desktopSettingsCategories => 'Settings categories';

  @override
  String get desktopSetupComplete => 'Setup complete';

  @override
  String get desktopWaitForGenerationToFinishBeforeDeletingThis =>
      'Wait for generation to finish before deleting this gallery';

  @override
  String get desktopCheckTheHighlightedGenerationSettings =>
      'Check the highlighted generation settings';

  @override
  String get desktopReadAndEditGenerationSettingsThenExportThe =>
      'Read and edit generation settings, then export the images';

  @override
  String get desktopCouldNotReadEndpointsClickToReload =>
      'Could not read endpoints. Click to reload';

  @override
  String get desktopAccountsCreationPreferencesAndAppSettings =>
      'Accounts, creation preferences, and app settings';

  @override
  String get desktopBack => 'Back';

  @override
  String get desktopFitToWindow => 'Fit to window';

  @override
  String get desktopChooseGallery => 'Choose gallery';

  @override
  String get desktopReloadMetadata => 'Reload metadata';

  @override
  String get desktopBotAccountsRequireAnInvitationYouCanAlso =>
      'Bot accounts require an invitation. You can also connect with a token.';

  @override
  String get desktopAccountsAndServices => 'Accounts and services';

  @override
  String get desktopCreationPreferences => 'Creation preferences';

  @override
  String get desktopApplication => 'Application';

  @override
  String get desktopNetworkAndProxy => 'Network and proxy';

  @override
  String get desktopBackupAndImport => 'Backup and import';

  @override
  String get desktopAppearanceAndExperience => 'Appearance and experience';

  @override
  String get desktopAboutPlana => 'About Plana';

  @override
  String get desktopReloadEndpoints => 'Reload endpoints';

  @override
  String get desktopRemoveReference => 'Remove reference';

  @override
  String get desktopEachCanvasKeepsItsOwnPromptsCharactersPresets =>
      'Each canvas keeps its own prompts, characters, presets and sampling settings. Vibes, character references, image inputs, inpainting and LoRAs are shared across canvases.';

  @override
  String get skipStep => 'Skip';

  @override
  String get desktopCreationControls => 'Creation settings';

  @override
  String get desktopRightPanelTabs => 'Assistant · Ideas · Codex';

  @override
  String get desktopImagesAndHistory => 'Images and history';

  @override
  String get desktopExpandLeft => 'Expand left sidebar';

  @override
  String get desktopCollapseLeft => 'Collapse left sidebar';

  @override
  String get desktopExpandRight => 'Expand right sidebar';

  @override
  String get desktopCollapseRight => 'Collapse right sidebar';

  @override
  String get desktopAllImages => 'All Images';

  @override
  String desktopGalleryCount(int count) {
    return '$count galleries';
  }

  @override
  String desktopImageCount(int count) {
    return '$count images';
  }

  @override
  String get desktopCouldNotDragThisImageTryAgainOr =>
      'Could not drag this image. Try again or copy the image.';

  @override
  String get desktopTips => 'Tips';

  @override
  String get desktopCouldNotQueueThisMessageYourDraftAnd =>
      'Could not queue this message. Your draft and attachments are still here.';

  @override
  String get desktopCouldNotReadTheImageSelectItAgain =>
      'Could not read the image. Select it again.';

  @override
  String get desktopCouldNotLoadTheOriginalImageFromHistory =>
      'Could not load the original image from history. Its file may have moved or been deleted.';

  @override
  String get desktopCouldNotAddTheOriginalImageFromHistory =>
      'Could not add the original image from history. Please select it again.';

  @override
  String get desktopTheClipboardHasNoImage => 'The clipboard has no image';

  @override
  String get desktopAddImagesToChat => 'Add images to chat';

  @override
  String get desktopTemporaryChatsDisappearWhenYouLeaveImageJobs =>
      'Temporary chats disappear when you leave. Image jobs already under way finish and save to your gallery.';

  @override
  String get desktopFinishAddingOrRemovingTheAttachmentsInYour =>
      'Finish adding or removing the attachments in your draft first. Your queued message is saved.';

  @override
  String get desktopThisChatIsExcludedFromConversationHistory =>
      'This chat is excluded from conversation history';

  @override
  String get desktopTemporaryChat => 'Temporary chat';

  @override
  String get desktopAddOneOrMoreImages => 'Add one or more images';

  @override
  String get desktopOlderServersCombineMultipleImagesIntoANumbered =>
      'Older servers combine multiple images into a numbered reference sheet';

  @override
  String get desktopChooseAModelEndpointFirst =>
      'Choose a model endpoint first';

  @override
  String get desktopWithoutBotAuthorizationChooseAnAvailableFreeModel =>
      'Without Bot authorization, choose an available free model or your own endpoint. Only your local library is used.';

  @override
  String get desktopAuthorizeBot => 'Authorize Bot';

  @override
  String get desktopEditMessage => 'Edit message';

  @override
  String get desktopMessageActions => 'Message actions';

  @override
  String get desktopScrollToBottom => 'Scroll to bottom';

  @override
  String get desktopChatNavigation => 'Chat navigation';

  @override
  String get desktopEnterAnAPIKeyToLoadModels =>
      'Enter an API key to load models';

  @override
  String get desktopNoModelConfigured => 'No model configured';

  @override
  String get desktopClearConversationHistory => 'Clear conversation history';

  @override
  String get desktopSearchConversations => 'Search conversations';

  @override
  String get desktopConversationActions => 'Conversation actions';

  @override
  String get desktopRenameConversation => 'Rename conversation';

  @override
  String get desktopConversationName => 'Conversation name';

  @override
  String get desktopOpenFullImage => 'Open full image';

  @override
  String get desktopCopyImage => 'Copy image';

  @override
  String get desktopTheOriginalImageIsTemporarilyUnavailable =>
      'The original image is temporarily unavailable';

  @override
  String get desktopAIAssistantImage => 'AI assistant image';

  @override
  String get desktopImageTemporarilyUnavailable =>
      'Image temporarily unavailable';

  @override
  String get desktopViewOriginal => 'View original';

  @override
  String get desktopChatAndCreationPreferences =>
      'Chat and creation preferences';

  @override
  String get desktopCloseAssistantSettings => 'Close assistant settings';

  @override
  String get desktopPasteFromClipboard => 'Paste from clipboard';

  @override
  String get desktopPlainTextIsOnAutomaticImportAndGeneration =>
      'Plain text is on. Automatic import and generation are paused.';

  @override
  String get desktopSourcesUsedToLookUpArtistPromptsAnd =>
      'Sources used to look up artist prompts and characters';

  @override
  String get desktopChangesAreSavedAutomatically =>
      'Changes are saved automatically';

  @override
  String get desktopImportCharacterReferenceImages =>
      'Import character reference images';

  @override
  String get desktopSelectImagesToAddAsCharacterReferences =>
      'Select images to add as character references';

  @override
  String get desktopCouldNotSaveCheckFolderPermissionsAndAvailable =>
      'Could not save. Check folder permissions and available disk space.';

  @override
  String get desktopBackToCreate => 'Back to Create';

  @override
  String get desktopDirectorTools => 'Director tools';

  @override
  String get desktopInputImages => 'Input images';

  @override
  String get desktopResultAndHistoryPreview => 'Result and history preview';

  @override
  String get desktopRetrySave => 'Retry save';

  @override
  String get desktopAddToInputImages => 'Add to input images';

  @override
  String get desktopPasteImage => 'Paste image';

  @override
  String get desktopRemoveInputImage => 'Remove input image';

  @override
  String get desktopAddAsInput => 'Add as input';

  @override
  String get desktopUsesYourGallerySaveSettingsJPGFillsTransparent =>
      'Uses your gallery save settings. JPG fills transparent areas with white.';

  @override
  String get desktopPaletteSize2256 => 'Palette size (2–256)';

  @override
  String get desktopAvoidOverRefining => 'Avoid over-refining';

  @override
  String get desktopUpscaleOutput => 'Upscale output';

  @override
  String get desktopPromptOptional => 'Prompt (optional)';

  @override
  String get desktopTheResultIsStillInMemoryFreeSome =>
      'The result is still in memory. Free some disk space and try saving again.';

  @override
  String get desktopConversionFinishedRetrySavingTheResultWithoutRunning =>
      'Conversion finished. Retry saving the result without running the conversion again.';

  @override
  String get desktopClickTextToEditItTheControlsBelow =>
      'Click text to edit it. The controls below apply to the entire block.';

  @override
  String get desktopFavoriteTag => 'Favorite tag';

  @override
  String get desktopRemoveFromFavorites => 'Remove from favorites';

  @override
  String get desktopRemovedFromFavorites => 'Removed from favorites';

  @override
  String get desktopMediumUsesAFixedNegativePresetYourOriginal =>
      'Medium uses a fixed negative preset. Your original negative prompt is saved.';

  @override
  String get desktopSwitchPreset => 'Switch preset';

  @override
  String get desktopUseThisImageAsTheCover => 'Use this image as the cover';

  @override
  String get desktopChooseFromThisGallery => 'Choose from this gallery';

  @override
  String get desktopThisGalleryHasNoImagesYet =>
      'This gallery has no images yet';

  @override
  String get desktopChooseFromHistoryLabel => 'Choose from history';

  @override
  String get desktopNoImagesInHistoryYet => 'No images in history yet';

  @override
  String get desktopUploadAnImageFromDisk => 'Upload an image from disk';

  @override
  String get desktopRestoreAutomaticCover => 'Restore automatic cover';

  @override
  String get desktopAutomaticCoverRestored => 'Automatic cover restored';

  @override
  String get desktopCoverUpdated => 'Cover updated';

  @override
  String get desktopAdjustCover => 'Adjust cover';

  @override
  String get desktopHorizontalPosition => 'Horizontal position';

  @override
  String get desktopVerticalPosition => 'Vertical position';

  @override
  String get desktopOrganizeIntoGalleries => 'Organize into galleries';

  @override
  String get desktopRemoveFromWhichGalleries => 'Remove from which galleries?';

  @override
  String get desktopOnlyMoveImagesFromTheSelectedSourceGalleries =>
      'Only move images from the selected source galleries. Keep their other memberships.';

  @override
  String get desktopTheseImagesHaveNoGalleryYetUseAdd =>
      'These images have no gallery yet. Use Add to assign one.';

  @override
  String get desktopKeepMembershipsInOtherGalleries =>
      'Keep memberships in other galleries';

  @override
  String get desktopCreateAGalleryFirst => 'Create a gallery first';

  @override
  String get desktopBrowse => 'Browse';

  @override
  String get desktopNewImages => 'New images';

  @override
  String get desktopGalleryName => 'Gallery name';

  @override
  String get desktopImagesRemainInAllImagesAndAnyOther =>
      'Images remain in All Images and any other galleries they belong to.';

  @override
  String get desktopDeleteGallery => 'Delete gallery';

  @override
  String get desktopChooseFromThisGalleryLabel => 'Choose from this gallery';

  @override
  String get desktopChooseFromAllImages => 'Choose from all images';

  @override
  String get desktopChooseFromDevicePhotos => 'Choose from device photos';

  @override
  String get desktopSetAsGalleryCover => 'Set as gallery cover';

  @override
  String get desktopAddFromAllImages => 'Add from all images';

  @override
  String get desktopChangeCover => 'Change cover';

  @override
  String get desktopAlsoSaveNewImagesHere => 'Also save new images here';

  @override
  String get desktopFinishEditingToSwitchGalleries =>
      'Finish editing to switch galleries';

  @override
  String get desktopSearchPrompts => 'Search prompts';

  @override
  String get desktopNoPhotosMatchTheseFilters =>
      'No photos match these filters';

  @override
  String get desktopImagePreview => 'Image preview';

  @override
  String get desktopThisImageIsTemporarilyUnavailable =>
      'This image is temporarily unavailable';

  @override
  String get desktopCreateAnotherGalleryFirst => 'Create another gallery first';

  @override
  String get desktopSwitchToTheImageSGallery => 'Switch to the image’s gallery';

  @override
  String get desktopChooseAGalleryOrKeepUsingTheCurrent =>
      'Choose a gallery or keep using the current one.';

  @override
  String get desktopAlsoSaveNewImagesToThisGallery =>
      'Also save new images to this gallery';

  @override
  String get desktopBrowseGallery => 'Browse gallery';

  @override
  String get desktopReadyToCreate => 'Ready to create';

  @override
  String get desktopEnterAPromptToCreateYourFirstImage =>
      'Enter a prompt to create your first image';

  @override
  String get desktopChooseOrCreateAGallery => 'Choose or create a gallery';

  @override
  String get desktopSaveNewImagesHere => 'Save new images here';

  @override
  String get desktopCouldNotPrepareTheImageForCopyingTry =>
      'Could not prepare the image for copying. Try again.';

  @override
  String get desktopConfirmExport => 'Confirm export';

  @override
  String get desktopConfirmAndExport => 'Confirm and export';

  @override
  String get desktopExportImages => 'Export images';

  @override
  String get desktopExportFolder => 'Export folder';

  @override
  String get desktopChooseASaveLocation => 'Choose a save location';

  @override
  String get desktopCreateSubfolder => 'Create subfolder';

  @override
  String get desktopAfterExport => 'After export';

  @override
  String get desktopAllImagesIsTheDefaultGalleryThisAction =>
      'All Images is the default gallery. This action clears its images.';

  @override
  String get desktopItemsMovedToTrashCanBeRestoredFor =>
      'Items moved to Trash can be restored for 30 days.';

  @override
  String get desktopQuickBrowseAndBatchExport =>
      'Quick browse and batch export';

  @override
  String get desktopCloseQuickBrowse => 'Close quick browse';

  @override
  String get desktopSearchPromptsSeedsOrImageIDs =>
      'Search prompts, seeds or image IDs…';

  @override
  String get desktopClearFilters => 'Clear filters';

  @override
  String get desktopSomeOlderImagesAreStillInTheirOriginal =>
      'Some older images are still in their original folder. They remain accessible in gallery history.';

  @override
  String get desktopOpeningTheImagesFolderTimedOutTryAgain =>
      'Opening the images folder timed out. Try again later.';

  @override
  String get desktopEnterDate => 'Enter date';

  @override
  String get desktopChooseADateRangeIncludingTheEndDate =>
      'Choose a date range including the end date';

  @override
  String get desktopCloseCalendar => 'Close calendar';

  @override
  String get desktopPermanentlyDeleteTheOriginalsGenerationSettingsAndApp =>
      'Permanently delete the originals, generation settings and app-managed files?';

  @override
  String get desktopCleanupIsIncompleteCheckYourDiskAndTry =>
      'Cleanup is incomplete. Check your disk and try again.';

  @override
  String get desktopCouldNotSaveFavoritesCheckYourDiskAnd =>
      'Could not save favorites. Check your disk and try again.';

  @override
  String get desktopTrashPreview => 'Trash preview';

  @override
  String get desktopBackToGallery => 'Back to gallery';

  @override
  String get desktopTrashIsEmpty => 'Trash is empty';

  @override
  String get desktopCouldNotReadImage => 'Could not read image';

  @override
  String get desktopImportIntoCreate => 'Import into Create';

  @override
  String get desktopOriginal => 'Original';

  @override
  String get desktopSaveToTheSelectedFolderRightClickOr =>
      'Save to the selected folder. Right-click or hold to open save settings.';

  @override
  String get desktopFolder => 'Folder';

  @override
  String get desktopCurrentImageSetAsTheBaseImage =>
      'Current image set as the base image';

  @override
  String get desktopHoldToSeeTheMaskedAreaBeforeInpainting =>
      'Hold to see the masked area before inpainting. Release to see the result.';

  @override
  String get desktopHoldToSeeTheOriginalInpaintArea =>
      'Hold to see the original inpaint area';

  @override
  String get desktopNoOriginalInpaintDataIsAvailableForThis =>
      'No original inpaint data is available for this image';

  @override
  String get desktopCouldNotReadThisImageSOriginalInpaint =>
      'Could not read this image’s original inpaint data';

  @override
  String get desktopInvalidImageDimensions => 'Invalid image dimensions';

  @override
  String get desktopImageSaved => 'Image saved';

  @override
  String get desktopImageResolution => 'Image resolution';

  @override
  String get desktopApplyAndCopySeed => 'Apply and copy seed';

  @override
  String get desktopImportPresetsJSON => 'Import presets (JSON)';

  @override
  String get desktopClosePresets => 'Close presets';

  @override
  String get desktopNaturalLanguage => 'Natural language';

  @override
  String get desktopAdded => 'Added';

  @override
  String get desktopOptionalInstructionsEGEmphasizeTheRainSoaked =>
      'Optional instructions, e.g. emphasize the rain-soaked textures';

  @override
  String get desktopWritingWithAI => 'Writing with AI…';

  @override
  String get desktopClickToAddOrRemoveFromThePositive =>
      'Click to add or remove from the positive prompt';

  @override
  String get desktopRewriteFromAnotherAngle => 'Rewrite from another angle';

  @override
  String get desktopClearResultsAndKeepSentencesAlreadyInThe =>
      'Clear results and keep sentences already in the positive prompt';

  @override
  String get desktopMyNAI5Quota => 'My NAI 5 quota';

  @override
  String get desktopIneligible => 'Ineligible';

  @override
  String get desktopCouldNotSaveThisSettingTryAgainLater =>
      'Could not save this setting. Try again later.';

  @override
  String get desktopRelayGeneration => 'Relay generation';

  @override
  String get desktopTemporarilyUnavailable => 'Temporarily unavailable';

  @override
  String get desktopCouldNotLoadCanvasHistoryTheOriginalHistory =>
      'Could not load canvas history. The original history is saved.';

  @override
  String get desktopCouldNotLoadTheHistoryOrReferencesThe =>
      'Could not load the history or references. The current canvas is intact.';

  @override
  String get desktopAddCharacterReference => 'Add character reference';

  @override
  String get desktopDisabled => 'Disabled';

  @override
  String get desktopDoubleClickToEnlarge => 'Double-click to enlarge';

  @override
  String get desktopUpscaleFactor => 'Upscale factor';

  @override
  String get desktopUpscalingMethod => 'Upscaling method';

  @override
  String get desktopUpscaleThenInpaint => 'Upscale, then inpaint';

  @override
  String get desktopInpaintDirectly => 'Inpaint directly';

  @override
  String get desktopUpscaleModel => 'Upscale model';

  @override
  String get desktopDenoisingStrength => 'Denoising strength';

  @override
  String get desktopHiresSteps => 'Hires steps';

  @override
  String get desktopUseAsImageToImageInput => 'Use as image-to-image input';

  @override
  String get desktopReplaced => 'Replaced';

  @override
  String get desktopOptionalInstructionsEGUseWarmEveningLight =>
      'Optional instructions, e.g. use warm evening light';

  @override
  String get desktopAIIsRevising => 'AI is revising…';

  @override
  String get desktopReviseAgain => 'Revise again';

  @override
  String get desktopClearTheResultAndKeepTheTextIn =>
      'Clear the result and keep the text in the prompt field';

  @override
  String get desktopRestorePreviousPrompt => 'Restore previous prompt';

  @override
  String get desktopReplacePositivePrompt => 'Replace positive prompt';

  @override
  String get desktopStyleReference => 'Style reference';

  @override
  String get desktopSwitchToTurbo => 'Switch to Turbo';

  @override
  String get desktopAddStyleReference => 'Add style reference';

  @override
  String get desktopCustomImageCount => 'Custom image count';

  @override
  String get desktopSaveAsLoRAStack => 'Save as LoRA stack';

  @override
  String get desktopLoRAManager => 'LoRA manager';

  @override
  String get desktopWeight => 'Weight';

  @override
  String get desktopThisLoRAHasNoTrainedTextEncoderCLIP =>
      'This LoRA has no trained text encoder. CLIP strength has no effect.';

  @override
  String get desktopLinkCLIPToWeight => 'Link CLIP to weight';

  @override
  String get desktopCLIPStrength => 'CLIP strength';

  @override
  String get desktopTriggerWordsClickToAddOrRemoveFrom =>
      'Trigger words · Click to add or remove from the positive prompt';

  @override
  String get desktopDisabledLabel => 'Disabled';

  @override
  String get desktopClosePreview => 'Close preview';

  @override
  String get desktopLoadingImage => 'Loading image…';

  @override
  String get desktopScrollToZoomDragToPanDoubleClick =>
      'Scroll to zoom · Drag to pan · Double-click to zoom or reset · Esc to close';

  @override
  String get desktopComputeAndCosts => 'Compute and costs';

  @override
  String get desktopAnimaAndKrea2ShareAnInstance =>
      'Anima and Krea 2 share an instance';

  @override
  String get desktopSharedQueue => 'Shared queue';

  @override
  String get desktopNoCharge => 'No charge';

  @override
  String get desktopTheFreePublicComputePoolCanBeSlow =>
      'The free public compute pool can be slow or unavailable.';

  @override
  String get desktopShutDownWhenIdle => 'Shut down when idle';

  @override
  String get desktopInstances => 'Instances';

  @override
  String get desktopStopThisInstance => 'Stop this instance';

  @override
  String get desktopShutDown => 'Shut down';

  @override
  String get desktopStopThisInstanceOnly => 'Stop this instance only';

  @override
  String get desktopTheInstanceWasAutomaticallyRemovedThereWasNo =>
      'The instance was automatically removed. There was no charge.';

  @override
  String get desktopDedicatedInstancesRequireBotAuthorizationConnectInProfile =>
      'Dedicated instances require Bot authorization. Connect in Profile under Accounts.';

  @override
  String get desktopCouldNotSaveTheSizePresetCheckYour =>
      'Could not save the size preset. Check your disk and try again.';

  @override
  String get desktopCouldNotSaveTheDeletionCheckYourDisk =>
      'Could not save the deletion. Check your disk and try again.';

  @override
  String get desktopSaveSizePreset => 'Save size preset';

  @override
  String get desktopFreeTier105MPOpusCoversA =>
      'Free tier (≤1.05 MP): Opus covers a single image up to 28 steps. Larger images cost Anlas.';

  @override
  String get desktopEnterWidthAndHeightDecimalsAreTruncatedAnd =>
      'Enter width and height. Decimals are truncated and sizes align to 64 pixels.';

  @override
  String get desktopDeleteSizePreset => 'Delete size preset';

  @override
  String get desktopGenerationTier => 'Generation tier';

  @override
  String get desktopMedium14FixedStepsEulerAncestral =>
      'Medium · 14 fixed steps · Euler Ancestral';

  @override
  String get desktopAuthorizeYourBotAccountInProfileUnderAccounts =>
      'Authorize your Bot account in Profile under Accounts to switch.';

  @override
  String get desktopAddVibeReference => 'Add Vibe reference';

  @override
  String get desktopExtractPrompt => 'Extract prompt';

  @override
  String get desktopExtractedPrompt => 'Extracted prompt';

  @override
  String get desktopClaiming => 'Claiming…';

  @override
  String get desktopPromptImportMode => 'Prompt import mode';

  @override
  String get desktopAIImageCaptioning => 'AI image captioning';

  @override
  String get desktopChooseACaptioningModel => 'Choose a captioning model';

  @override
  String get desktopExtractingPrompt => 'Extracting prompt…';

  @override
  String get desktopExtractPromptLabel => 'Extract prompt';

  @override
  String get desktopAddPixelsAroundTheCurrentCanvas =>
      'Add pixels around the current canvas';

  @override
  String get desktopExtendCanvas => 'Extend canvas';

  @override
  String get desktopThisImageIsTooSmallForAFocused =>
      'This image is too small for a focused inpaint area';

  @override
  String get desktopFullImageMask => 'Full-image mask';

  @override
  String get desktopContextMargin => 'Context margin';

  @override
  String get desktopExtendEdges => 'Extend edges';

  @override
  String get desktopLoadingPreview => 'Loading preview…';

  @override
  String get desktopCouldNotDownloadTheOriginalCheckYourConnection =>
      'Could not download the original. Check your connection.';

  @override
  String get desktopCouldNotSaveTheRandomDrawTryAgain =>
      'Could not save the random draw. Try again.';

  @override
  String get desktopDeleteDrawHistory => 'Delete draw history?';

  @override
  String get desktopCouldNotDeleteHistoryTryAgain =>
      'Could not delete history. Try again.';

  @override
  String get desktopBackToCodex => 'Back to codex';

  @override
  String get desktopDrawAtRandom => 'Draw at random';

  @override
  String get desktopDeleteHistory => 'Delete history';

  @override
  String get desktopCouldNotLoadDrawHistoryClickToRetry =>
      'Could not load draw history. Click to retry.';

  @override
  String get desktopNoDrawsYetDrawsWillAppearHereIn =>
      'No draws yet. Draws will appear here in chronological order.';

  @override
  String get desktopFavoritesAreFull => 'Favorites are full';

  @override
  String get desktopPreviousEntry => 'Previous entry';

  @override
  String get desktopNextEntry => 'Next entry';

  @override
  String get desktopPreviousExample => 'Previous example';

  @override
  String get desktopNextExample => 'Next example';

  @override
  String get desktopImportIntoANewSection => 'Import into a new section';

  @override
  String get desktopAppendedToTheMainPrompt => 'Appended to the main prompt';

  @override
  String get desktopSearchCodicesByNameOrAuthor =>
      'Search codices by name or author…';

  @override
  String get desktopClearCodexSearch => 'Clear codex search';

  @override
  String get desktopNoMatchingCodices => 'No matching codices';

  @override
  String get desktopRandomInspiration => 'Random inspiration';

  @override
  String get codexAllEntries => 'All entries';

  @override
  String get desktopBrowseCategories => 'Browse categories';

  @override
  String get desktopCouldNotSaveThePreviewSampleTryAgain =>
      'Could not save the preview sample. Try again.';

  @override
  String get desktopSearchNamesTagsOrPrompts =>
      'Search names, tags or prompts…';

  @override
  String get desktopAddPreviewSample => 'Add preview sample';

  @override
  String get desktopDataBackup => 'Data backup';

  @override
  String get desktopRefreshPublicLibrary => 'Refresh public library';

  @override
  String get desktopManageCategories => 'Manage categories';

  @override
  String get desktopOnline => 'Online';

  @override
  String get desktopSwitchCategory => 'Switch category';

  @override
  String get desktopMainPrompt => 'Main prompt';

  @override
  String get desktopAddCharacter => 'Add character';

  @override
  String get desktopBatchActionsOrRightClickACard =>
      'Batch actions (or right-click a card)';

  @override
  String get desktopMoreActions => 'More actions';

  @override
  String get desktopClickToShowOriginal => 'Click to show original';

  @override
  String get desktopViewDetails => 'View details';

  @override
  String get desktopPublishingRequiresBotAuthorization =>
      'Publishing requires Bot authorization';

  @override
  String get desktopAddAPreviewImageBeforePublishing =>
      'Add a preview image before publishing';

  @override
  String get desktopPublishedToThePublicLibrary =>
      'Published to the public library';

  @override
  String get desktopSyncRequiresBotAuthorization =>
      'Sync requires Bot authorization';

  @override
  String get desktopSavedAndSynced => 'Saved and synced';

  @override
  String tagSavedLocallySyncFailed(String reason) {
    return 'Saved on this device. Public library sync failed ($reason).';
  }

  @override
  String get desktopSavedAsALocalCopy => 'Saved as a local copy';

  @override
  String get desktopUnpublishFromThePublicLibrary =>
      'Unpublish from the public library';

  @override
  String get desktopBotAuthorizationRequired => 'Bot authorization required';

  @override
  String get desktopUnpublishedTheLocalCopyIsSaved =>
      'Unpublished. The local copy is saved.';

  @override
  String get desktopTransferOwnership => 'Transfer ownership';

  @override
  String get desktopNewOwnerIDQQNumber => 'New owner ID (QQ number)';

  @override
  String get desktopConfirmTransfer => 'Confirm transfer';

  @override
  String get desktopOwnershipTransferred => 'Ownership transferred';

  @override
  String get desktopPublished => 'Published';

  @override
  String get desktopCloseEditor => 'Close editor';

  @override
  String get desktopCompleteTheRequiredFieldsMarkedInRed =>
      'Complete the required fields marked in red';

  @override
  String get desktopRequired => 'Required';

  @override
  String get desktopImportPreviewImage => 'Import preview image';

  @override
  String get desktopCover => 'Cover';

  @override
  String get desktopReplaceThisPreview => 'Replace this preview';

  @override
  String get desktopOfferToApplyTheseSettingsWhenTheStyle =>
      'Suggest for matching models';

  @override
  String get desktopUnpublish => 'Unpublish';

  @override
  String get desktopTransfer => 'Transfer';

  @override
  String get desktopSaveAsALocalCopy => 'Save as a local copy';

  @override
  String get desktopSaveLocalCopy => 'Save local copy';

  @override
  String get desktopSaveAndSync => 'Save and sync';

  @override
  String get desktopCloseFilters => 'Close filters';

  @override
  String get desktopDragToReorderTags => 'Drag to reorder tags';

  @override
  String get desktopDataBackupRequiresBotAuthorization =>
      'Data backup requires Bot authorization';

  @override
  String get desktopUploadBackup => 'Upload backup?';

  @override
  String get desktopNoCloudBackupsYet => 'No cloud backups yet';

  @override
  String get desktopLocalFiles => 'Local files';

  @override
  String get desktopImportOrExportJSONByCategoryFilesAre =>
      'Import or export JSON by category. Files are compatible with the web app.';

  @override
  String get desktopSignInWithABotAccount => 'Sign in with a Bot account';

  @override
  String get desktopRemovedFromMyLibrary => 'Removed from my library';

  @override
  String get desktopAddedToMyLibrary => 'Added to my library';

  @override
  String get desktopDownloading => 'Downloading…';

  @override
  String get desktopBrowseOnlineDownloads => 'Browse online downloads →';

  @override
  String get desktopRetrySendingToTheGenerationServer =>
      'Retry sending to the generation server';

  @override
  String get desktopRemoveFromMyLibrary => 'Remove from my library';

  @override
  String get desktopUploadMyLoRASafetensors => 'Upload my LoRA (.safetensors)';

  @override
  String get desktopCouldNotSaveTheUndoCheckYourDisk =>
      'Could not save the undo. Check your disk and try again.';

  @override
  String get desktopAnime => 'Anime';

  @override
  String get desktopLoadMore => 'Load more';

  @override
  String get desktopInMyLibrary => 'In my library';

  @override
  String get desktopAlreadyInLibrary => 'Already in library';

  @override
  String get desktopTriggerWords => 'Trigger words';

  @override
  String get desktopViewOnCivitai => 'View on Civitai';

  @override
  String get desktopPrivate => 'Private';

  @override
  String get desktopViewSource => 'View source';

  @override
  String get desktopDescription => 'Description';

  @override
  String get desktopLoading => 'Loading…';

  @override
  String get desktopNoDescription => 'No description';

  @override
  String get desktopCouldNotSaveTheLoRAStackCheckYour =>
      'Could not save the LoRA stack. Check your storage and try again.';

  @override
  String get desktopSavingWillReplaceTheLoRAStackWithThe =>
      'Saving will replace the LoRA stack with the same name';

  @override
  String get desktopChooseASafetensorsFile => 'Choose a .safetensors file';

  @override
  String get desktopCouldNotReadTheFileTryAnotherLocation =>
      'Could not read the file. Try another location.';

  @override
  String get desktopInvalidSafetensorsFile => 'Invalid safetensors file';

  @override
  String get desktopUploadLoRA => 'Upload LoRA';

  @override
  String get desktopAddThisSet => 'Add this set';

  @override
  String get desktopVisibility => 'Visibility';

  @override
  String get desktopPublic => 'Public';

  @override
  String get desktopStartUpload => 'Start upload';

  @override
  String get desktopChooseAgain => 'Choose again';

  @override
  String get desktopStillSendingToTheGenerationServerCheckThe =>
      'Still sending to the generation server. Check the manager later.';

  @override
  String get desktopImportWebBackup => 'Import web backup';

  @override
  String get desktopThisBackupContainsNoDataTheAppCan =>
      'This backup contains no data the app can import.';

  @override
  String get desktopEnterTheBackendURLFirst => 'Enter the backend URL first';

  @override
  String get desktopBotAuthorizationComplete => 'Bot authorization complete';

  @override
  String get desktopGetACodeThenCopyTheCommandAnd =>
      'Get a code, then copy the command and send it to the Bot to authorize.';

  @override
  String get desktopBackendURL => 'Backend URL';

  @override
  String get desktopGetAuthorizationCode => 'Get authorization code';

  @override
  String get desktopCopiedPasteTheCommandIntoYourBotChat =>
      'Copied. Paste the command into your Bot chat.';

  @override
  String get desktopCopyTheCommandAndSendItToThe =>
      'Copy the command and send it to the Bot';

  @override
  String get desktopCopyCommand => 'Copy command';

  @override
  String get desktopDisconnectBotAuthorization =>
      'Disconnect Bot authorization';

  @override
  String get desktopTheSessionWillBeRemovedFromThisDevice =>
      'The session will be removed from this device. Authorize again to generate with the backend.';

  @override
  String get desktopAuthorizationRemoved => 'Authorization removed';

  @override
  String get desktopAPIKeys => 'API keys';

  @override
  String get desktopGenerateWithYourNovelAIClientAndPayFrom =>
      'Generate with your NovelAI client and pay from your wallet';

  @override
  String get desktopDirectToken => 'Direct token';

  @override
  String get desktopTagCompletion => 'Tag completion';

  @override
  String get desktopEnhancedCompletion => 'Enhanced completion';

  @override
  String get desktopOfflineTagLibrary => 'Offline tag library';

  @override
  String get desktopReauthorize => 'Reauthorize';

  @override
  String get desktopDisconnect => 'Disconnect';

  @override
  String get desktopAuthorize => 'Authorize';

  @override
  String get desktopCreateKey => 'Create key';

  @override
  String get desktopNameOptional => 'Name (optional)';

  @override
  String get desktopForExampleTheClientThatWillUseThis =>
      'For example, the client that will use this key';

  @override
  String get desktopKeyCreated => 'Key created';

  @override
  String get desktopCopyTheKeyIntoYourClientNowThe =>
      'Copy the key into your client now. The full key is shown once. If lost, revoke it and create another.';

  @override
  String get desktopISavedTheKey => 'I saved the key';

  @override
  String get desktopRevokeKey => 'Revoke key';

  @override
  String get desktopGenerateWithYourNovelAIClient =>
      'Generate with your NovelAI client';

  @override
  String get desktopCopyAddress => 'Copy address';

  @override
  String get desktopNoKeysYet => 'No keys yet';

  @override
  String get desktopAdjustTextSizeThroughoutTheAppTheDefault =>
      'Adjust text size throughout the app. The default is 100%.';

  @override
  String get desktopSetTheHorizontalAlignmentOfTheProfileContent =>
      'Set the horizontal alignment of the Profile content pane';

  @override
  String get desktopCenter => 'Center';

  @override
  String get desktopLeft => 'Left';

  @override
  String get desktopShowToolbox => 'Show toolbox';

  @override
  String get desktopShowToolboxInTheTopNavigationOrAccess =>
      'Show Toolbox in the top navigation, or access it from Profile when hidden';

  @override
  String get desktopCodexHoverPreview => 'Large Codex image on hover';

  @override
  String get desktopCodexImageHoverHint =>
      'Hover over an entry’s image for 0.4 seconds to enlarge it. Click, move away, or scroll to close.';

  @override
  String get desktopNoLocalContentToBackUp => 'No local content to back up';

  @override
  String get desktopChooseContentToBackUp => 'Choose content to back up';

  @override
  String get desktopChooseContentToRestore => 'Choose content to restore';

  @override
  String get desktopCanceled => 'Canceled';

  @override
  String get desktopDisconnectGoogleAccount => 'Disconnect Google account';

  @override
  String get desktopYourDriveBackupsAreRetainedReconnectTheSame =>
      'Your Drive backups are retained. Reconnect the same account to restore them.';

  @override
  String get desktopNoBackupsInGoogleDriveYet =>
      'No backups in Google Drive yet';

  @override
  String get desktopNoLocalContentToExport => 'No local content to export';

  @override
  String get desktopChooseContentToExport => 'Choose content to export';

  @override
  String get desktopExported => 'Exported';

  @override
  String get desktopAccount => 'Account';

  @override
  String get desktopBackUpToGoogleDrive => 'Back up to Google Drive';

  @override
  String get desktopRestoreFromGoogleDrive => 'Restore from Google Drive';

  @override
  String get desktopExportToFile => 'Export to file';

  @override
  String get desktopRestorePreviews => 'Restore previews';

  @override
  String get desktopRestoreVibes => 'Restore Vibes';

  @override
  String get desktopSavingCopyingAndDraggingImagesToOtherApps =>
      'Saving, copying and dragging images to other apps use this setting.';

  @override
  String get desktopImportPreviews => 'Import previews';

  @override
  String get desktopImportVibes => 'Import Vibes';

  @override
  String get desktopChooseADetectedProxyAddress =>
      'Choose a detected proxy address';

  @override
  String get desktopReadProxySettingsFromAScreenshot =>
      'Read proxy settings from a screenshot';

  @override
  String get desktopLocalProxy => 'Local proxy';

  @override
  String get desktopConnectThroughClashOrAnotherProxyAppStart =>
      'Route Plana traffic through a local proxy app such as Clash (start the proxy app first; usually unnecessary if system TUN mode is already active).';

  @override
  String get desktopUseLocalHTTPProxy => 'Use local HTTP proxy';

  @override
  String get desktopTakesEffectImmediatelyUsingTheSavedAddress =>
      'Toggles immediately using the saved proxy address below';

  @override
  String get desktopRetrySavingProxyToggle => 'Retry saving proxy toggle';

  @override
  String get desktopHTTPOrMixedProxyAddress => 'HTTP or mixed proxy address';

  @override
  String get desktop7890IsAnExampleUseYourProxyApp =>
      'Enter your proxy app\'s HTTP or mixed port (7890 is an example; do not use subscription links, control ports, or SOCKS ports). Click Local proxy above to expand screenshot OCR import.';

  @override
  String get desktopUnsavedChangesExpandToSave =>
      'Unsaved changes. Expand to save.';

  @override
  String get desktopSelectScreenshot => 'Select screenshot';

  @override
  String get desktopCopyAScreenshotOrAddressThenChoosePaste =>
      'Copy a proxy settings screenshot or address and click Paste and detect, or press Ctrl+V / drop a screenshot on this page. Recognition runs locally and never uploads images.';

  @override
  String get desktopAppNameForTheConnectionPath =>
      'App name for the connection path';

  @override
  String get desktopProxyApplication => 'Proxy application';

  @override
  String get desktopConnectDirectlyToLocalNetworkAddresses =>
      'Connect directly to local network addresses';

  @override
  String get desktopBypassLocalhostLocalNamesAndPrivateIPAddresses =>
      'Bypass the proxy for localhost, .local hosts, and LAN addresses so local services stay reachable';

  @override
  String get desktopUnappliedChanges => 'Unapplied changes';

  @override
  String get desktopSaveAndApplyUpdatesTheAddressAppName =>
      'Save and apply updates the address, app name, and direct-LAN rule without changing the proxy switch.';

  @override
  String get desktopTestTheEnteredProxyWithNovelAITestingDoes =>
      'Test proxy only checks connectivity to NovelAI using the entered address. It sends no token, costs no points, and does not save or enable the proxy.';

  @override
  String get desktopActiveConnectionPath => 'Active connection path';

  @override
  String get desktopDetectAgain => 'Detect again';

  @override
  String get desktopTheLocalProxyAppliesToPlanaNetworkRequests =>
      'The local proxy applies to Plana network requests, including NovelAI, assistants and downloads. The cloud relay applies only to official NovelAI endpoints.';

  @override
  String get desktopThePathAboveIsForOfficialNovelAIRequests =>
      '• Route note: The path above reflects Plana\'s own settings for official NovelAI requests (external routing such as system TUN is not detected). When both are enabled, requests go through the local proxy before the cloud relay.';

  @override
  String get desktopClearAllGalleryData => 'Clear all gallery data';

  @override
  String get desktopCleanUpOriginalInpaintImagesAndMasks =>
      'Clean up original inpaint images and masks';

  @override
  String get desktopAppStorageUsage => 'App storage usage';

  @override
  String get desktopIncludesPlanaDataCacheAndAutomaticallySavedImages =>
      'Includes Plana data, cache and automatically saved images. The app itself is excluded.';

  @override
  String get desktopWalletInformationIsTemporarilyUnavailable =>
      'Wallet information is temporarily unavailable';

  @override
  String get desktopTransactionsForThisDayAreTemporarilyUnavailable =>
      'Transactions for this day are temporarily unavailable';

  @override
  String get desktopIndividualTransactions => 'Individual transactions';

  @override
  String get desktopNoWalletTransactionsOnThisDay =>
      'No wallet transactions on this day';

  @override
  String get desktopPointsSpent => 'Points spent';

  @override
  String get desktopFreeImages => 'Free images';

  @override
  String get desktopAverageSteps => 'Average steps';

  @override
  String get desktopDailyDetailsAreUnavailableTheSessionMayHave =>
      'Daily details are unavailable. The session may have expired or the backend may not provide them.';

  @override
  String get desktopNoGenerationsOnThisDay => 'No generations on this day';

  @override
  String get desktopNoChargesOnThisDay => 'No charges on this day';

  @override
  String get desktopComputeBill => 'Compute bill';

  @override
  String get desktopCouldNotLoadTheBillPullToRetry =>
      'Could not load the bill. Pull to retry.';

  @override
  String get desktopSharedImageGenerationIsFreeDedicatedInstancesAnd =>
      'Shared image generation is free. Dedicated instances and video generation incur charges.';

  @override
  String get desktopGPURentalForImageGeneration =>
      'GPU rental for image generation';

  @override
  String get desktopVideoGeneration => 'Video generation';

  @override
  String get desktopSharedImageGenerationIsFree =>
      'Shared image generation is free';

  @override
  String get desktopPreviousBill => 'Previous bill';

  @override
  String get desktopBillingInProgress => 'Billing in progress';

  @override
  String get desktopChargeDetails => 'Charge details';

  @override
  String get desktopBilling => 'Billing';

  @override
  String get desktopDailyTransactions => 'Daily transactions';

  @override
  String get desktopCouldNotLoadTheBillReopenThePage =>
      'Could not load the bill. Reopen the page or try again later.';

  @override
  String get desktopNoPaymentDueThisPeriod => 'No payment due this period';

  @override
  String get desktopTotal => 'Total';

  @override
  String get desktopNoGenerationsThisMonth => 'No generations this month';

  @override
  String get desktopLocalBilling => 'Local billing';

  @override
  String get desktopTransactions => 'Transactions';

  @override
  String get desktopLocalEstimatesMayDifferFromActualNovelAICharges =>
      'Local estimates may differ from actual NovelAI charges';

  @override
  String get desktopNoRecordsYetNewDirectModeGenerationsWill =>
      'No records yet. New direct-mode generations will appear here.';

  @override
  String get desktopPlatformStatistics => 'Platform statistics';

  @override
  String get desktopAuthorizeABotAccountInProfileUnderAccounts =>
      'Authorize a Bot account in Profile under Accounts to view platform statistics.';

  @override
  String get desktopDailyLoadPeriods => 'Daily load periods';

  @override
  String get desktopUserActivityPeriods => 'User activity periods';

  @override
  String get desktopAverageGenerationTime => 'Average generation time';

  @override
  String get desktopImageGenerations => 'Image generations';

  @override
  String get desktopAIChats => 'AI chats';

  @override
  String get desktopActiveUsers => 'Active users';

  @override
  String get desktopAllTimePlatformTotals => 'All-time platform totals';

  @override
  String get desktopAuthorizeABotAccountInProfileUnderAccountsLabel =>
      'Authorize a Bot account in Profile under Accounts to view server statistics and your wallet.';

  @override
  String get desktopWallet => 'Wallet';

  @override
  String get desktopCurrentPeriodLoadPeriodsAverageGenerationTime =>
      'Current period · Load periods · Average generation time';

  @override
  String get desktopLow => 'Low ';

  @override
  String get desktopHigh => ' High';

  @override
  String get desktopAuthorizeABotAccountToViewYourWallet =>
      'Authorize a Bot account to view your wallet.';

  @override
  String get desktopThisBackendUsesSeparateNovelAIAndComputeBills =>
      'This backend uses separate NovelAI and compute bills.';

  @override
  String get desktopNovelAIBill => 'NovelAI bill';

  @override
  String get desktopRefreshWallet => 'Refresh wallet';

  @override
  String get desktopTransactionsAreTemporarilyUnavailable =>
      'Transactions are temporarily unavailable';

  @override
  String get desktopMoreTransactionsCouldNotBeLoadedRefreshTo =>
      'More transactions could not be loaded. Refresh to retry.';

  @override
  String get desktopBalance => 'Balance';

  @override
  String get desktopBalanceTemporarilyUnavailableRefreshToRetry =>
      'Balance temporarily unavailable. Refresh to retry.';

  @override
  String get desktopYourBalanceIsNegativeTopItUpTo =>
      'Your balance is negative. Top it up to continue.';

  @override
  String get desktopTotalCharges => 'Total charges';

  @override
  String get desktopTotalTopUps => 'Total top-ups';

  @override
  String get desktopPaymentQRCodeSaved => 'Payment QR code saved';

  @override
  String get desktopTheAccountOrBackendHasChangedReopenThe =>
      'The account or backend has changed. Reopen the top-up page.';

  @override
  String get desktopTopUp => 'Top up';

  @override
  String get desktopWeChatPay => 'WeChat Pay';

  @override
  String get desktopAlipay => 'Alipay';

  @override
  String get desktopPaymentQRCodeNotConfigured =>
      'Payment QR code not configured';

  @override
  String get desktopScanToTransferThenContactTheAdministratorTo =>
      'Scan to transfer, then contact the administrator to credit your wallet.';

  @override
  String get desktopClearInput => 'Clear input';

  @override
  String get desktopTheConvertedResultWillAppearHere =>
      'The converted result will appear here';

  @override
  String get desktopRemoveLoRA => 'Remove LoRA';

  @override
  String get desktopScanStopped => 'Scan stopped';

  @override
  String get desktopCouldNotReadTheFolderCheckItsPath =>
      'Could not read the folder. Check its path and try again.';

  @override
  String get desktopUnlinkAndKeepTheOriginalFiles =>
      'Unlink and keep the original files';

  @override
  String get desktopAllModels => 'All models';

  @override
  String get desktopClearSelection => 'Clear selection';

  @override
  String get desktopSupportsNaiv4vibeNaiv4vibebundleAndJson =>
      'Supports .naiv4vibe, .naiv4vibebundle and .json';

  @override
  String get desktopReadTheSelectedFolderOnlySubfoldersAreExcluded =>
      'Read the selected folder only. Subfolders are excluded.';

  @override
  String get desktopAssetActions => 'Asset actions';

  @override
  String get desktopPinForThisSession => 'Pin for this session';

  @override
  String get desktopHideForThisSessionAndKeepTheOriginal =>
      'Hide for this session and keep the original';

  @override
  String get desktopAddTheSelectionToCreateKeepTheOriginal =>
      'Add the selection to Create. Keep the original files and existing encodings.';

  @override
  String get desktopVibeCloudBackupRequiresBotAuthorization =>
      'Vibe cloud backup requires Bot authorization';

  @override
  String get desktopNoLocalVibesToBackUp => 'No local Vibes to back up';

  @override
  String get desktopBackUpToTheCloud => 'Back up to the cloud?';

  @override
  String get desktopTheLocalLibraryIsInSync => 'The local library is in sync';

  @override
  String get desktopRestoreFromTheCloud => 'Restore from the cloud?';

  @override
  String get desktopVibeCloudBackup => 'Vibe cloud backup';

  @override
  String get desktopRestoreFromCloud => 'Restore from cloud';

  @override
  String get desktopBackUpToCloud => 'Back up to cloud';

  @override
  String get desktopPublishingToThePublicLibraryRequiresBotAuthorization =>
      'Publishing to the public library requires Bot authorization';

  @override
  String get desktopCouldNotReadTheOriginalPublishingWasCanceled =>
      'Could not read the original. Publishing was canceled.';

  @override
  String get desktopAlreadyInTheLocalLibrary => 'Already in the local library';

  @override
  String get desktopAddedToLocalFavorites => 'Added to local favorites';

  @override
  String get desktopNoContentAvailableToPack => 'No content available to pack';

  @override
  String get desktopImportVibeLibrary => 'Import Vibe library';

  @override
  String get desktopCloudBackup => 'Cloud backup';

  @override
  String get desktopVibeLibrary => 'Vibe library';

  @override
  String get desktopImportFiles => 'Import files';

  @override
  String get desktopClickToRetry => 'Click to retry';

  @override
  String get desktopPublishToPublicLibrary => 'Publish to public library';

  @override
  String get desktopAllBotUsersWillBeAbleToView =>
      'All Bot users will be able to view and use this Vibe, including its original image and encodings.';

  @override
  String get desktopPrimaryName => 'Primary name';

  @override
  String get desktopNameThisVibe => 'Name this Vibe';

  @override
  String get desktopEncodingModel => 'Encoding model';

  @override
  String get desktopRequiredAbout2AnlasPerUncachedEncoding =>
      'Required · About 2 Anlas per uncached encoding';

  @override
  String get desktopThisVibeHasNoOriginalImageItsExisting =>
      'This Vibe has no original image. Its existing encodings will be published.';

  @override
  String get backupDriveName => 'Google Drive';

  @override
  String get backupConnecting => 'Connecting…';

  @override
  String get backupNotConnected => 'Not connected';

  @override
  String get backupUnchanged => 'No changes';

  @override
  String get backupUpToDate => 'Up to date';

  @override
  String get backupReadFailed => 'Could not read';

  @override
  String get backupNoneYet => 'No backups yet';

  @override
  String get backupComparing => 'Comparing…';

  @override
  String get backupCloudReadFailed => 'Could not read the cloud backup';

  @override
  String get backupNothingToRestore => 'Nothing to restore';

  @override
  String get backupCodexFavorites => 'Codex favorites';

  @override
  String backupPreviewSize(String size) {
    return 'Previews: $size';
  }

  @override
  String backupReplaceCloudItems(int count) {
    return 'Replaces $count existing cloud entries';
  }

  @override
  String backupPreviewLimit(String limit) {
    return 'Exceeds the $limit limit';
  }

  @override
  String backupUploadSize(String size) {
    return '$size to upload';
  }

  @override
  String backupUploadPreviews(String size) {
    return 'Previews to upload: $size';
  }

  @override
  String backupGoogleSignInFailed(String error) {
    return 'Google sign-in failed: $error';
  }

  @override
  String backupComparingPercent(int percent) {
    return 'Comparing $percent%';
  }

  @override
  String backupDriveReadFailed(String error) {
    return 'Could not read Google Drive: $error';
  }

  @override
  String backupDriveInsufficient(String free) {
    return 'Not enough space in Google Drive ($free available)';
  }

  @override
  String backupDriveRemaining(String free, String need) {
    return 'Google Drive has $free available. The upload needs $need.';
  }

  @override
  String backupFavoritesAdded(int n) {
    return 'Added $n';
  }

  @override
  String backupMinutesAgo(int n) {
    return '$n min ago';
  }

  @override
  String backupHoursAgo(int n) {
    return '$n h ago';
  }

  @override
  String backupDaysAgo(int n) {
    return '$n d ago';
  }

  @override
  String get signInGoogleDrive => 'Sign in with Google';

  @override
  String get driveClientNotConfigured =>
      'This build has no Google sign-in client. You can import your own desktop client in Advanced Settings.';

  @override
  String get useBundledDriveClient => 'Use the built-in Google client';

  @override
  String get sidebarEntryMenu => 'Menu';

  @override
  String get sidebarPickEntry => 'Select for creation';

  @override
  String get sidebarSelectAndReturn => 'Select and return';

  @override
  String get sidebarDeselectAndReturn => 'Deselect and return';

  @override
  String get sidebarPreviousEntry => 'Previous item';

  @override
  String get sidebarNextEntry => 'Next item';

  @override
  String get temporaryInspirationBlocks => 'Temporary inspiration blocks';

  @override
  String get semanticPromptGrouping => 'Semantic prompt groups';

  @override
  String get semanticPromptGroupingLite => 'Semantic prompt groups · Lite';

  @override
  String get saveSelectionAsInspiration => 'Save as inspiration block';

  @override
  String get editInspirationBlock => 'Edit inspiration';

  @override
  String get blockEditorPlacement => 'Block editor position';

  @override
  String get blockEditorPlacementHint =>
      'Open a named block near the selection or beside the prompt sidebar.';

  @override
  String get completionPlacement => 'Prompt completion position';

  @override
  String get studioCompletionPlacement =>
      'Full-screen prompt completion position';

  @override
  String get studioCompletionPlacementHint =>
      'Show suggestions near the caret or below the inspector in the full-screen editor.';

  @override
  String get completionPlacementHint =>
      'Show suggestions near the caret or beside the prompt card.';

  @override
  String get completionFollow => 'Follow';

  @override
  String get completionSide => 'Fixed to side';

  @override
  String get increaseTagWeight => 'Increase weight';

  @override
  String get decreaseTagWeight => 'Decrease weight';

  @override
  String get danbooruWiki => 'Danbooru Wiki';

  @override
  String get deleteWholeBlock => 'Delete block';

  @override
  String get wholeBlock => 'Block';

  @override
  String get disableBlock => 'Disable block';

  @override
  String get enableBlock => 'Enable block';

  @override
  String get unpackBlock => 'Unpack into tags';

  @override
  String get selectBlockTag => 'Select a tag in the block to edit it';

  @override
  String get pairedPromptBlock => 'Paired prompts';

  @override
  String get vibeOriginalPreview => 'Original image';

  @override
  String get vibePreviewFull => 'Show full image';

  @override
  String get vibePreviewFill => 'Fill preview';

  @override
  String get vibeDetailStrength => 'Default strength';

  @override
  String get vibeDetailExtracted => 'Default information extracted';

  @override
  String get vibeEncodeOnGenerate => 'Not encoded (encoded on generation)';

  @override
  String get vibeRemoveFromPanel => 'Remove from generation';

  @override
  String get materialLibrarySamples => 'Examples';

  @override
  String get materialLibraryMyAssets => 'My assets';

  @override
  String get materialLibraryLocalFolder => 'Local folder';

  @override
  String get publicVibeSearchHint => 'Search public Vibes…';

  @override
  String get publicVibeSelectHint =>
      'Select public Vibes, then confirm to download and add them to the canvas.';

  @override
  String get libraryCollectLocally => 'Save to local library';

  @override
  String get foldLibraryImports => 'Group imported prompts into blocks';

  @override
  String get foldLibraryImportsHint =>
      'Group library prompts imported from Inspiration, external libraries, the Codex, and basic AI Assistant presets. Turn off to edit individual tags. Semantic presets still create named blocks.';

  @override
  String get foldAfterInspirationSave => 'Merge into a block after saving';

  @override
  String get foldAfterInspirationSaveHint =>
      'Group selected prompts in place as a named block after saving them to Inspiration.';

  @override
  String get savedWithoutFolding =>
      'Saved to Inspiration. The selection changed or shares a weight with another block, so the prompt was kept.';

  @override
  String sidebarLocalEntries(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n local items',
      one: '1 local item',
    );
    return '$_temp0';
  }

  @override
  String codexDeckCandidates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count candidates',
      one: '1 candidate',
    );
    return '$_temp0';
  }

  @override
  String get codexDeckSeen => 'Seen';

  @override
  String get codexDeckNoRepeat => 'No repeats';

  @override
  String get codexDeckReshuffle => 'Reshuffle';

  @override
  String get codexDeckRecent => 'Recent draws';

  @override
  String get codexDeckHistory => 'Draw history';

  @override
  String get codexDeckBack => 'Back to random inspiration';

  @override
  String get codexDeckFirst => 'Draw your first entry';

  @override
  String get codexDeckDayBefore => 'Two days ago';

  @override
  String get codexDeckDates => 'Jump to date';

  @override
  String get codexDeckClear => 'Clear history';

  @override
  String codexDeckClearMessage(int count) {
    return 'Clear $count draws from all dictionaries?';
  }

  @override
  String get codexCloseDrawDesk => 'Close random inspiration';

  @override
  String get codexMyFavorites => 'My favorites';

  @override
  String get codexRecentAdditions => 'New this update';

  @override
  String get codexGalleryView => 'Gallery';

  @override
  String get codexGroupNavigation => 'Style group navigation';

  @override
  String get codexGroupNavigationHint =>
      'Click or drag to jump to a group. Use the wheel or arrow keys to change groups, or Home and End for the first and last groups.';

  @override
  String get codexGroupedView => 'Grouped by category';

  @override
  String get codexListView => 'Compact list';

  @override
  String get codexDensityCompact => 'Compact';

  @override
  String get codexDensityNormal => 'Standard';

  @override
  String get codexDensityLarge => 'Large';

  @override
  String get codexCardDensity => 'Change card size';

  @override
  String get codexEntryDetails => 'Entry details';

  @override
  String get codexCollapseTree => 'Collapse all';

  @override
  String get codexExpandTree => 'Expand tree';

  @override
  String get codexEnterCategory => 'Open category';

  @override
  String get codexDrawCategory => 'Draw from category';

  @override
  String get codexResetFilters => 'Reset filters';

  @override
  String get codexCategoryless => 'Uncategorized';

  @override
  String get codexOnlyFavorites => 'Favorites only';

  @override
  String get codexEmptyFavorites => 'No matching favorites';

  @override
  String get codexFullDetails => 'Expand details';

  @override
  String get codexAppendMain => 'Append to main prompt';

  @override
  String get codexNewSection => 'Import into new section';

  @override
  String get codexDrawScope => 'Draw scope';

  @override
  String get codexWideOriginal => 'Import original';

  @override
  String get codexWideSingle => 'Single card';

  @override
  String get codexWideTrio => 'Pick from three';

  @override
  String get codexWideReshuffle => 'Reshuffle deck';

  @override
  String get codexWideSameCategory => 'Draw again in this category';

  @override
  String get codexWideBrowseCategory => 'Browse category';

  @override
  String get codexWideNext => 'Draw next card';

  @override
  String get codexWideDeal => 'Deal again';

  @override
  String get codexWideHistory => 'View history';

  @override
  String get codexWideHideHistory => 'Close history';

  @override
  String rulesDropUnsupported(String file) {
    return 'Choose a YAML or JSON rule preset for import ($file).';
  }

  @override
  String rulesDropUnreadable(String file) {
    return 'Could not read $file.';
  }

  @override
  String metadataRemoveBatchImage(String name) {
    return 'Remove $name from this batch';
  }

  @override
  String get proxyExpandDetails => 'Expand proxy details';

  @override
  String get proxyCollapseDetails => 'Collapse proxy details';

  @override
  String get modelPresetMemory => 'Selections are saved per model';

  @override
  String get modelPresetOfficial => 'Official presets';

  @override
  String get modelPresetCustom => 'Custom';

  @override
  String get modelPresetNew => 'New custom preset';

  @override
  String get modelPresetNone => 'No preset';

  @override
  String get modelPresetOff => 'None';

  @override
  String get modelPresetEnabled => 'Active';

  @override
  String get modelPresetUsingCustom => 'Using custom preset';

  @override
  String get modelPresetIdle => 'Off (no added tags)';

  @override
  String get modelPresetOriginal => 'The original canvas prompts will be used.';

  @override
  String get modelPresetQuality => 'Quality tags';

  @override
  String get modelPresetNegative => 'Negative preset';

  @override
  String get modelPresetView => 'View full text';

  @override
  String get modelPresetCopy => 'Save as custom';

  @override
  String get modelPresetShared => 'My custom presets (shared across models)';

  @override
  String get modelPresetImportSort =>
      'Drop JSON to import. Drag cards to reorder.';

  @override
  String get modelPresetEmpty => 'No custom presets yet';

  @override
  String get modelPresetBound => 'Linked';

  @override
  String get modelPresetTemporary => 'On this canvas';

  @override
  String modelPresetReset(String model) {
    return 'Clear $model';
  }

  @override
  String get modelPresetMedium =>
      'Medium uses the fixed Heavy negative preset during generation.';

  @override
  String get modelPresetHuman => 'Human Focus';

  @override
  String get modelPresetFurry => 'Furry Focus';

  @override
  String get modelPresetQualityTier => 'Quality';

  @override
  String get promptPresetDesktopImportHint =>
      'Drop or select multiple JSON files to import them. Drag presets to reorder them.';

  @override
  String get promptPresetTouchImportHint =>
      'Select multiple JSON files to import them. Touch and hold a preset to reorder it.';

  @override
  String get promptPresetSelectJson => 'Choose a JSON preset file';

  @override
  String get promptPresetFileTooLarge =>
      'Each preset file must be 5 MB or smaller';

  @override
  String promptPresetsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count presets',
      one: '1 preset',
    );
    return 'Imported $_temp0. Matching IDs were updated.';
  }

  @override
  String get promptPresetSaveFailed =>
      'Could not save the presets. Check available space and file permissions, then try again.';

  @override
  String emptyTemporaryPrompt(String side) {
    return '$side prompt is empty. Type here to add tags.';
  }

  @override
  String releaseToAction(String action) {
    return 'Drop to $action';
  }

  @override
  String codexWideRelated(String category, int count) {
    return '$category · $count matching entries';
  }

  @override
  String get savedEndpoints => 'Saved endpoints';

  @override
  String get endpointService => 'Provider';

  @override
  String get endpointConnection => 'Connection';

  @override
  String get endpointName => 'Endpoint name';

  @override
  String get endpointPath => 'Request path';

  @override
  String get chatModelField => 'Chat models';

  @override
  String get galleryDragFeel => 'Drag response';

  @override
  String get galleryDragFeelHint =>
      'Adjust how nearby albums move aside as you drag and how the card settles when you release it.';

  @override
  String get galleryDragCrisp => 'Snappy';

  @override
  String get galleryDragSmooth => 'Smooth';

  @override
  String get galleryDragBouncy => 'Bouncy';

  @override
  String galleryMovedTo(String name, int position) {
    return 'Moved “$name” to position $position';
  }

  @override
  String get noImageModelsAvailable => 'No image models available';

  @override
  String get noModelsInGroup =>
      'No models of this type were listed. You can enter a model ID.';

  @override
  String get endpointModelTypeMismatch =>
      'Enter this model in the matching model field.';

  @override
  String get diagnosticLogs => 'Diagnostic logs';

  @override
  String get writeDiagnosticLogs => 'Write log files';

  @override
  String get writeDiagnosticLogsHint =>
      'Record startup, navigation and errors when troubleshooting. Text logs exclude prompts, API keys and sign-in credentials.';

  @override
  String get diagnosticDirectory => 'Log folder';

  @override
  String get diagnosticDirectoryHint =>
      'View this profile’s log files in File Explorer.';

  @override
  String get diagnosticOpen => 'Open';

  @override
  String get copyDiagnostics => 'Copy diagnostic information';

  @override
  String get copyDiagnosticsHint =>
      'Copy the version, operating system, display adapters and local service configuration for a support report.';

  @override
  String get diagnosticWriteFailed =>
      'Could not change logging. Check write access to your profile folder.';

  @override
  String get diagnosticOpenFailed =>
      'Could not open the log folder. Check your profile folder permissions.';

  @override
  String get diagnosticCopyFailed =>
      'Could not copy diagnostic information. Please try again.';

  @override
  String get diagnosticTimestamp => 'Captured (UTC)';

  @override
  String get diagnosticOperatingSystem => 'Operating system';

  @override
  String get diagnosticDisplayAdapters => 'Display adapters';

  @override
  String get diagnosticAccountMode => 'Account mode';

  @override
  String get diagnosticNaiAccount => 'NovelAI direct configuration';

  @override
  String get diagnosticBotSession => 'Local Bot session';

  @override
  String get diagnosticEnabledEndpoints => 'Enabled AI endpoints';

  @override
  String get diagnosticHttpProxy => 'Local HTTP proxy';

  @override
  String get diagnosticConfigured => 'Configured';

  @override
  String get diagnosticExpired => 'Expired';

  @override
  String get compareImages => 'Compare';

  @override
  String get swapAB => 'Swap A / B';

  @override
  String get onlyInA => 'A only';

  @override
  String get onlyInB => 'B only';

  @override
  String get weightChanged => 'Weight';

  @override
  String get orderChanged => 'Moved';

  @override
  String get identical => 'Same';

  @override
  String identicalN(int n) {
    return '$n same';
  }

  @override
  String differentN(int n) {
    return '$n different';
  }

  @override
  String get retryStripImage => 'Drop images on last retry';

  @override
  String get retryStripImageDesc => 'Omit attached images on the final retry';

  @override
  String get compareSideBySide => 'Side by side';

  @override
  String get compareContain => 'Fit';

  @override
  String get compareCover => 'Fill';

  @override
  String get compareResetView => 'Reset view';

  @override
  String get compareClear => 'Clear slots';

  @override
  String get compareOpenFile => 'Open local file';

  @override
  String get comparePickGallery => 'Choose from gallery';

  @override
  String compareDrop(String slot) {
    return 'Drop an image in slot $slot';
  }

  @override
  String get comparePairHint => 'Choose two files to fill A and B together';

  @override
  String compareEmptySlot(String slot) {
    return 'No image in $slot';
  }

  @override
  String get compareEmpty => 'Choose two images with generation metadata';

  @override
  String get compareInspectHint =>
      'Compare parameters, prompts, weights and character positions.';

  @override
  String get compareAllChanges => 'All changes';

  @override
  String get compareDiffOnly => 'Changed tags only';

  @override
  String get compareNoMatches => 'No differences of this type';

  @override
  String compareUseSide(String slot) {
    return 'Import $slot parameters';
  }

  @override
  String get compareCopyReport => 'Copy differences';

  @override
  String get compareOriginals => 'View A / B originals';

  @override
  String get compareReady => 'Both images ready';

  @override
  String get compareZoomIn => 'Zoom in';

  @override
  String get compareZoomOut => 'Zoom out';

  @override
  String get compareTagPosition => 'Position';

  @override
  String get compareMetadataHint =>
      'Use an original with metadata to compare its prompts';

  @override
  String get studioSearchLibrary => 'Search names, pinyin or prompt tags…';

  @override
  String get studioNoMatches => 'No matching inspirations';

  @override
  String get studioOriginalWeights => 'Original';

  @override
  String get studioBlockWeight => 'Block weight';

  @override
  String get studioIndependentWeights => 'Preserves individual tag weights';

  @override
  String get studioCopyBlock => 'Copy block';

  @override
  String get studioParent => 'Back to parent';

  @override
  String get temporaryBatchPick => 'Select images for batch actions…';

  @override
  String get temporaryBatchTarget => 'Destination gallery';

  @override
  String get temporaryBatchFile => 'Add to gallery';

  @override
  String get temporaryBatchZip => 'ZIP selected images';

  @override
  String temporaryBatchAll(int count, String name) {
    return 'Add all $count uncollected images to “$name”';
  }

  @override
  String temporaryBatchCount(int count, int total) {
    return '$count / $total selected';
  }

  @override
  String temporaryBatchFiled(int count) {
    return '$count images added';
  }

  @override
  String get studioMain => 'Main prompt';

  @override
  String get studioSections => 'Main prompt and sections';

  @override
  String get studioPosOnly => 'Positive only';

  @override
  String get studioNegOnly => 'Negative only';

  @override
  String get studioGlobal => 'Main scope';

  @override
  String get studioWritePositive => 'Add to positive';

  @override
  String get studioWriteNegative => 'Add to negative';

  @override
  String get studioSection => 'Section';

  @override
  String get studioFocusHere => 'Type in this pane';

  @override
  String get studioPack => 'Group into a block';

  @override
  String get studioBoth => 'Both';

  @override
  String get studioExpand => 'Edit in center pane';

  @override
  String get studioBlock => 'Block editor';

  @override
  String get studioCopyComplete => 'Copy full prompt';

  @override
  String get studioFocused => 'Active input';

  @override
  String get studioOutline => 'Prompt outline';

  @override
  String get studioNoLocal => 'No local inspirations available';

  @override
  String get studioTranslateFailed =>
      'Translation is unavailable. You can insert the original text.';

  @override
  String get studioLoading => 'Loading inspirations…';

  @override
  String get studioNoPositive => 'This block has no positive prompt';

  @override
  String get studioNoNegative => 'This block has no negative prompt';

  @override
  String get studioLibrary => 'Insert from inspirations';

  @override
  String get studioInspectHint =>
      'Select a tag to adjust its weight. Double-click a block to edit it.';

  @override
  String get studioPosition => 'Canvas position';

  @override
  String get studioRemoveBlock => 'Remove block';

  @override
  String get studioInspector => 'Tag and block inspector';

  @override
  String get studioNegative => 'Negative prompt';

  @override
  String get studioAddTags => 'Type an English or Chinese tag';

  @override
  String get studioUp => 'Back to parent';

  @override
  String get studioRedo => 'Redo';

  @override
  String get studioResetWeight => 'Reset weight';

  @override
  String get studioManual => 'Manual';

  @override
  String get studioCopyTag => 'Copy tag';

  @override
  String get studioDisableTag => 'Disable tag';

  @override
  String get studioDeleteTag => 'Delete tag';

  @override
  String get studioCompleting => 'Completing';

  @override
  String get studioReturnInspector => 'Inspector';

  @override
  String get temporaryName => 'Temporary gallery';

  @override
  String get temporaryScope => 'This canvas · cleaned up on exit';

  @override
  String get temporaryCollectSaved => 'Collect downloads in Saved';

  @override
  String get temporaryCollectHint =>
      'Keep a gallery copy when saving an individual image to a folder.';

  @override
  String get temporaryExitPolicy => 'Temporary gallery on exit';

  @override
  String get temporaryPolicyHint =>
      'Apply the rule to uncollected images on each canvas. Favorites and gallery copies are kept.';

  @override
  String get temporaryClearAll => 'Clear all';

  @override
  String get temporaryKeepLatest => 'Keep latest';

  @override
  String get temporaryKeepCount => 'Latest uncollected images per canvas';

  @override
  String get temporaryKeepHint =>
      'Each canvas retains up to this many temporary images.';

  @override
  String get temporaryConfirmExit => 'Action on exit';

  @override
  String get temporaryConfirmHint =>
      'Ask before clearing uncollected images, with an option to export one ZIP per canvas.';

  @override
  String get temporaryDirectHint =>
      'Apply the cleanup rule to uncollected images on exit.';

  @override
  String get temporaryArchiveHint =>
      'On exit, export a ZIP per canvas to your save folder, then apply the cleanup rule.';

  @override
  String get temporaryHistoryCount => 'Initial filmstrip history';

  @override
  String get temporaryHistoryHint =>
      'Load all history when opening or switching galleries. New images are appended.';

  @override
  String get temporaryHistoryHelp =>
      'Enter 0 to load all images. This controls the creation filmstrip.';

  @override
  String get temporaryFolder => 'Choose the individual save folder';

  @override
  String get temporaryPacking => 'Creating ZIP archives';

  @override
  String get temporaryCancelPack => 'Cancel export';

  @override
  String get temporaryDeleteQuestion =>
      'Delete this canvas and its temporary images?';

  @override
  String get temporaryExitQuestion => 'Temporary gallery before exit';

  @override
  String get temporarySkipPrompt => 'Remember this choice for future exits';

  @override
  String get temporaryZipDelete => 'Export ZIP and delete canvas';

  @override
  String get temporaryZipExit => 'Export ZIPs by canvas and exit';

  @override
  String get temporaryCleanDelete => 'Clear and delete canvas';

  @override
  String get temporaryCleanExit => 'Clean up and exit';

  @override
  String get temporaryStar => 'Add to favorites';

  @override
  String get temporaryFile => 'Add to a standard gallery';

  @override
  String get temporaryFiled => 'Added to the selected gallery';

  @override
  String get temporaryRecoveryQuestion =>
      'Clear temporary images from the interrupted session?';

  @override
  String get temporaryRecoveryHint =>
      'Collected images remain in their galleries.';

  @override
  String get temporaryLoadError => 'Temporary gallery unavailable · Retry';

  @override
  String temporaryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return '$_temp0';
  }

  @override
  String temporaryMore(int n) {
    return 'Load more (+$n)';
  }

  @override
  String temporaryCloseCounts(int total, int collected, int kept, int removed) {
    return 'Of $total images, $collected are in your galleries, $kept will be kept here and $removed will be cleared.';
  }

  @override
  String temporaryRecovered(int n) {
    return '$n temporary images were recovered after an interrupted session';
  }

  @override
  String temporaryPacked(int n) {
    return 'Exported $n canvas ZIP archives';
  }

  @override
  String get temporaryBusy =>
      'Temporary gallery work is still in progress. Finish or cancel it and try again.';

  @override
  String temporaryOpenFailed(String error) {
    return 'Could not open the temporary gallery: $error';
  }

  @override
  String temporaryActionFailed(String error) {
    return 'Action failed: $error';
  }

  @override
  String temporarySavedPath(String path) {
    return 'Saved to $path';
  }

  @override
  String temporaryCleanupFailed(String error) {
    return 'Temporary gallery cleanup did not finish: $error';
  }

  @override
  String get temporaryAsk => 'Ask each time';

  @override
  String get temporaryDirectClean => 'Clean up directly';

  @override
  String get temporaryArchiveThenClean => 'Export ZIP then clean up';

  @override
  String get temporaryInitialCountLabel =>
      'Initial images when opening a gallery';

  @override
  String temporaryLimitedHistory(int n) {
    return 'Load the latest $n images when opening or switching galleries. New images are appended.';
  }

  @override
  String temporarySingleLead(String quantity) {
    return 'This will clear $quantity from the uncollected temporary images.';
  }

  @override
  String temporaryMultiLead(int canvases, String quantity) {
    return 'Across $canvases canvases, $quantity will be cleared from the uncollected temporary images.';
  }

  @override
  String temporaryCleanStat(int n) {
    return '$n to clear';
  }

  @override
  String temporaryCollectedStat(int n) {
    return '$n in galleries';
  }

  @override
  String temporaryKeptStat(int n) {
    return '$n kept for next time';
  }

  @override
  String temporarySingleDetail(String name) {
    return 'Canvas: $name. Favorites and gallery copies are kept.';
  }

  @override
  String temporaryMultiDetail(String details) {
    return 'By canvas: $details. Each ZIP is named after its canvas.';
  }

  @override
  String temporaryCanvasCountDetail(String name, String status) {
    return '$name ($status)';
  }

  @override
  String get temporaryRememberHint =>
      'Exporting a ZIP remembers “Export ZIP then clean up”. Cleaning up remembers “Clean up directly”.';

  @override
  String get temporarySingleZipExit => 'Export ZIP and exit';

  @override
  String get guideBrowseManual => 'Open user manual';

  @override
  String get guideBanner =>
      'New to Plana? Set up image generation and choose where to save images.';

  @override
  String get guideOpen => 'Open setup guide';

  @override
  String get guideWelcome => 'Welcome';

  @override
  String get guideAppearance => 'Appearance';

  @override
  String get guideGeneration => 'Image generation';

  @override
  String get guideBotStep => 'Bot authorization';

  @override
  String get guideStorage => 'Saving and galleries';

  @override
  String get guideFinish => 'Finish and quick tips';

  @override
  String get guideWelcomeSub => 'Explore the workspace';

  @override
  String get guideAppearanceSub => 'Theme and colors';

  @override
  String get guideAccessSub => 'Accounts and endpoints';

  @override
  String get guideBotSub => 'Generation or optional features';

  @override
  String get guideStorageSub => 'Folder, gallery and format';

  @override
  String get guideFinishSub => 'Review your settings';

  @override
  String guideProgress(int step, int total, String title) {
    return 'Step $step of $total · $title';
  }

  @override
  String get guideLater => 'You can change these settings later in Profile.';

  @override
  String get guideCompleteBack => 'Finish and return';

  @override
  String get guideStart => 'Start creating';

  @override
  String get guideSkipExtensions => 'Skip extensions';

  @override
  String get guideNeedAccess => 'Save a token or skip account setup for now.';

  @override
  String get guideNeedBot => 'Authorize a Bot account to generate with it.';

  @override
  String get guideIntroLead =>
      'Set up your theme, image generation and saving preferences.';

  @override
  String get guideWrite => 'Write prompts';

  @override
  String get guideWriteBody =>
      'Edit sections and characters with autocomplete and quick inserts. The AI Assistant can draft prompts using an API or a ChatGPT subscription.';

  @override
  String get guideCanvases => 'Work with multiple canvases';

  @override
  String get guideCanvasesBody =>
      'Use + to create a canvas and double-click its tab to rename it. Each canvas keeps its prompts, dimensions and temporary images.';

  @override
  String get guideContinueImage => 'Continue from an image';

  @override
  String get guideImageBody =>
      'Drop an image with generation metadata to choose prompts, characters and parameters to import. Use other images as references or image-to-image inputs.';

  @override
  String get guideThemeLead =>
      'See your theme and accent color in the canvas preview.';

  @override
  String get guideThemePreview => 'Canvas preview';

  @override
  String get guideOfficial => 'Official token';

  @override
  String get guideOfficialHint => 'Use a NovelAI access token';

  @override
  String get guideEmailHint => 'Sign in with a NovelAI account';

  @override
  String get guideThirdHint => 'NovelAI or OpenAI-compatible format';

  @override
  String get guideBotHint => 'Authorize an invited account in the next step';

  @override
  String get guideAccessLead =>
      'Choose how to generate images, or skip this step to explore the workspace.';

  @override
  String get guideLocalProxy => 'Configure a local proxy';

  @override
  String get guideAuthorize => 'Authorize a Bot to generate images';

  @override
  String get guideOptional => 'Optional features';

  @override
  String get guideOptionalBody =>
      'Invited accounts can enable these features. Skip this step when generating through an official or third-party endpoint.';

  @override
  String get guidePerks =>
      'Additional models including Anima and Krea 2, public Vibes, artist lists and characters, and WD Tagger image tagging.';

  @override
  String get guideBackupOptions =>
      'Plana cloud backup uses Bot authorization for Inspirations and Vibes. Google Drive uses a Google account. Local file backup needs no sign-in.';

  @override
  String get guideStorageLead =>
      'Choose a folder for exports, a gallery for this canvas and an image format.';

  @override
  String get guideDirectory => 'Export folder';

  @override
  String get guideDirectoryHint =>
      'Single-image exports and temporary gallery ZIPs use this folder.';

  @override
  String get guideUnset => 'Choose on first export';

  @override
  String get guidePickFolder => 'Choose folder';

  @override
  String get guideClearFolder => 'Clear folder choice';

  @override
  String get guideCurrentGallery => 'Gallery for this canvas';

  @override
  String get guideStandard => 'Standard gallery';

  @override
  String get guideStandardHint =>
      'Automatically archive images and generation parameters.';

  @override
  String get guideTempHint =>
      'Keep images per canvas. Archive them or export a ZIP before exit cleanup.';

  @override
  String get guideNewTemp => 'Use a temporary gallery for new canvases';

  @override
  String get guideFormat => 'Default image export format';

  @override
  String get guideJpgHint =>
      'JPG discards generation parameters. To restore them from an export, use PNG or WebP and keep the original metadata in save settings.';

  @override
  String get guideReady => 'Your generation connection is configured.';

  @override
  String get guideNotReady =>
      'Preferences saved. Add an account in Profile → Accounts when you are ready to generate.';

  @override
  String get guideNoAccess => 'Not configured';

  @override
  String get guideSavedOfficial => 'Official token · saved';

  @override
  String get guideBotReady => 'Bot account · authorized';

  @override
  String get guideNoBot => 'Not authorized · optional';

  @override
  String get guideSaveFormat => 'Folder and format';

  @override
  String get guideMode => 'Gallery mode';

  @override
  String get guideTips => 'Desktop quick tips';

  @override
  String get guideImportTip => 'Import generation parameters';

  @override
  String get guideImportTipBody =>
      'Drop the original image on Create and select the parts to apply in the import preview.';

  @override
  String get guideStudioTip => 'Open the prompt workbench';

  @override
  String get guideStudioTipBody =>
      'Expand a prompt card for the three-pane workbench. Select a named block to edit the block or its tags.';

  @override
  String get guideTempTip => 'Archive or ZIP selected images';

  @override
  String get guideTempTipBody =>
      'Open Batch processing in a temporary gallery to select images for a standard gallery or a ZIP.';

  @override
  String get guideToolsTip => 'Compare images and inspect metadata';

  @override
  String get guideToolsTipBody =>
      'Drop two originals into slots A and B in Image Compare. Open Image Metadata to inspect, edit or export copies in batches.';

  @override
  String get temporaryNewCanvas => 'Use temporary gallery for new canvases';

  @override
  String get temporaryNewCanvasHint =>
      'Start newly created, duplicated, or restored canvases in a temporary gallery; existing canvases keep their choice.';

  @override
  String get guideTempDetail =>
      'Favorites and images moved to a standard gallery stay in Plana. Individual saves and ZIP exports go to your chosen folder (individual saves also stay in Plana when Collect downloads in Saved is on). Exporting a ZIP does not skip exit cleanup.';

  @override
  String get guideNewTempShort => 'new canvases default to temporary';

  @override
  String get captureCrashDumps => 'Keep native crash dumps';

  @override
  String get captureCrashDumpsHint =>
      'Keep a small memory dump locally after a Windows crash. Choose whether to include it when exporting a report.';

  @override
  String get interruptedSessionNotice =>
      'A previous session ended unexpectedly. Export its diagnostic report?';

  @override
  String get cleanDiagnosticLogs => 'Clear diagnostic history';

  @override
  String get cleanDiagnosticLogsBody =>
      'Delete diagnostic history, detailed logs and crash dumps from ended sessions. Export any report you need first. Open windows will continue recording.';

  @override
  String diagnosticStorageHint(String size) {
    return '$size total. The size on the right can be freed from ended sessions.';
  }

  @override
  String get diagnosticCleanupPartial =>
      'Some diagnostic files could not be removed. Try again later.';

  @override
  String get rulesSettingsTabHint => 'Sources, rules and presets';

  @override
  String get imageImportExtractWithAi => 'Extract prompt with AI';

  @override
  String get galleryExportNoFilename =>
      'Couldn’t find an unused filename for the image.';

  @override
  String get galleryExportOutsideTemporary =>
      'Choose a location outside the temporary gallery.';

  @override
  String get imageImportPromptsOnly => 'Prompts only';

  @override
  String get imageImportWithCharacters => 'With characters';

  @override
  String get imageImportFullSetup => 'Full setup';

  @override
  String get imageImportReplaceAll => 'Replace all';

  @override
  String get imageImportReplaceAllHint =>
      'Clear all sections and put the selected prompts in the main section.';

  @override
  String get imageImportAddSectionHint =>
      'Keep existing sections and add a numbered “Image import” section.';

  @override
  String get imageImportReplaceMainHint =>
      'Replace only the selected prompts in the main section. Keep all other sections.';

  @override
  String imageImportSectionName(int n) {
    return 'Image import $n';
  }

  @override
  String get imageImportAlbumUnavailable =>
      'The source gallery has changed. The current gallery will stay selected.';

  @override
  String get imageImportAlbumAfter => 'Switch after the import finishes.';

  @override
  String get imageImportAlbumKeep => 'Keep using the current gallery.';

  @override
  String get imageImportAlbumEditing =>
      'Finish editing before switching galleries. The current gallery is still selected.';

  @override
  String imageImportBrowseGallery(String name) {
    return 'Now browsing “$name”';
  }

  @override
  String get imageImportSaveHere => 'New images will also be saved here';

  @override
  String get imageImportSummary => 'To import';

  @override
  String get imageImportUseAsReference => 'Use as an image reference';

  @override
  String get imageImportCopyMetadata => 'Copy full metadata';

  @override
  String imageImportPositiveSections(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n positive sections',
      one: '1 positive section',
    );
    return '$_temp0';
  }

  @override
  String imageImportParameterCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n settings',
      one: '1 setting',
    );
    return '$_temp0';
  }

  @override
  String imageImportLoraCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n LoRAs',
      one: '1 LoRA',
    );
    return '$_temp0';
  }

  @override
  String get imageImportApplyPreset => 'Import preset';

  @override
  String get imageImportStripPreset => 'Strip preset';

  @override
  String get imageImportStrip => 'Strip';

  @override
  String imageImportPresetRemoved(String name) {
    return 'Removed preset “$name”';
  }

  @override
  String get imageImportStripAndSwitch =>
      'Remove embedded text and switch to this preset';

  @override
  String get imageImportStripAndKeep =>
      'Remove embedded text and keep the current preset';

  @override
  String imageImportSwitchAlbum(String name) {
    return 'Switch to “$name”';
  }

  @override
  String get imageImportReading => 'Reading image…';

  @override
  String get imageImportReferenceImage => 'Reference image';

  @override
  String get imageImportNoSettings =>
      'This image has no generation settings. Use it as a reference or extract a prompt with AI.';

  @override
  String imageImportSelectedCount(int n) {
    return 'Import selected ($n)';
  }

  @override
  String get imageImportExtracted =>
      'Added the extracted tags to the positive prompt.';

  @override
  String get imageImportExtractTitle => 'AI-extracted prompt';

  @override
  String get imageImportExtractAction => 'Import extracted prompt';

  @override
  String get imageImportNegativeIncluded => 'Includes negative prompt';

  @override
  String get imageImportSelectCharacters => 'Select all characters';

  @override
  String get imageImportUpscaling => 'Upscaling…';

  @override
  String get imageImportUpscaleHint =>
      'NAI 2× upscale · 1–4 credits · saves to the selected gallery';

  @override
  String imageImportSwitchModel(String model) {
    return 'Switch to $model';
  }

  @override
  String imageImportModelNeedsBot(String model) {
    return 'Sign in with Bot to switch to $model.';
  }

  @override
  String imageImportSupportedRange(String min, String max) {
    return 'Supported range: $min–$max';
  }

  @override
  String get imageImportUnsupportedSampler => 'Unsupported sampler';

  @override
  String get imageImportUnsupportedScheduler => 'Unsupported scheduler';

  @override
  String imageImportVibeName(int n) {
    return 'Imported Vibe $n';
  }

  @override
  String get imageImportLoraMatching => 'Looking for a match…';

  @override
  String get imageImportLoraUnmatched => 'No match yet';

  @override
  String get imageImportLoraNameMatch =>
      'Name matches. The version may differ.';

  @override
  String get imageImportLoraInLibrary => 'Already in library';

  @override
  String imageImportCivitaiBase(String model) {
    return 'Civitai · Base model: $model';
  }

  @override
  String get imageImportCivitaiDownload => 'Civitai · Downloads after import';

  @override
  String get imageImportLoraNotFound =>
      'Not found in the library or on Civitai';

  @override
  String get imageImportLoraNoHash =>
      'No hash available. Matching by name only.';

  @override
  String get imageImportExtractNeedsBot =>
      'Sign in to Bot under Profile to extract prompts with AI.';

  @override
  String get imageImportExtractFailed =>
      'Couldn’t extract a prompt. Try again later.';

  @override
  String get imageImportTaggerHint =>
      'Detects character, style, and general tags using Danbooru tags.';

  @override
  String get galleryExportSampleRule =>
      'Each group keeps a selected image first, then a favorite. Ties go to the newest image. Groups ignore the seed.';

  @override
  String get galleryExportKeep => 'Keep gallery images';

  @override
  String get galleryExportDeleteSelected => 'Delete selected images';

  @override
  String get galleryExportKeepSamples => 'Keep one per group';

  @override
  String get galleryExportRemoveOthers =>
      'Keep one image per group and delete the rest';

  @override
  String get galleryExportClearAll => 'Clear All Images';

  @override
  String get galleryExportClearDefault =>
      'Clear All Images and keep the default gallery';

  @override
  String get galleryExportDeleteAlbum => 'Clear and delete gallery';

  @override
  String get galleryExportDirectoryPicker => 'Choose an image export folder';

  @override
  String galleryExportConfirmQuestion(String operation) {
    return 'Export the images and apply “$operation”?';
  }

  @override
  String galleryExportCounts(int exported, String name, int deleted) {
    String _temp0 = intl.Intl.pluralLogic(
      exported,
      locale: localeName,
      other: '$exported selected images',
      one: '1 selected image',
    );
    return 'Export $_temp0 and delete $deleted from “$name”.';
  }

  @override
  String galleryExportUnselected(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n of the images to be deleted were not selected for export.',
      one: '1 of the images to be deleted was not selected for export.',
    );
    return '$_temp0';
  }

  @override
  String galleryExportShared(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n images also belong to other galleries and will be removed from them.',
      one:
          '1 image also belongs to other galleries and will be removed from them.',
    );
    return '$_temp0';
  }

  @override
  String galleryExportSamplesRetained(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n samples will be kept.',
      one: '1 sample will be kept.',
    );
    return '$_temp0';
  }

  @override
  String galleryExportMissingMetadata(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n images have incomplete generation data and will be kept separately.',
      one:
          '1 image has incomplete generation data and will be kept separately.',
    );
    return '$_temp0';
  }

  @override
  String get galleryExportDeleteSuccessful =>
      'Only selected images that export successfully will be deleted.';

  @override
  String get galleryExportWaitForSuccess =>
      'Cleanup runs after all selected images are exported. If the export fails or stops, the gallery is kept.';

  @override
  String get galleryExportFixedScope =>
      'Only selected images can be deleted from this built-in view.';

  @override
  String get galleryExportStoppedClean => 'Export stopped. Gallery kept.';

  @override
  String get galleryExportIncomplete =>
      'Some images failed to export. Gallery cleanup was skipped.';

  @override
  String get galleryExportGalleryChanged =>
      'The gallery changed. Review the selection and try cleanup again.';

  @override
  String get galleryExportGenerationActive =>
      'Images are still being generated for this gallery, so it was kept.';

  @override
  String galleryExportPartialDelete(int deleted, int remaining) {
    return 'Deleted $deleted. Couldn’t delete $remaining. The remaining images and gallery were kept. Try again later.';
  }

  @override
  String galleryExportKeptChanged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return 'Deleted $_temp0. The gallery was kept because it has new images or active jobs.';
  }

  @override
  String get galleryExportClearedDefault =>
      'Cleared All Images and kept the default gallery.';

  @override
  String galleryExportDeletedNamed(String name) {
    return 'Cleared and deleted “$name”.';
  }

  @override
  String galleryExportDeletedKept(int deleted, int kept) {
    String _temp0 = intl.Intl.pluralLogic(
      deleted,
      locale: localeName,
      other: '$deleted images',
      one: '1 image',
    );
    String _temp1 = intl.Intl.pluralLogic(
      kept,
      locale: localeName,
      other: '$kept samples',
      one: '1 sample',
    );
    return 'Deleted $_temp0 and kept $_temp1.';
  }

  @override
  String galleryExportDeletedExported(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n exported images',
      one: '1 exported image',
    );
    return 'Deleted $_temp0.';
  }

  @override
  String get galleryExportChooseDirectory => 'Choose an export folder first.';

  @override
  String get galleryExportPreparing => 'Preparing export';

  @override
  String get galleryExportMissingDirectory =>
      'The export folder no longer exists. Choose another folder.';

  @override
  String get galleryExportChangedSelection =>
      'The selected images have changed. Close this dialog and select them again.';

  @override
  String get galleryExportWaitBeforeClear =>
      'Wait for generation to finish before clearing All Images.';

  @override
  String get galleryExportWaitBeforeDelete =>
      'Wait for the gallery’s generation jobs to finish before deleting it.';

  @override
  String get galleryExportRunning => 'Exporting';

  @override
  String get galleryExportFinishing => 'Finishing export';

  @override
  String get galleryExportStopped => 'Stopped';

  @override
  String galleryExportCleanupError(int n, String error) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return 'Exported $_temp0. Gallery cleanup could not finish: $error';
  }

  @override
  String galleryExportSelection(String name, int n) {
    return '“$name” · $n selected';
  }

  @override
  String get galleryExportFolderDate => 'Use export date';

  @override
  String get galleryExportFolderGallery => 'Use gallery name';

  @override
  String get galleryExportOnlyHint =>
      'Leave these options off to export without deleting images.';

  @override
  String get galleryExportSelectedHint =>
      'Delete selected images after they are exported successfully.';

  @override
  String get galleryExportGroupHint =>
      'This also affects images in this gallery that aren’t selected for export.';

  @override
  String get galleryExportClearDefaultHint =>
      'Clear every image in All Images, including unselected images. Keep the default gallery.';

  @override
  String get galleryExportClearGalleryHint =>
      'Delete this gallery and all its images, including images not selected for export.';

  @override
  String get galleryExportStopping => 'Stopping…';

  @override
  String get galleryExportStop => 'Stop export';

  @override
  String galleryExportSubmit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return 'Export $_temp0';
  }

  @override
  String get galleryExportMissingImage =>
      'The original image file is missing or empty.';

  @override
  String get galleryExportWriteFailed =>
      'The exported file could not be verified.';

  @override
  String get galleryExportOutsideDirectory =>
      'The export subfolder must be inside the selected folder.';

  @override
  String get gallerySaveNewTo => 'Save new images to';

  @override
  String galleryBrowseNamed(String name) {
    return 'Browse gallery: $name';
  }

  @override
  String get galleryEmptyPhotos => 'This gallery has no images yet';

  @override
  String get galleryDeleted => 'This gallery was deleted';

  @override
  String get galleryBrowsing => 'Browsing';

  @override
  String get galleryLoad => 'Open gallery';

  @override
  String galleryChooseFrom(String name) {
    return 'Choose from $name';
  }

  @override
  String get galleryUseCover => 'Use this cover';

  @override
  String get galleryCoverError =>
      'Could not create the cover. Try another image.';

  @override
  String get galleryRemoveHere => 'Remove from this gallery';

  @override
  String gallerySourceName(String name) {
    return 'Source: $name';
  }

  @override
  String get galleryAddToMany => 'Add to one or more galleries';

  @override
  String galleryAffected(int n) {
    return 'Images affected: $n';
  }

  @override
  String galleryOutsideSource(int n) {
    return 'Outside the selected source: $n';
  }

  @override
  String get galleryAlreadyAtTarget =>
      'These images are already in the selected galleries.';

  @override
  String galleryCopiedCount(int n) {
    return 'Images copied: $n';
  }

  @override
  String galleryMovedCount(int n) {
    return 'Images moved: $n';
  }

  @override
  String get galleryCopyTo => 'Copy to galleries';

  @override
  String get galleryMoveTo => 'Move to gallery';

  @override
  String get galleryCopyHint =>
      'Each gallery gets a separate copy. The copies also appear in All Images.';

  @override
  String get galleryMoveAllHint =>
      'Moves images from their current galleries to the destination. They stay in All Images.';

  @override
  String get galleryMoveHereHint =>
      'Moves images from this gallery. Copies in other galleries are kept.';

  @override
  String galleryCopySelection(int n, int total) {
    return 'Copy ($n × $total)';
  }

  @override
  String galleryHistoryPick(int total) {
    return 'Images: $total · Click an image to select it';
  }

  @override
  String galleryHistoryMulti(int total, int n) {
    return '$n of $total selected · Click or drag to select';
  }

  @override
  String get galleryHistoryEmpty => 'Generated images will appear here.';

  @override
  String galleryAddImages(int n) {
    return 'Add ($n)';
  }

  @override
  String galleryTrashRetention(int days) {
    return 'Images are permanently deleted after $days days. Restoring returns them to their original position and any galleries that still exist.';
  }

  @override
  String galleryTrashDay(String day, int days) {
    return 'Deleted $day · Days left: $days';
  }

  @override
  String get galleryDeleteFailedKept =>
      'Could not delete the images. They were kept.';

  @override
  String galleryPurged(int n) {
    return 'Permanently deleted: $n';
  }

  @override
  String get galleryRestInTrash => 'The remaining images are still in Trash.';

  @override
  String get galleryTrashRestoreFailed =>
      'Could not save the restored images. Check the disk and try again.';

  @override
  String galleryFavoriteRestoreFailed(String error) {
    return 'Could not restore favorite: $error';
  }

  @override
  String galleryClearedCount(int n) {
    return 'Images deleted: $n. The galleries were kept.';
  }

  @override
  String galleryClearFailed(int n, int remaining) {
    return 'Deleted: $n. Still in the gallery: $remaining.';
  }

  @override
  String galleryDeleteContents(int n) {
    return 'Delete this gallery and its contents ($n images)?';
  }

  @override
  String galleryDeleteExclusive(int n) {
    return 'Images found only in this gallery ($n) will also be deleted from All Images.';
  }

  @override
  String galleryKeepShared(int n) {
    return 'Images shared with other galleries ($n) will be kept.';
  }

  @override
  String get galleryDeleteEmpty => 'Only the empty gallery will be deleted.';

  @override
  String get galleryDeleteBusy =>
      'This gallery has a generation in progress and was kept.';

  @override
  String get galleryDeleteChanged =>
      'The gallery changed and was kept. Review it and try again.';

  @override
  String get galleryDeleteFilesRemain =>
      'Some images could not be deleted. They and the gallery were kept. Try again later.';

  @override
  String galleryDeletedReason(int n, String reason) {
    return 'Deleted: $n. $reason';
  }

  @override
  String get galleryReadingParams => 'Loading image settings…';

  @override
  String get galleryMissingSettings =>
      'No saved settings. Import the image to read its metadata.';

  @override
  String get galleryNoPositive => 'No positive prompt';

  @override
  String get galleryNoSettings => 'No saved settings';

  @override
  String galleryModelSteps(int steps, String model) {
    return '$steps steps · $model';
  }

  @override
  String get galleryTimeUnknown => 'Generation time unknown';

  @override
  String galleryImageInLibrary(String name, String id) {
    return '$name · Image $id';
  }

  @override
  String get galleryClickAgain => 'Click again to delete';

  @override
  String get galleryDoubleDelete => 'Delete (click twice)';

  @override
  String galleryJobIn(String name) {
    return 'Job · $name';
  }

  @override
  String galleryDeleteError(String error) {
    return 'Could not delete: $error';
  }

  @override
  String get galleryCopiedImage =>
      'Copied the image using your gallery save settings.';

  @override
  String get galleryClipboardBusy =>
      'Clipboard unavailable. Try copying again.';

  @override
  String galleryBaseLoadFailed(String error) {
    return 'Could not load the base image: $error';
  }

  @override
  String galleryFolderFailed(String error) {
    return 'Could not select a folder: $error';
  }

  @override
  String get galleryJpgDate =>
      'JPEG omits generation settings and keeps the creation date.';

  @override
  String get galleryStripKeepDate =>
      'Remove generation data and keep the creation date';

  @override
  String galleryClearAllBody(int n) {
    return 'Permanently deletes all $n images, their settings and their gallery memberships. All Images, your other galleries and exported files are kept.';
  }

  @override
  String galleryDeletedWithImages(int n) {
    return 'Gallery deleted. Images deleted: $n.';
  }

  @override
  String galleryInputTooLarge(int w, int h) {
    return 'The $w×$h image exceeds the 3,145,728-pixel image-to-image limit. Use the original or a smaller image. You can still adjust the settings below.';
  }

  @override
  String get createKreaSchedule =>
      'Simple usually gives better results than Karras on Krea 2.';

  @override
  String get createRandomSeedHint =>
      'Clear the seed to randomize each generation';

  @override
  String createTapToSet(String label, String value) {
    return '$label: $value · Click to change';
  }

  @override
  String createLoopRange(int limit) {
    return 'Enter a whole number from 1 to $limit';
  }

  @override
  String get createLoopEstimate => 'Enter a valid count for an estimate';

  @override
  String get createLoopNeedCount => 'Enter an image count';

  @override
  String get createSizePaid => 'Paid';

  @override
  String get createSizeOverLimit => 'Over limit';

  @override
  String get createBotAccount => 'Bot account';

  @override
  String createRestoredVersion(String time) {
    return 'Restored the version from $time';
  }

  @override
  String createCloseCanvas(String name) {
    return 'Close canvas “$name”';
  }

  @override
  String get createDisableHires => 'Disable high-res redraw';

  @override
  String get createEnableHires => 'Enable high-res redraw';

  @override
  String get createFollowSteps => 'Use main step count';

  @override
  String createImageSizeAdjusted(int w, int h) {
    return 'Resolution set to $w×$h to match the base image';
  }

  @override
  String get createPositiveReplaced => 'Positive prompt replaced';

  @override
  String get createOrganizedPrompt => 'Organized prompt';

  @override
  String createRefLimitDropped(int limit, int n) {
    return 'Up to $limit references. Skipped: $n.';
  }

  @override
  String createRefLimit(int limit) {
    return 'Limit: $limit references. Remove one first.';
  }

  @override
  String get createImportStyleRef => 'Import style reference';

  @override
  String get createStyleRefTurbo =>
      'The official style LoRA was trained on Turbo. Raw can produce smearing or distorted perspective.';

  @override
  String createDragLabel(String label) {
    return '$label · Drag to reorder';
  }

  @override
  String get createVibePreview => 'Vibe reference';

  @override
  String get createSavedInpaint => 'Saved for inpainting';

  @override
  String createInpaintSaveError(String error) {
    return 'Could not save the selection: $error';
  }

  @override
  String get createCfgNegativeHint =>
      'At CFG 1 the negative prompt has no effect. Set CFG above 1 to use it.';

  @override
  String get createOneStyleHint =>
      'Using several references can bring objects from the reference images into the result. Use one to transfer just the style.';

  @override
  String createTokensMedium(int pos) {
    return 'Positive: $pos · Medium uses a fixed negative prompt';
  }

  @override
  String createTokens(int pos, int neg) {
    return 'Positive: $pos · Negative: $neg';
  }

  @override
  String get createClickRename => 'Click to rename';

  @override
  String get createDragOrder => 'Drag to reorder';

  @override
  String get createReferencePreview => 'Reference preview';

  @override
  String get createWalletBalance => 'Wallet balance';

  @override
  String get createWalletRelay => 'Wallet and relay';

  @override
  String get createWalletQuota => 'Wallet and quota';

  @override
  String get createLegacyBilling => 'Legacy billing';

  @override
  String get createViewBill => 'View bill';

  @override
  String get createUnavailable => 'Unavailable';

  @override
  String get createPointBalance => 'Point balance';

  @override
  String createImagesPerDay(String value) {
    return '$value images/day';
  }

  @override
  String get createPlatformQuota => 'Platform quota';

  @override
  String createQuotaBonus(String value) {
    return '+$value bonus';
  }

  @override
  String get createQuotaUnlimited => 'Quota usage is currently unlimited.';

  @override
  String get createQuotaAdmin => 'Administrators have unlimited quota.';

  @override
  String createDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String createDurationHours(String value) {
    return '$value h';
  }

  @override
  String createDurationDays(String value) {
    return '$value d';
  }

  @override
  String createLoraFavorited(String name) {
    return '“$name” is already in your LoRA library and was added to favorites.';
  }

  @override
  String createLoraUploaded(String name) {
    return 'Uploaded “$name”. Add it in the LoRA manager.';
  }

  @override
  String get createDownloadFailed => 'Download failed';

  @override
  String createLoraDownloadError(String name, String error) {
    return 'Could not download “$name”: $error';
  }

  @override
  String createLoraReady(String name) {
    return '“$name” was downloaded and is ready to use.';
  }

  @override
  String createLoraAdd(String name) {
    return 'Downloaded “$name”. Add it in the LoRA manager.';
  }

  @override
  String createLoraUploading(String name, String progress) {
    return 'LoRA · Uploading $name $progress';
  }

  @override
  String createLoraQueued(int n) {
    return 'LoRA · Queued: $n';
  }

  @override
  String createDownloading(String progress) {
    return 'Downloading $progress';
  }

  @override
  String get createLoraWaitHint =>
      'Adjust after the download. The value from metadata is saved.';

  @override
  String createInspirationExists(String name) {
    return '“$name” is already in Inspiration.';
  }

  @override
  String createPixelCount(int n) {
    return '$n px';
  }

  @override
  String createResizePane(String name, String dimension) {
    return 'Drag to change $name ($dimension). Double-click to reset.';
  }

  @override
  String get createV5QuotaHelp =>
      'V5 quota is available to earlier Bot users. Contact an administrator for access. Other models are available as usual.';

  @override
  String createRefillTime(String value, String duration) {
    return 'Refills $value images/day · Full in about $duration';
  }

  @override
  String createLoraPending(int n) {
    return 'LoRAs downloading: $n. They will be applied when ready.';
  }

  @override
  String get unknownErrorLabel => 'Unknown reason';

  @override
  String get createInstanceStarting => 'Starting';

  @override
  String get createInstanceStopping => 'Stopping';

  @override
  String get createInstanceStartFailed => 'Startup failed';

  @override
  String get createDedicatedStopped => 'Dedicated · Offline';

  @override
  String get createFreeShared => 'Shared (free)';

  @override
  String get createInstanceOffline => 'Offline';

  @override
  String get createDedicatedCompute => 'Dedicated compute';

  @override
  String get createDedicatedInstance => 'Dedicated instance';

  @override
  String createHourlyRate(String price) {
    return '¥$price/h';
  }

  @override
  String createStartInstances(int n, String price) {
    return 'Start $n · ¥$price/h';
  }

  @override
  String get createStartInstance => 'Start instance';

  @override
  String createUptimeLimit(int hours) {
    return 'Maximum runtime: $hours h';
  }

  @override
  String get createInstanceRunning => 'Running';

  @override
  String createInstanceCount(int n) {
    return 'Instances: $n';
  }

  @override
  String get createBilledTime => 'Billed time';

  @override
  String get createInstanceCost => 'Cost';

  @override
  String createStatusError(String error) {
    return 'Could not refresh status: $error';
  }

  @override
  String get createStopFailed =>
      'Could not stop the instance. Try again later.';

  @override
  String createStoppedCharge(String duration, String price) {
    return 'Stopped · $duration min · $price';
  }

  @override
  String createStopAllCount(int n) {
    return 'Stop all and pay ($n)';
  }

  @override
  String get createStopPay => 'Stop and pay';

  @override
  String createStopNamed(String name) {
    return 'Stop “$name”?';
  }

  @override
  String createStoppedName(String name, String price) {
    return 'Stopped $name · $price';
  }

  @override
  String get createStopAllPay => 'Stop all and pay';

  @override
  String createStartAnother(String name) {
    return 'Start another · $name';
  }

  @override
  String get createComputeSource => 'Compute source';

  @override
  String createVram(int n) {
    return '$n GB VRAM';
  }

  @override
  String createCpuCores(int n) {
    return '$n CPU cores';
  }

  @override
  String get createNoAutoStop => 'Keep running';

  @override
  String get createFailedDestroyed =>
      'Startup failed. The instance was removed.';

  @override
  String get createRouteDisconnected =>
      'Generation still uses the free shared queue. Starting this instance would incur charges without using it.';

  @override
  String createBootTime(int a, int b) {
    return 'Startup takes about $a s. The first image takes another $b s to load the model.';
  }

  @override
  String get createBootBilling =>
      'Startup time is billed. Images use the free queue until the instance is ready.';

  @override
  String createStopOneBody(String duration, String price, int n) {
    return 'Charge for $duration: $price. Other instances still running: $n. This instance and its data will be deleted.';
  }

  @override
  String createStopBody(String duration, String price, int n) {
    return 'Charge for $duration: $price. The instances and their data will be deleted. Restarting takes about $n s.';
  }

  @override
  String createStopAllNotice(int n) {
    return 'All your instances ($n) will be stopped.';
  }

  @override
  String get createAnimaTurbo => 'Distilled · 12 steps · Fast drafts';

  @override
  String get createAnimaAesthetic => 'Style-tuned · 36 steps · Explore styles';

  @override
  String get createAnimaBase => 'Base model · 36 steps';

  @override
  String get createAnimaBeta =>
      'Community extension · Data through July · Weaker LoRA effect';

  @override
  String get createKreaTurbo =>
      'Distilled · 8 steps · Fastest · No negative prompt';

  @override
  String get createKreaRaw =>
      'Base model · 36 steps · Supports negative prompts';

  @override
  String get galleryNameLength => 'Enter a gallery name with 1–40 characters.';

  @override
  String get galleryNameExists => 'A gallery already has this name.';

  @override
  String get galleryFixedRename => 'Built-in galleries cannot be renamed.';

  @override
  String get galleryFixedDelete => 'Built-in galleries cannot be deleted.';

  @override
  String get gallerySelectTarget => 'Choose a destination gallery.';

  @override
  String get galleryCopyChanged =>
      'The source or destination changed. Select the images again.';

  @override
  String get galleryCopiesRemain =>
      'Some copies could not be removed. Try again later.';

  @override
  String get galleryFixedCover =>
      'Built-in galleries use an icon as their cover.';

  @override
  String get galleryReadOnly =>
      'The gallery needs recovery before it can be changed.';

  @override
  String get galleryMarkDisk =>
      'The image was saved, but its gallery status could not be written. Check free disk space.';

  @override
  String get galleryUnfavoriteError =>
      'Could not remove this favorite. Try again.';

  @override
  String get galleryTempSourceMissing =>
      'Could not read the temporary image or its settings.';

  @override
  String get galleryAutoExportFailed =>
      'The image was saved in the app. Export to the output folder failed. You can export it again from the gallery.';

  @override
  String get gallerySelectionMissing =>
      'The selected images are no longer available. Select again.';

  @override
  String get galleryCopyReadFailed =>
      'Copy stopped because an image or its settings could not be read.';

  @override
  String get galleryTrashSaveFailed =>
      'Trash changes could not be saved. The images were kept. Check the disk and try again.';

  @override
  String get galleryRestoreMissing =>
      'The original file is missing. To remove this entry, try permanent deletion again.';

  @override
  String get galleryExpiredPending =>
      'Some expired images could not be removed. Try again later.';

  @override
  String get galleryCleanupBusy =>
      'Wait for generation and saving to finish before clearing images.';

  @override
  String get createRandomCharacter => 'Pick a random character from this work';

  @override
  String get createKeepInserting => 'Keep inserting';

  @override
  String gallerySaveNamed(String name) {
    return 'Save new images to: $name';
  }

  @override
  String get galleryEmptyScope => 'No images in this gallery';

  @override
  String galleryDeletedWithShared(int n, int remaining) {
    return 'Gallery deleted. Images deleted: $n. Shared images kept: $remaining.';
  }

  @override
  String get createRefReadError => 'Could not read this reference image.';

  @override
  String get createNoCharacterToPick => 'No characters are available to pick.';

  @override
  String createTranslateSuggestion(String q) {
    return 'Translate “$q” to English tags and insert';
  }

  @override
  String createInsertSuggestion(String q) {
    return 'Insert “$q” as typed';
  }

  @override
  String get createSuggestKeysEmpty => '↑↓ Select    Enter Insert    Esc Close';

  @override
  String get createSuggestKeys =>
      '↑↓ Select    Enter Replace    Shift+Enter Keep inserting    Tab Category    Esc Close';

  @override
  String get createSortByPopularity => 'Popularity';

  @override
  String get createSortAlphabetically => 'A–Z';

  @override
  String get createUpscaleSessionMissing =>
      'Sign in to your Bot account to upscale.';

  @override
  String get createSubmittingToBackend => 'Sending request…';

  @override
  String get createNaiUpscaleFailed => 'NAI upscaling failed';

  @override
  String get galleryZipFolderMissing => 'The export folder no longer exists.';

  @override
  String galleryZipIncomplete(String name) {
    return 'The ZIP for “$name” is incomplete. Temporary images have been kept.';
  }

  @override
  String get galleryZipSelection => 'Selected';

  @override
  String get createPngConvertFailed =>
      'The image could not be converted to PNG.';

  @override
  String get createUpscaleMinimum =>
      'Upscaling requires an image at least 16 × 16 pixels.';

  @override
  String get preferSameOutfit => 'Prefer same outfit';

  @override
  String get cantReachUpdateServer =>
      'Can\'t reach the server; check your network and try again';

  @override
  String get newAlbumGroup => 'New group';

  @override
  String get renameAlbumGroup => 'Rename group';

  @override
  String get albumGroupName => 'Group name';

  @override
  String get albumGroupNameInvalid => 'Enter a group name (1–40 characters)';

  @override
  String get albumGroupNameExists => 'A group with this name already exists';

  @override
  String get albumGroupDeleted => 'Group was deleted';

  @override
  String get ungroupedAlbums => 'Ungrouped';

  @override
  String get albumGroup => 'Group';

  @override
  String get moveToGroup => 'Move to group';

  @override
  String get removeFromGroup => 'Remove from group';

  @override
  String ungroupQ(String name) {
    return 'Ungroup \"$name\"?';
  }

  @override
  String get ungroupBody =>
      'Only removes the group. Albums and images inside are kept.';

  @override
  String get ungroupAction => 'Ungroup';

  @override
  String groupUngrouped(String name) {
    return 'Ungrouped \"$name\"';
  }

  @override
  String movedAlbumsToGroup(int n, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Moved $n albums to \"$name\"',
      one: 'Moved 1 album to \"$name\"',
    );
    return '$_temp0';
  }

  @override
  String removedAlbumsFromGroup(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Removed $n albums from group',
      one: 'Removed 1 album from group',
    );
    return '$_temp0';
  }

  @override
  String albumsAlreadyInGroup(String name) {
    return 'Already in \"$name\"';
  }

  @override
  String get albumsAlreadyUngrouped => 'Already ungrouped';

  @override
  String get noAlbumsInGroup => 'No albums';

  @override
  String get newAlbumInGroup => 'New album in this group';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get assistantQueueFull => 'Message or attachment queue is full';

  @override
  String modelCharCapTruncated(int cap, int dropped) {
    return 'Current model supports up to $cap characters; trimmed $dropped';
  }

  @override
  String get trashRetention => 'Trash retention';

  @override
  String get trashRetentionHint =>
      'Items in Trash are permanently deleted after this period.';

  @override
  String daysN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get neverAutoClean => 'Never';

  @override
  String get savePublicWithTag => 'Save with tag';

  @override
  String get showTagWiki => 'Examples and Wiki';

  @override
  String get randomWorkCharacter => 'Random character';

  @override
  String get sortAlbumGroups => 'Sort groups';
}
