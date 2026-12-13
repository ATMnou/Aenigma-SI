// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Ænigma SI';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonConfirm => '確認';

  @override
  String get commonDelete => '削除';

  @override
  String get commonSave => '保存';

  @override
  String get commonEdit => '編集';

  @override
  String get commonAdd => '追加';

  @override
  String get commonClose => '閉じる';

  @override
  String get commonCopy => 'コピー';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsLanguageDialogTitle => '言語を選択';

  @override
  String get languageSystemDefault => 'システム既定';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get myPageTitle => 'マイページ';

  @override
  String get myPageEditProfileButton => '会話プロフィール編集';

  @override
  String get myPageAiPresetButton => 'AIプリセット設定';

  @override
  String get myPageTokensUsedLabel => '使用トークン';

  @override
  String get myPageHistoryButton => '履歴';

  @override
  String get myPageBackupSectionTitle => 'データバックアップ';

  @override
  String get myPageBackupSectionDescription =>
      'プロット・キャラクター・会話・ロアブック・プリセットなどすべてのデータを1つのファイルとして保存・復元できます。';

  @override
  String get myPageExportAllButton => 'すべて保存';

  @override
  String get myPageImportAllButton => 'すべて読み込み';

  @override
  String get myPageExportSuccessMessage => 'すべてのデータを保存しました。';

  @override
  String myPageExportFailureMessage(Object error) {
    return '保存に失敗しました: $error';
  }

  @override
  String get myPageImportDialogTitle => 'すべて読み込み';

  @override
  String get myPageImportDialogContent =>
      '現在アプリ内にあるすべてのプロット・キャラクター・会話・ロアブック・プリセットが、このバックアップ内容で完全に置き換えられます。\nこの操作は元に戻せません。続けますか?';

  @override
  String get myPageImportRestoreButton => '復元';

  @override
  String myPageImportSuccessMessage(
    Object plotCount,
    Object chatMessageCount,
    Object lorebookCount,
  ) {
    return '復元完了: プロット$plotCount件、会話メッセージ$chatMessageCount件、ロアブック$lorebookCount件';
  }

  @override
  String myPageImportFailureMessage(Object error) {
    return '読み込みに失敗しました: $error';
  }

  @override
  String get myPageLicensesButton => 'オープンソースライセンス';

  @override
  String get myPageSourceCodeButton => 'GitHubリポジトリ';

  @override
  String get myPageSnapshotSettingsButton => 'スナップショット設定';

  @override
  String get myPageLocalLlmButton => 'ローカルLLM';

  @override
  String get localLlmScreenTitle => 'ローカルLLM';

  @override
  String get localLlmScreenDescription =>
      'インターネット接続なしで端末上でAIモデルを直接実行します。速度と品質は端末の性能とモデルサイズによって変わります。';

  @override
  String get localLlmRecommendedSectionTitle => 'おすすめモデル';

  @override
  String get localLlmModelDescHuihuiQwen3508b => 'IQ4 XSなので性能はあまり期待しないでください。';

  @override
  String get localLlmModelDescHuihuiQwen354b => '速度と品質のバランス型。日本語対応も比較的良好。';

  @override
  String get localLlmModelDescHuihuiGemma4E2b => '最も軽くて速い。低スペック端末向け。';

  @override
  String get localLlmModelDescHuihuiGemma4E4b => 'より高品質。ハイスペック端末/PC推奨。';

  @override
  String get localLlmImportSectionTitle => 'ファイルから読み込み';

  @override
  String get localLlmSavedPresetsSectionTitle => '保存済みローカルプリセット';

  @override
  String get localLlmCacheSectionTitle => 'ダウンロード済みモデル';

  @override
  String get localLlmCurrentStatusLabel => '現在読み込まれているモデル';

  @override
  String get localLlmNoModelLoaded => '読み込まれたモデルはありません';

  @override
  String get localLlmUnloadButton => 'アンロード';

  @override
  String get localLlmUseButton => '使用';

  @override
  String get localLlmLoadButton => '読み込む';

  @override
  String get localLlmInUseLabel => '使用中';

  @override
  String get localLlmImportButton => 'GGUFファイルを選択';

  @override
  String get localLlmImportDescription => 'すでにダウンロード済みの.ggufモデルファイルを選択できます。';

  @override
  String get localLlmNoSavedPresets => '保存されたローカルプリセットはまだありません。';

  @override
  String get localLlmNoCachedModels => 'ダウンロード済みのモデルはありません。';

  @override
  String get localLlmPresetDescription => '端末内蔵のローカルモデル';

  @override
  String localLlmLoadSuccessMessage(Object modelName) {
    return '$modelName モデルを読み込みました。';
  }

  @override
  String localLlmLoadFailureMessage(Object error) {
    return 'モデルの読み込みに失敗しました: $error';
  }

  @override
  String get preferencesTitle => '環境設定';

  @override
  String get preferencesImageDisplayModeLabel => '画像の表示方法';

  @override
  String get preferencesImageDisplayModeDescription =>
      'イントロ/スナップショット画像をチャットでどう表示するか選びます。';

  @override
  String get preferencesImageDisplaySquareOption => '正方形(今のまま)';

  @override
  String get preferencesImageDisplayFullWidthOption => '横幅いっぱいに表示';

  @override
  String get preferencesAiSectionTitle => 'AI設定';

  @override
  String get preferencesThemeSectionTitle => 'テーマ';

  @override
  String get preferencesThemeDarkOption => 'ダーク';

  @override
  String get preferencesThemeLightOption => 'ホワイト';

  @override
  String get preferencesThemeAmoledOption => 'AMOLEDブラック';

  @override
  String get preferencesThemeSystemOption => 'システムに合わせる';

  @override
  String get paletteAddButton => 'プリセット追加';

  @override
  String get paletteDeleteConfirmTitle => 'プリセット削除';

  @override
  String paletteDeleteConfirmContent(String name) {
    return '\'$name\' プリセットを削除しますか？この操作は元に戻せません。';
  }

  @override
  String get paletteEditNewTitle => 'プリセット追加';

  @override
  String get paletteEditEditTitle => 'プリセット編集';

  @override
  String get paletteEditNameEmptyMessage => 'プリセット名を入力してください。';

  @override
  String get paletteEditPreviewLabel => 'プレビュー';

  @override
  String get paletteEditNameLabel => 'プリセット名';

  @override
  String get paletteEditColorsLabel => 'カラー';

  @override
  String get paletteEditBrightnessLabel => '明るさ';

  @override
  String get paletteEditBrightnessDark => 'ダーク';

  @override
  String get paletteEditBrightnessLight => 'ライト';

  @override
  String get paletteSlotBackground => '背景';

  @override
  String get paletteSlotSurface => 'カード/表面';

  @override
  String get paletteSlotSurfaceAlt => '補助表面(入力欄など)';

  @override
  String get paletteSlotBorder => '枠線';

  @override
  String get paletteSlotPrimary => 'アクセントカラー';

  @override
  String get paletteSlotOnPrimary => 'アクセント上のテキスト';

  @override
  String get paletteSlotTextPrimary => '本文テキスト';

  @override
  String get paletteSlotTextSecondary => '補助テキスト';

  @override
  String get paletteSlotTextMuted => '薄いテキスト';

  @override
  String get paletteSlotTextFaint => 'より薄いテキスト';

  @override
  String get paletteSlotTextGhost => '最も薄いテキスト';

  @override
  String get colorPickerTitle => '色を選択';

  @override
  String get colorPickerHexLabel => '16進コード';

  @override
  String get colorPickerAlphaLabel => '不透明度';

  @override
  String get colorPickerQuickPicksLabel => 'クイック選択';

  @override
  String get preferencesVersionSectionTitle => 'バージョン情報';

  @override
  String preferencesCurrentVersionLabel(String version) {
    return '現在のバージョン $version';
  }

  @override
  String get preferencesCheckUpdateButton => 'アップデート確認';

  @override
  String preferencesUpdateAvailableMessage(String version) {
    return '新しいバージョン$versionがあります。';
  }

  @override
  String get preferencesUpToDateMessage => '最新バージョンを使用しています。';

  @override
  String get preferencesUpdateCheckFailedMessage => 'アップデートの確認に失敗しました。';

  @override
  String get preferencesViewReleaseButton => 'リリースを見る';

  @override
  String get preferencesDangerZoneTitle => '危険な操作';

  @override
  String get preferencesResetAllDescription =>
      'プロット/キャラクター/会話/ロアブック/プリセット/画像など、この端末に保存されたすべてのデータを削除し、アプリを初回インストール時の状態に戻します。ダウンロード済みのローカルLLMモデルファイルは削除されません。この操作は元に戻せません。';

  @override
  String get preferencesResetAllButton => '全データを初期化';

  @override
  String get preferencesResetConfirmContent =>
      'すべてのデータが完全に削除されます。まだバックアップしていない場合は、続ける前にマイページで「全体保存」を行ってください。';

  @override
  String get preferencesResetConfirmWord => '初期化';

  @override
  String preferencesResetTypeToConfirm(Object word) {
    return '続けるには下に「$word」と入力してください。';
  }

  @override
  String get preferencesResetSuccessMessage => 'すべてのデータを初期化しました。';

  @override
  String preferencesResetFailureMessage(Object error) {
    return '初期化に失敗しました: $error';
  }

  @override
  String get navHome => 'ホーム';

  @override
  String get navChat => '会話';

  @override
  String get navCreate => '制作';

  @override
  String get navMyPage => 'マイページ';

  @override
  String get navExplore => '探検';

  @override
  String get exploreTitle => '探検';

  @override
  String get exploreChubSectionTitle => 'Chub AI';

  @override
  String get exploreChubSectionSubtitle => 'キャラカードデータベースを検索してすぐ取り込めます';

  @override
  String get exploreChubSearchHint => '検索ワードを入力';

  @override
  String get exploreChubSearchEmpty => '検索結果がありません';

  @override
  String get exploreChubLoadMore => 'もっと見る';

  @override
  String get exploreChubCountryBlocked =>
      'Chub AIがこの地域からのアクセスをブロックしています。VPNが必要な場合があります。';

  @override
  String get exploreChubStarsLabel => 'スター';

  @override
  String get exploreDatacatSectionTitle => 'Datacat';

  @override
  String get exploreDatacatSectionSubtitle => '20万以上の公開キャラカードを検索してすぐ取り込めます';

  @override
  String get exploreWebCloneSectionTitle => 'Webから複製';

  @override
  String get exploreWebCloneSectionSubtitle =>
      'JanitorAI・Zetaのキャラページの公開テキストをそのまま取得します';

  @override
  String get exploreWebCloneUnsupportedPlatform =>
      'Web複製はAndroidとWindowsで対応しています。';

  @override
  String get exploreCloneJanitorSubtitle => 'キャラページの公開定義を複製';

  @override
  String get exploreCloneZetaTitle => 'Zeta（ゼタ）';

  @override
  String get exploreCloneZetaSubtitle => 'プロットプロフィールページの公開テキストを複製';

  @override
  String get exploreCloneFab => '複製';

  @override
  String get exploreCloneWindowsHint =>
      'Webビュー窓でキャラ（プロット）ページに移動し、「Ænigma SIに複製」ボタンを押してください。';

  @override
  String get exploreCloneWindowsButton => 'Ænigma SIに複製';

  @override
  String get exploreCloneNotCharacterPage => 'キャラ（プロット）ページで複製できます。';

  @override
  String get exploreCloneJanitorHidden => 'このボットは定義を非公開にしているため複製できません。';

  @override
  String get exploreCloneJanitorLoginRequired =>
      '定義を見るにはJanitorAIへのログインが必要です。先にログインしてください。';

  @override
  String get exploreCloneZetaNoticeTitle => '複製前の確認';

  @override
  String get exploreCloneZetaNoticeBody =>
      'Zetaが非公開設定かどうかをアプリが正確に判断するのは難しいです。公開テキストか直接確認してから複製してください。';

  @override
  String get exploreCloneZetaProceed => '続けて複製';

  @override
  String get exploreCloneFailed => 'ページからキャラデータを見つけられませんでした。';

  @override
  String get exploreClonePreviewTitle => '複製プレビュー';

  @override
  String get exploreClonePreviewNameLabel => '名前';

  @override
  String get exploreClonePreviewCreatorLabel => '作者';

  @override
  String get exploreClonePreviewDescriptionLabel => '説明';

  @override
  String get exploreClonePreviewCharactersLabel => 'キャラ';

  @override
  String get exploreCloneImporting => '取り込み中...';

  @override
  String get commonNoSearchResults => '検索結果がありません';

  @override
  String get searchHintPlot => 'プロットのタイトル・紹介・ハッシュタグ検索';

  @override
  String get searchHintLorebook => 'ロアブックのタイトル検索';

  @override
  String totalCountLabel(Object count) {
    return '全$count件';
  }

  @override
  String conversationCountLabel(Object count) {
    return '会話数 $count';
  }

  @override
  String get homeTabFilterRecommended => 'すべて';

  @override
  String get homeTabFilterGames => 'ゲーム';

  @override
  String get homeNoPlotsYet => 'まだ作成したプロットがありません';

  @override
  String get conversationTabTitle => '会話';

  @override
  String get conversationTabEmpty => '進行中の会話はまだありません';

  @override
  String conversationTabSelectedCount(int count) {
    return '$count件選択中';
  }

  @override
  String get conversationTabDeleteConfirmTitle => '会話を削除';

  @override
  String get conversationTabDeleteConfirmContent => '選択した会話を削除しますか?元に戻せません。';

  @override
  String get conversationTilePlaceholder => '会話を始めてみましょう';

  @override
  String get createTabPlotLabel => 'プロット';

  @override
  String get createTabLorebookLabel => 'ロアブック';

  @override
  String get createTabNoLorebooksYet => 'まだ作成したロアブックがありません';

  @override
  String get createTabLorebookNote1 => '• 会話数は、このロアブックが接続されたプロットで発生した会話の合計です。';

  @override
  String get createTabLorebookNote2 =>
      '• ロアブックを編集・削除すると、接続されたすべてのプロットに即座に反映されます。変更前に必ずもう一度ご確認ください。';

  @override
  String lorebookTileStats(Object count, Object linked) {
    return '会話数 $count ・ 接続プロット $linked';
  }

  @override
  String get createTabImportButton => '読み込み';

  @override
  String get createTabImportSheetTitle => 'SillyTavernカードを読み込み';

  @override
  String get createTabImportFromFileTitle => 'ファイルから読み込み (PNG/JSON)';

  @override
  String get createTabImportFromFileSubtitle =>
      'SillyTavernキャラクターカードファイルを選択します';

  @override
  String get createTabImportFromUrlTitle => 'リンク(URL)から取り込み';

  @override
  String get createTabImportFromUrlSubtitle => 'カードファイルのリンクやサイトURLを貼り付けます';

  @override
  String get createTabImportFromPlotDataTitle => '専用形式(.mzplot)から取り込み';

  @override
  String get createTabImportFromPlotDataSubtitle =>
      '画像を含むプロット全体のデータを読み込みます(会話履歴は除く)';

  @override
  String get createTabImportUrlDialogTitle => 'リンクから取り込み';

  @override
  String get createTabImportConfirmButton => '取り込み';

  @override
  String get createTabNoIntroWarning =>
      'このカードにはオープニングメッセージがないため、イントロタブは空のままにしました。「イントロ」タブでご自身で作成してください。';

  @override
  String createTabImportFailureMessage(Object error) {
    return '読み込みに失敗しました: $error';
  }

  @override
  String get createTabCreateButton => '作成する';

  @override
  String get createTabPlotTypeFilterAll => '全体';

  @override
  String get createTabPlotTypeFilterStoryChat => 'ストーリーチャット';

  @override
  String get createTabPlotTypeFilterVisualNovel => 'ビジュアルノベル';

  @override
  String get createTabPlotTypeChooserTitle => 'プロット';

  @override
  String get createTabPlotTypeStoryChatTitle => 'ストーリーチャット';

  @override
  String get createTabPlotTypeStoryChatSubtitle => '吹き出し形式で進めるロールプレイ';

  @override
  String get createTabPlotTypeVisualNovelTitle => 'ビジュアルノベル';

  @override
  String get createTabPlotTypeVisualNovelSubtitle => '背景とキャラクターイラストで進める物語';

  @override
  String get createTabEditPlotMenuItem => 'プロットを編集';

  @override
  String get createTabDeleteLorebookConfirmTitle => 'ロアブックを削除しますか?';

  @override
  String get createTabDeleteLorebookConfirmContent =>
      '接続されたすべてのプロットに即座に反映されます。';

  @override
  String get createTabDeletePlotConfirmTitle => 'プロットを削除しますか?';

  @override
  String get createTabDeletePlotConfirmContent => '削除したプロットと関連する会話は元に戻せません。';

  @override
  String get chatDefaultUserName => 'ユーザー';

  @override
  String get chatDefaultCharacterName => 'キャラクター';

  @override
  String get chatSelectPresetFirstMessage => '先にAIプリセットを選択してください';

  @override
  String get chatReasoningInProgressLabel => '考え中...';

  @override
  String chatGenerateFailureMessage(Object error) {
    return 'AI応答の生成に失敗しました: $error';
  }

  @override
  String get chatGeneratingIndicator => '返信を生成中...';

  @override
  String get chatReviseDialogTitle => 'AI修正';

  @override
  String get chatReviseDialogHint => 'どう直したいか教えてください(例: もっと短く)';

  @override
  String get chatReviseConfirmButton => '修正する';

  @override
  String get chatDrawerStartFreshTitle => '最初からやり直す';

  @override
  String get chatDrawerStartFreshSubtitle => '現在の内容を保存してから最初からやり直せます';

  @override
  String get chatDrawerResumeTitle => '続きから';

  @override
  String get chatDrawerDeleteTitle => '会話を削除';

  @override
  String get chatDrawerProfileTitle => '会話プロフィール';

  @override
  String get chatDrawerChoicesTitle => '選択肢';

  @override
  String get chatDrawerChoicesDisabled => '使用しない';

  @override
  String get chatDrawerMemoryTitle => '記憶を見る';

  @override
  String get chatMemorySheetTitle => 'これまでの会話の要約';

  @override
  String get chatMemoryEmptyMessage => 'まだ要約された記憶がありません。会話が長くなると自動的に作られます。';

  @override
  String get chatDrawerExitButton => '会話ルームを退出';

  @override
  String get chatDisclaimerBanner => '回答はすべてAIが生成した内容です';

  @override
  String get chatInputHint => '内容を入力';

  @override
  String get chatModelSheetTitle => 'AIモデルを選択';

  @override
  String get chatModelSheetDescription =>
      '選択したプリセットの設定で会話が進みます。プリセットはマイページで管理できます。';

  @override
  String get chatModelSheetPresetSettingsLink => 'プリセット設定';

  @override
  String get chatModelSheetNoPresets => 'まだ作成したプリセットがありません';

  @override
  String get chatPresetSelectDefault => 'プリセットを選択';

  @override
  String get chatSheetStartFreshFromHere => 'ここから最初からやり直す';

  @override
  String get chatProfileSheetTitle => '自分の会話プロフィール';

  @override
  String get chatProfileSheetAddButton => '会話プロフィールを追加';

  @override
  String get chatSuggestSheetTitle => '次の会話の提案';

  @override
  String get chatSuggestUseHint => 'タップすると入力欄に入り、矢印を押すとすぐ送信します。';

  @override
  String chatSuggestFailureMessage(Object error) {
    return '次の会話の提案生成に失敗しました: $error';
  }

  @override
  String get chatSuggestEmptyMessage => '提案できる内容が見つかりませんでした。';

  @override
  String chatSnapshotFailureMessage(Object error) {
    return 'スナップショットの生成に失敗しました: $error';
  }

  @override
  String get chatSnapshotNotConfiguredMessage =>
      'マイページ > スナップショット設定で画像生成APIキーを先に登録してください。';

  @override
  String get characterDetailExportMenuItem => 'エクスポート';

  @override
  String get characterDetailContinueChatButton => '会話する';

  @override
  String get characterDetailCharacterSectionTitle => 'キャラクター';

  @override
  String get characterDetailIntroSectionTitle => 'イントロ';

  @override
  String get characterDetailIntroNarratorLabel => 'ナレーション';

  @override
  String get characterDetailIntroUserLabel => '私';

  @override
  String get characterDetailIntroImageLabel => '画像';

  @override
  String get plotEditTabPrompt => 'プロンプト';

  @override
  String get plotEditTabLorebook => 'ロアブック';

  @override
  String get plotEditTabAbout => '紹介';

  @override
  String plotEditDefaultCharacterName(Object index) {
    return 'キャラクター$index';
  }

  @override
  String get plotEditAppBarTitle => 'プロット';

  @override
  String get plotEditExportCardMenuItem => 'SillyTavernカードとしてエクスポート';

  @override
  String get plotEditExportDataMenuItem => '専用形式でエクスポート(全データ)';

  @override
  String get plotEditSaveButtonEdit => '更新';

  @override
  String get plotEditSaveButtonCreate => '作成';

  @override
  String get plotEditExportSuccessMessage => 'SillyTavernカードとしてエクスポートしました。';

  @override
  String get plotEditExportDataSuccessMessage => '専用形式(.mzplot)でエクスポートしました。';

  @override
  String plotEditExportFailureMessage(Object error) {
    return 'エクスポートに失敗しました: $error';
  }

  @override
  String plotEditCharCountLabel(Object count) {
    return '$count文字';
  }

  @override
  String get plotEditBasicSettingsTitle => '基本設定';

  @override
  String get plotEditTitleFieldLabel => 'タイトル';

  @override
  String get plotEditDescriptionFieldLabel => '説明';

  @override
  String get plotEditAddCharacterButton => 'キャラクター追加';

  @override
  String get plotEditRepresentativeBadge => '代表';

  @override
  String get plotEditCharacterImagePlaceholder => 'キャラクター画像';

  @override
  String get plotEditNameFieldLabel => '名前';

  @override
  String get plotEditLorebookSavePlotFirst =>
      'プロットを先に保存するとロアブックを接続できます。\nプロンプトタブでタイトル・キャラクターを入力し、上部の保存ボタンを押してください。';

  @override
  String get plotEditLorebookConnectTitle => 'ロアブックを接続してください';

  @override
  String get plotEditLorebookConnectDescription =>
      'ロアブックに登録したキーワードが言及されるたびに\n作成した内容がAIに伝わります';

  @override
  String plotEditLorebookConnectButton(Object linked) {
    return 'ロアブック接続 ($linked件)';
  }

  @override
  String get plotEditIntroHintNarrator => '*状況を説明してください*';

  @override
  String get plotEditIntroHintUser => 'ユーザーメッセージを入力してください';

  @override
  String plotEditIntroHintCharacter(Object name) {
    return '$nameのセリフを入力してください';
  }

  @override
  String get plotEditEditContentDialogTitle => '内容を編集';

  @override
  String get plotEditIntroSavePlotFirst =>
      'プロットを先に保存するとイントロを作成できます。\nプロンプトタブでタイトル・キャラクターを入力し、上部の保存ボタンを押してください。';

  @override
  String get plotEditIntroAiGenerateButton => 'AIで生成';

  @override
  String get plotEditIntroFirstSceneTitle => '最初の状況を作成してください';

  @override
  String get plotEditIntroEmptyMessage =>
      'まだ作成されたイントロがありません。下の入力欄から最初の行を追加してみましょう。';

  @override
  String get plotEditProfileMarkerLabel => '会話プロフィール選択タイミング';

  @override
  String get plotProfileSectionTitle => 'プレイするユーザーが使う会話プロフィールを作成してください';

  @override
  String get plotProfileSectionDescription =>
      'このプロットだけで使う専用プロフィールです。個数の制限はありません。';

  @override
  String get plotProfileSavePlotFirst =>
      'プロットを先に保存すると会話プロフィールを作成できます。\nプロンプトタブでタイトル/キャラクターを入力し、上部の保存ボタンを押してください。';

  @override
  String get plotProfileAddButton => '会話プロフィールを追加';

  @override
  String get plotProfileUseGlobalNameLabel => 'プレイするユーザーの名前を使う';

  @override
  String plotProfileUseGlobalNameDescription(String name) {
    return 'チェックするとマイページの既定プロフィール名($name)がそのまま使われます';
  }

  @override
  String get plotProfileShortIntroLabel => '短い紹介';

  @override
  String get plotProfileShortIntroDescription => 'カードに表示される一行紹介です。AIには伝わりません。';

  @override
  String get plotProfileDescriptionLabel => '説明';

  @override
  String get plotProfileDescriptionHint =>
      'キャラクターを作るときのように具体的な説明を書くといいです。\n例) 18歳、身長181cm、格好良い顔と首位を逃さない成績で皆に人気のある模範生';

  @override
  String get plotProfilePickerTitle => 'プロフィールを選択してください';

  @override
  String get plotProfilePickerSwipeHint => '横にスワイプして他のプロフィールを見る';

  @override
  String get plotProfilePickerSelectButton => '選択';

  @override
  String get plotProfilePickerListTitle => 'プロフィールを選択してください';

  @override
  String get plotEditAddImageTooltip => '画像を追加(AIには伝わりません)';

  @override
  String get plotEditComposerNarrator => 'ナレーター';

  @override
  String get plotEditAddHashtagDialogTitle => 'ハッシュタグ追加';

  @override
  String get plotEditHashtagHint => '#なしで入力してください';

  @override
  String get plotEditCoverTitle => 'カバー';

  @override
  String get plotEditCoverImagePlaceholder => 'カバー画像';

  @override
  String get plotEditShortIntroLabel => '短い紹介';

  @override
  String get plotEditShortIntroHint => 'タイトルと一緒に表示される短い紹介を入力してください';

  @override
  String get plotEditHashtagsLabel => 'ハッシュタグ';

  @override
  String plotEditHashtagAddButton(Object count) {
    return '追加 $count/10';
  }

  @override
  String get plotEditAboutSectionTitle => '紹介文';

  @override
  String get plotEditAboutSectionDescription =>
      '詳細ページに表示する内容や画像を追加してください。\nこの内容はAIには伝わりません。';

  @override
  String get plotEditAboutFieldHint =>
      '詳細ページに表示する内容を書いてください。\nこの内容はAIには伝わりません。';

  @override
  String get aiPresetScreenDescription => '会話で使うAIプリセットを作成・管理しましょう。';

  @override
  String get aiPresetScreenAddButton => 'プリセット追加';

  @override
  String get aiPresetEditTitleEdit => 'プリセットを編集';

  @override
  String get aiPresetEditTitleCreate => 'プリセットを追加';

  @override
  String get aiPresetNameHint => '例: 基本スタイル';

  @override
  String get aiPresetDescHint => 'このプリセットを一言で紹介してください';

  @override
  String get aiPresetBaseUrlHint => '例: https://api.openai.com/v1';

  @override
  String get aiPresetModelNameLabel => 'モデル名';

  @override
  String get aiPresetModelNameHint => '例: gpt-4o-mini, claude-sonnet-5';

  @override
  String get aiPresetWalletWarning => 'あなたの財布が悲鳴を上げています！';

  @override
  String get aiPresetApiKeyLabel => 'APIキー';

  @override
  String get aiPresetApiKeyStorageNote => '端末内にのみ安全に保存されます';

  @override
  String get aiPresetApiKeyHint => '取得したAPIキーを入力してください';

  @override
  String get aiPresetApiKeyGuideButton => 'キー発行案内';

  @override
  String get apiKeyGuideDialogTitle => 'APIキー発行案内';

  @override
  String get apiKeyGuideOpenButton => '開く';

  @override
  String get apiKeyGuideOpenRouterDescription =>
      '1つのAPIキーで様々なモデルを使えるルーターサービスです。';

  @override
  String get apiKeyGuideFeatherlessDescription =>
      'オープンソースモデルを定額でほぼ無制限に使えるサービスです。';

  @override
  String get apiKeyGuideFeatherlessReferralNote => 'このリンクから登録すると初月10ドル割引になります。';

  @override
  String get apiKeyGuideAtlasCloudDescription => '複数のモデルを従量課金で使えるサービスです。';

  @override
  String get apiKeyGuideAtlasCloudReferralNote => 'このリンクから登録すると5ドル追加チャージされます。';

  @override
  String get apiKeyGuideNanoGptDescription =>
      'ChatGPT・Claude・Geminiなど数百のAIモデルをひとつに。従量課金で使い、プライバシーを守り、OpenAI互換APIで開発できます。';

  @override
  String get aiPresetAdvancedSettingsTitle => '詳細設定';

  @override
  String get aiPresetAdvancedSettingsDescription =>
      'すべて任意です。空欄の場合はリクエストに含まれません。';

  @override
  String get aiPresetTemperatureHint => '例: 1.0';

  @override
  String get aiPresetTopKHint => '例: 40';

  @override
  String get aiPresetMaxTokensHint => '例: 1024';

  @override
  String get aiPresetContextLengthHint => '直近何件のメッセージまで含めるか';

  @override
  String get aiPresetAdditionalPromptLabel => '追加システムプロンプト';

  @override
  String get aiPresetAdditionalPromptHint => '基本プロンプトの後に追加する指示(任意)';

  @override
  String get aiPresetSaveButton => '保存する';

  @override
  String get aiPresetDefaultSectionTitle => 'デフォルトプリセット';

  @override
  String get aiPresetApplyDefaultLabel => '新しい会話・ゲームでデフォルトとして使う';

  @override
  String get aiPresetApplyDefaultDescription =>
      'プリセットを選んでいないすべての会話とゲームがこのプリセットを使います。会話中はいつでも別のプリセットに切り替えられます。';

  @override
  String get aiPresetReasoningEffortLabel => '推論の深さ(Reasoning effort)';

  @override
  String get aiPresetReasoningEffortDescription =>
      '推論モデルが答える前にどれくらい深く考えるかを指定します。ローカルモデルは思考モードがオンになり、リモートモデルは対応している場合のみ適用されます。';

  @override
  String get aiPresetReasoningEffortOff => 'オフ';

  @override
  String get aiPresetReasoningEffortLow => '低い';

  @override
  String get aiPresetReasoningEffortMedium => '普通';

  @override
  String get aiPresetReasoningEffortHigh => '高い';

  @override
  String get aiPresetAdvancedMenuTitle => '詳細オプション';

  @override
  String get aiPresetAdvancedMenuDescription =>
      'Top K・Top P・ペナルティ・推論・リトライなどの残りの設定はこちら。すべて任意です。';

  @override
  String get aiPresetTopPLabel => 'Top P';

  @override
  String get aiPresetTopPHint => '例: 1.0';

  @override
  String get aiPresetFrequencyPenaltyLabel => 'Frequency Penalty';

  @override
  String get aiPresetFrequencyPenaltyHint => '例: 0.0';

  @override
  String get aiPresetPresencePenaltyLabel => 'Presence Penalty';

  @override
  String get aiPresetPresencePenaltyHint => '例: 0.0';

  @override
  String get aiPresetSamplingDescription =>
      'Top Pは0〜1、ペナルティは-2〜2の範囲で送信します。空欄の場合はリクエストに含まれません。';

  @override
  String get aiPresetReasoningPrefillLabel => 'Reasoning Prefill';

  @override
  String get aiPresetReasoningPrefillDescription =>
      'Kimi K3のようにアシスタントのプリフィルで推論を誘導するモデル用です。オンにすると下の内容をリクエスト末尾にassistantメッセージとして追加します。';

  @override
  String get aiPresetReasoningPrefillHint => '例: <think>\n(空欄ならプリフィルなしで送信します)';

  @override
  String get aiPresetHideReasoningLabel => '思考過程を隠す';

  @override
  String get aiPresetHideReasoningDescription =>
      '推論内容を公開するモデルでのみ意味があります。オンにすると生成中の思考過程を表示しません。';

  @override
  String get aiPresetAutoRetryOnRefusalLabel => '拒否時に自動リトライ';

  @override
  String get aiPresetAutoRetryOnRefusalDescription =>
      'モデルがリクエストを拒否したと思われる場合(セーフティフィルターなど)、破棄して下の回数まで再生成します。';

  @override
  String get aiPresetRefusalMaxRetriesLabel => '最大リトライ回数';

  @override
  String get aiPresetFetchModelsButton => 'モデル一覧を取得';

  @override
  String get aiPresetFetchModelsLoading => '取得中...';

  @override
  String get aiPresetFetchModelsHint =>
      'Base URLの/modelsから一覧を取得し、モデル名の自動補完と推論対応表示に使います。';

  @override
  String aiPresetFetchModelsSuccess(Object count) {
    return '$count件のモデルを取得しました。';
  }

  @override
  String aiPresetFetchModelsFailure(Object error) {
    return 'モデル一覧を取得できませんでした: $error';
  }

  @override
  String get aiPresetReasoningSupported => 'このモデルは推論パラメータに対応しているようです。';

  @override
  String get aiPresetReasoningUnsupported => 'このモデルは推論パラメータに対応していないようです。';

  @override
  String get aiPresetReasoningUnknown => 'このモデルの推論対応状況は分かりません。';

  @override
  String get aiPresetEndpointFormatLabel => 'エンドポイント形式';

  @override
  String get aiPresetEndpointFormatDescription =>
      '選択した形式に合わせたリクエスト/レスポンス処理で通信します。';

  @override
  String get aiPresetEndpointFormatOpenAi => 'OpenAI互換';

  @override
  String get aiPresetEndpointFormatAnthropic => 'Anthropic';

  @override
  String get aiPresetSupportsVisionLabel => '画像認識(ビジョン)対応';

  @override
  String get aiPresetSupportsVisionDescription =>
      'オンにすると、ZedTalkで添付した画像をこのプリセットのモデルに一緒に送ります。実際に画像を理解できるモデルの場合のみオンにしてください。';

  @override
  String get aiPresetOpenRouterSectionTitle => 'OpenRouter専用オプション';

  @override
  String get aiPresetOpenRouterSectionDescription =>
      'Base URLがopenrouter.aiの場合のみ適用されます。';

  @override
  String get aiPresetOpenRouterZdrOnlyLabel => 'ZDR提供者のみ使用';

  @override
  String get aiPresetOpenRouterZdrOnlyDescription =>
      'データを保持しない(Zero Data Retention)提供者にのみルーティングします。';

  @override
  String get aiPresetOpenRouterExcludeChinaLabel => '中国の提供者を除外';

  @override
  String get aiPresetOpenRouterExcludeChinaDescription =>
      'アリババなど中国拠点の提供者をルーティングから除外します。';

  @override
  String get aiPresetOpenRouterExcludeTrainingLabel => '学習利用提供者を除外';

  @override
  String get aiPresetOpenRouterExcludeTrainingDescription =>
      'リクエストデータを学習に利用する可能性がある提供者を除外します。';

  @override
  String get lorebookConnectTitle => 'ロアブック接続';

  @override
  String get lorebookConnectNoneButton => '接続しない';

  @override
  String lorebookConnectConfirmButton(Object count) {
    return '接続する ($count件)';
  }

  @override
  String get lorebookDetailDeletedMessage => '削除されたロアブックです';

  @override
  String get lorebookInfoTabLabel => 'ロア情報';

  @override
  String get lorebookLinkedPlotsTabLabel => '接続プロット';

  @override
  String get lorebookPlotConnectTabLabel => 'プロット接続';

  @override
  String get lorebookDetailEditMenuItem => 'ロアブックを編集';

  @override
  String get lorebookDetailNoEntriesMessage => '作成された項目がありません';

  @override
  String get lorebookDetailNoLinkedPlotsMessage => '接続されたプロットがありません';

  @override
  String get lorebookEditAppBarTitle => 'ロアブック';

  @override
  String get lorebookEditSaveButtonCreate => '登録';

  @override
  String get lorebookEditSaveFirstMessage => 'ロアブックを先に登録するとプロットを接続できます。';

  @override
  String get lorebookEditIntroDescription =>
      '紹介文はAIには伝わりません。\nロアブックを管理する用途にご活用ください。';

  @override
  String get lorebookEditTitleFieldLabel => 'ロアブックタイトル';

  @override
  String get lorebookEditEntriesSectionTitle => '項目';

  @override
  String get lorebookEditAddEntryButton => '項目追加';

  @override
  String lorebookEditEntryCardTitle(Object index) {
    return '項目 $index';
  }

  @override
  String get lorebookEditEntryTitleHint => 'タイトルを入力してください';

  @override
  String get lorebookEditKeywordsLabel => 'キーワード';

  @override
  String get lorebookEditKeywordsHint =>
      'キーワードをカンマ(,)で区切って入力してください。\n入力したキーワードが言及されると、下に書いた内容がAIに伝わります。';

  @override
  String get lorebookEditContentLabel => '内容';

  @override
  String get lorebookEditContentHint => 'キーワード言及時にAIへ伝える内容を入力してください。';

  @override
  String get lorebookEditConnectPlotsTitle => 'プロットを接続してください';

  @override
  String get lorebookEditConnectPlotsDescription =>
      'プロットを接続すると、キーワードが言及されるたびに\nロアブックの世界観がAIに伝わります';

  @override
  String lorebookConnectButtonWithCount(Object count) {
    return '接続する ($count)';
  }

  @override
  String get profileEditNameDescription => 'キャラクターがこう呼んでくれます';

  @override
  String get profileEditDescriptionLabel => '説明(任意)';

  @override
  String get profileEditVnStandingImageLabel => 'ビジュアルノベル用スタンディング画像';

  @override
  String get profileEditVnStandingImageDescription =>
      'プレイアブルキャラクターを使わないビジュアルノベルで、自分が話すときに表示する全身画像です';

  @override
  String get profileEditVnStandingImageSelectButton => '画像を選択';

  @override
  String get profileEditVnStandingImageClearButton => '削除';

  @override
  String get profileExportButton => '専用形式でエクスポート';

  @override
  String get profileExportSuccessMessage => '対話プロフィールをエクスポートしました。';

  @override
  String profileExportFailureMessage(Object error) {
    return 'エクスポートに失敗しました: $error';
  }

  @override
  String get profileImportButton => '専用形式からインポート';

  @override
  String get profileImportSuccessMessage => '対話プロフィールをインポートしました。';

  @override
  String profileImportFailureMessage(Object error) {
    return 'インポートに失敗しました: $error';
  }

  @override
  String get profileEditScopeSectionTitle => '適用範囲';

  @override
  String get profileEditDefaultSectionTitle => 'デフォルト会話プロフィール';

  @override
  String get profileEditApplyDefaultTitle => '新しい会話開始時にこのプロフィールを適用';

  @override
  String get profileEditApplyDefaultDescription => '会話中に別のプロフィールに切り替えられます';

  @override
  String get resumeNoSavedConversations => '保存された会話がありません';

  @override
  String get resumeJustNow => 'たった今';

  @override
  String resumeMinutesAgo(Object count) {
    return '$count分前';
  }

  @override
  String resumeHoursAgo(Object count) {
    return '$count時間前';
  }

  @override
  String resumeDaysAgo(Object count) {
    return '$count日前';
  }

  @override
  String resumeSavedAtLabel(Object date) {
    return '$dateに保存された会話';
  }

  @override
  String get resumeNoSavedMessage => '保存されたメッセージがありません';

  @override
  String get tokenUsageTitle => 'トークン使用履歴';

  @override
  String get tokenUsageDeleteAllButton => '全削除';

  @override
  String get tokenUsageDeleteAllConfirmTitle => '履歴をすべて削除しますか?';

  @override
  String get tokenUsageDeleteAllConfirmContent => '削除すると元に戻せません。';

  @override
  String get tokenUsageEmptyMessage => 'まだ使用履歴がありません';

  @override
  String tokenUsageProviderLabel(Object provider, Object presetName) {
    return '提供元: $provider ・ $presetName';
  }

  @override
  String tokenUsageBreakdown(Object prompt, Object completion, Object total) {
    return '入力 $prompt ・ 出力 $completion ・ 合計 $total';
  }

  @override
  String get startFreshDialogTitle => '会話を最初からやり直しますか?';

  @override
  String get startFreshDialogDescription => '保存した会話は「続きから」で\nいつでもまた再開できます';

  @override
  String get startFreshDialogSaveCheckbox => '現在の会話を保存する';

  @override
  String get startFreshFromHereDialogTitle => 'ここから最初からやり直しますか?';

  @override
  String get startFreshFromHereDialogDescription =>
      '既存の会話は「続きから」で\nいつでもまた再開できます';

  @override
  String get systemPromptButtonLabel => 'システムプロンプト設定';

  @override
  String get systemPromptWarning =>
      '本当に必要な場合のみ修正してください。誤って修正するとAIの応答がおかしくなることがあります。';

  @override
  String get systemPromptPlaceholderHintTitle => '使用できるプレースホルダー';

  @override
  String get systemPromptPlaceholderHintBody =>
      '次の名前を二重中括弧で囲むと実際の値に自動的に置き換わります: plot_title, plot_description, characters_block, example_character_name, user_profile_name, lore_block, extra_block\nただしuserはAIが応答にそのまま残す必要があるトークンなので削除しないでください。';

  @override
  String get systemPromptResetButton => 'デフォルトに戻す';

  @override
  String get systemPromptResetConfirmTitle => 'デフォルトに戻しますか?';

  @override
  String get systemPromptResetConfirmContent =>
      '現在の修正内容は消え、デフォルトのシステムプロンプトに戻ります。';

  @override
  String get systemPromptSavedMessage => '保存しました。';

  @override
  String get systemPromptResetDoneMessage => 'デフォルトに戻しました。';

  @override
  String get snapshotSettingsTitle => 'スナップショット設定';

  @override
  String get snapshotSettingsDescription =>
      'チャットでスナップショットを押すと、今の状況をAIが要約して、下で設定したエンドポイントで画像を生成します。';

  @override
  String get snapshotSettingsProviderLabel => '画像生成エンドポイント';

  @override
  String get snapshotSettingsApiKeyLabel => 'APIキー';

  @override
  String get snapshotSettingsApiKeyHint => '選択したエンドポイントのAPIキーを入力してください';

  @override
  String get snapshotSettingsModelNameLabel => '画像モデル名';

  @override
  String get snapshotSettingsModelNameHint =>
      '例: google/gemini-2.5-flash-image';

  @override
  String get snapshotSettingsSaveButton => '保存する';

  @override
  String get snapshotSettingsSavedMessage => '保存しました。';

  @override
  String get createTabAiGenerateButton => 'AIで生成';

  @override
  String get plotAiGenerateTitle => 'AIでプロット生成';

  @override
  String get plotAiGeneratePresetLabel => '使用するAIプリセット';

  @override
  String get plotAiGeneratePresetEmptyHint => '先に環境設定 > AI設定でAIプリセットを作成してください。';

  @override
  String get plotAiGeneratePlotTypeLabel => 'プロットの種類';

  @override
  String get plotAiGeneratePlotTypeStoryChat => 'ストーリーチャット';

  @override
  String get plotAiGeneratePlotTypeVisualNovel => 'ビジュアルノベル';

  @override
  String get plotAiGeneratePromptLabel => 'どんなプロットを作りますか?';

  @override
  String get plotAiGeneratePromptHint => 'ジャンル、背景、登場人物の特徴などを自由に説明してください';

  @override
  String get plotAiGenerateWebSearchLabel => 'Web検索で参考資料を探す';

  @override
  String get plotAiGenerateWebSearchUnsupportedHint =>
      '選択したプリセットはネイティブWeb検索に対応していません(OpenRouterまたはOpenAI系のみ対応)。';

  @override
  String get plotAiGenerateLoreLengthLabel => 'ロアの長さ';

  @override
  String get plotAiGenerateLoreLengthShort => '短め';

  @override
  String get plotAiGenerateLoreLengthMedium => '普通';

  @override
  String get plotAiGenerateLoreLengthLong => '長め';

  @override
  String get plotAiGenerateAccuracyLabel => '正確さ';

  @override
  String get plotAiGenerateAccuracyAccurate => '正確(Accurate)';

  @override
  String get plotAiGenerateAccuracyMixed => 'ミックス(Mixed)';

  @override
  String get plotAiGenerateSubmitButton => '生成する';

  @override
  String get plotAiGeneratePromptEmptyMessage => 'まずどんなプロットを作りたいか説明してください。';

  @override
  String plotAiGenerateFailureMessage(Object error) {
    return 'プロットの生成に失敗しました: $error';
  }

  @override
  String get plotAiGenerateGeneratingMessage => 'AIがプロットを生成しています...';

  @override
  String get lanSyncSectionTitle => 'LAN同期';

  @override
  String get lanSyncScreenTitle => 'LAN同期';

  @override
  String get lanSyncExportSectionTitle => 'この端末からエクスポート';

  @override
  String get lanSyncExportSectionDescription =>
      '同じWi-Fi/LANに接続した別の端末から下記情報で接続すると、全データを取得できます。';

  @override
  String get lanSyncStartHostButton => '接続待機を開始';

  @override
  String get lanSyncStopHostButton => '中止';

  @override
  String get lanSyncWaitingMessage => '他の端末からの接続を待っています...';

  @override
  String get lanSyncAddressLabel => 'アドレス';

  @override
  String get lanSyncPortLabel => 'ポート';

  @override
  String get lanSyncPinLabel => 'PIN';

  @override
  String get lanSyncExportedMessage => '転送が完了しました。';

  @override
  String lanSyncExportFailedMessage(Object error) {
    return '転送に失敗しました: $error';
  }

  @override
  String get lanSyncNoAddressWarning =>
      'この端末でLANアドレスが見つかりませんでした。Wi-Fi接続を確認してください。';

  @override
  String get lanSyncImportSectionTitle => '他の端末から取り込む';

  @override
  String get lanSyncImportSectionDescription =>
      'エクスポート側の画面に表示されたアドレス/ポート/PINを入力してください。';

  @override
  String get lanSyncHostFieldLabel => 'アドレス(IP)';

  @override
  String get lanSyncPortFieldLabel => 'ポート';

  @override
  String get lanSyncPinFieldLabel => 'PIN';

  @override
  String get lanSyncImportButton => '取り込む';

  @override
  String get lanSyncImportConfirmTitle => '全データを置き換え';

  @override
  String get lanSyncImportConfirmContent => '受信したデータでこの端末の全データを上書きします。元に戻せません。';

  @override
  String lanSyncImportFailedMessage(Object error) {
    return '取り込みに失敗しました: $error';
  }

  @override
  String createTabSelectedCount(int count) {
    return '$count件選択中';
  }

  @override
  String get createTabDeleteSelectedConfirmTitle => 'プロットを削除';

  @override
  String get createTabDeleteSelectedConfirmContent =>
      '選択したプロットを削除しますか?元に戻せません。';

  @override
  String get createTabExportPackageButton => 'パッケージとしてエクスポート(.mzpack)';

  @override
  String createTabExportPackageSuccessMessage(int count) {
    return '$count件のプロットをエクスポートしました。';
  }

  @override
  String createTabExportPackageFailureMessage(Object error) {
    return 'エクスポートに失敗しました: $error';
  }

  @override
  String get createTabImportFromPackageTitle => 'プロットパッケージから読み込む(.mzpack)';

  @override
  String get createTabImportFromPackageSubtitle => '複数のプロットを一度に読み込みます';

  @override
  String createTabImportPackageSuccessMessage(int count) {
    return '$count件のプロットを読み込みました。';
  }

  @override
  String get conversationTabTalkLabel => 'トーク';

  @override
  String get characterDetailTalkButton => 'ZedTalk';

  @override
  String get talkListEmpty => 'まだトークしたキャラクターがいません';

  @override
  String get talkAttachmentSheetTitle => '添付';

  @override
  String get talkAttachmentImageOption => '画像';

  @override
  String get talkAttachmentVideoOption => '動画';

  @override
  String get talkAttachmentDocumentOption => 'ドキュメント';

  @override
  String get talkVisionUnsupportedNote =>
      'このプリセットは画像認識に対応していないため、添付した画像はAIに送信されません。';

  @override
  String get talkPresetSheetTitle => '使用するAIプリセット';

  @override
  String get talkNoPresetMessage => 'まずAIプリセットを選んでください。';

  @override
  String get talkDeleteConfirmTitle => 'トークを削除';

  @override
  String get talkDeleteConfirmContent => '選択したトークを削除しますか?元に戻せません。';

  @override
  String get talkCharacterPickerTitle => '会話するキャラクターを選んでください';

  @override
  String get talkDrawerStartFreshTitle => '最初から始める';

  @override
  String get talkDrawerStartFreshSubtitle => '新しいトークルームを作ります';

  @override
  String get talkDrawerResumeTitle => '他のトークルーム';

  @override
  String get talkDrawerDeleteTitle => 'トークルームを削除';

  @override
  String get talkDrawerProfileTitle => '会話プロフィール';

  @override
  String get talkDrawerChoicesTitle => '選択肢';

  @override
  String get talkDrawerExitButton => 'トークルームを退出';

  @override
  String get talkResumeSheetTitle => '他のトークルーム';

  @override
  String get talkResumeSheetEmpty => 'このプロットの他のトークルームはありません';

  @override
  String get talkSheetStartFreshFromHere => 'ここから最初から始める';

  @override
  String get talkEditMessageTitle => 'メッセージを編集';

  @override
  String get lorebookImportButtonTooltip =>
      'インポート(SillyTavern World Info / JanitorAI)';

  @override
  String get lorebookExportButtonTooltip => 'SillyTavern World Infoでエクスポート';

  @override
  String lorebookImportSuccessMessage(Object count) {
    return '$count件の項目を読み込みました。保存を押すと反映されます。';
  }

  @override
  String lorebookImportFailureMessage(Object error) {
    return 'インポートに失敗しました: $error';
  }

  @override
  String get lorebookExportSuccessMessage => 'World Info JSONでエクスポートしました。';

  @override
  String lorebookExportFailureMessage(Object error) {
    return 'エクスポートに失敗しました: $error';
  }

  @override
  String get createTabImportTargetSheetTitle => 'インポート先を選んでください';

  @override
  String get createTabImportTargetNewPlot => '新しいプロットとして作成';

  @override
  String get createTabImportLorebookTargetSheetTitle => 'ロアブックをどう追加しますか?';

  @override
  String get createTabImportLorebookTargetNew => '新しいロアブックを作成';

  @override
  String get myPageSummarySettingsButton => '要約(長期記憶)設定';

  @override
  String get summarySettingsTitle => '要約(長期記憶)設定';

  @override
  String get summarySettingsDescription =>
      'AIプリセットにコンテキスト長(最近のメッセージ数の上限)が設定されていると、その範囲を超えた古い会話を自動で要約してシステムプロンプトに含めます。ここでこの機能をオフにしたり、要約プロンプトや使用するプリセットを指定できます。';

  @override
  String get summarySettingsEnabledLabel => '長期記憶の要約を使う';

  @override
  String get summarySettingsPromptLabel => '要約プロンプト';

  @override
  String get summarySettingsPromptHint => '空欄なら既定のプロンプトを使います';

  @override
  String get summarySettingsPresetLabel => '要約に使うプリセット';

  @override
  String get summarySettingsPresetDefaultOption => 'チャットと同じプリセットを使う';

  @override
  String get summarySettingsSaveButton => '保存';

  @override
  String get summarySettingsSavedMessage => '保存しました。';

  @override
  String get vnEditAppBarTitleCreate => 'ビジュアルノベル作成';

  @override
  String get vnEditAppBarTitleEdit => 'ビジュアルノベル編集';

  @override
  String get vnEditSaveButtonCreate => '制作';

  @override
  String get vnEditSaveButtonEdit => '修正';

  @override
  String get vnEditSavedMessage => '保存しました';

  @override
  String get vnEditTitleRequiredMessage => 'タイトルを入力してください';

  @override
  String get vnEditTabContents => 'コンテンツ';

  @override
  String get vnEditTabInfo => '紹介';

  @override
  String get vnEditTabPlaySettings => 'プレイ設定';

  @override
  String get vnEditTitleFieldLabel => 'タイトル';

  @override
  String get vnEditTitleFieldHint => 'プロットのタイトルを入力してください';

  @override
  String vnEditCharCountLabel(int count) {
    return '$count文字';
  }

  @override
  String get vnEditWorldviewLabel => '世界観';

  @override
  String get vnEditWorldviewHint => 'あなただけの独創的な世界観を書いてください';

  @override
  String get vnEditHashtagsLabel => 'ハッシュタグ';

  @override
  String vnEditHashtagAddButton(int count) {
    return '追加 $count/10';
  }

  @override
  String get vnEditAddHashtagDialogTitle => 'ハッシュタグ追加';

  @override
  String get vnEditHashtagHint => '#なしで入力してください';

  @override
  String get vnEditCharactersSectionTitle => '登場人物';

  @override
  String get vnEditCharactersEmptyMessage => 'プロットを共に導く人物を追加してください';

  @override
  String get vnEditAddCharacterButton => '新しい人物を追加';

  @override
  String get vnEditPlayableSectionTitle => 'プレイアブルキャラクター';

  @override
  String get vnEditPlayableEmptyMessage => 'プレイヤーが選べる主人公を作成してください';

  @override
  String get vnEditSelectExistingCharacterButton => '登場人物から選択';

  @override
  String get vnEditSelectExistingCharacterDialogTitle => '登場人物から選択';

  @override
  String get vnEditSelectExistingCharacterEmptyMessage => '選択できる登場人物がいません';

  @override
  String get vnEditBackgroundsSectionTitle => '背景';

  @override
  String get vnEditBackgroundsEmptyMessage => 'プロットの没入感を高める背景を作成してください';

  @override
  String get vnEditAddBackgroundButton => '新しい背景を追加';

  @override
  String get vnEditAddBackgroundDialogTitle => '新しい背景を追加';

  @override
  String get vnEditEditBackgroundDialogTitle => '背景を編集';

  @override
  String get vnEditBackgroundImageLabel => '背景画像';

  @override
  String get vnEditBackgroundTitleLabel => 'タイトル';

  @override
  String get vnEditBackgroundTitleHint => '例）学校の教室_昼';

  @override
  String get vnEditSavePlotFirstMessage => 'タイトルと世界観を入力し、上の保存ボタンを押してください';

  @override
  String get vnEditDeleteCharacterConfirmMessage =>
      'この人物を削除しますか？表情画像も一緒に削除されます。';

  @override
  String get vnEditDeleteBackgroundConfirmMessage => 'この背景を削除しますか？';

  @override
  String get vnEditCharacterFormTitleCreate => '新しい人物';

  @override
  String get vnEditCharacterFormTitleEdit => '人物を編集';

  @override
  String get vnEditCharacterNameLabel => '名前';

  @override
  String get vnEditCharacterNameHint => '名前を入力してください';

  @override
  String get vnEditCharacterShortDescLabel => '短い説明';

  @override
  String get vnEditCharacterShortDescHint => '人物の特徴を短く紹介してください';

  @override
  String get vnEditCharacterPersonaLabel => '人物説明';

  @override
  String get vnEditCharacterPersonaHint =>
      '話し方、性格、癖などAIが人物を表現する際に参考にする特徴を書いてください';

  @override
  String get vnEditCharacterImageLabel => '人物イメージ';

  @override
  String get vnEditCharacterImagePlaceholder => '全身画像を追加';

  @override
  String get vnEditSpritePlacementSectionTitle => '人物配置';

  @override
  String get vnEditSpritePlacementPreviewEmptyMessage => '人物画像を追加するとプレビューできます';

  @override
  String vnEditSpriteScaleLabel(String scale) {
    return 'サイズ倍率 ${scale}x';
  }

  @override
  String get vnEditSpriteOffsetXLabel => '横位置';

  @override
  String get vnEditSpriteOffsetYLabel => '縦位置';

  @override
  String get vnEditExpressionSectionTitle => '表情画像（任意）';

  @override
  String get vnEditExpressionSavePlotFirstMessage => '先に人物を保存すると表情を追加できます';

  @override
  String get vnEditExpressionAddTile => '画像追加';

  @override
  String get vnEditExpressionJoy => '喜び';

  @override
  String get vnEditExpressionSad => '悲しみ';

  @override
  String get vnEditExpressionAngry => '怒り';

  @override
  String get vnEditExpressionWorried => '心配';

  @override
  String get vnEditExpressionSurprised => '驚き';

  @override
  String get vnEditExpressionConfused => '疑問';

  @override
  String get vnEditExpressionDefault => '基本イメージ';

  @override
  String get vnEditCharacterPickEntryLabel => 'プレイアブルキャラクター選択';

  @override
  String get vnEditCharacterPickEntryHint =>
      'イントロ再生中、この位置でプレイヤーがキャラクターを選びます。ドラッグで順序のみ変更できます。';

  @override
  String get vnEditIntroEmptyMessage => 'まだターンがありません。下のボタンで最初のターンを追加してみましょう。';

  @override
  String get vnEditAddTurnButton => 'ターン追加';

  @override
  String get vnEditSceneTypeDialogue => '対話型';

  @override
  String get vnEditSceneTypeDirection => '演出型';

  @override
  String get vnEditSpeakerNarratorLabel => 'ナレーター';

  @override
  String get vnEditNoChangeLabel => '変化なし';

  @override
  String get vnEditIntroContentHint => '内容を入力してください';

  @override
  String get vnEditDirectionCaptionHint => '短い演出文を入力してください';

  @override
  String vnEditChoicesSectionTitle(int count) {
    return '選択肢 $count/4';
  }

  @override
  String get vnEditAddChoiceButton => '選択肢を追加';

  @override
  String get vnEditChoiceContentHint => '選択肢の内容を入力してください';

  @override
  String get vnEditUseDiceLabel => 'サイコロを使用';

  @override
  String get vnEditDifficultyEasy => '簡単';

  @override
  String get vnEditDifficultyMedium => '普通';

  @override
  String get vnEditDifficultyHard => '難しい';

  @override
  String get vnEditCoverTitle => 'カバー';

  @override
  String get vnEditCoverImagePlaceholder => 'カバー画像';

  @override
  String get vnEditShortIntroLabel => '短い紹介';

  @override
  String get vnEditShortIntroHint => 'タイトルと一緒に表示される短い紹介を入力してください';

  @override
  String get vnEditPlaySettingsSectionTitle => 'プレイ方式';

  @override
  String get vnEditInputModeLabel => '基本入力方式';

  @override
  String get vnEditInputModeChoice => '選択肢';

  @override
  String get vnEditInputModeFreeText => '直接入力';

  @override
  String get vnEditInputModeChoiceDescription => '用意された選択肢の中から選んで答えます';

  @override
  String get vnEditInputModeFreeTextDescription => 'プレイヤーが直接回答を入力します';

  @override
  String get vnEditAiAssistLabel => 'AI入力アシスト';

  @override
  String get vnEditAiAssistDescription =>
      'AIがプレイヤーの入力を整え、プレイアブルキャラクターの画像も一緒に表示します。';

  @override
  String get vnEditDiceEventLabel => 'サイコロイベント';

  @override
  String get vnEditDiceEventDescription =>
      '重要な瞬間にプレイヤーが直接サイコロを振ります。\n結果によって成功可否が決まります。';

  @override
  String get vnPlayAddPlayableCharacterCardTitle => '新しいプレイアブル\nキャラクター';

  @override
  String get vnPlayAiAssistTooltip => 'AI入力サポートを受ける';

  @override
  String get vnPlayBackToChoicesButton => '選択肢に戻る';

  @override
  String get vnPlayBackTooltip => '戻る';

  @override
  String get vnPlayCancelGenerationTooltip => '生成を中止';

  @override
  String get vnPlayCharacterPickerTitle => 'プレイするキャラクターを選択してください';

  @override
  String get vnPlayDefaultCharacterName => 'キャラクター';

  @override
  String get vnPlayDeleteSessionConfirmMessage => 'この会話を削除しますか?元に戻せません。';

  @override
  String get vnPlayDeleteSessionMenuItem => '削除';

  @override
  String get vnPlayDiceBonusLabel => 'ボーナス';

  @override
  String get vnPlayDiceConfirmButton => '確認';

  @override
  String get vnPlayDiceGoalLabel => '目標';

  @override
  String vnPlayDiceResultDetail(int roll, int bonus, int total, int target) {
    return '$roll + $bonus = $total / 目標 $target';
  }

  @override
  String get vnPlayDiceResultFailure => '失敗…';

  @override
  String get vnPlayDiceResultSuccess => '成功!';

  @override
  String get vnPlayDiceRollButton => '運命のサイコロを振る';

  @override
  String get vnPlayDiceSheetTitle => '運命のサイコロ';

  @override
  String get vnPlayDiceTargetLabel => '成功基準';

  @override
  String get vnPlayEditCharacterTooltip => 'キャラクターを編集';

  @override
  String get vnPlayEmptyStateMessage => 'まだ物語が始まっていません';

  @override
  String get vnPlayFreeInputHint => '行動やセリフを入力してください...';

  @override
  String vnPlayGenerateFailureMessage(Object error) {
    return '物語の生成に失敗しました: $error';
  }

  @override
  String get vnPlayGeneratingIndicator => '物語を生成中...';

  @override
  String get vnPlayHistoryEmptyMessage => 'まだ記録がありません';

  @override
  String get vnPlayHistoryMenuItem => '履歴を見る';

  @override
  String get vnPlayProfileMenuItem => '会話プロフィール';

  @override
  String get vnPlayProfileSheetTitle => '会話プロフィールを選択';

  @override
  String get vnPlayProfileSheetEmpty => 'ビジュアルノベルで使えるプロフィールがありません';

  @override
  String get vnPlayHistoryNarratorLabel => 'ナレーション';

  @override
  String get vnPlayHistoryCharacterPickLabel => 'キャラクター選択';

  @override
  String get vnPlayHistorySheetTitle => 'ストーリー記録';

  @override
  String get vnPlayHistoryTooltip => '履歴';

  @override
  String get vnPlayJumpToPlotDetailMenuItem => 'プロット詳細ページへ';

  @override
  String get vnPlayManualInputToggle => '直接入力';

  @override
  String get vnPlayPresetDropdownPlaceholder => 'プリセットを選択';

  @override
  String get vnPlayPresetManageLink => 'プリセット設定';

  @override
  String get vnPlayPresetSheetDescription =>
      '選択したプリセットの設定でストーリーが進行します。プリセットはマイページで管理できます。';

  @override
  String get vnPlayPresetSheetEmpty => 'まだ作成したプリセットがありません';

  @override
  String get vnPlayPresetSheetTitle => 'AIプリセット';

  @override
  String get vnPlayRegenerateSuggestionsTooltip => 'もう一度提案を受ける';

  @override
  String get vnPlaySelectCharacterButton => '選択';

  @override
  String get vnPlaySelectPresetMessage => '先にAIプリセットを選択してください';

  @override
  String get vnPlaySessionLoadFailedMessage => 'セッションを読み込めませんでした';

  @override
  String get vnPlaySettingsSheetTitle => '設定';

  @override
  String get vnPlaySettingsTooltip => '設定';

  @override
  String get vnPlayStartFreshMenuItem => '最初からやり直す';

  @override
  String get vnPlayStepBackTooltip => '前へ';

  @override
  String get vnPlayStepForwardTooltip => '次へ';

  @override
  String get vnPlaySuggestionEditTooltip => '編集';

  @override
  String get vnPlaySuggestionsEmptyMessage => '提案できる選択肢がありません';

  @override
  String get vnPlaySuggestionsLoadingLabel => '次の行動を考え中...';

  @override
  String get vnPlayUntitledPlotTitle => '無題';

  @override
  String get gamesHomeTitle => 'ゲーム';

  @override
  String get gamesHomeChessTitle => 'チェス';

  @override
  String get gamesHomeChessSubtitle => 'キャラクターと対戦するチェス';

  @override
  String get gamesHomeOmokTitle => '五目並べ';

  @override
  String get gamesHomeOmokSubtitle => '先に5つ並べたら勝ち';

  @override
  String get gamesHomeUnoTitle => 'UNO';

  @override
  String get gamesHomeUnoSubtitle => '先に手札をなくしたら勝ち';

  @override
  String get gamesHomeLiarsBarTitle => 'ライアーズバー';

  @override
  String get gamesHomeLiarsBarSubtitle => 'ブラフで相手のライフを奪うカードゲーム';

  @override
  String gamesHomeRecordSummary(Object wins, Object losses, Object draws) {
    return '$wins勝$losses敗$draws分';
  }

  @override
  String get gamesHomeNoRecord => 'まだプレイ記録がありません';

  @override
  String get gameOpponentPickerTitle => '対戦相手を選択';

  @override
  String get gameOpponentPickerDifficultyLabel => '難易度';

  @override
  String get gameOpponentPickerEmptyMessage =>
      '選べるキャラクターがいません。\nまずプロットでキャラクターを作成してください';

  @override
  String get gameOpponentPickerUseLlmLabel => 'LLMで相手を判断';

  @override
  String get gameOpponentPickerUseLlmDescription =>
      'オンにすると、CPUアルゴリズムの代わりにAIプリセット(マイページの既定プリセット)が相手の手を判断します。失敗した場合は自動的に既存の方式に戻ります。';

  @override
  String get gameOpponentPickerSpeakEveryMoveLabel => '毎手ごとにセリフ';

  @override
  String get gameOpponentPickerSpeakEveryMoveDescription =>
      'オンにすると、相手が手を打つたびにキャラクターの性格に合った短いセリフを話します。';

  @override
  String get gameYouLabel => '自分';

  @override
  String get gameYourTurnLabel => 'あなたの番';

  @override
  String get gameOpponentTurnLabel => '相手の番';

  @override
  String get gameResignButton => '投了';

  @override
  String get gameResignConfirmMessage => '本当に投了しますか？';

  @override
  String get gamePlayAgainButton => 'もう一度プレイ';

  @override
  String get gameBackToListButton => 'ゲーム一覧へ';

  @override
  String get gameYouWinTitle => '勝利！';

  @override
  String get gameYouLoseTitle => '敗北';

  @override
  String get gameDrawTitle => '引き分け';

  @override
  String get chessCheckLabel => 'チェック';

  @override
  String get chessCheckmateMessage => 'チェックメイトです';

  @override
  String get chessStalemateMessage => 'ステイルメイト、引き分けです';

  @override
  String get chessPromotionTitle => '昇格させる駒を選んでください';

  @override
  String get chessCapturedByYouLabel => '自分が取った駒';

  @override
  String get chessCapturedByOpponentLabel => '相手が取った駒';

  @override
  String get omokWinMessage => '5つ並びました！';

  @override
  String get unoYourHandLabel => '自分の手札';

  @override
  String get unoOpponentHandLabel => '相手の手札';

  @override
  String get unoDrawPileTooltip => 'カードを引く';

  @override
  String get unoChooseColorTitle => '色を選んでください';

  @override
  String get unoUnoCalloutLabel => 'UNO!';

  @override
  String get unoCannotPlayMessage => '出せるカードがなく、1枚引きました';

  @override
  String get liarsBarTargetCardLabel => '今ラウンドの目標カード';

  @override
  String get liarsBarYourHandLabel => '自分の手札';

  @override
  String get liarsBarSelectHint => '出すカードを1〜3枚選んでください';

  @override
  String get liarsBarPlayButton => '提出';

  @override
  String get liarsBarBelieveButton => '信じる';

  @override
  String get liarsBarChallengeButton => '疑う';

  @override
  String get liarsBarRevealTrueMessage => '本当でした';

  @override
  String get liarsBarRevealBluffMessage => 'ブラフでした';

  @override
  String get liarsBarLifeLabel => 'ライフ';

  @override
  String liarsBarOpponentClaimLabel(Object count) {
    return '相手が$count枚出しました';
  }

  @override
  String get apiKeyGuideNanoGptReferralNote =>
      'このリンクから登録すると料金が5%割引になります（通常ルーティング利用は紹介者に10%、サブスクは5%還元）。';

  @override
  String get imageAdjustTitle => '画像の位置・拡大を調整';

  @override
  String get imageAdjustAspectOriginal => '元画像';

  @override
  String get imageAdjustReset => 'リセット';

  @override
  String get conversationTabBasicLabel => 'ベーシック';

  @override
  String get apiKeyGuideTabRecommended => 'おすすめ';

  @override
  String get apiKeyGuideTabGeneral => '一般';

  @override
  String get apiKeyGuideTabKorea => '韓国';

  @override
  String get apiKeyGuideOrcaRouterDescription =>
      '150以上のモデルを1つのキーで使い、プロンプトに合うモデルへ自動ルーティングするゲートウェイです。';

  @override
  String get apiKeyGuideRefuselessDescription =>
      '検閲を外した(abliterated)オープンモデル専用のAPIサービスです。';

  @override
  String get apiKeyGuideKtTokenFactoryDescription =>
      'KTが国内インフラで70以上のモデルを単一API・ウォン建て決済で提供する企業向けゲートウェイです。';

  @override
  String get apiKeyGuideBizRouterDescription =>
      'GPT・Claude・国産モデル50以上を単一請求書・ウォン決済・個人情報マスキングでまとめた韓国企業向けルーターです。';

  @override
  String get apiKeyGuideCafe24Description =>
      '120以上のモデルを自動ルーティングで束ね、加入時に1,000ウォンクレジットがもらえるOpenAI互換ルーターです。';

  @override
  String get basicListEmpty => 'まだベーシックチャットがありません';

  @override
  String get basicNewChatButton => '新規チャット';

  @override
  String get basicChatTitle => 'ベーシック';

  @override
  String get basicChatEmptyHint => '何でも聞いてください。画像やドキュメントも添付できます。';

  @override
  String get basicInstructionsTitle => 'Instructions';

  @override
  String get basicInstructionsHint => '毎回の回答でAIが従う指示を書いてください（例：3行以内で答えて）';

  @override
  String get basicInstructionPresetTitle => 'Instructionsプリセット';

  @override
  String get basicInstructionPresetNameHint => 'プリセット名（例：要約スタイル）';

  @override
  String get basicInstructionPresetSaveButton => '現在の内容で保存';

  @override
  String get basicInstructionPresetEmpty => '保存されたプリセットがありません';

  @override
  String get basicDeleteConfirmTitle => 'ベーシックチャット削除';

  @override
  String get basicDeleteConfirmContent => '選択したチャットを削除しますか？元に戻せません。';

  @override
  String get basicNoPresetMessage => '先にAIプリセットを選んでください。';

  @override
  String get basicInstructionsSavedMessage => '保存しました。';

  @override
  String get basicCopiedMessage => 'コピーしました。';

  @override
  String get lorebookEntryEnabledTooltip => '項目のオン/オフ';

  @override
  String get lorebookEntryDisabledBadge => 'オフ';

  @override
  String get lorebookEntryConstantLabel => '常に有効';

  @override
  String get lorebookEntryConstantDescription => 'キーワードが出なくても常にAIに渡します。';

  @override
  String get lorebookEntryAdvancedTitle => '有効化の条件';

  @override
  String get lorebookEntrySecondaryKeywordsLabel => '補助キーワード';

  @override
  String get lorebookEntrySecondaryKeywordsHint =>
      '上のキーワードが出たあとに確認するキーワード（カンマ区切り）';

  @override
  String get lorebookEntryLogicLabel => '補助キーワードの条件';

  @override
  String get lorebookEntryLogicAndAny => 'どれか1つでもあれば';

  @override
  String get lorebookEntryLogicAndAll => 'すべてあれば';

  @override
  String get lorebookEntryLogicNotAny => '1つもなければ';

  @override
  String get lorebookEntryLogicNotAll => '1つでも欠けていれば';

  @override
  String get lorebookEntryCaseSensitiveLabel => '大文字と小文字を区別';

  @override
  String get lorebookEntryWholeWordsLabel => '単語単位で一致';

  @override
  String get lorebookScanDepthLabel => 'スキャンの深さ';

  @override
  String get lorebookScanDepthHint => '空欄なら会話全体';

  @override
  String get lorebookScanDepthDescription =>
      '最近のメッセージ何件からキーワードを探すかを決めます。小さくすると、ずっと前に出た項目が外れてトークンを節約できます。';

  @override
  String get lorebookEntryScanDepthHint => '空欄ならロアブックの設定';

  @override
  String get lorebookEntryOrderLabel => '挿入順';

  @override
  String get lorebookEntryOrderHint => '大きいほど後ろ';

  @override
  String get plotInstructionsTitle => '高度な指示';

  @override
  String get plotInstructionsDescription =>
      'SillyTavernカードを読み込むと、カードの指示がここに入ります。空欄でもかまいません。';

  @override
  String get plotInstructionsSystemPromptLabel => 'システムプロンプト';

  @override
  String get plotInstructionsSystemPromptHint => '基本のシステムプロンプトの後に追加します';

  @override
  String get plotInstructionsPostHistoryLabel => '会話履歴の後の指示';

  @override
  String get plotInstructionsPostHistoryHint => '返答の直前に渡すので、最も強く反映されます';

  @override
  String get plotInstructionsDepthPromptLabel => '会話途中の指示';

  @override
  String get plotInstructionsDepthPromptHint => '最近のメッセージの間に挿入します';

  @override
  String get instructionDepthLabel => '挿入位置（末尾から何件目の前）';

  @override
  String get chatDrawerAuthorNoteTitle => '作者ノート';

  @override
  String get chatAuthorNoteOn => '使用中';

  @override
  String get chatAuthorNoteDescription =>
      'この会話だけで使う指示です。最近のメッセージの間に挿入するので、会話が長くなっても文体や展開が保たれます。';

  @override
  String get chatAuthorNoteHint => '例：描写を減らして台詞中心に。今は雨の夜。';

  @override
  String get chatSheetSaveButton => '保存';

  @override
  String get chatMemoryEditDescription =>
      '直接編集した内容は自動要約で上書きされません。以降の会話だけが後ろに追加されます。';

  @override
  String get chatMemoryRegenerateButton => '作り直す';

  @override
  String get chatMemoryRegenerateConfirm => '編集した内容を破棄して、元の会話から要約を作り直しますか？';

  @override
  String get chatMemoryRegenerateNothing => '要約するほど会話が長くないか、要約機能がオフになっています。';

  @override
  String get chatDrawerExportTitle => '会話をエクスポート';

  @override
  String get chatDrawerImportTitle => '会話をインポート';

  @override
  String get chatDrawerImportSubtitle => 'SillyTavernの会話ファイル（.jsonl）';

  @override
  String get chatExportJsonlOption => 'SillyTavern形式（.jsonl）';

  @override
  String get chatExportTextOption => 'テキスト（.txt）';

  @override
  String get chatExportSuccessMessage => '会話をエクスポートしました。';

  @override
  String get chatImportConfirm => 'ファイルの会話で新しい会話ルームを作ります。今の会話は「続きから」に保管されます。';

  @override
  String get chatContinueTooltip => '続きを書く';

  @override
  String get aiPresetMinPHint => '0～1（空欄で未適用）';

  @override
  String get aiPresetRepetitionPenaltyHint => '例：1.1（空欄で未適用）';

  @override
  String get aiPresetSeedHint => '空欄でランダム';

  @override
  String get aiPresetExtraSamplerDescription =>
      'Min PとRepetition PenaltyはOpenRouterなど一部のサーバーのみ対応しています。非対応のサーバーはリクエストを拒否することがあります。';

  @override
  String get aiPresetStopLabel => '停止文字列';

  @override
  String get aiPresetStopHint => '1行に1つ、最大4つ。改行は\\nと書きます';

  @override
  String get aiPresetContextTokensLabel => 'コンテキストのトークン上限';

  @override
  String get aiPresetContextTokensHint => '例：32000（空欄で無制限）';

  @override
  String get aiPresetContextTokensDescription =>
      '返答を含めた長さがこの値を超えないように、古いメッセージから外します。トークン数は推定値なので、モデルの上限より少し小さくすると安全です。';

  @override
  String get plotEditTabPlugin => 'プラグイン';

  @override
  String get pluginCategoryStoryEvents => '展開イベント';

  @override
  String get pluginCategoryWorld => '背景設定';

  @override
  String get pluginTabTitle => 'プラグイン';

  @override
  String get pluginTabDescription =>
      'オンにしたプラグインはこのプロットのストーリーチャットに適用されます。\nAIが応答に隠したタグで状態を更新するため、指示によく従うモデルほど正確に動作します。';

  @override
  String get pluginSuddenEventTitle => '突発イベント';

  @override
  String get pluginSuddenEventDescription =>
      '設定した状況でイベントが始まります。限られたターン内でゲージの目標に挑戦できます。';

  @override
  String get pluginSuddenEventTriggersTitle => '発動状況（任意）';

  @override
  String pluginSuddenEventTriggersDescription(Object max) {
    return 'イベントが始まる状況を最大$max個まで書けます。';
  }

  @override
  String get pluginSuddenEventTriggersEmpty =>
      '状況がまだありません。好きなタイミングでイベントを開きたい場合は状況を書いてください。';

  @override
  String get pluginSuddenEventAddTrigger => '状況を追加';

  @override
  String get pluginSuddenEventTriggerHint => '例：プレイヤーの嘘がばれそうになったとき';

  @override
  String get pluginEndingTitle => 'エンディング';

  @override
  String get pluginEndingDescription => '物語が結末に達すると、エンディングカードとエピローグを見られます。';

  @override
  String get pluginDiceTitle => 'ダイスイベント';

  @override
  String get pluginDiceDescription => '重要な瞬間にプレイヤーが自分でダイスを振ります。その結果で成否が決まります。';

  @override
  String get pluginDiceFrequent => '頻繁に登場';

  @override
  String get pluginDiceCritical => '決定的な瞬間のみ';

  @override
  String get pluginDiceFrequentCaption => '結果が不確かな行動のたびにダイスがよく登場します';

  @override
  String get pluginDiceCriticalCaption => '物語の重要な分岐点や危機のときだけダイスが登場します';

  @override
  String get pluginDiceThemeTitle => 'ダイスのテーマ';

  @override
  String get pluginDicePreview => 'プレビュー';

  @override
  String get diceThemeBasic => 'ベーシック';

  @override
  String get diceThemeSchoolDesk => '学校の机';

  @override
  String get diceThemeSpace => '宇宙探検';

  @override
  String get diceThemeOccult => 'オカルト';

  @override
  String get diceThemePancakeButter => 'パンケーキバター';

  @override
  String get diceThemeRomanticRose => 'ロマンティックローズ';

  @override
  String get pluginQuestTitle => 'クエスト';

  @override
  String get pluginQuestDescription =>
      'AIが物語の流れに合わせて目標を追加・完了します。\nプレイヤーは不要な目標をリストから消せます。';

  @override
  String get pluginQuestIntroHint => 'イントロタブで初期クエストを設定できます。';

  @override
  String get pluginClockTitle => 'カレンダー・時計';

  @override
  String get pluginClockDescription => '物語の中の日付と時間を画面上に表示し続けます。会話が進むと時間も進みます。';

  @override
  String get pluginClockDisplayItems => '表示する項目';

  @override
  String get pluginClockShowYear => '年を表示';

  @override
  String get pluginClockShowMonthDay => '月/日';

  @override
  String get pluginClockShowWeekday => '曜日を表示';

  @override
  String get pluginClockShowTime => '時間';

  @override
  String get pluginClockIntroHint => 'イントロタブで初期の日付・時間を設定できます。';

  @override
  String get pluginTierListTitle => 'ティアリスト';

  @override
  String get pluginTierListDescription =>
      '設定した基準と会話内容によってキャラクターのティアが変わります。プレイヤーは自分とキャラクターの現在のティアを一目で確認できます。';

  @override
  String get pluginTierListIntroHint => 'イントロタブで必ずティアリストを設定してください。';

  @override
  String get pluginLovelineTitle => 'ラブライン';

  @override
  String get pluginLovelineDescription => '会話によって変わるキャラクターたちのラブラインを一目で確認できます。';

  @override
  String get pluginLovelineIntroHint => 'イントロタブで初期のラブラインを設定できます。';

  @override
  String get pluginSuddenEventHelp =>
      '⚔️ 制限ターン内に目標を達成しよう\nプレイ中に決定的な瞬間が来ると突発イベントが始まります。\n• イベントが始まると目標とゲージが画面に表示されます。制限ターン内に目標を達成すれば成功！（例：3ターン以内に疑いを20以下に／5ターン以内に説得を70以上に）\n• ゲージは状況に合わせて毎回新しく作られます。疑い、執着、説得、体力など——下げれば成功のものも、上げれば成功のものもあります。\n• 毎ターン、あなたの返答でゲージが上下し、その理由も表示されます。\n• ゲージが極端に達すると、ターンが残っていても即失敗。慎重に答えましょう！\n\n🎭 結果によって物語が分岐します\nイベントの結果はすぐに次の展開に反映されます。';

  @override
  String get pluginEndingHelp =>
      '🏁 エンディングを見る\n① AI自動提案：物語が自然に結末に達すると、AIが先にエンディングを提案します。受け入れて見るか、無視して続けられます。\n② 自分で見る：好きなタイミングで終わらせたいときは、入力欄左の「+」ボタン >「エンディング」で「物語を締めくくる」を選んでください。\n\n📖 エンディングカード＆エピローグ\nエンディングカードと、その後を描いたエピローグが表示されます。一度見たエンディングは「エンディング集」でいつでも見返せます。\n\n自動提案が不要なら、チャットメニュー >「エンディング自動提案」でオフにできます。';

  @override
  String get pluginDiceHelp =>
      '🎲 ダイスで物語の運命を決めよう\n危険な攻撃をかわす、隠された手がかりを探す、誰かを説得する——そんな決定的な瞬間に20面ダイスの判定が登場します。\n• 出目と補正値の合計が目標値以上なら成功です。\n• 20なら大成功、1なら大失敗！\n• 失敗しても振り直すか、結果を受け入れて物語を続けられます。\n• 作品の雰囲気に合う特別なダイステーマを選べます。';

  @override
  String get pluginQuestHelp =>
      '📋 クエストを確認して達成しよう\n• ストーリーの進行に合わせてAIがクエストを追加し、達成したものは完了に移します。\n• 最新のクエストがプレイ画面上部に表示され、タップすると進行中・完了のクエストをすべて確認できます。\n• 不要なクエストは✕ボタンで削除できます。';

  @override
  String get pluginClockHelp =>
      '⏰ カレンダー・時計とは？\n物語の中の日付と時間をチャット画面の一番上に常に表示する機能です。会話をさかのぼらなくても、今が物語のいつなのかすぐ分かります。\n\n⏳ 物語が進むと時間も流れます\n日付と時間はクリエイターが決めた時点から始まり、物語の進行に合わせて自然に進みます。\n• 眠って目覚める、遠くへ移動する、食事を終えるなど時間のかかる場面を過ぎると、その分時間が進みます。\n※ 物語の時間は実際の時刻とは関係なく、会話内容に応じて進みます。場面と合わない時点が表示された場合は、会話で時点を伝えると以降の応答に反映されます。';

  @override
  String get pluginTierListHelp =>
      '📈 会話が進むとティアがリアルタイムで変わります\n会話が続き事件が起きるたびに、人物の位置が自然に動きます。\n• 物語の流れに合わせて人物のティアが自動で上下します。\n• 昇格や降格が起きるとチャット画面ですぐにお知らせします。\n• いつでも入力欄左の「+」ボタン >「ティアリスト」で、今みんながどこにいるか確認できます。';

  @override
  String get pluginLovelineHelp =>
      '💞 刻々と変わるキャラクターたちの関係を一目で確認しよう\n物語の流れをもとにAIが関係の変化を把握し、二人が今どんな関係かを自動で反映します。\n• 入力欄左の「+」ボタン >「ラブライン」でいつでも現在の関係を確認できます。';

  @override
  String get pluginIntroSetupTitle => 'プラグイン初期設定';

  @override
  String get pluginIntroSetupDescription =>
      'このイントロで始めたときの状態です。イントロのバージョンごとに設定します。';

  @override
  String get pluginIntroClockLabel => '開始日時';

  @override
  String get pluginIntroQuestsLabel => '初期クエスト';

  @override
  String pluginIntroCount(Object count) {
    return '$count件';
  }

  @override
  String pluginIntroTierListSummary(Object title, Object count) {
    return '$title・ティア$count個';
  }

  @override
  String get pluginIntroRequired => '設定が必要';

  @override
  String get pluginIntroLovelineLabel => '初期ラブライン';

  @override
  String get pluginIntroNotSet => 'なし';

  @override
  String get pluginQuestEditorHint => '例：🏰 ギルドの受付で冒険者登録をする';

  @override
  String get pluginQuestEditorAdd => 'クエストを追加';

  @override
  String get pluginTierEditorTitle => 'ティアリスト設定';

  @override
  String get pluginTierEditorNameLabel => 'タイトル';

  @override
  String get pluginTierEditorNameHint => '例：魔王軍団';

  @override
  String get pluginTierEditorCriteriaLabel => 'ティアの基準';

  @override
  String get pluginTierEditorCriteriaHint =>
      '例：魔王に認められた度合いと軍団内での影響力。大きな手柄で昇格し、失敗や裏切りで降格します。';

  @override
  String get pluginTierEditorTiersLabel => 'ティア（高い順）';

  @override
  String get pluginTierEditorTierHint => 'ティア名';

  @override
  String get pluginTierEditorAddTier => 'ティアを追加';

  @override
  String get pluginTierEditorMembersLabel => '人物の配置';

  @override
  String get pluginTierEditorMembersDescription => 'リストに載せる人物の最初のティアを選んでください。';

  @override
  String get pluginTierEditorUnplaced => '未配置';

  @override
  String get pluginTierEditorNeedTiers => '先にティアを追加してください。';

  @override
  String get pluginPlayerLabel => 'プレイヤー（自分）';

  @override
  String get pluginLoveEditorAdd => '関係を追加';

  @override
  String get pluginLoveEditorRelationLabel => '関係';

  @override
  String get pluginLoveEditorRelationHint => '例：幼なじみ、片思い';

  @override
  String pluginLoveEditorScoreLabel(Object score) {
    return '好感度 $score';
  }

  @override
  String get pluginLoveEditorEmpty => 'まだ関係がありません。物語の流れでAIが新しい関係を追加することもあります。';

  @override
  String pluginQuestCurrentGoal(Object count) {
    return '現在の目標（$count）';
  }

  @override
  String get pluginQuestTabActive => '進行中';

  @override
  String get pluginQuestTabDone => '完了';

  @override
  String get pluginQuestEmptyActive => '進行中のクエストはありません。';

  @override
  String get pluginQuestEmptyDone => '完了したクエストはありません。';

  @override
  String pluginEventTurnsLeft(Object count) {
    return '残り$countターン';
  }

  @override
  String get pluginEventSuccess => '成功';

  @override
  String get pluginEventFail => '失敗';

  @override
  String get pluginNoticeEventStart => '突発イベント開始';

  @override
  String pluginNoticeEventSuccess(Object goal) {
    return '突発イベント成功・$goal';
  }

  @override
  String pluginNoticeEventFail(Object goal) {
    return '突発イベント失敗・$goal';
  }

  @override
  String pluginNoticeTierUp(Object name, Object from, Object to) {
    return '$name 昇格・$from → $to';
  }

  @override
  String pluginNoticeTierDown(Object name, Object from, Object to) {
    return '$name 降格・$from → $to';
  }

  @override
  String pluginNoticeTierPlaced(Object name, Object tier) {
    return '$name・$tier';
  }

  @override
  String pluginNoticeQuestAdded(Object title) {
    return '新しいクエスト・$title';
  }

  @override
  String pluginNoticeQuestDone(Object title) {
    return 'クエスト完了・$title';
  }

  @override
  String pluginNoticeLoveChanged(Object a, Object b, Object relation) {
    return '$a ♥ $b・$relation';
  }

  @override
  String get pluginDiceGoalLabel => '目標';

  @override
  String get pluginDiceTargetLabel => '成功基準';

  @override
  String get pluginDiceBonusLabel => 'ボーナス';

  @override
  String get pluginDiceRollButton => '運命のダイスを振る';

  @override
  String get pluginDiceRerollButton => '振り直す';

  @override
  String get pluginDiceAcceptButton => 'この結果で続ける';

  @override
  String get pluginDiceCriticalSuccess => '大成功！';

  @override
  String get pluginDiceSuccess => '成功';

  @override
  String get pluginDiceFailure => '失敗';

  @override
  String get pluginDiceCriticalFailure => '大失敗…';

  @override
  String get pluginDiceSkipped => 'ダイスを振らずに進みました';

  @override
  String pluginDiceResultMessage(
    Object goal,
    Object outcome,
    Object roll,
    Object bonus,
    Object total,
    Object target,
  ) {
    return '$goal — $outcome（出目 $roll $bonus = $total / 成功基準 $target）';
  }

  @override
  String get pluginDicePreviewGoal => '古代の封印を解く';

  @override
  String get pluginDicePreviewBonusReason => '星の導きと魔法の道具';

  @override
  String get pluginMenuTitle => 'プラグイン';

  @override
  String get pluginEndingSuggestTitle => '物語が結末に達しました';

  @override
  String get pluginEndingSuggestBody => '今エンディングを見るか、無視して物語を続けられます。';

  @override
  String get pluginEndingSuggestView => 'エンディングを見る';

  @override
  String get pluginEndingSuggestContinue => '続ける';

  @override
  String get pluginEndingFinishButton => '物語を締めくくる';

  @override
  String get pluginEndingGenerating => 'エンディングを執筆中…';

  @override
  String get pluginEndingCollection => 'エンディング集';

  @override
  String pluginEndingCollectionCount(Object count) {
    return '$count件保管';
  }

  @override
  String get pluginEndingCollectionEmpty => 'まだ見たエンディングはありません。';

  @override
  String get pluginEndingTapToRead => 'タップしてエピローグを読む ›';

  @override
  String get pluginEndingContinueTitle => '続きから';

  @override
  String get pluginEndingContinueDescription => '選んだ時点から続けてプレイできます。';

  @override
  String get pluginEndingAfterEpilogue => 'エピローグの後から';

  @override
  String get pluginEndingBeforeEnding => 'エンディング直前から';

  @override
  String pluginEndingFailure(Object error) {
    return 'エンディングを作成できませんでした：$error';
  }

  @override
  String get pluginEndingDeleteConfirm => 'このエンディングをエンディング集から削除しますか？';

  @override
  String get pluginEndingAutoSuggest => 'エンディング自動提案';

  @override
  String get pluginOn => 'オン';

  @override
  String get pluginOff => 'オフ';

  @override
  String get pluginTierListEmpty => 'ティアリストが設定されていません。';

  @override
  String get pluginLovelineBanner => '変わる関係を一目で';

  @override
  String get pluginLovelineEmpty => 'まだラブラインはありません。';

  @override
  String pluginLovelineScore(Object score) {
    return '好感度 $score';
  }

  @override
  String get pluginEpilogueTitle => 'エピローグ';
}
