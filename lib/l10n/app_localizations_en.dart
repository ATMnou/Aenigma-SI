// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Ænigma SI';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'OK';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSave => 'Save';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonClose => 'Close';

  @override
  String get commonCopy => 'Copy';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageDialogTitle => 'Choose language';

  @override
  String get languageSystemDefault => 'System default';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get myPageTitle => 'My Page';

  @override
  String get myPageEditProfileButton => 'Edit chat profile';

  @override
  String get myPageAiPresetButton => 'AI preset settings';

  @override
  String get myPageTokensUsedLabel => 'Tokens used';

  @override
  String get myPageHistoryButton => 'History';

  @override
  String get myPageBackupSectionTitle => 'Data backup';

  @override
  String get myPageBackupSectionDescription =>
      'Save or restore all your data — plots, characters, chats, lorebooks, presets — as a single file.';

  @override
  String get myPageExportAllButton => 'Export all';

  @override
  String get myPageImportAllButton => 'Import all';

  @override
  String get myPageExportSuccessMessage => 'All data saved.';

  @override
  String myPageExportFailureMessage(Object error) {
    return 'Failed to save: $error';
  }

  @override
  String get myPageImportDialogTitle => 'Import all';

  @override
  String get myPageImportDialogContent =>
      'All plots/characters/chats/lorebooks/presets currently in the app will be completely replaced by this backup.\nThis cannot be undone. Continue?';

  @override
  String get myPageImportRestoreButton => 'Restore';

  @override
  String myPageImportSuccessMessage(
    Object plotCount,
    Object chatMessageCount,
    Object lorebookCount,
  ) {
    return 'Restore complete: $plotCount plots, $chatMessageCount chat messages, $lorebookCount lorebooks';
  }

  @override
  String myPageImportFailureMessage(Object error) {
    return 'Failed to import: $error';
  }

  @override
  String get myPageLicensesButton => 'Open-source licenses';

  @override
  String get myPageSourceCodeButton => 'GitHub repository';

  @override
  String get myPageSnapshotSettingsButton => 'Snapshot settings';

  @override
  String get myPageLocalLlmButton => 'Local LLM';

  @override
  String get localLlmScreenTitle => 'Local LLM';

  @override
  String get localLlmScreenDescription =>
      'Run an AI model directly on your device, no internet needed. Speed and quality depend on your device and the model size.';

  @override
  String get localLlmRecommendedSectionTitle => 'Recommended models';

  @override
  String get localLlmModelDescHuihuiQwen3508b =>
      'IQ4 XS, don\'t expect much performance.';

  @override
  String get localLlmModelDescHuihuiQwen354b =>
      'Balanced speed and quality. Handles Korean reasonably well.';

  @override
  String get localLlmModelDescHuihuiGemma4E2b =>
      'Lightest and fastest. Good for low-spec devices.';

  @override
  String get localLlmModelDescHuihuiGemma4E4b =>
      'Better quality. Recommended for high-spec devices/PC.';

  @override
  String get localLlmImportSectionTitle => 'Import from a file';

  @override
  String get localLlmSavedPresetsSectionTitle => 'Saved local presets';

  @override
  String get localLlmCacheSectionTitle => 'Downloaded models';

  @override
  String get localLlmCurrentStatusLabel => 'Currently loaded model';

  @override
  String get localLlmNoModelLoaded => 'No model loaded';

  @override
  String get localLlmUnloadButton => 'Unload';

  @override
  String get localLlmUseButton => 'Use';

  @override
  String get localLlmLoadButton => 'Load';

  @override
  String get localLlmInUseLabel => 'In use';

  @override
  String get localLlmImportButton => 'Choose GGUF file';

  @override
  String get localLlmImportDescription =>
      'Pick a .gguf model file you\'ve already downloaded.';

  @override
  String get localLlmNoSavedPresets => 'No saved local presets yet.';

  @override
  String get localLlmNoCachedModels => 'No downloaded models yet.';

  @override
  String get localLlmPresetDescription => 'On-device local model';

  @override
  String localLlmLoadSuccessMessage(Object modelName) {
    return 'Loaded $modelName.';
  }

  @override
  String localLlmLoadFailureMessage(Object error) {
    return 'Failed to load the model: $error';
  }

  @override
  String get preferencesTitle => 'Preferences';

  @override
  String get preferencesImageDisplayModeLabel => 'Image display';

  @override
  String get preferencesImageDisplayModeDescription =>
      'Choose how intro/snapshot images are shown in chat.';

  @override
  String get preferencesImageDisplaySquareOption => 'Square (current)';

  @override
  String get preferencesImageDisplayFullWidthOption => 'Fill width';

  @override
  String get preferencesAiSectionTitle => 'AI settings';

  @override
  String get preferencesThemeSectionTitle => 'Theme';

  @override
  String get preferencesThemeDarkOption => 'Dark';

  @override
  String get preferencesThemeLightOption => 'Light';

  @override
  String get preferencesThemeAmoledOption => 'AMOLED black';

  @override
  String get preferencesThemeSystemOption => 'System default';

  @override
  String get paletteAddButton => 'Add preset';

  @override
  String get paletteDeleteConfirmTitle => 'Delete preset';

  @override
  String paletteDeleteConfirmContent(String name) {
    return 'Delete the \'$name\' preset? This can\'t be undone.';
  }

  @override
  String get paletteEditNewTitle => 'Add preset';

  @override
  String get paletteEditEditTitle => 'Edit preset';

  @override
  String get paletteEditNameEmptyMessage => 'Please enter a preset name.';

  @override
  String get paletteEditPreviewLabel => 'Preview';

  @override
  String get paletteEditNameLabel => 'Preset name';

  @override
  String get paletteEditColorsLabel => 'Colors';

  @override
  String get paletteEditBrightnessLabel => 'Brightness';

  @override
  String get paletteEditBrightnessDark => 'Dark';

  @override
  String get paletteEditBrightnessLight => 'Light';

  @override
  String get paletteSlotBackground => 'Background';

  @override
  String get paletteSlotSurface => 'Card / surface';

  @override
  String get paletteSlotSurfaceAlt => 'Secondary surface (input fields, etc.)';

  @override
  String get paletteSlotBorder => 'Border';

  @override
  String get paletteSlotPrimary => 'Accent color';

  @override
  String get paletteSlotOnPrimary => 'Text on accent';

  @override
  String get paletteSlotTextPrimary => 'Body text';

  @override
  String get paletteSlotTextSecondary => 'Secondary text';

  @override
  String get paletteSlotTextMuted => 'Muted text';

  @override
  String get paletteSlotTextFaint => 'Fainter text';

  @override
  String get paletteSlotTextGhost => 'Faintest text';

  @override
  String get colorPickerTitle => 'Choose color';

  @override
  String get colorPickerHexLabel => 'Hex code';

  @override
  String get colorPickerAlphaLabel => 'Alpha';

  @override
  String get colorPickerQuickPicksLabel => 'Quick picks';

  @override
  String get preferencesVersionSectionTitle => 'Version';

  @override
  String preferencesCurrentVersionLabel(String version) {
    return 'Current version $version';
  }

  @override
  String get preferencesCheckUpdateButton => 'Check for updates';

  @override
  String preferencesUpdateAvailableMessage(String version) {
    return 'Version $version is available.';
  }

  @override
  String get preferencesUpToDateMessage => 'You\'re on the latest version.';

  @override
  String get preferencesUpdateCheckFailedMessage =>
      'Couldn\'t check for updates.';

  @override
  String get preferencesViewReleaseButton => 'View release';

  @override
  String get preferencesDangerZoneTitle => 'Danger zone';

  @override
  String get preferencesResetAllDescription =>
      'Erases all data stored on this device — plots, characters, chats, lorebooks, presets, images — and returns the app to its freshly-installed state. Downloaded local LLM model files are kept. This cannot be undone.';

  @override
  String get preferencesResetAllButton => 'Reset everything';

  @override
  String get preferencesResetConfirmContent =>
      'All data will be permanently deleted. If you haven\'t backed up yet, use \"Export all\" on My Page before continuing.';

  @override
  String get preferencesResetConfirmWord => 'RESET';

  @override
  String preferencesResetTypeToConfirm(Object word) {
    return 'Type \"$word\" below to continue.';
  }

  @override
  String get preferencesResetSuccessMessage => 'All data has been reset.';

  @override
  String preferencesResetFailureMessage(Object error) {
    return 'Reset failed: $error';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navChat => 'Chat';

  @override
  String get navCreate => 'Create';

  @override
  String get navMyPage => 'My Page';

  @override
  String get navExplore => 'Explore';

  @override
  String get exploreTitle => 'Explore';

  @override
  String get exploreChubSectionTitle => 'Chub AI';

  @override
  String get exploreChubSectionSubtitle =>
      'Search the character card database and import instantly';

  @override
  String get exploreChubSearchHint => 'Enter a search term';

  @override
  String get exploreChubSearchEmpty => 'No results';

  @override
  String get exploreChubLoadMore => 'Load more';

  @override
  String get exploreChubCountryBlocked =>
      'Chub AI blocks access from this region. You may need a VPN.';

  @override
  String get exploreChubStarsLabel => 'stars';

  @override
  String get exploreDatacatSectionTitle => 'Datacat';

  @override
  String get exploreDatacatSectionSubtitle =>
      'Search 200K+ public character cards and import instantly';

  @override
  String get exploreWebCloneSectionTitle => 'Clone from the web';

  @override
  String get exploreWebCloneSectionSubtitle =>
      'Import public text straight from JanitorAI and Zeta character pages';

  @override
  String get exploreWebCloneUnsupportedPlatform =>
      'Web cloning is supported on Android and Windows.';

  @override
  String get exploreCloneJanitorSubtitle =>
      'Clone public definitions from character pages';

  @override
  String get exploreCloneZetaTitle => 'Zeta';

  @override
  String get exploreCloneZetaSubtitle =>
      'Clone public text from plot profile pages';

  @override
  String get exploreCloneFab => 'Clone';

  @override
  String get exploreCloneWindowsHint =>
      'Open a character (plot) page in the webview window, then press \"Clone to Ænigma SI\".';

  @override
  String get exploreCloneWindowsButton => 'Clone to Ænigma SI';

  @override
  String get exploreCloneNotCharacterPage =>
      'Open a character (plot) page to clone it.';

  @override
  String get exploreCloneJanitorHidden =>
      'This bot hides its definition, so it can\'t be cloned.';

  @override
  String get exploreCloneJanitorLoginRequired =>
      'Sign in to JanitorAI first — the definition is only visible when logged in.';

  @override
  String get exploreCloneZetaNoticeTitle => 'Before cloning';

  @override
  String get exploreCloneZetaNoticeBody =>
      'The app can\'t reliably tell whether Zeta content is private. Please confirm the text is public before cloning.';

  @override
  String get exploreCloneZetaProceed => 'Continue cloning';

  @override
  String get exploreCloneFailed =>
      'Couldn\'t find character data on this page.';

  @override
  String get exploreClonePreviewTitle => 'Clone preview';

  @override
  String get exploreClonePreviewNameLabel => 'Name';

  @override
  String get exploreClonePreviewCreatorLabel => 'Creator';

  @override
  String get exploreClonePreviewDescriptionLabel => 'Description';

  @override
  String get exploreClonePreviewCharactersLabel => 'Characters';

  @override
  String get exploreCloneImporting => 'Importing...';

  @override
  String get commonNoSearchResults => 'No search results';

  @override
  String get searchHintPlot => 'Search by title, description, hashtags';

  @override
  String get searchHintLorebook => 'Search lorebook titles';

  @override
  String totalCountLabel(Object count) {
    return '$count total';
  }

  @override
  String conversationCountLabel(Object count) {
    return '$count chats';
  }

  @override
  String get homeTabFilterRecommended => 'All';

  @override
  String get homeTabFilterGames => 'Games';

  @override
  String get homeNoPlotsYet => 'You haven\'t created any plots yet';

  @override
  String get conversationTabTitle => 'Chats';

  @override
  String get conversationTabEmpty => 'No conversations yet';

  @override
  String conversationTabSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get conversationTabDeleteConfirmTitle => 'Delete chats';

  @override
  String get conversationTabDeleteConfirmContent =>
      'Delete the selected chats? This can\'t be undone.';

  @override
  String get conversationTilePlaceholder => 'Start a conversation';

  @override
  String get createTabPlotLabel => 'Plots';

  @override
  String get createTabLorebookLabel => 'Lorebooks';

  @override
  String get createTabNoLorebooksYet =>
      'You haven\'t created any lorebooks yet';

  @override
  String get createTabLorebookNote1 =>
      '• Chat count is the total of all conversations across plots linked to this lorebook.';

  @override
  String get createTabLorebookNote2 =>
      '• Editing or deleting a lorebook applies instantly to every linked plot. Please double-check before making changes.';

  @override
  String lorebookTileStats(Object count, Object linked) {
    return '$count chats · $linked linked plots';
  }

  @override
  String get createTabImportButton => 'Import';

  @override
  String get createTabImportSheetTitle => 'Import a SillyTavern card';

  @override
  String get createTabImportFromFileTitle => 'Import from file (PNG/JSON)';

  @override
  String get createTabImportFromFileSubtitle =>
      'Choose a SillyTavern character card file';

  @override
  String get createTabImportFromUrlTitle => 'Import from a link (URL)';

  @override
  String get createTabImportFromUrlSubtitle =>
      'Paste a card file link or site URL';

  @override
  String get createTabImportFromPlotDataTitle =>
      'Import from native format (.mzplot)';

  @override
  String get createTabImportFromPlotDataSubtitle =>
      'Loads the whole plot including images (chat history excluded)';

  @override
  String get createTabImportUrlDialogTitle => 'Import from a link';

  @override
  String get createTabImportConfirmButton => 'Import';

  @override
  String get createTabNoIntroWarning =>
      'This card has no opening message, so the intro tab was left blank. Please write one yourself in the \"Intro\" tab.';

  @override
  String createTabImportFailureMessage(Object error) {
    return 'Failed to import: $error';
  }

  @override
  String get createTabCreateButton => 'Create';

  @override
  String get createTabPlotTypeFilterAll => 'All';

  @override
  String get createTabPlotTypeFilterStoryChat => 'Story Chat';

  @override
  String get createTabPlotTypeFilterVisualNovel => 'Visual Novel';

  @override
  String get createTabPlotTypeChooserTitle => 'Plot';

  @override
  String get createTabPlotTypeStoryChatTitle => 'Story Chat';

  @override
  String get createTabPlotTypeStoryChatSubtitle => 'Roleplay in chat bubbles';

  @override
  String get createTabPlotTypeVisualNovelTitle => 'Visual Novel';

  @override
  String get createTabPlotTypeVisualNovelSubtitle =>
      'A story told with background and character art';

  @override
  String get createTabEditPlotMenuItem => 'Edit plot';

  @override
  String get createTabDeleteLorebookConfirmTitle => 'Delete this lorebook?';

  @override
  String get createTabDeleteLorebookConfirmContent =>
      'This will apply instantly to every linked plot.';

  @override
  String get createTabDeletePlotConfirmTitle => 'Delete this plot?';

  @override
  String get createTabDeletePlotConfirmContent =>
      'The plot and its conversations can\'t be recovered once deleted.';

  @override
  String get chatDefaultUserName => 'User';

  @override
  String get chatDefaultCharacterName => 'Character';

  @override
  String get chatSelectPresetFirstMessage => 'Please choose an AI preset first';

  @override
  String get chatReasoningInProgressLabel => 'Thinking...';

  @override
  String chatGenerateFailureMessage(Object error) {
    return 'Failed to generate AI reply: $error';
  }

  @override
  String get chatGeneratingIndicator => 'Generating reply...';

  @override
  String get chatReviseDialogTitle => 'Revise with AI';

  @override
  String get chatReviseDialogHint =>
      'Tell it how to change this (e.g. make it shorter)';

  @override
  String get chatReviseConfirmButton => 'Revise';

  @override
  String get chatDrawerStartFreshTitle => 'Start fresh';

  @override
  String get chatDrawerStartFreshSubtitle =>
      'Save the current chat and start over';

  @override
  String get chatDrawerResumeTitle => 'Resume';

  @override
  String get chatDrawerDeleteTitle => 'Delete chat';

  @override
  String get chatDrawerProfileTitle => 'Chat profile';

  @override
  String get chatDrawerChoicesTitle => 'Choices';

  @override
  String get chatDrawerChoicesDisabled => 'Off';

  @override
  String get chatDrawerMemoryTitle => 'View memory';

  @override
  String get chatMemorySheetTitle => 'Previous conversation summary';

  @override
  String get chatMemoryEmptyMessage =>
      'No summarized memory yet. It\'s created automatically as the chat gets longer.';

  @override
  String get chatDrawerExitButton => 'Leave chat room';

  @override
  String get chatDisclaimerBanner => 'All replies are AI-generated content';

  @override
  String get chatInputHint => 'Type a message';

  @override
  String get chatModelSheetTitle => 'Choose AI model';

  @override
  String get chatModelSheetDescription =>
      'The chat runs on the selected preset\'s settings. You can manage presets from My Page.';

  @override
  String get chatModelSheetPresetSettingsLink => 'Preset settings';

  @override
  String get chatModelSheetNoPresets => 'You haven\'t created any presets yet';

  @override
  String get chatPresetSelectDefault => 'Choose a preset';

  @override
  String get chatSheetStartFreshFromHere => 'Start fresh from here';

  @override
  String get chatProfileSheetTitle => 'My chat profiles';

  @override
  String get chatProfileSheetAddButton => 'Add chat profile';

  @override
  String get chatSuggestSheetTitle => 'Suggested replies';

  @override
  String get chatSuggestUseHint =>
      'Tap to fill the input, or tap the arrow to send right away.';

  @override
  String chatSuggestFailureMessage(Object error) {
    return 'Failed to generate suggestions: $error';
  }

  @override
  String get chatSuggestEmptyMessage =>
      'Couldn\'t come up with any suggestions.';

  @override
  String chatSnapshotFailureMessage(Object error) {
    return 'Failed to generate snapshot: $error';
  }

  @override
  String get chatSnapshotNotConfiguredMessage =>
      'Set up an image generation API key first, in My Page > Snapshot settings.';

  @override
  String get characterDetailExportMenuItem => 'Export';

  @override
  String get characterDetailContinueChatButton => 'Chat';

  @override
  String get characterDetailCharacterSectionTitle => 'Character';

  @override
  String get characterDetailIntroSectionTitle => 'Intro';

  @override
  String get characterDetailIntroNarratorLabel => 'Narration';

  @override
  String get characterDetailIntroUserLabel => 'Me';

  @override
  String get characterDetailIntroImageLabel => 'Image';

  @override
  String get plotEditTabPrompt => 'Prompt';

  @override
  String get plotEditTabLorebook => 'Lorebook';

  @override
  String get plotEditTabAbout => 'About';

  @override
  String plotEditDefaultCharacterName(Object index) {
    return 'Character $index';
  }

  @override
  String get plotEditAppBarTitle => 'Plot';

  @override
  String get plotEditExportCardMenuItem => 'Export as SillyTavern card';

  @override
  String get plotEditExportDataMenuItem => 'Export in native format (all data)';

  @override
  String get plotEditSaveButtonEdit => 'Save';

  @override
  String get plotEditSaveButtonCreate => 'Create';

  @override
  String get plotEditExportSuccessMessage => 'Exported as a SillyTavern card.';

  @override
  String get plotEditExportDataSuccessMessage =>
      'Exported in native format (.mzplot).';

  @override
  String plotEditExportFailureMessage(Object error) {
    return 'Failed to export: $error';
  }

  @override
  String plotEditCharCountLabel(Object count) {
    return '$count chars';
  }

  @override
  String get plotEditBasicSettingsTitle => 'Basic settings';

  @override
  String get plotEditTitleFieldLabel => 'Title';

  @override
  String get plotEditDescriptionFieldLabel => 'Description';

  @override
  String get plotEditAddCharacterButton => 'Add character';

  @override
  String get plotEditRepresentativeBadge => 'Main';

  @override
  String get plotEditCharacterImagePlaceholder => 'Character image';

  @override
  String get plotEditNameFieldLabel => 'Name';

  @override
  String get plotEditLorebookSavePlotFirst =>
      'Save the plot first to connect a lorebook.\nEnter the title/characters in the Prompt tab and tap the save button above.';

  @override
  String get plotEditLorebookConnectTitle => 'Connect a lorebook';

  @override
  String get plotEditLorebookConnectDescription =>
      'Whenever a keyword registered in the lorebook is mentioned,\nits content is sent to the AI';

  @override
  String plotEditLorebookConnectButton(Object linked) {
    return 'Connect lorebook ($linked)';
  }

  @override
  String get plotEditIntroHintNarrator => '*Describe the situation*';

  @override
  String get plotEditIntroHintUser => 'Type the user\'s message';

  @override
  String plotEditIntroHintCharacter(Object name) {
    return 'Type $name\'s line';
  }

  @override
  String get plotEditEditContentDialogTitle => 'Edit content';

  @override
  String get plotEditIntroSavePlotFirst =>
      'Save the plot first to write an intro.\nEnter the title/characters in the Prompt tab and tap the save button above.';

  @override
  String get plotEditIntroAiGenerateButton => 'Generate with AI';

  @override
  String get plotEditIntroFirstSceneTitle => 'Create the opening scene';

  @override
  String get plotEditIntroEmptyMessage =>
      'No intro written yet. Add the first line in the input box below.';

  @override
  String get plotEditProfileMarkerLabel => 'Chat profile picked here';

  @override
  String get plotProfileSectionTitle =>
      'Create a conversation profile for the playing user';

  @override
  String get plotProfileSectionDescription =>
      'These profiles are only used for this plot. There\'s no limit on how many you can make.';

  @override
  String get plotProfileSavePlotFirst =>
      'Save the plot first to create conversation profiles.\nEnter a title/character on the Prompt tab and tap the save button above.';

  @override
  String get plotProfileAddButton => 'Add conversation profile';

  @override
  String get plotProfileUseGlobalNameLabel => 'Use the playing user\'s name';

  @override
  String plotProfileUseGlobalNameDescription(String name) {
    return 'When checked, this uses your My Page default profile\'s name ($name)';
  }

  @override
  String get plotProfileShortIntroLabel => 'Short intro';

  @override
  String get plotProfileShortIntroDescription =>
      'A one-line blurb shown on the card. Not sent to the AI.';

  @override
  String get plotProfileDescriptionLabel => 'Description';

  @override
  String get plotProfileDescriptionHint =>
      'Write specific details like when making a character.\nE.g. 18 years old, 181cm tall, handsome and top of the class, popular with everyone';

  @override
  String get plotProfilePickerTitle => 'Choose a profile';

  @override
  String get plotProfilePickerSwipeHint =>
      'Swipe sideways to see other profiles';

  @override
  String get plotProfilePickerSelectButton => 'Select';

  @override
  String get plotProfilePickerListTitle => 'Choose a profile';

  @override
  String get plotEditAddImageTooltip => 'Add image (not sent to the AI)';

  @override
  String get plotEditComposerNarrator => 'Narrator';

  @override
  String get plotEditAddHashtagDialogTitle => 'Add hashtag';

  @override
  String get plotEditHashtagHint => 'Enter without the #';

  @override
  String get plotEditCoverTitle => 'Cover';

  @override
  String get plotEditCoverImagePlaceholder => 'Cover image';

  @override
  String get plotEditShortIntroLabel => 'Short intro';

  @override
  String get plotEditShortIntroHint =>
      'Write a short intro to show alongside the title';

  @override
  String get plotEditHashtagsLabel => 'Hashtags';

  @override
  String plotEditHashtagAddButton(Object count) {
    return 'Add $count/10';
  }

  @override
  String get plotEditAboutSectionTitle => 'About';

  @override
  String get plotEditAboutSectionDescription =>
      'Add content and images to show on the detail page.\nThis isn\'t sent to the AI.';

  @override
  String get plotEditAboutFieldHint =>
      'Write content to show on the detail page.\nThis isn\'t sent to the AI.';

  @override
  String get aiPresetScreenDescription =>
      'Create and manage the AI presets used in chats.';

  @override
  String get aiPresetScreenAddButton => 'Add preset';

  @override
  String get aiPresetEditTitleEdit => 'Edit preset';

  @override
  String get aiPresetEditTitleCreate => 'Add preset';

  @override
  String get aiPresetNameHint => 'e.g. Default style';

  @override
  String get aiPresetDescHint => 'Describe this preset in one line';

  @override
  String get aiPresetBaseUrlHint => 'e.g. https://api.openai.com/v1';

  @override
  String get aiPresetModelNameLabel => 'Model name';

  @override
  String get aiPresetModelNameHint => 'e.g. gpt-4o-mini, claude-sonnet-5';

  @override
  String get aiPresetWalletWarning => 'Your wallet is screaming!';

  @override
  String get aiPresetApiKeyLabel => 'API key';

  @override
  String get aiPresetApiKeyStorageNote => 'Stored securely on this device only';

  @override
  String get aiPresetApiKeyHint => 'Enter your own API key';

  @override
  String get aiPresetApiKeyGuideButton => 'Get an API key';

  @override
  String get apiKeyGuideDialogTitle => 'Getting an API key';

  @override
  String get apiKeyGuideOpenButton => 'Open';

  @override
  String get apiKeyGuideOpenRouterDescription =>
      'A router service that lets you access many models with one API key.';

  @override
  String get apiKeyGuideFeatherlessDescription =>
      'Flat-rate access to open-source models, close to unlimited usage.';

  @override
  String get apiKeyGuideFeatherlessReferralNote =>
      'Sign up with this link for \$10 off your first month.';

  @override
  String get apiKeyGuideAtlasCloudDescription =>
      'Pay-as-you-go access to a range of models.';

  @override
  String get apiKeyGuideAtlasCloudReferralNote =>
      'Sign up with this link for an extra \$5 in credit.';

  @override
  String get apiKeyGuideNanoGptDescription =>
      'ChatGPT, Claude, Gemini and hundreds more AI models in one place. Pay as you go, stay private, and build with an OpenAI-compatible API.';

  @override
  String get aiPresetAdvancedSettingsTitle => 'Advanced settings';

  @override
  String get aiPresetAdvancedSettingsDescription =>
      'All optional. Leave blank to omit from requests.';

  @override
  String get aiPresetTemperatureHint => 'e.g. 1.0';

  @override
  String get aiPresetTopKHint => 'e.g. 40';

  @override
  String get aiPresetMaxTokensHint => 'e.g. 1024';

  @override
  String get aiPresetContextLengthHint => 'How many recent messages to include';

  @override
  String get aiPresetAdditionalPromptLabel => 'Additional system prompt';

  @override
  String get aiPresetAdditionalPromptHint =>
      'Instructions to append after the base prompt (optional)';

  @override
  String get aiPresetSaveButton => 'Save';

  @override
  String get aiPresetDefaultSectionTitle => 'Default preset';

  @override
  String get aiPresetApplyDefaultLabel => 'Use as default for new chats/games';

  @override
  String get aiPresetApplyDefaultDescription =>
      'Any chat or game that hasn\'t been assigned a preset will use this one. You can still switch presets mid-chat.';

  @override
  String get aiPresetReasoningEffortLabel => 'Reasoning effort';

  @override
  String get aiPresetReasoningEffortDescription =>
      'How deeply a reasoning model should think before answering. Local models get thinking mode turned on; remote models only apply this if they support it.';

  @override
  String get aiPresetReasoningEffortOff => 'Off';

  @override
  String get aiPresetReasoningEffortLow => 'Low';

  @override
  String get aiPresetReasoningEffortMedium => 'Medium';

  @override
  String get aiPresetReasoningEffortHigh => 'High';

  @override
  String get aiPresetAdvancedMenuTitle => 'Advanced options';

  @override
  String get aiPresetAdvancedMenuDescription =>
      'Tune Top K, Top P, penalties, reasoning, and retries here. All optional.';

  @override
  String get aiPresetTopPLabel => 'Top P';

  @override
  String get aiPresetTopPHint => 'e.g. 1.0';

  @override
  String get aiPresetFrequencyPenaltyLabel => 'Frequency Penalty';

  @override
  String get aiPresetFrequencyPenaltyHint => 'e.g. 0.0';

  @override
  String get aiPresetPresencePenaltyLabel => 'Presence Penalty';

  @override
  String get aiPresetPresencePenaltyHint => 'e.g. 0.0';

  @override
  String get aiPresetSamplingDescription =>
      'Top P is sent in the 0–1 range, penalties in the -2–2 range. Leave blank to omit from requests.';

  @override
  String get aiPresetReasoningPrefillLabel => 'Reasoning Prefill';

  @override
  String get aiPresetReasoningPrefillDescription =>
      'For models like Kimi K3 that steer reasoning with an assistant prefill. When on, the text below is appended as an assistant message at the end of the request.';

  @override
  String get aiPresetReasoningPrefillHint =>
      'e.g. <think>\n(leave empty to send without a prefill)';

  @override
  String get aiPresetHideReasoningLabel => 'Hide reasoning';

  @override
  String get aiPresetHideReasoningDescription =>
      'Only matters for models that expose their reasoning. When on, the thinking process isn\'t shown while generating.';

  @override
  String get aiPresetAutoRetryOnRefusalLabel => 'Auto-retry on refusal';

  @override
  String get aiPresetAutoRetryOnRefusalDescription =>
      'If the model seems to refuse the request (e.g. safety filter), discard it and generate again, up to the count below.';

  @override
  String get aiPresetRefusalMaxRetriesLabel => 'Max retries';

  @override
  String get aiPresetFetchModelsButton => 'Fetch model list';

  @override
  String get aiPresetFetchModelsLoading => 'Fetching...';

  @override
  String get aiPresetFetchModelsHint =>
      'Fetches the list from the base URL\'s /models endpoint for name autocomplete and reasoning support hints.';

  @override
  String aiPresetFetchModelsSuccess(Object count) {
    return 'Fetched $count models.';
  }

  @override
  String aiPresetFetchModelsFailure(Object error) {
    return 'Couldn\'t fetch the model list: $error';
  }

  @override
  String get aiPresetReasoningSupported =>
      'This model looks like it supports reasoning parameters.';

  @override
  String get aiPresetReasoningUnsupported =>
      'This model doesn\'t look like it supports reasoning parameters.';

  @override
  String get aiPresetReasoningUnknown =>
      'Can\'t tell whether this model supports reasoning.';

  @override
  String get aiPresetEndpointFormatLabel => 'Endpoint format';

  @override
  String get aiPresetEndpointFormatDescription =>
      'Uses the request/response parser matching the selected format.';

  @override
  String get aiPresetEndpointFormatOpenAi => 'OpenAI-compatible';

  @override
  String get aiPresetEndpointFormatAnthropic => 'Anthropic';

  @override
  String get aiPresetSupportsVisionLabel =>
      'Supports image recognition (vision)';

  @override
  String get aiPresetSupportsVisionDescription =>
      'When on, ZedTalk sends attached images to this preset\'s model. Only enable it for models that actually understand images.';

  @override
  String get aiPresetOpenRouterSectionTitle => 'OpenRouter-only options';

  @override
  String get aiPresetOpenRouterSectionDescription =>
      'Only applies when the base URL is openrouter.ai.';

  @override
  String get aiPresetOpenRouterZdrOnlyLabel => 'ZDR providers only';

  @override
  String get aiPresetOpenRouterZdrOnlyDescription =>
      'Route only to providers with Zero Data Retention.';

  @override
  String get aiPresetOpenRouterExcludeChinaLabel => 'Exclude Chinese providers';

  @override
  String get aiPresetOpenRouterExcludeChinaDescription =>
      'Exclude China-based providers (e.g. Alibaba) from routing.';

  @override
  String get aiPresetOpenRouterExcludeTrainingLabel =>
      'Exclude training-data providers';

  @override
  String get aiPresetOpenRouterExcludeTrainingDescription =>
      'Exclude providers that may use request data for training.';

  @override
  String get lorebookConnectTitle => 'Connect lorebook';

  @override
  String get lorebookConnectNoneButton => 'Not connected';

  @override
  String lorebookConnectConfirmButton(Object count) {
    return 'Connect ($count)';
  }

  @override
  String get lorebookDetailDeletedMessage => 'This lorebook has been deleted';

  @override
  String get lorebookInfoTabLabel => 'Lore info';

  @override
  String get lorebookLinkedPlotsTabLabel => 'Linked plots';

  @override
  String get lorebookPlotConnectTabLabel => 'Connect plots';

  @override
  String get lorebookDetailEditMenuItem => 'Edit lorebook';

  @override
  String get lorebookDetailNoEntriesMessage => 'No entries written yet';

  @override
  String get lorebookDetailNoLinkedPlotsMessage => 'No linked plots';

  @override
  String get lorebookEditAppBarTitle => 'Lorebook';

  @override
  String get lorebookEditSaveButtonCreate => 'Create';

  @override
  String get lorebookEditSaveFirstMessage =>
      'Create the lorebook first to connect plots.';

  @override
  String get lorebookEditIntroDescription =>
      'The intro isn\'t sent to the AI.\nUse it to help manage the lorebook.';

  @override
  String get lorebookEditTitleFieldLabel => 'Lorebook title';

  @override
  String get lorebookEditEntriesSectionTitle => 'Entries';

  @override
  String get lorebookEditAddEntryButton => 'Add entry';

  @override
  String lorebookEditEntryCardTitle(Object index) {
    return 'Entry $index';
  }

  @override
  String get lorebookEditEntryTitleHint => 'Enter a title';

  @override
  String get lorebookEditKeywordsLabel => 'Keywords';

  @override
  String get lorebookEditKeywordsHint =>
      'Separate keywords with commas.\nWhenever one is mentioned, the content below is sent to the AI.';

  @override
  String get lorebookEditContentLabel => 'Content';

  @override
  String get lorebookEditContentHint =>
      'Enter the content to send to the AI when a keyword is mentioned.';

  @override
  String get lorebookEditConnectPlotsTitle => 'Connect plots';

  @override
  String get lorebookEditConnectPlotsDescription =>
      'Once connected, the lorebook\'s world info\nis sent to the AI whenever a keyword is mentioned';

  @override
  String lorebookConnectButtonWithCount(Object count) {
    return 'Connect ($count)';
  }

  @override
  String get profileEditNameDescription =>
      'This is what characters will call me';

  @override
  String get profileEditDescriptionLabel => 'Description (optional)';

  @override
  String get profileEditVnStandingImageLabel => 'Visual novel standing image';

  @override
  String get profileEditVnStandingImageDescription =>
      'The full-body image shown when I speak in a visual novel that has no playable character';

  @override
  String get profileEditVnStandingImageSelectButton => 'Choose image';

  @override
  String get profileEditVnStandingImageClearButton => 'Clear';

  @override
  String get profileExportButton => 'Export as dedicated format';

  @override
  String get profileExportSuccessMessage =>
      'Exported the conversation profile.';

  @override
  String profileExportFailureMessage(Object error) {
    return 'Export failed: $error';
  }

  @override
  String get profileImportButton => 'Import from dedicated format';

  @override
  String get profileImportSuccessMessage =>
      'Imported the conversation profile.';

  @override
  String profileImportFailureMessage(Object error) {
    return 'Import failed: $error';
  }

  @override
  String get profileEditScopeSectionTitle => 'Applies to';

  @override
  String get profileEditDefaultSectionTitle => 'Default chat profile';

  @override
  String get profileEditApplyDefaultTitle => 'Apply this profile to new chats';

  @override
  String get profileEditApplyDefaultDescription =>
      'You can switch profiles mid-chat';

  @override
  String get resumeNoSavedConversations => 'No saved conversations';

  @override
  String get resumeJustNow => 'Just now';

  @override
  String resumeMinutesAgo(Object count) {
    return '$count min ago';
  }

  @override
  String resumeHoursAgo(Object count) {
    return '$count hr ago';
  }

  @override
  String resumeDaysAgo(Object count) {
    return '$count d ago';
  }

  @override
  String resumeSavedAtLabel(Object date) {
    return 'Chat saved at $date';
  }

  @override
  String get resumeNoSavedMessage => 'No saved messages';

  @override
  String get tokenUsageTitle => 'Token usage history';

  @override
  String get tokenUsageDeleteAllButton => 'Delete all';

  @override
  String get tokenUsageDeleteAllConfirmTitle => 'Delete all history?';

  @override
  String get tokenUsageDeleteAllConfirmContent => 'This cannot be undone.';

  @override
  String get tokenUsageEmptyMessage => 'No usage history yet';

  @override
  String tokenUsageProviderLabel(Object provider, Object presetName) {
    return 'Provider: $provider · $presetName';
  }

  @override
  String tokenUsageBreakdown(Object prompt, Object completion, Object total) {
    return 'In $prompt · Out $completion · Total $total';
  }

  @override
  String get startFreshDialogTitle => 'Start this chat over?';

  @override
  String get startFreshDialogDescription =>
      'Saved chats can always be resumed later\nfrom \"Resume\"';

  @override
  String get startFreshDialogSaveCheckbox => 'Save the current chat';

  @override
  String get startFreshFromHereDialogTitle => 'Start over from here?';

  @override
  String get startFreshFromHereDialogDescription =>
      'The existing chat can always be resumed later\nfrom \"Resume\"';

  @override
  String get systemPromptButtonLabel => 'System prompt settings';

  @override
  String get systemPromptWarning =>
      'Please only edit this if truly necessary. Editing it incorrectly can make the AI\'s replies behave strangely.';

  @override
  String get systemPromptPlaceholderHintTitle => 'Available placeholders';

  @override
  String get systemPromptPlaceholderHintBody =>
      'Wrap any of these names in double curly braces to have them replaced with real values: plot_title, plot_description, characters_block, example_character_name, user_profile_name, lore_block, extra_block\nDon\'\'t remove the \"user\" token, though — the AI needs to leave that one as-is in its replies.';

  @override
  String get systemPromptResetButton => 'Reset to default';

  @override
  String get systemPromptResetConfirmTitle => 'Reset to default?';

  @override
  String get systemPromptResetConfirmContent =>
      'Your current edits will be discarded and the default system prompt will be restored.';

  @override
  String get systemPromptSavedMessage => 'Saved.';

  @override
  String get systemPromptResetDoneMessage => 'Reset to default.';

  @override
  String get snapshotSettingsTitle => 'Snapshot settings';

  @override
  String get snapshotSettingsDescription =>
      'When you tap snapshot in a chat, the AI summarizes the current scene and generates an image using the endpoint set up below.';

  @override
  String get snapshotSettingsProviderLabel => 'Image generation endpoint';

  @override
  String get snapshotSettingsApiKeyLabel => 'API key';

  @override
  String get snapshotSettingsApiKeyHint =>
      'Enter the API key for the endpoint you chose';

  @override
  String get snapshotSettingsModelNameLabel => 'Image model name';

  @override
  String get snapshotSettingsModelNameHint =>
      'e.g. google/gemini-2.5-flash-image';

  @override
  String get snapshotSettingsSaveButton => 'Save';

  @override
  String get snapshotSettingsSavedMessage => 'Saved.';

  @override
  String get createTabAiGenerateButton => 'Generate with AI';

  @override
  String get plotAiGenerateTitle => 'Generate plot with AI';

  @override
  String get plotAiGeneratePresetLabel => 'AI preset to use';

  @override
  String get plotAiGeneratePresetEmptyHint =>
      'Create an AI preset in Preferences > AI settings first.';

  @override
  String get plotAiGeneratePlotTypeLabel => 'Plot type';

  @override
  String get plotAiGeneratePlotTypeStoryChat => 'Story Chat';

  @override
  String get plotAiGeneratePlotTypeVisualNovel => 'Visual Novel';

  @override
  String get plotAiGeneratePromptLabel => 'What plot do you want to make?';

  @override
  String get plotAiGeneratePromptHint =>
      'Describe the genre, setting, characters, etc. freely';

  @override
  String get plotAiGenerateWebSearchLabel =>
      'Look up references via web search';

  @override
  String get plotAiGenerateWebSearchUnsupportedHint =>
      'The selected preset doesn\'t support native web search (only OpenRouter or OpenAI-family endpoints do).';

  @override
  String get plotAiGenerateLoreLengthLabel => 'Lore length';

  @override
  String get plotAiGenerateLoreLengthShort => 'Short';

  @override
  String get plotAiGenerateLoreLengthMedium => 'Medium';

  @override
  String get plotAiGenerateLoreLengthLong => 'Long';

  @override
  String get plotAiGenerateAccuracyLabel => 'Accuracy';

  @override
  String get plotAiGenerateAccuracyAccurate => 'Accurate';

  @override
  String get plotAiGenerateAccuracyMixed => 'Mixed';

  @override
  String get plotAiGenerateSubmitButton => 'Generate';

  @override
  String get plotAiGeneratePromptEmptyMessage =>
      'Describe what plot you want first.';

  @override
  String plotAiGenerateFailureMessage(Object error) {
    return 'Failed to generate plot: $error';
  }

  @override
  String get plotAiGenerateGeneratingMessage => 'AI is generating the plot...';

  @override
  String get lanSyncSectionTitle => 'LAN sync';

  @override
  String get lanSyncScreenTitle => 'LAN sync';

  @override
  String get lanSyncExportSectionTitle => 'Export from this device';

  @override
  String get lanSyncExportSectionDescription =>
      'Connect from another device on the same Wi-Fi/LAN using the info below to pull all data.';

  @override
  String get lanSyncStartHostButton => 'Start waiting for connection';

  @override
  String get lanSyncStopHostButton => 'Stop';

  @override
  String get lanSyncWaitingMessage =>
      'Waiting for another device to connect...';

  @override
  String get lanSyncAddressLabel => 'Address';

  @override
  String get lanSyncPortLabel => 'Port';

  @override
  String get lanSyncPinLabel => 'PIN';

  @override
  String get lanSyncExportedMessage => 'Transfer complete.';

  @override
  String lanSyncExportFailedMessage(Object error) {
    return 'Transfer failed: $error';
  }

  @override
  String get lanSyncNoAddressWarning =>
      'Couldn\'t find a LAN address on this device. Check your Wi-Fi connection.';

  @override
  String get lanSyncImportSectionTitle => 'Import from another device';

  @override
  String get lanSyncImportSectionDescription =>
      'Enter the address/port/PIN shown on the exporting device\'s screen.';

  @override
  String get lanSyncHostFieldLabel => 'Address (IP)';

  @override
  String get lanSyncPortFieldLabel => 'Port';

  @override
  String get lanSyncPinFieldLabel => 'PIN';

  @override
  String get lanSyncImportButton => 'Import';

  @override
  String get lanSyncImportConfirmTitle => 'Replace all data';

  @override
  String get lanSyncImportConfirmContent =>
      'This overwrites all data on this device with what\'s received. This can\'t be undone.';

  @override
  String lanSyncImportFailedMessage(Object error) {
    return 'Import failed: $error';
  }

  @override
  String createTabSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get createTabDeleteSelectedConfirmTitle => 'Delete plots';

  @override
  String get createTabDeleteSelectedConfirmContent =>
      'Delete the selected plots? This can\'t be undone.';

  @override
  String get createTabExportPackageButton => 'Export as package (.mzpack)';

  @override
  String createTabExportPackageSuccessMessage(int count) {
    return 'Exported $count plots.';
  }

  @override
  String createTabExportPackageFailureMessage(Object error) {
    return 'Failed to export: $error';
  }

  @override
  String get createTabImportFromPackageTitle =>
      'Import from plot package (.mzpack)';

  @override
  String get createTabImportFromPackageSubtitle =>
      'Import multiple plots at once';

  @override
  String createTabImportPackageSuccessMessage(int count) {
    return 'Imported $count plots.';
  }

  @override
  String get conversationTabTalkLabel => 'Talk';

  @override
  String get characterDetailTalkButton => 'ZedTalk';

  @override
  String get talkListEmpty => 'No ZedTalk chats yet';

  @override
  String get talkAttachmentSheetTitle => 'Attach';

  @override
  String get talkAttachmentImageOption => 'Image';

  @override
  String get talkAttachmentVideoOption => 'Video';

  @override
  String get talkAttachmentDocumentOption => 'Document';

  @override
  String get talkVisionUnsupportedNote =>
      'This preset doesn\'t support image recognition, so the attached image won\'t be sent to the AI.';

  @override
  String get talkPresetSheetTitle => 'AI preset to use';

  @override
  String get talkNoPresetMessage => 'Choose an AI preset first.';

  @override
  String get talkDeleteConfirmTitle => 'Delete chats';

  @override
  String get talkDeleteConfirmContent =>
      'Delete the selected ZedTalk chats? This can\'t be undone.';

  @override
  String get talkCharacterPickerTitle => 'Choose who to talk to';

  @override
  String get talkDrawerStartFreshTitle => 'Start fresh';

  @override
  String get talkDrawerStartFreshSubtitle => 'Create a new chat room';

  @override
  String get talkDrawerResumeTitle => 'Other chat rooms';

  @override
  String get talkDrawerDeleteTitle => 'Delete chat room';

  @override
  String get talkDrawerProfileTitle => 'Chat profile';

  @override
  String get talkDrawerChoicesTitle => 'Choices';

  @override
  String get talkDrawerExitButton => 'Leave chat room';

  @override
  String get talkResumeSheetTitle => 'Other chat rooms';

  @override
  String get talkResumeSheetEmpty => 'No other chat rooms for this plot';

  @override
  String get talkSheetStartFreshFromHere => 'Start fresh from here';

  @override
  String get talkEditMessageTitle => 'Edit message';

  @override
  String get lorebookImportButtonTooltip =>
      'Import (SillyTavern World Info / JanitorAI)';

  @override
  String get lorebookExportButtonTooltip => 'Export as SillyTavern World Info';

  @override
  String lorebookImportSuccessMessage(Object count) {
    return 'Loaded $count entries. Tap Save to actually apply them.';
  }

  @override
  String lorebookImportFailureMessage(Object error) {
    return 'Import failed: $error';
  }

  @override
  String get lorebookExportSuccessMessage => 'Exported as World Info JSON.';

  @override
  String lorebookExportFailureMessage(Object error) {
    return 'Export failed: $error';
  }

  @override
  String get createTabImportTargetSheetTitle => 'Choose where to import into';

  @override
  String get createTabImportTargetNewPlot => 'Create as a new plot';

  @override
  String get createTabImportLorebookTargetSheetTitle =>
      'How should the lorebook be added?';

  @override
  String get createTabImportLorebookTargetNew => 'Create a new lorebook';

  @override
  String get myPageSummarySettingsButton =>
      'Summary (long-term memory) settings';

  @override
  String get summarySettingsTitle => 'Summary (long-term memory) settings';

  @override
  String get summarySettingsDescription =>
      'If an AI preset has a context length (a cap on recent messages) set, older messages beyond that range are automatically summarized and included in the system prompt. Here you can turn this off, or customize the summary prompt and which preset generates it.';

  @override
  String get summarySettingsEnabledLabel => 'Enable long-term memory summary';

  @override
  String get summarySettingsPromptLabel => 'Summary prompt';

  @override
  String get summarySettingsPromptHint =>
      'Leave empty to use the default prompt';

  @override
  String get summarySettingsPresetLabel => 'Preset used for summarizing';

  @override
  String get summarySettingsPresetDefaultOption =>
      'Use the same preset as the chat';

  @override
  String get summarySettingsSaveButton => 'Save';

  @override
  String get summarySettingsSavedMessage => 'Saved.';

  @override
  String get vnEditAppBarTitleCreate => 'Create visual novel';

  @override
  String get vnEditAppBarTitleEdit => 'Edit visual novel';

  @override
  String get vnEditSaveButtonCreate => 'Create';

  @override
  String get vnEditSaveButtonEdit => 'Save';

  @override
  String get vnEditSavedMessage => 'Saved';

  @override
  String get vnEditTitleRequiredMessage => 'Please enter a title';

  @override
  String get vnEditTabContents => 'Contents';

  @override
  String get vnEditTabInfo => 'About';

  @override
  String get vnEditTabPlaySettings => 'Play settings';

  @override
  String get vnEditTitleFieldLabel => 'Title';

  @override
  String get vnEditTitleFieldHint => 'Enter the plot\'s title';

  @override
  String vnEditCharCountLabel(int count) {
    return '$count chars';
  }

  @override
  String get vnEditWorldviewLabel => 'Worldview';

  @override
  String get vnEditWorldviewHint => 'Write your own original worldview';

  @override
  String get vnEditHashtagsLabel => 'Hashtags';

  @override
  String vnEditHashtagAddButton(int count) {
    return 'Add $count/10';
  }

  @override
  String get vnEditAddHashtagDialogTitle => 'Add hashtag';

  @override
  String get vnEditHashtagHint => 'Enter without the #';

  @override
  String get vnEditCharactersSectionTitle => 'Characters';

  @override
  String get vnEditCharactersEmptyMessage =>
      'Add characters to help lead the plot';

  @override
  String get vnEditAddCharacterButton => 'Add new character';

  @override
  String get vnEditPlayableSectionTitle => 'Playable characters';

  @override
  String get vnEditPlayableEmptyMessage =>
      'Create protagonists players can choose from';

  @override
  String get vnEditSelectExistingCharacterButton => 'Select from characters';

  @override
  String get vnEditSelectExistingCharacterDialogTitle =>
      'Select from characters';

  @override
  String get vnEditSelectExistingCharacterEmptyMessage =>
      'No characters available to select';

  @override
  String get vnEditBackgroundsSectionTitle => 'Backgrounds';

  @override
  String get vnEditBackgroundsEmptyMessage =>
      'Create backgrounds to boost immersion';

  @override
  String get vnEditAddBackgroundButton => 'Add new background';

  @override
  String get vnEditAddBackgroundDialogTitle => 'Add new background';

  @override
  String get vnEditEditBackgroundDialogTitle => 'Edit background';

  @override
  String get vnEditBackgroundImageLabel => 'Background image';

  @override
  String get vnEditBackgroundTitleLabel => 'Title';

  @override
  String get vnEditBackgroundTitleHint => 'e.g. School classroom_day';

  @override
  String get vnEditSavePlotFirstMessage =>
      'Enter a title and worldview, then tap Save above';

  @override
  String get vnEditDeleteCharacterConfirmMessage =>
      'Delete this character? Its expression images will be deleted too.';

  @override
  String get vnEditDeleteBackgroundConfirmMessage => 'Delete this background?';

  @override
  String get vnEditCharacterFormTitleCreate => 'New character';

  @override
  String get vnEditCharacterFormTitleEdit => 'Edit character';

  @override
  String get vnEditCharacterNameLabel => 'Name';

  @override
  String get vnEditCharacterNameHint => 'Enter a name';

  @override
  String get vnEditCharacterShortDescLabel => 'Short description';

  @override
  String get vnEditCharacterShortDescHint =>
      'Write a short intro capturing the character\'s traits';

  @override
  String get vnEditCharacterPersonaLabel => 'Persona';

  @override
  String get vnEditCharacterPersonaHint =>
      'Write traits like speech style, personality, and habits for the AI to reference';

  @override
  String get vnEditCharacterImageLabel => 'Character image';

  @override
  String get vnEditCharacterImagePlaceholder => 'Add full-body image';

  @override
  String get vnEditSpritePlacementSectionTitle => 'Character placement';

  @override
  String get vnEditSpritePlacementPreviewEmptyMessage =>
      'Add a character image to preview';

  @override
  String vnEditSpriteScaleLabel(String scale) {
    return 'Scale ${scale}x';
  }

  @override
  String get vnEditSpriteOffsetXLabel => 'Horizontal position';

  @override
  String get vnEditSpriteOffsetYLabel => 'Vertical position';

  @override
  String get vnEditExpressionSectionTitle => 'Expression images (optional)';

  @override
  String get vnEditExpressionSavePlotFirstMessage =>
      'Save the character first to add expressions';

  @override
  String get vnEditExpressionAddTile => 'Add image';

  @override
  String get vnEditExpressionJoy => 'Joy';

  @override
  String get vnEditExpressionSad => 'Sad';

  @override
  String get vnEditExpressionAngry => 'Angry';

  @override
  String get vnEditExpressionWorried => 'Worried';

  @override
  String get vnEditExpressionSurprised => 'Surprised';

  @override
  String get vnEditExpressionConfused => 'Confused';

  @override
  String get vnEditExpressionDefault => 'Default image';

  @override
  String get vnEditCharacterPickEntryLabel => 'Select playable character';

  @override
  String get vnEditCharacterPickEntryHint =>
      'During intro playback, the player picks a character here. You can only reorder this step by dragging.';

  @override
  String get vnEditIntroEmptyMessage =>
      'No turns yet. Use the button below to add the first one.';

  @override
  String get vnEditAddTurnButton => 'Add turn';

  @override
  String get vnEditSceneTypeDialogue => 'Dialogue';

  @override
  String get vnEditSceneTypeDirection => 'Direction';

  @override
  String get vnEditSpeakerNarratorLabel => 'Narrator';

  @override
  String get vnEditNoChangeLabel => 'No change';

  @override
  String get vnEditIntroContentHint => 'Enter the content';

  @override
  String get vnEditDirectionCaptionHint => 'Enter a short caption';

  @override
  String vnEditChoicesSectionTitle(int count) {
    return 'Choices $count/4';
  }

  @override
  String get vnEditAddChoiceButton => 'Add choice';

  @override
  String get vnEditChoiceContentHint => 'Enter the choice text';

  @override
  String get vnEditUseDiceLabel => 'Use dice';

  @override
  String get vnEditDifficultyEasy => 'Easy';

  @override
  String get vnEditDifficultyMedium => 'Medium';

  @override
  String get vnEditDifficultyHard => 'Hard';

  @override
  String get vnEditCoverTitle => 'Cover';

  @override
  String get vnEditCoverImagePlaceholder => 'Cover image';

  @override
  String get vnEditShortIntroLabel => 'Short intro';

  @override
  String get vnEditShortIntroHint =>
      'Enter a short intro to show alongside the title';

  @override
  String get vnEditPlaySettingsSectionTitle => 'Play style';

  @override
  String get vnEditInputModeLabel => 'Default input mode';

  @override
  String get vnEditInputModeChoice => 'Choices';

  @override
  String get vnEditInputModeFreeText => 'Free text';

  @override
  String get vnEditInputModeChoiceDescription =>
      'Answer by picking from prepared choices';

  @override
  String get vnEditInputModeFreeTextDescription =>
      'The player types their own answer';

  @override
  String get vnEditAiAssistLabel => 'AI input assist';

  @override
  String get vnEditAiAssistDescription =>
      'The AI polishes the player\'s input and shows the playable character\'s image alongside it.';

  @override
  String get vnEditDiceEventLabel => 'Dice events';

  @override
  String get vnEditDiceEventDescription =>
      'At key moments, the player rolls the dice themselves.\nThe outcome decides success or failure.';

  @override
  String get vnPlayAddPlayableCharacterCardTitle => 'New playable\ncharacter';

  @override
  String get vnPlayAiAssistTooltip => 'Get AI input help';

  @override
  String get vnPlayBackToChoicesButton => 'Back to choices';

  @override
  String get vnPlayBackTooltip => 'Back';

  @override
  String get vnPlayCancelGenerationTooltip => 'Stop generating';

  @override
  String get vnPlayCharacterPickerTitle => 'Choose a character to play';

  @override
  String get vnPlayDefaultCharacterName => 'Character';

  @override
  String get vnPlayDeleteSessionConfirmMessage =>
      'Delete this session? This can\'t be undone.';

  @override
  String get vnPlayDeleteSessionMenuItem => 'Delete';

  @override
  String get vnPlayDiceBonusLabel => 'Bonus';

  @override
  String get vnPlayDiceConfirmButton => 'Confirm';

  @override
  String get vnPlayDiceGoalLabel => 'Goal';

  @override
  String vnPlayDiceResultDetail(int roll, int bonus, int total, int target) {
    return '$roll + $bonus = $total / Target $target';
  }

  @override
  String get vnPlayDiceResultFailure => 'Failure...';

  @override
  String get vnPlayDiceResultSuccess => 'Success!';

  @override
  String get vnPlayDiceRollButton => 'Roll the dice of fate';

  @override
  String get vnPlayDiceSheetTitle => 'Dice of Fate';

  @override
  String get vnPlayDiceTargetLabel => 'Target number';

  @override
  String get vnPlayEditCharacterTooltip => 'Edit character';

  @override
  String get vnPlayEmptyStateMessage => 'The story hasn\'t started yet';

  @override
  String get vnPlayFreeInputHint => 'Type an action or line...';

  @override
  String vnPlayGenerateFailureMessage(Object error) {
    return 'Failed to generate the story: $error';
  }

  @override
  String get vnPlayGeneratingIndicator => 'Generating the story...';

  @override
  String get vnPlayHistoryEmptyMessage => 'No history yet';

  @override
  String get vnPlayHistoryMenuItem => 'View history';

  @override
  String get vnPlayProfileMenuItem => 'Chat profile';

  @override
  String get vnPlayProfileSheetTitle => 'Select chat profile';

  @override
  String get vnPlayProfileSheetEmpty =>
      'No profiles available for visual novels';

  @override
  String get vnPlayHistoryNarratorLabel => 'Narration';

  @override
  String get vnPlayHistoryCharacterPickLabel => 'Character selection';

  @override
  String get vnPlayHistorySheetTitle => 'Story log';

  @override
  String get vnPlayHistoryTooltip => 'History';

  @override
  String get vnPlayJumpToPlotDetailMenuItem => 'Go to plot details';

  @override
  String get vnPlayManualInputToggle => 'Type manually';

  @override
  String get vnPlayPresetDropdownPlaceholder => 'Select preset';

  @override
  String get vnPlayPresetManageLink => 'Manage presets';

  @override
  String get vnPlayPresetSheetDescription =>
      'The story runs on the selected preset\'s settings. You can manage presets from My Page.';

  @override
  String get vnPlayPresetSheetEmpty => 'You haven\'t created any presets yet';

  @override
  String get vnPlayPresetSheetTitle => 'AI preset';

  @override
  String get vnPlayRegenerateSuggestionsTooltip => 'Get new suggestions';

  @override
  String get vnPlaySelectCharacterButton => 'Select';

  @override
  String get vnPlaySelectPresetMessage => 'Please select an AI preset first';

  @override
  String get vnPlaySessionLoadFailedMessage => 'Couldn\'t load this session';

  @override
  String get vnPlaySettingsSheetTitle => 'Settings';

  @override
  String get vnPlaySettingsTooltip => 'Settings';

  @override
  String get vnPlayStartFreshMenuItem => 'Start fresh';

  @override
  String get vnPlayStepBackTooltip => 'Previous';

  @override
  String get vnPlayStepForwardTooltip => 'Next';

  @override
  String get vnPlaySuggestionEditTooltip => 'Edit';

  @override
  String get vnPlaySuggestionsEmptyMessage => 'No choices to suggest';

  @override
  String get vnPlaySuggestionsLoadingLabel =>
      'Thinking of what happens next...';

  @override
  String get vnPlayUntitledPlotTitle => 'Untitled';

  @override
  String get gamesHomeTitle => 'Games';

  @override
  String get gamesHomeChessTitle => 'Chess';

  @override
  String get gamesHomeChessSubtitle =>
      'Play a game of chess against a character';

  @override
  String get gamesHomeOmokTitle => 'Omok';

  @override
  String get gamesHomeOmokSubtitle => 'Get five in a row to win';

  @override
  String get gamesHomeUnoTitle => 'Uno';

  @override
  String get gamesHomeUnoSubtitle => 'Empty your hand first to win';

  @override
  String get gamesHomeLiarsBarTitle => 'Liar\'s Bar';

  @override
  String get gamesHomeLiarsBarSubtitle =>
      'A bluffing card game where you drain the opponent\'s life';

  @override
  String gamesHomeRecordSummary(Object wins, Object losses, Object draws) {
    return '${wins}W ${losses}L ${draws}D';
  }

  @override
  String get gamesHomeNoRecord => 'No games played yet';

  @override
  String get gameOpponentPickerTitle => 'Choose an opponent';

  @override
  String get gameOpponentPickerDifficultyLabel => 'Difficulty';

  @override
  String get gameOpponentPickerEmptyMessage =>
      'No characters to choose from.\nCreate a character in a plot first';

  @override
  String get gameOpponentPickerUseLlmLabel => 'Let the LLM decide moves';

  @override
  String get gameOpponentPickerUseLlmDescription =>
      'When on, the AI preset (your default preset) decides the opponent\'s moves instead of the built-in algorithm. Falls back automatically if it fails.';

  @override
  String get gameOpponentPickerSpeakEveryMoveLabel => 'Comment on every move';

  @override
  String get gameOpponentPickerSpeakEveryMoveDescription =>
      'When on, the opponent says a short in-character line after every move.';

  @override
  String get gameYouLabel => 'You';

  @override
  String get gameYourTurnLabel => 'Your turn';

  @override
  String get gameOpponentTurnLabel => 'Opponent\'s turn';

  @override
  String get gameResignButton => 'Resign';

  @override
  String get gameResignConfirmMessage => 'Are you sure you want to resign?';

  @override
  String get gamePlayAgainButton => 'Play again';

  @override
  String get gameBackToListButton => 'Back to games';

  @override
  String get gameYouWinTitle => 'You win!';

  @override
  String get gameYouLoseTitle => 'You lose';

  @override
  String get gameDrawTitle => 'Draw';

  @override
  String get chessCheckLabel => 'Check';

  @override
  String get chessCheckmateMessage => 'Checkmate';

  @override
  String get chessStalemateMessage => 'Stalemate, it\'s a draw';

  @override
  String get chessPromotionTitle => 'Choose a piece to promote to';

  @override
  String get chessCapturedByYouLabel => 'Captured by you';

  @override
  String get chessCapturedByOpponentLabel => 'Captured by opponent';

  @override
  String get omokWinMessage => 'Five in a row!';

  @override
  String get unoYourHandLabel => 'Your hand';

  @override
  String get unoOpponentHandLabel => 'Opponent\'s hand';

  @override
  String get unoDrawPileTooltip => 'Draw a card';

  @override
  String get unoChooseColorTitle => 'Choose a color';

  @override
  String get unoUnoCalloutLabel => 'UNO!';

  @override
  String get unoCannotPlayMessage => 'No playable card, drew one instead';

  @override
  String get liarsBarTargetCardLabel => 'This round\'s target card';

  @override
  String get liarsBarYourHandLabel => 'Your hand';

  @override
  String get liarsBarSelectHint => 'Choose 1 to 3 cards to play';

  @override
  String get liarsBarPlayButton => 'Play';

  @override
  String get liarsBarBelieveButton => 'Believe';

  @override
  String get liarsBarChallengeButton => 'Challenge';

  @override
  String get liarsBarRevealTrueMessage => 'It was true';

  @override
  String get liarsBarRevealBluffMessage => 'It was a bluff';

  @override
  String get liarsBarLifeLabel => 'Life';

  @override
  String liarsBarOpponentClaimLabel(Object count) {
    return 'Opponent played $count card(s)';
  }

  @override
  String get apiKeyGuideNanoGptReferralNote =>
      'Sign up with this link for 5% off your charges; eligible usage earns the referrer 10% (5% on subscriptions).';

  @override
  String get imageAdjustTitle => 'Adjust image position & zoom';

  @override
  String get imageAdjustAspectOriginal => 'Original';

  @override
  String get imageAdjustReset => 'Reset';

  @override
  String get conversationTabBasicLabel => 'Basic';

  @override
  String get apiKeyGuideTabRecommended => 'Featured';

  @override
  String get apiKeyGuideTabGeneral => 'General';

  @override
  String get apiKeyGuideTabKorea => 'Korea';

  @override
  String get apiKeyGuideOrcaRouterDescription =>
      'One key for 150+ models with automatic routing to the best model for each prompt.';

  @override
  String get apiKeyGuideRefuselessDescription =>
      'A dedicated API for uncensored (abliterated) open models.';

  @override
  String get apiKeyGuideKtTokenFactoryDescription =>
      'KT\'s enterprise gateway with 70+ models on Korean infrastructure, one API and KRW billing.';

  @override
  String get apiKeyGuideBizRouterDescription =>
      'A Korean enterprise router bundling 50+ models (GPT, Claude, Korean models) with one invoice, KRW billing and PII masking.';

  @override
  String get apiKeyGuideCafe24Description =>
      'An OpenAI-compatible router with auto-routing across 120+ models and ₩1,000 free credit on signup.';

  @override
  String get basicListEmpty => 'No basic chats yet';

  @override
  String get basicNewChatButton => 'New chat';

  @override
  String get basicChatTitle => 'Basic';

  @override
  String get basicChatEmptyHint =>
      'Ask anything. You can also attach images or documents.';

  @override
  String get basicInstructionsTitle => 'Instructions';

  @override
  String get basicInstructionsHint =>
      'Write instructions the AI follows for every reply (e.g. answer in 3 lines or less)';

  @override
  String get basicInstructionPresetTitle => 'Instruction presets';

  @override
  String get basicInstructionPresetNameHint =>
      'Preset name (e.g. summary style)';

  @override
  String get basicInstructionPresetSaveButton => 'Save current text';

  @override
  String get basicInstructionPresetEmpty => 'No saved presets';

  @override
  String get basicDeleteConfirmTitle => 'Delete basic chat';

  @override
  String get basicDeleteConfirmContent =>
      'Delete the selected chats? This can\'t be undone.';

  @override
  String get basicNoPresetMessage => 'Pick an AI preset first.';

  @override
  String get basicInstructionsSavedMessage => 'Saved.';

  @override
  String get basicCopiedMessage => 'Copied.';

  @override
  String get lorebookEntryEnabledTooltip => 'Turn entry on/off';

  @override
  String get lorebookEntryDisabledBadge => 'Off';

  @override
  String get lorebookEntryConstantLabel => 'Always active';

  @override
  String get lorebookEntryConstantDescription =>
      'Always sent to the AI, even when no keyword appears.';

  @override
  String get lorebookEntryAdvancedTitle => 'Activation rules';

  @override
  String get lorebookEntrySecondaryKeywordsLabel => 'Secondary keywords';

  @override
  String get lorebookEntrySecondaryKeywordsHint =>
      'Checked after a main keyword matches (comma separated)';

  @override
  String get lorebookEntryLogicLabel => 'Secondary keyword rule';

  @override
  String get lorebookEntryLogicAndAny => 'If any is present';

  @override
  String get lorebookEntryLogicAndAll => 'If all are present';

  @override
  String get lorebookEntryLogicNotAny => 'If none is present';

  @override
  String get lorebookEntryLogicNotAll => 'If any is missing';

  @override
  String get lorebookEntryCaseSensitiveLabel => 'Case sensitive';

  @override
  String get lorebookEntryWholeWordsLabel => 'Match whole words';

  @override
  String get lorebookScanDepthLabel => 'Scan depth';

  @override
  String get lorebookScanDepthHint => 'Blank = whole chat';

  @override
  String get lorebookScanDepthDescription =>
      'How many recent messages are searched for keywords. A smaller number drops entries mentioned long ago and saves tokens.';

  @override
  String get lorebookEntryScanDepthHint => 'Blank = lorebook setting';

  @override
  String get lorebookEntryOrderLabel => 'Insertion order';

  @override
  String get lorebookEntryOrderHint => 'Higher = later';

  @override
  String get plotInstructionsTitle => 'Advanced instructions';

  @override
  String get plotInstructionsDescription =>
      'Instructions from imported SillyTavern cards go here. You can leave these blank.';

  @override
  String get plotInstructionsSystemPromptLabel => 'System prompt';

  @override
  String get plotInstructionsSystemPromptHint =>
      'Added after the default system prompt';

  @override
  String get plotInstructionsPostHistoryLabel => 'Post-history instructions';

  @override
  String get plotInstructionsPostHistoryHint =>
      'Sent right before the reply, so it has the strongest effect';

  @override
  String get plotInstructionsDepthPromptLabel => 'In-chat instructions';

  @override
  String get plotInstructionsDepthPromptHint =>
      'Inserted among the recent messages';

  @override
  String get instructionDepthLabel => 'Position (messages from the end)';

  @override
  String get chatDrawerAuthorNoteTitle => 'Author\'s note';

  @override
  String get chatAuthorNoteOn => 'On';

  @override
  String get chatAuthorNoteDescription =>
      'Instructions for this chat only. They are inserted among the recent messages, so style and direction hold up in long chats.';

  @override
  String get chatAuthorNoteHint =>
      'e.g. Less description, more dialogue. It is a rainy night.';

  @override
  String get chatSheetSaveButton => 'Save';

  @override
  String get chatMemoryEditDescription =>
      'Automatic summaries won\'t overwrite your edits. Only later conversation is added after them.';

  @override
  String get chatMemoryRegenerateButton => 'Regenerate';

  @override
  String get chatMemoryRegenerateConfirm =>
      'Discard your edits and rebuild the summary from the original chat?';

  @override
  String get chatMemoryRegenerateNothing =>
      'The chat isn\'t long enough to summarize yet, or summaries are turned off.';

  @override
  String get chatDrawerExportTitle => 'Export chat';

  @override
  String get chatDrawerImportTitle => 'Import chat';

  @override
  String get chatDrawerImportSubtitle => 'SillyTavern chat file (.jsonl)';

  @override
  String get chatExportJsonlOption => 'SillyTavern format (.jsonl)';

  @override
  String get chatExportTextOption => 'Text (.txt)';

  @override
  String get chatExportSuccessMessage => 'Chat exported.';

  @override
  String get chatImportConfirm =>
      'A new chat will be created from the file. The current chat is kept under Resume.';

  @override
  String get chatContinueTooltip => 'Continue';

  @override
  String get aiPresetMinPHint => '0-1 (blank = off)';

  @override
  String get aiPresetRepetitionPenaltyHint => 'e.g. 1.1 (blank = off)';

  @override
  String get aiPresetSeedHint => 'Blank = random';

  @override
  String get aiPresetExtraSamplerDescription =>
      'Min P and Repetition Penalty work only on some servers, such as OpenRouter. Other servers may reject the request.';

  @override
  String get aiPresetStopLabel => 'Stop strings';

  @override
  String get aiPresetStopHint =>
      'One per line, up to 4. Write a line break as \\n';

  @override
  String get aiPresetContextTokensLabel => 'Context token limit';

  @override
  String get aiPresetContextTokensHint => 'e.g. 32000 (blank = no limit)';

  @override
  String get aiPresetContextTokensDescription =>
      'Drops the oldest messages so the prompt plus the reply stays under this value. Token counts are estimates, so set it a little below the model\'s limit.';

  @override
  String get plotEditTabPlugin => 'Plugins';

  @override
  String get pluginCategoryStoryEvents => 'Story events';

  @override
  String get pluginCategoryWorld => 'World settings';

  @override
  String get pluginTabTitle => 'Plugins';

  @override
  String get pluginTabDescription =>
      'Plugins you turn on apply to story chats of this plot.\nThe AI updates them with hidden tags in its replies, so they work best with models that follow instructions well.';

  @override
  String get pluginSuddenEventTitle => 'Sudden event';

  @override
  String get pluginSuddenEventDescription =>
      'An event starts in the situations you set. Players try to reach a gauge goal within limited turns.';

  @override
  String get pluginSuddenEventTriggersTitle => 'Trigger situations (optional)';

  @override
  String pluginSuddenEventTriggersDescription(Object max) {
    return 'You can write up to $max situations that start an event.';
  }

  @override
  String get pluginSuddenEventTriggersEmpty =>
      'No situations yet. Write one if you want events to open at specific moments.';

  @override
  String get pluginSuddenEventAddTrigger => 'Add situation';

  @override
  String get pluginSuddenEventTriggerHint =>
      'e.g. When the player\'s lie is about to be exposed';

  @override
  String get pluginEndingTitle => 'Ending';

  @override
  String get pluginEndingDescription =>
      'When the story reaches its end, players can see an ending card and an epilogue.';

  @override
  String get pluginDiceTitle => 'Dice event';

  @override
  String get pluginDiceDescription =>
      'At key moments the player rolls the dice. The result decides success or failure.';

  @override
  String get pluginDiceFrequent => 'Often';

  @override
  String get pluginDiceCritical => 'Key moments only';

  @override
  String get pluginDiceFrequentCaption =>
      'Dice appear often, whenever an action has an uncertain outcome';

  @override
  String get pluginDiceCriticalCaption =>
      'Dice appear only at major turning points or crises';

  @override
  String get pluginDiceThemeTitle => 'Dice theme';

  @override
  String get pluginDicePreview => 'Preview';

  @override
  String get diceThemeBasic => 'Basic';

  @override
  String get diceThemeSchoolDesk => 'School desk';

  @override
  String get diceThemeSpace => 'Space exploration';

  @override
  String get diceThemeOccult => 'Occult';

  @override
  String get diceThemePancakeButter => 'Pancake butter';

  @override
  String get diceThemeRomanticRose => 'Romantic rose';

  @override
  String get pluginQuestTitle => 'Quests';

  @override
  String get pluginQuestDescription =>
      'The AI adds and completes goals as the story flows.\nPlayers can remove goals they don\'t want.';

  @override
  String get pluginQuestIntroHint =>
      'You can set starting quests in the Intro tab.';

  @override
  String get pluginClockTitle => 'Calendar & clock';

  @override
  String get pluginClockDescription =>
      'Keeps the in-story date and time on screen. Time moves on as the conversation flows.';

  @override
  String get pluginClockDisplayItems => 'Show';

  @override
  String get pluginClockShowYear => 'Year';

  @override
  String get pluginClockShowMonthDay => 'Month/day';

  @override
  String get pluginClockShowWeekday => 'Day of week';

  @override
  String get pluginClockShowTime => 'Time';

  @override
  String get pluginClockIntroHint =>
      'You can set the starting date and time in the Intro tab.';

  @override
  String get pluginTierListTitle => 'Tier list';

  @override
  String get pluginTierListDescription =>
      'Characters\' tiers change based on your criteria and the conversation. Players can see everyone\'s current tier, including their own, at a glance.';

  @override
  String get pluginTierListIntroHint =>
      'Be sure to set up the tier list in the Intro tab.';

  @override
  String get pluginLovelineTitle => 'Loveline';

  @override
  String get pluginLovelineDescription =>
      'See at a glance how relationships between characters change with the conversation.';

  @override
  String get pluginLovelineIntroHint =>
      'You can set starting relationships in the Intro tab.';

  @override
  String get pluginSuddenEventHelp =>
      '⚔️ Reach the goal within limited turns\nAt a decisive moment during play, a sudden event begins.\n• When it starts, a goal and a gauge appear on screen. Reach the goal within the turn limit to succeed! (e.g. bring suspicion to 20 or below in 3 turns / raise persuasion to 70 or above in 5 turns)\n• The gauge is made fresh for each situation — suspicion, obsession, persuasion, stamina and more. Some must be lowered, others raised.\n• Every turn the gauge moves with your reply, along with the reason it moved.\n• If the gauge hits the extreme, you fail at once even with turns left — answer carefully!\n\n🎭 The story branches on the result\nThe result is reflected in the story right away, changing how characters act from then on.';

  @override
  String get pluginEndingHelp =>
      '🏁 Watching an ending\n① AI suggestion: when the story naturally reaches an end, the AI suggests an ending first. Accept it to see the ending, or ignore it and keep playing.\n② Your choice: to wrap up whenever you want, tap \'+\' left of the input box > \'Ending\' > \'Finish the story\'.\n\n📖 Ending cards & epilogues\nYou get an ending card and an epilogue about what happened after. Endings you\'ve seen stay in the \'Ending collection\'.\n\nTo stop the suggestions, turn off \'Suggest endings\' in the chat menu.';

  @override
  String get pluginDiceHelp =>
      '🎲 Let the dice decide the story\'s fate\nAt decisive moments — dodging a deadly attack, finding a hidden clue, persuading someone — a d20 check appears.\n• Roll plus bonus at or above the target is a success.\n• A 20 is a critical success, a 1 a critical failure!\n• If you fail, you can roll again or accept the result and keep going.\n• Pick a special dice theme that fits the mood of your story.';

  @override
  String get pluginQuestHelp =>
      '📋 Track and complete quests\n• As the story moves, the AI adds quests and moves finished ones to Completed.\n• The latest quest is shown at the top of the chat. Tap it to see all active and completed quests.\n• Remove quests you don\'t want with the ✕ button.';

  @override
  String get pluginClockHelp =>
      '⏰ What is the calendar & clock?\nIt keeps the in-story date and time pinned to the top of the chat, so you always know when the story is without scrolling back.\n\n⏳ Time flows with the story\nIt starts from the moment the creator set and moves on by itself as the story goes.\n• Sleeping, traveling far, or finishing a meal moves the clock forward accordingly.\n※ Story time is independent of real time. Since the AI advances it by reading the conversation, it may sometimes not match the scene — just mention the correct time in the chat and later replies will follow it.';

  @override
  String get pluginTierListHelp =>
      '📈 Tiers change in real time\nAs the conversation goes on and events happen, everyone\'s position shifts by itself.\n• Tiers rise and fall with the flow of the story.\n• Promotions and demotions are announced right in the chat.\n• Open \'+\' left of the input box > \'Tier list\' anytime to see where everyone stands.';

  @override
  String get pluginLovelineHelp =>
      '💞 See how relationships change moment to moment\nBased on the story, the AI tracks relationship changes and shows what two characters are to each other right now.\n• Open \'+\' left of the input box > \'Loveline\' to check current relationships anytime.';

  @override
  String get pluginIntroSetupTitle => 'Plugin starting state';

  @override
  String get pluginIntroSetupDescription =>
      'The state when a chat starts from this intro. Set it per intro version.';

  @override
  String get pluginIntroClockLabel => 'Start date & time';

  @override
  String get pluginIntroQuestsLabel => 'Starting quests';

  @override
  String pluginIntroCount(Object count) {
    return '$count';
  }

  @override
  String pluginIntroTierListSummary(Object title, Object count) {
    return '$title · $count tiers';
  }

  @override
  String get pluginIntroRequired => 'Setup needed';

  @override
  String get pluginIntroLovelineLabel => 'Starting loveline';

  @override
  String get pluginIntroNotSet => 'None';

  @override
  String get pluginQuestEditorHint =>
      'e.g. 🏰 Register as an adventurer at the guild desk';

  @override
  String get pluginQuestEditorAdd => 'Add quest';

  @override
  String get pluginTierEditorTitle => 'Tier list setup';

  @override
  String get pluginTierEditorNameLabel => 'Title';

  @override
  String get pluginTierEditorNameHint => 'e.g. The Demon King\'s Legion';

  @override
  String get pluginTierEditorCriteriaLabel => 'Tier criteria';

  @override
  String get pluginTierEditorCriteriaHint =>
      'e.g. How much the Demon King trusts them and their influence in the legion. Great deeds promote, failure or betrayal demotes.';

  @override
  String get pluginTierEditorTiersLabel => 'Tiers (highest first)';

  @override
  String get pluginTierEditorTierHint => 'Tier name';

  @override
  String get pluginTierEditorAddTier => 'Add tier';

  @override
  String get pluginTierEditorMembersLabel => 'Placement';

  @override
  String get pluginTierEditorMembersDescription =>
      'Choose the starting tier of each person on the list.';

  @override
  String get pluginTierEditorUnplaced => 'Not placed';

  @override
  String get pluginTierEditorNeedTiers => 'Add tiers first.';

  @override
  String get pluginPlayerLabel => 'Player (you)';

  @override
  String get pluginLoveEditorAdd => 'Add relationship';

  @override
  String get pluginLoveEditorRelationLabel => 'Relationship';

  @override
  String get pluginLoveEditorRelationHint => 'e.g. childhood friends, crush';

  @override
  String pluginLoveEditorScoreLabel(Object score) {
    return 'Affection $score';
  }

  @override
  String get pluginLoveEditorEmpty =>
      'No relationships yet. The AI may add new ones as the story goes.';

  @override
  String pluginQuestCurrentGoal(Object count) {
    return 'Current goal ($count)';
  }

  @override
  String get pluginQuestTabActive => 'Active';

  @override
  String get pluginQuestTabDone => 'Completed';

  @override
  String get pluginQuestEmptyActive => 'No active quests.';

  @override
  String get pluginQuestEmptyDone => 'No completed quests.';

  @override
  String pluginEventTurnsLeft(Object count) {
    return '$count turns left';
  }

  @override
  String get pluginEventSuccess => 'Success';

  @override
  String get pluginEventFail => 'Failed';

  @override
  String get pluginNoticeEventStart => 'Sudden event started';

  @override
  String pluginNoticeEventSuccess(Object goal) {
    return 'Sudden event succeeded · $goal';
  }

  @override
  String pluginNoticeEventFail(Object goal) {
    return 'Sudden event failed · $goal';
  }

  @override
  String pluginNoticeTierUp(Object name, Object from, Object to) {
    return '$name promoted · $from → $to';
  }

  @override
  String pluginNoticeTierDown(Object name, Object from, Object to) {
    return '$name demoted · $from → $to';
  }

  @override
  String pluginNoticeTierPlaced(Object name, Object tier) {
    return '$name · $tier';
  }

  @override
  String pluginNoticeQuestAdded(Object title) {
    return 'New quest · $title';
  }

  @override
  String pluginNoticeQuestDone(Object title) {
    return 'Quest complete · $title';
  }

  @override
  String pluginNoticeLoveChanged(Object a, Object b, Object relation) {
    return '$a ♥ $b · $relation';
  }

  @override
  String get pluginDiceGoalLabel => 'Goal';

  @override
  String get pluginDiceTargetLabel => 'Target';

  @override
  String get pluginDiceBonusLabel => 'Bonus';

  @override
  String get pluginDiceRollButton => 'Roll the dice of fate';

  @override
  String get pluginDiceRerollButton => 'Roll again';

  @override
  String get pluginDiceAcceptButton => 'Continue with this';

  @override
  String get pluginDiceCriticalSuccess => 'Critical success!';

  @override
  String get pluginDiceSuccess => 'Success';

  @override
  String get pluginDiceFailure => 'Failure';

  @override
  String get pluginDiceCriticalFailure => 'Critical failure...';

  @override
  String get pluginDiceSkipped => 'Moved on without rolling';

  @override
  String pluginDiceResultMessage(
    Object goal,
    Object outcome,
    Object roll,
    Object bonus,
    Object total,
    Object target,
  ) {
    return '$goal — $outcome (roll $roll $bonus = $total / target $target)';
  }

  @override
  String get pluginDicePreviewGoal => 'Break the ancient seal';

  @override
  String get pluginDicePreviewBonusReason =>
      'Guidance of the stars and a magic tool';

  @override
  String get pluginMenuTitle => 'Plugins';

  @override
  String get pluginEndingSuggestTitle => 'The story has reached an ending';

  @override
  String get pluginEndingSuggestBody =>
      'See the ending now, or ignore it and keep the story going.';

  @override
  String get pluginEndingSuggestView => 'See ending';

  @override
  String get pluginEndingSuggestContinue => 'Keep going';

  @override
  String get pluginEndingFinishButton => 'Finish the story';

  @override
  String get pluginEndingGenerating => 'Writing the ending...';

  @override
  String get pluginEndingCollection => 'Ending collection';

  @override
  String pluginEndingCollectionCount(Object count) {
    return '$count saved';
  }

  @override
  String get pluginEndingCollectionEmpty =>
      'You haven\'t seen any endings yet.';

  @override
  String get pluginEndingTapToRead => 'Tap to read the epilogue ›';

  @override
  String get pluginEndingContinueTitle => 'Continue';

  @override
  String get pluginEndingContinueDescription =>
      'Keep playing from the point you choose.';

  @override
  String get pluginEndingAfterEpilogue => 'After the epilogue';

  @override
  String get pluginEndingBeforeEnding => 'Right before the ending';

  @override
  String pluginEndingFailure(Object error) {
    return 'Couldn\'t create the ending: $error';
  }

  @override
  String get pluginEndingDeleteConfirm =>
      'Remove this ending from the collection?';

  @override
  String get pluginEndingAutoSuggest => 'Suggest endings';

  @override
  String get pluginOn => 'On';

  @override
  String get pluginOff => 'Off';

  @override
  String get pluginTierListEmpty => 'The tier list has not been set up.';

  @override
  String get pluginLovelineBanner => 'Changing relationships at a glance';

  @override
  String get pluginLovelineEmpty => 'No lovelines yet.';

  @override
  String pluginLovelineScore(Object score) {
    return 'Affection $score';
  }

  @override
  String get pluginEpilogueTitle => 'Epilogue';
}
