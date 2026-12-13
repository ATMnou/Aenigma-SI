// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'Ænigma SI';

  @override
  String get commonCancel => '취소';

  @override
  String get commonConfirm => '확인';

  @override
  String get commonDelete => '삭제';

  @override
  String get commonSave => '저장';

  @override
  String get commonEdit => '편집';

  @override
  String get commonAdd => '추가';

  @override
  String get commonClose => '닫기';

  @override
  String get commonCopy => '복사';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsLanguageDialogTitle => '언어 선택';

  @override
  String get languageSystemDefault => '시스템 기본';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get myPageTitle => '마이페이지';

  @override
  String get myPageEditProfileButton => '대화 프로필 편집';

  @override
  String get myPageAiPresetButton => 'AI 프리셋 설정';

  @override
  String get myPageTokensUsedLabel => '소모된 토큰';

  @override
  String get myPageHistoryButton => '내역';

  @override
  String get myPageBackupSectionTitle => '데이터 백업';

  @override
  String get myPageBackupSectionDescription =>
      '플롯/캐릭터/대화/로어북/프리셋 등 모든 데이터를 파일 하나로 저장하거나 불러올 수 있어요.';

  @override
  String get myPageExportAllButton => '전체 저장';

  @override
  String get myPageImportAllButton => '전체 불러오기';

  @override
  String get myPageExportSuccessMessage => '전체 데이터를 저장했어요.';

  @override
  String myPageExportFailureMessage(Object error) {
    return '저장에 실패했어요: $error';
  }

  @override
  String get myPageImportDialogTitle => '전체 불러오기';

  @override
  String get myPageImportDialogContent =>
      '지금 앱에 있는 모든 플롯/캐릭터/대화/로어북/프리셋이 이 백업 내용으로 완전히 대체돼요.\n이 작업은 되돌릴 수 없어요. 계속할까요?';

  @override
  String get myPageImportRestoreButton => '복원';

  @override
  String myPageImportSuccessMessage(
    Object plotCount,
    Object chatMessageCount,
    Object lorebookCount,
  ) {
    return '복원 완료: 플롯 $plotCount개, 대화 메시지 $chatMessageCount개, 로어북 $lorebookCount개';
  }

  @override
  String myPageImportFailureMessage(Object error) {
    return '불러오기에 실패했어요: $error';
  }

  @override
  String get myPageLicensesButton => '오픈소스 라이선스';

  @override
  String get myPageSourceCodeButton => 'GitHub 저장소';

  @override
  String get myPageSnapshotSettingsButton => '스냅샷 설정';

  @override
  String get myPageLocalLlmButton => '로컬 LLM';

  @override
  String get localLlmScreenTitle => '로컬 LLM';

  @override
  String get localLlmScreenDescription =>
      '인터넷 연결 없이 기기에서 직접 AI 모델을 돌려요. 응답 속도와 품질은 기기 사양과 모델 크기에 따라 달라져요.';

  @override
  String get localLlmRecommendedSectionTitle => '추천 모델';

  @override
  String get localLlmModelDescHuihuiQwen3508b => 'IQ4 XS임 성능 기대 ㄴㄴ';

  @override
  String get localLlmModelDescHuihuiQwen354b => '속도와 품질의 균형. 한국어 대응이 비교적 좋음.';

  @override
  String get localLlmModelDescHuihuiGemma4E2b => '가장 가볍고 빠름. 저사양 기기에 적합.';

  @override
  String get localLlmModelDescHuihuiGemma4E4b => '더 나은 품질. 고사양 기기/PC 권장.';

  @override
  String get localLlmImportSectionTitle => '내 파일에서 가져오기';

  @override
  String get localLlmSavedPresetsSectionTitle => '저장된 로컬 프리셋';

  @override
  String get localLlmCacheSectionTitle => '다운로드된 모델 관리';

  @override
  String get localLlmCurrentStatusLabel => '현재 로드된 모델';

  @override
  String get localLlmNoModelLoaded => '로드된 모델 없음';

  @override
  String get localLlmUnloadButton => '언로드';

  @override
  String get localLlmUseButton => '사용';

  @override
  String get localLlmLoadButton => '불러오기';

  @override
  String get localLlmInUseLabel => '사용 중';

  @override
  String get localLlmImportButton => 'GGUF 파일 선택';

  @override
  String get localLlmImportDescription => '직접 받아둔 .gguf 모델 파일을 선택해서 쓸 수 있어요.';

  @override
  String get localLlmNoSavedPresets => '아직 저장된 로컬 프리셋이 없어요.';

  @override
  String get localLlmNoCachedModels => '다운로드된 모델이 없어요.';

  @override
  String get localLlmPresetDescription => '기기에 내장된 로컬 모델';

  @override
  String localLlmLoadSuccessMessage(Object modelName) {
    return '$modelName 모델을 불러왔어요.';
  }

  @override
  String localLlmLoadFailureMessage(Object error) {
    return '모델을 불러오지 못했어요: $error';
  }

  @override
  String get preferencesTitle => '환경설정';

  @override
  String get preferencesImageDisplayModeLabel => '이미지 표시 방식';

  @override
  String get preferencesImageDisplayModeDescription =>
      '인트로/스냅샷 이미지를 채팅에서 어떻게 보여줄지 골라요.';

  @override
  String get preferencesImageDisplaySquareOption => '정사각형 (지금처럼)';

  @override
  String get preferencesImageDisplayFullWidthOption => '가로 꽉 채우기';

  @override
  String get preferencesAiSectionTitle => 'AI 설정';

  @override
  String get preferencesThemeSectionTitle => '테마';

  @override
  String get preferencesThemeDarkOption => '다크';

  @override
  String get preferencesThemeLightOption => '화이트';

  @override
  String get preferencesThemeAmoledOption => 'AMOLED 블랙';

  @override
  String get preferencesThemeSystemOption => '시스템 자동';

  @override
  String get paletteAddButton => '프리셋 추가';

  @override
  String get paletteDeleteConfirmTitle => '프리셋 삭제';

  @override
  String paletteDeleteConfirmContent(String name) {
    return '\'$name\' 프리셋을 삭제할까요? 이 작업은 되돌릴 수 없어요.';
  }

  @override
  String get paletteEditNewTitle => '프리셋 추가';

  @override
  String get paletteEditEditTitle => '프리셋 편집';

  @override
  String get paletteEditNameEmptyMessage => '프리셋 이름을 입력해주세요.';

  @override
  String get paletteEditPreviewLabel => '미리보기';

  @override
  String get paletteEditNameLabel => '프리셋 이름';

  @override
  String get paletteEditColorsLabel => '색상';

  @override
  String get paletteEditBrightnessLabel => '밝기';

  @override
  String get paletteEditBrightnessDark => '다크';

  @override
  String get paletteEditBrightnessLight => '라이트';

  @override
  String get paletteSlotBackground => '배경';

  @override
  String get paletteSlotSurface => '카드/표면';

  @override
  String get paletteSlotSurfaceAlt => '보조 표면(입력창 등)';

  @override
  String get paletteSlotBorder => '테두리';

  @override
  String get paletteSlotPrimary => '포인트 색상';

  @override
  String get paletteSlotOnPrimary => '포인트 위 텍스트';

  @override
  String get paletteSlotTextPrimary => '본문 텍스트';

  @override
  String get paletteSlotTextSecondary => '보조 텍스트';

  @override
  String get paletteSlotTextMuted => '흐린 텍스트';

  @override
  String get paletteSlotTextFaint => '더 흐린 텍스트';

  @override
  String get paletteSlotTextGhost => '가장 흐린 텍스트';

  @override
  String get colorPickerTitle => '색상 선택';

  @override
  String get colorPickerHexLabel => '헥스코드';

  @override
  String get colorPickerAlphaLabel => '투명도';

  @override
  String get colorPickerQuickPicksLabel => '빠른 선택';

  @override
  String get preferencesVersionSectionTitle => '버전 정보';

  @override
  String preferencesCurrentVersionLabel(String version) {
    return '현재 버전 $version';
  }

  @override
  String get preferencesCheckUpdateButton => '업데이트 확인';

  @override
  String preferencesUpdateAvailableMessage(String version) {
    return '새 버전 $version이(가) 있어요.';
  }

  @override
  String get preferencesUpToDateMessage => '최신 버전을 사용하고 있어요.';

  @override
  String get preferencesUpdateCheckFailedMessage => '업데이트 확인에 실패했어요.';

  @override
  String get preferencesViewReleaseButton => '릴리스 보기';

  @override
  String get preferencesDangerZoneTitle => '위험 구역';

  @override
  String get preferencesResetAllDescription =>
      '플롯/캐릭터/대화/로어북/프리셋/이미지 등 이 기기에 저장된 모든 데이터를 지우고 앱을 처음 설치했을 때 상태로 되돌려요. 다운로드해둔 로컬 LLM 모델 파일은 지우지 않아요. 이 작업은 되돌릴 수 없어요.';

  @override
  String get preferencesResetAllButton => '전체 초기화';

  @override
  String get preferencesResetConfirmContent =>
      '모든 데이터가 영구적으로 삭제돼요. 미리 백업해두지 않았다면 계속하기 전에 마이페이지에서 \'전체 저장\'을 먼저 해주세요.';

  @override
  String get preferencesResetConfirmWord => '초기화';

  @override
  String preferencesResetTypeToConfirm(Object word) {
    return '계속하려면 아래에 \"$word\"를 입력해주세요.';
  }

  @override
  String get preferencesResetSuccessMessage => '모든 데이터를 초기화했어요.';

  @override
  String preferencesResetFailureMessage(Object error) {
    return '초기화에 실패했어요: $error';
  }

  @override
  String get navHome => '홈';

  @override
  String get navChat => '대화';

  @override
  String get navCreate => '제작';

  @override
  String get navMyPage => '마이페이지';

  @override
  String get navExplore => '탐색';

  @override
  String get exploreTitle => '탐색';

  @override
  String get exploreChubSectionTitle => 'Chub AI';

  @override
  String get exploreChubSectionSubtitle => '캐릭터 카드 데이터베이스를 검색해서 바로 가져와요';

  @override
  String get exploreChubSearchHint => '검색어를 입력하세요';

  @override
  String get exploreChubSearchEmpty => '검색 결과가 없어요';

  @override
  String get exploreChubLoadMore => '더 보기';

  @override
  String get exploreChubCountryBlocked =>
      'Chub AI가 이 지역의 접근을 차단했어요. VPN이 필요할 수 있어요.';

  @override
  String get exploreChubStarsLabel => '별점';

  @override
  String get exploreDatacatSectionTitle => 'Datacat';

  @override
  String get exploreDatacatSectionSubtitle => '20만+ 공개 캐릭터 카드를 검색해서 바로 가져와요';

  @override
  String get exploreWebCloneSectionTitle => '웹에서 복제';

  @override
  String get exploreWebCloneSectionSubtitle =>
      'JanitorAI·Zeta 캐릭터 페이지의 공개 텍스트를 그대로 가져와요';

  @override
  String get exploreWebCloneUnsupportedPlatform =>
      '웹 복제는 Android와 Windows에서 지원해요.';

  @override
  String get exploreCloneJanitorSubtitle => '캐릭터 페이지에서 공개된 정의를 복제';

  @override
  String get exploreCloneZetaTitle => 'Zeta (제타)';

  @override
  String get exploreCloneZetaSubtitle => '플롯 프로필 페이지에서 공개 텍스트를 복제';

  @override
  String get exploreCloneFab => '복제';

  @override
  String get exploreCloneWindowsHint =>
      '웹뷰 창에서 캐릭터(플롯) 페이지로 이동한 뒤 \'Ænigma SI로 복제\' 버튼을 누르세요.';

  @override
  String get exploreCloneWindowsButton => 'Ænigma SI로 복제';

  @override
  String get exploreCloneNotCharacterPage => '캐릭터(플롯) 상세 페이지에서 복제할 수 있어요.';

  @override
  String get exploreCloneJanitorHidden => '이 봇은 정의(프롬프트)를 비공개로 숨겨서 복제할 수 없어요.';

  @override
  String get exploreCloneJanitorLoginRequired =>
      '정의를 보려면 JanitorAI 로그인이 필요해요. 웹뷰에서 먼저 로그인해 주세요.';

  @override
  String get exploreCloneZetaNoticeTitle => '복제 전 확인';

  @override
  String get exploreCloneZetaNoticeBody =>
      '제타는 비공개 설정 여부를 앱이 확실하게 판단하기 어려워요. 이 내용이 공개된 텍스트인지 직접 확인한 뒤 복제해 주세요.';

  @override
  String get exploreCloneZetaProceed => '계속 복제';

  @override
  String get exploreCloneFailed => '페이지에서 캐릭터 데이터를 찾지 못했어요.';

  @override
  String get exploreClonePreviewTitle => '복제 미리보기';

  @override
  String get exploreClonePreviewNameLabel => '이름';

  @override
  String get exploreClonePreviewCreatorLabel => '제작자';

  @override
  String get exploreClonePreviewDescriptionLabel => '설명';

  @override
  String get exploreClonePreviewCharactersLabel => '캐릭터';

  @override
  String get exploreCloneImporting => '가져오는 중...';

  @override
  String get commonNoSearchResults => '검색 결과가 없어요';

  @override
  String get searchHintPlot => '플롯 제목, 소개, 해시태그 검색';

  @override
  String get searchHintLorebook => '로어북 제목 검색';

  @override
  String totalCountLabel(Object count) {
    return '총 $count개';
  }

  @override
  String conversationCountLabel(Object count) {
    return '대화량 $count';
  }

  @override
  String get homeTabFilterRecommended => '전체';

  @override
  String get homeTabFilterGames => '게임';

  @override
  String get homeNoPlotsYet => '아직 만든 플롯이 없어요';

  @override
  String get conversationTabTitle => '대화';

  @override
  String get conversationTabEmpty => '아직 진행 중인 대화가 없어요';

  @override
  String conversationTabSelectedCount(int count) {
    return '$count개 선택됨';
  }

  @override
  String get conversationTabDeleteConfirmTitle => '대화방 삭제';

  @override
  String get conversationTabDeleteConfirmContent =>
      '선택한 대화방을 삭제할까요? 되돌릴 수 없어요.';

  @override
  String get conversationTilePlaceholder => '대화를 시작해보세요';

  @override
  String get createTabPlotLabel => '플롯';

  @override
  String get createTabLorebookLabel => '로어북';

  @override
  String get createTabNoLorebooksYet => '아직 만든 로어북이 없어요';

  @override
  String get createTabLorebookNote1 => '• 대화량은 해당 로어북이 연결된 플롯에서 생긴 대화의 총합이에요.';

  @override
  String get createTabLorebookNote2 =>
      '• 로어북을 수정하거나 삭제하면 연결된 모든 플롯에 즉시 반영돼요. 변경하실 때 꼭 한 번 더 확인해주세요.';

  @override
  String lorebookTileStats(Object count, Object linked) {
    return '대화량 $count · 연결 플롯 $linked';
  }

  @override
  String get createTabImportButton => '불러오기';

  @override
  String get createTabImportSheetTitle => 'SillyTavern 카드 불러오기';

  @override
  String get createTabImportFromFileTitle => '파일에서 불러오기 (PNG/JSON)';

  @override
  String get createTabImportFromFileSubtitle => 'SillyTavern 캐릭터 카드 파일을 선택해요';

  @override
  String get createTabImportFromUrlTitle => '링크(URL)에서 가져오기';

  @override
  String get createTabImportFromUrlSubtitle => '카드 파일 링크나 사이트 주소를 붙여넣어요';

  @override
  String get createTabImportFromPlotDataTitle => '전용 형식(.mzplot)에서 가져오기';

  @override
  String get createTabImportFromPlotDataSubtitle =>
      '이미지를 포함한 플롯 전체 데이터를 불러와요(대화 기록 제외)';

  @override
  String get createTabImportUrlDialogTitle => '링크에서 가져오기';

  @override
  String get createTabImportConfirmButton => '가져오기';

  @override
  String get createTabNoIntroWarning =>
      '이 카드엔 오프닝 메시지가 없어서 인트로 탭을 비워뒀어요. \"인트로\" 탭에서 직접 작성해주세요.';

  @override
  String createTabImportFailureMessage(Object error) {
    return '불러오기에 실패했어요: $error';
  }

  @override
  String get createTabCreateButton => '제작하기';

  @override
  String get createTabPlotTypeFilterAll => '전체';

  @override
  String get createTabPlotTypeFilterStoryChat => '스토리챗';

  @override
  String get createTabPlotTypeFilterVisualNovel => '비주얼 노벨';

  @override
  String get createTabPlotTypeChooserTitle => '플롯';

  @override
  String get createTabPlotTypeStoryChatTitle => '스토리챗';

  @override
  String get createTabPlotTypeStoryChatSubtitle => '말풍선 형태로 대화하는 롤플레이';

  @override
  String get createTabPlotTypeVisualNovelTitle => '비주얼 노벨';

  @override
  String get createTabPlotTypeVisualNovelSubtitle => '배경/캐릭터 일러스트와 함께 진행하는 이야기';

  @override
  String get createTabEditPlotMenuItem => '플롯 수정';

  @override
  String get createTabDeleteLorebookConfirmTitle => '로어북을 삭제할까요?';

  @override
  String get createTabDeleteLorebookConfirmContent => '연결된 모든 플롯에 즉시 반영돼요.';

  @override
  String get createTabDeletePlotConfirmTitle => '플롯을 삭제할까요?';

  @override
  String get createTabDeletePlotConfirmContent => '삭제한 플롯과 관련 대화는 되돌릴 수 없어요.';

  @override
  String get chatDefaultUserName => '유저';

  @override
  String get chatDefaultCharacterName => '캐릭터';

  @override
  String get chatSelectPresetFirstMessage => 'AI 프리셋을 먼저 선택해주세요';

  @override
  String get chatReasoningInProgressLabel => '생각하는 중...';

  @override
  String chatGenerateFailureMessage(Object error) {
    return 'AI 응답 생성에 실패했어요: $error';
  }

  @override
  String get chatGeneratingIndicator => '답변 생성 중...';

  @override
  String get chatReviseDialogTitle => 'AI 수정';

  @override
  String get chatReviseDialogHint => '어떻게 고칠지 알려주세요 (예: 더 짧게)';

  @override
  String get chatReviseConfirmButton => '수정하기';

  @override
  String get chatDrawerStartFreshTitle => '새로하기';

  @override
  String get chatDrawerStartFreshSubtitle => '현재 내용을 저장하고 다시 시작할 수 있어요';

  @override
  String get chatDrawerResumeTitle => '이어하기';

  @override
  String get chatDrawerDeleteTitle => '대화 삭제';

  @override
  String get chatDrawerProfileTitle => '대화 프로필';

  @override
  String get chatDrawerChoicesTitle => '선택지';

  @override
  String get chatDrawerChoicesDisabled => '사용 안함';

  @override
  String get chatDrawerMemoryTitle => '기억 보기';

  @override
  String get chatMemorySheetTitle => '이전 대화 요약';

  @override
  String get chatMemoryEmptyMessage => '아직 요약된 기억이 없어요. 대화가 길어지면 자동으로 만들어져요.';

  @override
  String get chatDrawerExitButton => '대화방 나가기';

  @override
  String get chatDisclaimerBanner => '답변은 모두 AI가 생성한 내용이에요';

  @override
  String get chatInputHint => '내용 입력하기';

  @override
  String get chatModelSheetTitle => 'AI 모델 선택';

  @override
  String get chatModelSheetDescription =>
      '선택한 프리셋의 설정으로 대화가 진행돼요. 프리셋은 마이페이지에서 관리할 수 있어요.';

  @override
  String get chatModelSheetPresetSettingsLink => '프리셋 설정';

  @override
  String get chatModelSheetNoPresets => '아직 만든 프리셋이 없어요';

  @override
  String get chatPresetSelectDefault => '프리셋 선택';

  @override
  String get chatSheetStartFreshFromHere => '여기서부터 새로하기';

  @override
  String get chatProfileSheetTitle => '내 대화 프로필';

  @override
  String get chatProfileSheetAddButton => '대화 프로필 추가';

  @override
  String get chatSuggestSheetTitle => '다음 대화 추천';

  @override
  String get chatSuggestUseHint => '탭하면 입력창에 채워지고, 화살표를 누르면 바로 보내요.';

  @override
  String chatSuggestFailureMessage(Object error) {
    return '다음 대화 추천 생성에 실패했어요: $error';
  }

  @override
  String get chatSuggestEmptyMessage => '추천할 만한 대화를 찾지 못했어요.';

  @override
  String chatSnapshotFailureMessage(Object error) {
    return '스냅샷 생성에 실패했어요: $error';
  }

  @override
  String get chatSnapshotNotConfiguredMessage =>
      '마이페이지 > 스냅샷 설정에서 이미지 생성 API 키를 먼저 등록해주세요.';

  @override
  String get characterDetailExportMenuItem => '내보내기';

  @override
  String get characterDetailContinueChatButton => '대화하기';

  @override
  String get characterDetailCharacterSectionTitle => '캐릭터';

  @override
  String get characterDetailIntroSectionTitle => '인트로';

  @override
  String get characterDetailIntroNarratorLabel => '내레이션';

  @override
  String get characterDetailIntroUserLabel => '나';

  @override
  String get characterDetailIntroImageLabel => '이미지';

  @override
  String get plotEditTabPrompt => '프롬프트';

  @override
  String get plotEditTabLorebook => '로어북';

  @override
  String get plotEditTabAbout => '소개';

  @override
  String plotEditDefaultCharacterName(Object index) {
    return '캐릭터 $index';
  }

  @override
  String get plotEditAppBarTitle => '플롯';

  @override
  String get plotEditExportCardMenuItem => 'SillyTavern 카드로 내보내기';

  @override
  String get plotEditExportDataMenuItem => '전용 형식으로 내보내기 (전체 데이터)';

  @override
  String get plotEditSaveButtonEdit => '수정';

  @override
  String get plotEditSaveButtonCreate => '제작';

  @override
  String get plotEditExportSuccessMessage => 'SillyTavern 카드로 내보냈어요.';

  @override
  String get plotEditExportDataSuccessMessage => '전용 형식(.mzplot)으로 내보냈어요.';

  @override
  String plotEditExportFailureMessage(Object error) {
    return '내보내기에 실패했어요: $error';
  }

  @override
  String plotEditCharCountLabel(Object count) {
    return '$count자';
  }

  @override
  String get plotEditBasicSettingsTitle => '기본 설정';

  @override
  String get plotEditTitleFieldLabel => '제목';

  @override
  String get plotEditDescriptionFieldLabel => '설명';

  @override
  String get plotEditAddCharacterButton => '캐릭터 추가';

  @override
  String get plotEditRepresentativeBadge => '대표';

  @override
  String get plotEditCharacterImagePlaceholder => '캐릭터 이미지';

  @override
  String get plotEditNameFieldLabel => '이름';

  @override
  String get plotEditLorebookSavePlotFirst =>
      '플롯을 먼저 저장하면 로어북을 연결할 수 있어요.\n프롬프트 탭에서 제목/캐릭터를 입력하고 상단의 저장 버튼을 눌러주세요.';

  @override
  String get plotEditLorebookConnectTitle => '로어북을 연결해 주세요';

  @override
  String get plotEditLorebookConnectDescription =>
      '로어북에 등록한 키워드가 언급될 때마다\n작성한 내용이 AI에게 전달돼요';

  @override
  String plotEditLorebookConnectButton(Object linked) {
    return '로어북 연결 ($linked개)';
  }

  @override
  String get plotEditIntroHintNarrator => '*상황을 설명해주세요*';

  @override
  String get plotEditIntroHintUser => '유저 메시지를 입력해주세요';

  @override
  String plotEditIntroHintCharacter(Object name) {
    return '$name의 대사를 입력해주세요';
  }

  @override
  String get plotEditEditContentDialogTitle => '내용 수정';

  @override
  String get plotEditIntroSavePlotFirst =>
      '플롯을 먼저 저장하면 인트로를 작성할 수 있어요.\n프롬프트 탭에서 제목/캐릭터를 입력하고 상단의 저장 버튼을 눌러주세요.';

  @override
  String get plotEditIntroAiGenerateButton => 'AI로 생성';

  @override
  String get plotEditIntroFirstSceneTitle => '첫 상황을 만들어 주세요';

  @override
  String get plotEditIntroEmptyMessage =>
      '아직 작성된 인트로가 없어요. 아래 입력창에서 첫 줄을 추가해보세요.';

  @override
  String get plotEditProfileMarkerLabel => '대화 프로필 선택 시점';

  @override
  String get plotProfileSectionTitle => '플레이하는 유저가 사용할 대화 프로필을 만들어 주세요';

  @override
  String get plotProfileSectionDescription =>
      '이 플롯에서만 쓰는 전용 프로필이에요. 개수 제한은 없어요.';

  @override
  String get plotProfileSavePlotFirst =>
      '플롯을 먼저 저장하면 대화 프로필을 만들 수 있어요.\n프롬프트 탭에서 제목/캐릭터를 입력하고 상단의 저장 버튼을 눌러주세요.';

  @override
  String get plotProfileAddButton => '대화 프로필 추가';

  @override
  String get plotProfileUseGlobalNameLabel => '플레이하는 유저 이름 사용하기';

  @override
  String plotProfileUseGlobalNameDescription(String name) {
    return '체크하면 마이페이지 기본 프로필 이름($name)을 그대로 가져와요';
  }

  @override
  String get plotProfileShortIntroLabel => '짧은 소개';

  @override
  String get plotProfileShortIntroDescription =>
      '카드에 표시되는 한 줄 소개예요. AI에게는 전달되지 않아요.';

  @override
  String get plotProfileDescriptionLabel => '설명';

  @override
  String get plotProfileDescriptionHint =>
      '캐릭터를 만들 때처럼 구체적인 설명을 써주시면 좋아요.\n예) 18살, 키 181cm, 잘생긴 얼굴과 1등을 놓치지 않는 성적으로 모두에게 인기있는 모범생';

  @override
  String get plotProfilePickerTitle => '프로필을 선택하세요';

  @override
  String get plotProfilePickerSwipeHint => '옆으로 넘겨서 다른 프로필 보기';

  @override
  String get plotProfilePickerSelectButton => '선택';

  @override
  String get plotProfilePickerListTitle => '프로필을 선택하세요';

  @override
  String get plotEditAddImageTooltip => '이미지 추가 (AI에게 전달되지 않아요)';

  @override
  String get plotEditComposerNarrator => '내레이터';

  @override
  String get plotEditAddHashtagDialogTitle => '해시태그 추가';

  @override
  String get plotEditHashtagHint => '# 없이 입력해주세요';

  @override
  String get plotEditCoverTitle => '커버';

  @override
  String get plotEditCoverImagePlaceholder => '커버 이미지';

  @override
  String get plotEditShortIntroLabel => '짧은 소개';

  @override
  String get plotEditShortIntroHint => '제목과 함께 보일 짧은 소개를 입력해주세요';

  @override
  String get plotEditHashtagsLabel => '해시태그';

  @override
  String plotEditHashtagAddButton(Object count) {
    return '추가 $count/10';
  }

  @override
  String get plotEditAboutSectionTitle => '소개글';

  @override
  String get plotEditAboutSectionDescription =>
      '상세 페이지에 표시할 내용, 이미지를 추가해 주세요.\n이 내용은 AI에게 전달되지 않아요.';

  @override
  String get plotEditAboutFieldHint =>
      '상세 페이지에 표시할 내용을 써주세요.\n이 내용은 AI에게 전달되지 않아요.';

  @override
  String get aiPresetScreenDescription => '대화에서 사용할 AI 프리셋을 만들고 관리하세요.';

  @override
  String get aiPresetScreenAddButton => '프리셋 추가';

  @override
  String get aiPresetEditTitleEdit => '프리셋 수정';

  @override
  String get aiPresetEditTitleCreate => '프리셋 추가';

  @override
  String get aiPresetNameHint => '예: 기본 스타일';

  @override
  String get aiPresetDescHint => '이 프리셋을 한 줄로 소개해주세요';

  @override
  String get aiPresetBaseUrlHint => '예: https://api.openai.com/v1';

  @override
  String get aiPresetModelNameLabel => '모델명';

  @override
  String get aiPresetModelNameHint => '예: gpt-4o-mini, claude-sonnet-5';

  @override
  String get aiPresetWalletWarning => '당신의 지갑이 비명을 지릅니다!';

  @override
  String get aiPresetApiKeyLabel => 'API 키';

  @override
  String get aiPresetApiKeyStorageNote => '기기에만 안전하게 저장돼요';

  @override
  String get aiPresetApiKeyHint => '직접 발급받은 API 키를 입력해주세요';

  @override
  String get aiPresetApiKeyGuideButton => '키 발급 안내';

  @override
  String get apiKeyGuideDialogTitle => 'API 키 발급 안내';

  @override
  String get apiKeyGuideOpenButton => '바로가기';

  @override
  String get apiKeyGuideOpenRouterDescription =>
      '다양한 모델을 하나의 API 키로 쓸 수 있는 라우터 서비스예요.';

  @override
  String get apiKeyGuideFeatherlessDescription =>
      '오픈소스 모델을 정액제로 무제한에 가깝게 쓸 수 있는 서비스예요.';

  @override
  String get apiKeyGuideFeatherlessReferralNote =>
      '이 링크로 가입하면 첫 달 10달러 할인 혜택을 받아요.';

  @override
  String get apiKeyGuideAtlasCloudDescription => '여러 모델을 종량제로 제공하는 서비스예요.';

  @override
  String get apiKeyGuideAtlasCloudReferralNote => '이 링크로 가입하면 5달러를 추가로 충전해줘요.';

  @override
  String get apiKeyGuideNanoGptDescription =>
      'ChatGPT·Claude·Gemini 등 수백 개 AI 모델을 한곳에서. 종량제로 쓰고, 프라이버시를 지키며, OpenAI 호환 API로 개발할 수 있어요.';

  @override
  String get aiPresetAdvancedSettingsTitle => '고급 설정';

  @override
  String get aiPresetAdvancedSettingsDescription =>
      '전부 선택 사항이에요. 비워두면 요청에 포함하지 않아요.';

  @override
  String get aiPresetTemperatureHint => '예: 1.0';

  @override
  String get aiPresetTopKHint => '예: 40';

  @override
  String get aiPresetMaxTokensHint => '예: 1024';

  @override
  String get aiPresetContextLengthHint => '최근 메시지 몇 개까지';

  @override
  String get aiPresetAdditionalPromptLabel => '추가 시스템 프롬프트';

  @override
  String get aiPresetAdditionalPromptHint => '기본 프롬프트 뒤에 덧붙일 지침(선택)';

  @override
  String get aiPresetSaveButton => '저장하기';

  @override
  String get aiPresetDefaultSectionTitle => '기본 프리셋';

  @override
  String get aiPresetApplyDefaultLabel => '새 대화/게임 상대에 기본으로 사용하기';

  @override
  String get aiPresetApplyDefaultDescription =>
      '프리셋을 따로 고르지 않은 모든 대화와 게임이 이 프리셋을 사용해요. 대화 중엔 언제든 다른 프리셋으로 바꿀 수 있어요.';

  @override
  String get aiPresetReasoningEffortLabel => '추론 노력(Reasoning effort)';

  @override
  String get aiPresetReasoningEffortDescription =>
      '추론 모델에게 답하기 전 얼마나 깊게 생각할지 지정해요. 로컬 모델은 사고 모드가 켜지고, 원격 모델은 지원하는 경우에만 적용돼요.';

  @override
  String get aiPresetReasoningEffortOff => '끔';

  @override
  String get aiPresetReasoningEffortLow => '낮음';

  @override
  String get aiPresetReasoningEffortMedium => '보통';

  @override
  String get aiPresetReasoningEffortHigh => '높음';

  @override
  String get aiPresetAdvancedMenuTitle => '고급 옵션';

  @override
  String get aiPresetAdvancedMenuDescription =>
      'Top K·Top P·페널티·추론·재시도 등 나머지 설정은 여기서 조정해요. 전부 선택 사항이에요.';

  @override
  String get aiPresetTopPLabel => 'Top P';

  @override
  String get aiPresetTopPHint => '예: 1.0';

  @override
  String get aiPresetFrequencyPenaltyLabel => 'Frequency Penalty';

  @override
  String get aiPresetFrequencyPenaltyHint => '예: 0.0';

  @override
  String get aiPresetPresencePenaltyLabel => 'Presence Penalty';

  @override
  String get aiPresetPresencePenaltyHint => '예: 0.0';

  @override
  String get aiPresetSamplingDescription =>
      'Top P는 0~1, 페널티는 -2~2 범위로 보내요. 비워두면 요청에 포함하지 않아요.';

  @override
  String get aiPresetReasoningPrefillLabel => 'Reasoning Prefill';

  @override
  String get aiPresetReasoningPrefillDescription =>
      'Kimi K3처럼 어시스턴트 프리필로 추론을 유도하는 모델용이에요. 켜두면 요청 말미에 아래 내용을 assistant 메시지로 덧붙여서 보내요.';

  @override
  String get aiPresetReasoningPrefillHint => '예: <think>\n(비워두면 프리필 없이 보내요)';

  @override
  String get aiPresetHideReasoningLabel => '사고 과정 숨기기';

  @override
  String get aiPresetHideReasoningDescription =>
      '추론 내용을 응답에 공개하는 모델에서만 의미가 있어요. 켜두면 생성 중 사고 과정을 화면에 보여주지 않아요.';

  @override
  String get aiPresetAutoRetryOnRefusalLabel => '거부 시 자동 재시도';

  @override
  String get aiPresetAutoRetryOnRefusalDescription =>
      '모델이 요청을 거부한 것 같으면(안전 필터 등) 버리고 아래 횟수만큼 다시 생성해요.';

  @override
  String get aiPresetRefusalMaxRetriesLabel => '최대 재시도 횟수';

  @override
  String get aiPresetFetchModelsButton => '모델 목록 불러오기';

  @override
  String get aiPresetFetchModelsLoading => '불러오는 중...';

  @override
  String get aiPresetFetchModelsHint =>
      'Base URL의 /models에서 목록을 가져와 모델명 자동완성과 추론 지원 여부 표시에 써요.';

  @override
  String aiPresetFetchModelsSuccess(Object count) {
    return '$count개 모델을 불러왔어요.';
  }

  @override
  String aiPresetFetchModelsFailure(Object error) {
    return '모델 목록을 가져오지 못했어요: $error';
  }

  @override
  String get aiPresetReasoningSupported => '선택한 모델은 추론 파라미터를 지원하는 것 같아요.';

  @override
  String get aiPresetReasoningUnsupported => '선택한 모델은 추론 파라미터를 지원하지 않는 것 같아요.';

  @override
  String get aiPresetReasoningUnknown => '이 모델의 추론 지원 여부는 알 수 없어요.';

  @override
  String get aiPresetEndpointFormatLabel => '엔드포인트 형식';

  @override
  String get aiPresetEndpointFormatDescription => '선택한 형식에 맞는 요청/응답 파서로 통신해요.';

  @override
  String get aiPresetEndpointFormatOpenAi => 'OpenAI 호환';

  @override
  String get aiPresetEndpointFormatAnthropic => 'Anthropic';

  @override
  String get aiPresetSupportsVisionLabel => '이미지 인식(비전) 지원';

  @override
  String get aiPresetSupportsVisionDescription =>
      '켜두면 ZedTalk에서 첨부한 이미지를 이 프리셋의 모델에게 함께 보내요. 실제로 이미지를 이해하는 모델일 때만 켜주세요.';

  @override
  String get aiPresetOpenRouterSectionTitle => 'OpenRouter 전용 옵션';

  @override
  String get aiPresetOpenRouterSectionDescription =>
      'Base URL이 openrouter.ai일 때만 적용돼요.';

  @override
  String get aiPresetOpenRouterZdrOnlyLabel => 'ZDR 제공자만 사용';

  @override
  String get aiPresetOpenRouterZdrOnlyDescription =>
      '데이터를 저장하지 않는(Zero Data Retention) 제공자로만 라우팅해요.';

  @override
  String get aiPresetOpenRouterExcludeChinaLabel => '중국 제공자 제외';

  @override
  String get aiPresetOpenRouterExcludeChinaDescription =>
      '알리바바 등 중국 소재 제공자는 라우팅에서 제외해요.';

  @override
  String get aiPresetOpenRouterExcludeTrainingLabel => '데이터 학습 제공자 제외';

  @override
  String get aiPresetOpenRouterExcludeTrainingDescription =>
      '요청 데이터를 학습에 활용할 수 있는 제공자는 제외해요.';

  @override
  String get lorebookConnectTitle => '로어북 연결';

  @override
  String get lorebookConnectNoneButton => '연결 안 함';

  @override
  String lorebookConnectConfirmButton(Object count) {
    return '연결하기 ($count개)';
  }

  @override
  String get lorebookDetailDeletedMessage => '삭제된 로어북이에요';

  @override
  String get lorebookInfoTabLabel => '로어 정보';

  @override
  String get lorebookLinkedPlotsTabLabel => '연결 플롯';

  @override
  String get lorebookPlotConnectTabLabel => '플롯 연결';

  @override
  String get lorebookDetailEditMenuItem => '로어북 수정';

  @override
  String get lorebookDetailNoEntriesMessage => '작성된 항목이 없어요';

  @override
  String get lorebookDetailNoLinkedPlotsMessage => '연결된 플롯이 없어요';

  @override
  String get lorebookEditAppBarTitle => '로어북';

  @override
  String get lorebookEditSaveButtonCreate => '등록';

  @override
  String get lorebookEditSaveFirstMessage => '로어북을 먼저 등록하면 플롯을 연결할 수 있어요.';

  @override
  String get lorebookEditIntroDescription =>
      '소개글은 AI에게 전달되지 않아요.\n로어북을 관리하는 용도로 활용하세요.';

  @override
  String get lorebookEditTitleFieldLabel => '로어북 제목';

  @override
  String get lorebookEditEntriesSectionTitle => '항목';

  @override
  String get lorebookEditAddEntryButton => '항목 추가';

  @override
  String lorebookEditEntryCardTitle(Object index) {
    return '항목 $index';
  }

  @override
  String get lorebookEditEntryTitleHint => '제목을 입력하세요';

  @override
  String get lorebookEditKeywordsLabel => '키워드';

  @override
  String get lorebookEditKeywordsHint =>
      '키워드를 쉼표(,)로 구분해서 입력해주세요.\n입력한 키워드가 언급되면 아래 작성한 내용이 AI에게 전달돼요.';

  @override
  String get lorebookEditContentLabel => '내용';

  @override
  String get lorebookEditContentHint => '키워드 언급 시 AI에게 전달할 내용을 입력해 주세요.';

  @override
  String get lorebookEditConnectPlotsTitle => '플롯을 연결해 주세요';

  @override
  String get lorebookEditConnectPlotsDescription =>
      '플롯을 연결하면 키워드가 언급될 때마다\n로어북의 세계관이 AI에게 전달돼요';

  @override
  String lorebookConnectButtonWithCount(Object count) {
    return '연결하기 ($count)';
  }

  @override
  String get profileEditNameDescription => '캐릭터가 날 이렇게 불러 거예요';

  @override
  String get profileEditDescriptionLabel => '설명(선택)';

  @override
  String get profileEditVnStandingImageLabel => '비주얼 노벨 스탠딩 이미지';

  @override
  String get profileEditVnStandingImageDescription =>
      '플레이어블 캐릭터 없이 진행하는 비주얼 노벨에서, 내가 말할 때 화면에 표시할 전신 이미지예요';

  @override
  String get profileEditVnStandingImageSelectButton => '이미지 선택';

  @override
  String get profileEditVnStandingImageClearButton => '지우기';

  @override
  String get profileExportButton => '전용 형식으로 내보내기';

  @override
  String get profileExportSuccessMessage => '대화 프로필을 내보냈어요.';

  @override
  String profileExportFailureMessage(Object error) {
    return '내보내기에 실패했어요: $error';
  }

  @override
  String get profileImportButton => '전용 형식으로 가져오기';

  @override
  String get profileImportSuccessMessage => '대화 프로필을 가져왔어요.';

  @override
  String profileImportFailureMessage(Object error) {
    return '가져오기에 실패했어요: $error';
  }

  @override
  String get profileEditScopeSectionTitle => '적용 범위';

  @override
  String get profileEditDefaultSectionTitle => '기본 대화 프로필';

  @override
  String get profileEditApplyDefaultTitle => '새로운 대화 시작할 때 이 프로필 적용하기';

  @override
  String get profileEditApplyDefaultDescription => '대화 중에 다른 프로필로 바꿀 수 있어요';

  @override
  String get resumeNoSavedConversations => '저장된 대화가 없어요';

  @override
  String get resumeJustNow => '방금 전';

  @override
  String resumeMinutesAgo(Object count) {
    return '$count분 전';
  }

  @override
  String resumeHoursAgo(Object count) {
    return '$count시간 전';
  }

  @override
  String resumeDaysAgo(Object count) {
    return '$count일 전';
  }

  @override
  String resumeSavedAtLabel(Object date) {
    return '$date에 저장된 대화';
  }

  @override
  String get resumeNoSavedMessage => '저장된 메시지가 없어요';

  @override
  String get tokenUsageTitle => '토큰 사용 내역';

  @override
  String get tokenUsageDeleteAllButton => '전체 삭제';

  @override
  String get tokenUsageDeleteAllConfirmTitle => '내역을 전부 삭제할까요?';

  @override
  String get tokenUsageDeleteAllConfirmContent => '삭제하면 되돌릴 수 없어요.';

  @override
  String get tokenUsageEmptyMessage => '아직 사용 내역이 없어요';

  @override
  String tokenUsageProviderLabel(Object provider, Object presetName) {
    return '제공자: $provider · $presetName';
  }

  @override
  String tokenUsageBreakdown(Object prompt, Object completion, Object total) {
    return '입력 $prompt · 출력 $completion · 합계 $total';
  }

  @override
  String get startFreshDialogTitle => '대화를 새로 시작할까요?';

  @override
  String get startFreshDialogDescription =>
      '저장한 대화는 \'이어하기\'에서\n언제든 다시 할 수 있어요';

  @override
  String get startFreshDialogSaveCheckbox => '현재 대화 저장하기';

  @override
  String get startFreshFromHereDialogTitle => '여기서부터 새로 시작할까요?';

  @override
  String get startFreshFromHereDialogDescription =>
      '기존 대화는 \'이어하기\'에서\n언제든 다시 할 수 있어요';

  @override
  String get systemPromptButtonLabel => '시스템 프롬프트 설정';

  @override
  String get systemPromptWarning =>
      '꼭 필요한 경우에만 수정해 주세요. 잘못 수정하면 AI 응답이 이상해질 수 있어요.';

  @override
  String get systemPromptPlaceholderHintTitle => '사용 가능한 자리표시자';

  @override
  String get systemPromptPlaceholderHintBody =>
      '다음 이름을 중괄호 두 겹으로 감싸서 쓰면 실제 값으로 자동 치환돼요: plot_title, plot_description, characters_block, example_character_name, user_profile_name, lore_block, extra_block\n단, user는 AI가 응답에 그대로 남겨야 하는 토큰이니 지우지 마세요.';

  @override
  String get systemPromptResetButton => '기본값으로 되돌리기';

  @override
  String get systemPromptResetConfirmTitle => '기본값으로 되돌릴까요?';

  @override
  String get systemPromptResetConfirmContent =>
      '지금 수정한 내용은 사라지고 기본 시스템 프롬프트로 돌아가요.';

  @override
  String get systemPromptSavedMessage => '저장했어요.';

  @override
  String get systemPromptResetDoneMessage => '기본값으로 되돌렸어요.';

  @override
  String get snapshotSettingsTitle => '스냅샷 설정';

  @override
  String get snapshotSettingsDescription =>
      '채팅에서 스냅샷을 누르면 지금 상황을 AI가 요약해서, 아래 설정한 엔드포인트로 이미지를 생성해요.';

  @override
  String get snapshotSettingsProviderLabel => '이미지 생성 엔드포인트';

  @override
  String get snapshotSettingsApiKeyLabel => 'API 키';

  @override
  String get snapshotSettingsApiKeyHint => '선택한 엔드포인트의 API 키를 입력해주세요';

  @override
  String get snapshotSettingsModelNameLabel => '이미지 모델명';

  @override
  String get snapshotSettingsModelNameHint =>
      '예: google/gemini-2.5-flash-image';

  @override
  String get snapshotSettingsSaveButton => '저장하기';

  @override
  String get snapshotSettingsSavedMessage => '저장했어요.';

  @override
  String get createTabAiGenerateButton => 'AI로 생성';

  @override
  String get plotAiGenerateTitle => 'AI로 플롯 생성';

  @override
  String get plotAiGeneratePresetLabel => '사용할 AI 프리셋';

  @override
  String get plotAiGeneratePresetEmptyHint =>
      '먼저 환경설정 > AI 설정에서 AI 프리셋을 만들어주세요.';

  @override
  String get plotAiGeneratePlotTypeLabel => '플롯 종류';

  @override
  String get plotAiGeneratePlotTypeStoryChat => '스토리챗';

  @override
  String get plotAiGeneratePlotTypeVisualNovel => '비주얼 노벨';

  @override
  String get plotAiGeneratePromptLabel => '어떤 플롯을 만들까요?';

  @override
  String get plotAiGeneratePromptHint => '장르, 배경, 등장인물 특징 등을 자유롭게 설명해주세요';

  @override
  String get plotAiGenerateWebSearchLabel => '웹 검색으로 참고자료 찾기';

  @override
  String get plotAiGenerateWebSearchUnsupportedHint =>
      '선택한 프리셋에서는 네이티브 웹 검색을 지원하지 않아요(OpenRouter 또는 OpenAI 계열만 가능).';

  @override
  String get plotAiGenerateLoreLengthLabel => '로어 길이';

  @override
  String get plotAiGenerateLoreLengthShort => '짧게';

  @override
  String get plotAiGenerateLoreLengthMedium => '보통';

  @override
  String get plotAiGenerateLoreLengthLong => '길게';

  @override
  String get plotAiGenerateAccuracyLabel => '정확도';

  @override
  String get plotAiGenerateAccuracyAccurate => '정확함(Accurate)';

  @override
  String get plotAiGenerateAccuracyMixed => '혼합(Mixed)';

  @override
  String get plotAiGenerateSubmitButton => '생성하기';

  @override
  String get plotAiGeneratePromptEmptyMessage => '어떤 플롯을 만들지 먼저 설명해주세요.';

  @override
  String plotAiGenerateFailureMessage(Object error) {
    return '플롯 생성에 실패했어요: $error';
  }

  @override
  String get plotAiGenerateGeneratingMessage => 'AI가 플롯을 만들고 있어요...';

  @override
  String get lanSyncSectionTitle => 'LAN 동기화';

  @override
  String get lanSyncScreenTitle => 'LAN 동기화';

  @override
  String get lanSyncExportSectionTitle => '이 기기에서 내보내기';

  @override
  String get lanSyncExportSectionDescription =>
      '같은 Wi-Fi/LAN에 연결된 다른 기기에서 아래 정보로 접속하면 전체 데이터를 가져갈 수 있어요.';

  @override
  String get lanSyncStartHostButton => '연결 대기 시작';

  @override
  String get lanSyncStopHostButton => '중지';

  @override
  String get lanSyncWaitingMessage => '다른 기기의 접속을 기다리는 중...';

  @override
  String get lanSyncAddressLabel => '주소';

  @override
  String get lanSyncPortLabel => '포트';

  @override
  String get lanSyncPinLabel => 'PIN';

  @override
  String get lanSyncExportedMessage => '전송을 완료했어요.';

  @override
  String lanSyncExportFailedMessage(Object error) {
    return '전송에 실패했어요: $error';
  }

  @override
  String get lanSyncNoAddressWarning =>
      '이 기기에서 LAN 주소를 찾지 못했어요. Wi-Fi 연결을 확인해주세요.';

  @override
  String get lanSyncImportSectionTitle => '다른 기기에서 가져오기';

  @override
  String get lanSyncImportSectionDescription =>
      '내보내는 쪽 화면에 표시된 주소/포트/PIN을 입력해주세요.';

  @override
  String get lanSyncHostFieldLabel => '주소(IP)';

  @override
  String get lanSyncPortFieldLabel => '포트';

  @override
  String get lanSyncPinFieldLabel => 'PIN';

  @override
  String get lanSyncImportButton => '가져오기';

  @override
  String get lanSyncImportConfirmTitle => '전체 데이터 교체';

  @override
  String get lanSyncImportConfirmContent =>
      '받아온 데이터로 이 기기의 전체 데이터를 덮어써요. 되돌릴 수 없어요.';

  @override
  String lanSyncImportFailedMessage(Object error) {
    return '가져오기에 실패했어요: $error';
  }

  @override
  String createTabSelectedCount(int count) {
    return '$count개 선택됨';
  }

  @override
  String get createTabDeleteSelectedConfirmTitle => '플롯 삭제';

  @override
  String get createTabDeleteSelectedConfirmContent =>
      '선택한 플롯을 삭제할까요? 되돌릴 수 없어요.';

  @override
  String get createTabExportPackageButton => '패키지로 내보내기(.mzpack)';

  @override
  String createTabExportPackageSuccessMessage(int count) {
    return '$count개 플롯을 내보냈어요.';
  }

  @override
  String createTabExportPackageFailureMessage(Object error) {
    return '내보내기에 실패했어요: $error';
  }

  @override
  String get createTabImportFromPackageTitle => '플롯 패키지에서 가져오기(.mzpack)';

  @override
  String get createTabImportFromPackageSubtitle => '여러 플롯을 한 번에 불러와요';

  @override
  String createTabImportPackageSuccessMessage(int count) {
    return '$count개 플롯을 가져왔어요.';
  }

  @override
  String get conversationTabTalkLabel => '톡';

  @override
  String get characterDetailTalkButton => 'ZedTalk';

  @override
  String get talkListEmpty => '아직 톡한 캐릭터가 없어요';

  @override
  String get talkAttachmentSheetTitle => '첨부';

  @override
  String get talkAttachmentImageOption => '이미지';

  @override
  String get talkAttachmentVideoOption => '동영상';

  @override
  String get talkAttachmentDocumentOption => '문서';

  @override
  String get talkVisionUnsupportedNote =>
      '이 프리셋은 이미지 인식을 지원하지 않아서, 첨부한 이미지는 AI에게 전달되지 않아요.';

  @override
  String get talkPresetSheetTitle => '사용할 AI 프리셋';

  @override
  String get talkNoPresetMessage => '먼저 AI 프리셋을 골라주세요.';

  @override
  String get talkDeleteConfirmTitle => '톡 삭제';

  @override
  String get talkDeleteConfirmContent => '선택한 톡을 삭제할까요? 되돌릴 수 없어요.';

  @override
  String get talkCharacterPickerTitle => '대화할 캐릭터를 선택하세요';

  @override
  String get talkDrawerStartFreshTitle => '새로 시작';

  @override
  String get talkDrawerStartFreshSubtitle => '새 톡방을 만들어요';

  @override
  String get talkDrawerResumeTitle => '다른 톡방 보기';

  @override
  String get talkDrawerDeleteTitle => '톡방 삭제';

  @override
  String get talkDrawerProfileTitle => '대화 프로필';

  @override
  String get talkDrawerChoicesTitle => '선택지';

  @override
  String get talkDrawerExitButton => '톡방 나가기';

  @override
  String get talkResumeSheetTitle => '다른 톡방';

  @override
  String get talkResumeSheetEmpty => '이 플롯의 다른 톡방이 없어요';

  @override
  String get talkSheetStartFreshFromHere => '여기서 새로 시작';

  @override
  String get talkEditMessageTitle => '메시지 수정';

  @override
  String get lorebookImportButtonTooltip =>
      '가져오기 (SillyTavern World Info / JanitorAI)';

  @override
  String get lorebookExportButtonTooltip => 'SillyTavern World Info로 내보내기';

  @override
  String lorebookImportSuccessMessage(Object count) {
    return '$count개 항목을 불러왔어요. 저장을 눌러야 실제로 반영돼요.';
  }

  @override
  String lorebookImportFailureMessage(Object error) {
    return '가져오기에 실패했어요: $error';
  }

  @override
  String get lorebookExportSuccessMessage => 'World Info JSON으로 내보냈어요.';

  @override
  String lorebookExportFailureMessage(Object error) {
    return '내보내기에 실패했어요: $error';
  }

  @override
  String get createTabImportTargetSheetTitle => '가져올 위치를 선택하세요';

  @override
  String get createTabImportTargetNewPlot => '새 플롯으로 만들기';

  @override
  String get createTabImportLorebookTargetSheetTitle => '로어북을 어떻게 추가할까요?';

  @override
  String get createTabImportLorebookTargetNew => '새 로어북 만들기';

  @override
  String get myPageSummarySettingsButton => '요약(장기 기억) 설정';

  @override
  String get summarySettingsTitle => '요약(장기 기억) 설정';

  @override
  String get summarySettingsDescription =>
      'AI 프리셋에 컨텍스트 길이(최근 메시지 개수 상한)를 설정해두면, 그 범위를 벗어나는 오래된 대화를 자동으로 요약해서 시스템 프롬프트에 함께 실어요. 여기서 이 기능을 끄거나, 요약 프롬프트/사용할 프리셋을 직접 고를 수 있어요.';

  @override
  String get summarySettingsEnabledLabel => '장기 기억 요약 사용';

  @override
  String get summarySettingsPromptLabel => '요약 프롬프트';

  @override
  String get summarySettingsPromptHint => '비워두면 기본 프롬프트를 사용해요';

  @override
  String get summarySettingsPresetLabel => '요약에 사용할 프리셋';

  @override
  String get summarySettingsPresetDefaultOption => '채팅과 동일한 프리셋 사용';

  @override
  String get summarySettingsSaveButton => '저장';

  @override
  String get summarySettingsSavedMessage => '저장했어요.';

  @override
  String get vnEditAppBarTitleCreate => '비주얼 노벨 만들기';

  @override
  String get vnEditAppBarTitleEdit => '비주얼 노벨 편집';

  @override
  String get vnEditSaveButtonCreate => '제작';

  @override
  String get vnEditSaveButtonEdit => '수정';

  @override
  String get vnEditSavedMessage => '저장했어요';

  @override
  String get vnEditTitleRequiredMessage => '제목을 입력해주세요';

  @override
  String get vnEditTabContents => '콘텐츠';

  @override
  String get vnEditTabInfo => '소개';

  @override
  String get vnEditTabPlaySettings => '플레이 설정';

  @override
  String get vnEditTitleFieldLabel => '제목';

  @override
  String get vnEditTitleFieldHint => '플롯의 제목을 입력해주세요';

  @override
  String vnEditCharCountLabel(int count) {
    return '$count자';
  }

  @override
  String get vnEditWorldviewLabel => '세계관';

  @override
  String get vnEditWorldviewHint => '나만의 독창적인 세계관을 직접 써주세요';

  @override
  String get vnEditHashtagsLabel => '해시태그';

  @override
  String vnEditHashtagAddButton(int count) {
    return '추가 $count/10';
  }

  @override
  String get vnEditAddHashtagDialogTitle => '해시태그 추가';

  @override
  String get vnEditHashtagHint => '# 없이 입력해주세요';

  @override
  String get vnEditCharactersSectionTitle => '등장인물';

  @override
  String get vnEditCharactersEmptyMessage => '플롯을 함께 이끌어갈 인물들을 추가해 주세요';

  @override
  String get vnEditAddCharacterButton => '새 인물 추가';

  @override
  String get vnEditPlayableSectionTitle => '플레이어블 캐릭터';

  @override
  String get vnEditPlayableEmptyMessage => '플레이어가 선택할 수 있는 플롯의 주인공을 만들어주세요';

  @override
  String get vnEditSelectExistingCharacterButton => '등장인물 중 선택';

  @override
  String get vnEditSelectExistingCharacterDialogTitle => '등장인물 중 선택';

  @override
  String get vnEditSelectExistingCharacterEmptyMessage => '선택할 수 있는 등장인물이 없어요';

  @override
  String get vnEditBackgroundsSectionTitle => '배경';

  @override
  String get vnEditBackgroundsEmptyMessage => '플롯의 몰입도를 높여줄 배경을 만들어 주세요';

  @override
  String get vnEditAddBackgroundButton => '새 배경 추가';

  @override
  String get vnEditAddBackgroundDialogTitle => '새 배경 추가';

  @override
  String get vnEditEditBackgroundDialogTitle => '배경 수정';

  @override
  String get vnEditBackgroundImageLabel => '배경 이미지';

  @override
  String get vnEditBackgroundTitleLabel => '제목';

  @override
  String get vnEditBackgroundTitleHint => '예) 학교 교실_낮';

  @override
  String get vnEditSavePlotFirstMessage => '제목과 세계관을 입력하고 상단의 저장 버튼을 눌러주세요';

  @override
  String get vnEditDeleteCharacterConfirmMessage =>
      '이 인물을 삭제할까요? 표정 이미지도 함께 삭제돼요.';

  @override
  String get vnEditDeleteBackgroundConfirmMessage => '이 배경을 삭제할까요?';

  @override
  String get vnEditCharacterFormTitleCreate => '새 인물';

  @override
  String get vnEditCharacterFormTitleEdit => '인물 수정';

  @override
  String get vnEditCharacterNameLabel => '이름';

  @override
  String get vnEditCharacterNameHint => '이름을 입력해 주세요';

  @override
  String get vnEditCharacterShortDescLabel => '짧은 설명';

  @override
  String get vnEditCharacterShortDescHint => '인물의 특징을 담은 짧은 소개를 적어 주세요';

  @override
  String get vnEditCharacterPersonaLabel => '인물 설명';

  @override
  String get vnEditCharacterPersonaHint =>
      '말투, 성격, 버릇처럼 AI가 인물을 표현할 때 참고할 특징을 적어 주세요';

  @override
  String get vnEditCharacterImageLabel => '인물 이미지';

  @override
  String get vnEditCharacterImagePlaceholder => '전신 이미지 추가';

  @override
  String get vnEditSpritePlacementSectionTitle => '인물 배치';

  @override
  String get vnEditSpritePlacementPreviewEmptyMessage =>
      '인물 이미지를 추가하면 미리볼 수 있어요';

  @override
  String vnEditSpriteScaleLabel(String scale) {
    return '크기 배율 ${scale}x';
  }

  @override
  String get vnEditSpriteOffsetXLabel => '가로 위치';

  @override
  String get vnEditSpriteOffsetYLabel => '세로 위치';

  @override
  String get vnEditExpressionSectionTitle => '표정 이미지 (선택)';

  @override
  String get vnEditExpressionSavePlotFirstMessage =>
      '먼저 인물을 저장하면 표정을 추가할 수 있어요';

  @override
  String get vnEditExpressionAddTile => '이미지 추가';

  @override
  String get vnEditExpressionJoy => '기쁨';

  @override
  String get vnEditExpressionSad => '슬픔';

  @override
  String get vnEditExpressionAngry => '분노';

  @override
  String get vnEditExpressionWorried => '걱정';

  @override
  String get vnEditExpressionSurprised => '놀람';

  @override
  String get vnEditExpressionConfused => '의문';

  @override
  String get vnEditExpressionDefault => '기본 이미지';

  @override
  String get vnEditCharacterPickEntryLabel => '플레이어블 캐릭터 선택';

  @override
  String get vnEditCharacterPickEntryHint =>
      '인트로 재생 중 이 위치에서 플레이어가 캐릭터를 고릅니다. 드래그로 순서만 바꿀 수 있어요.';

  @override
  String get vnEditIntroEmptyMessage => '아직 작성된 턴이 없어요. 아래 버튼으로 첫 턴을 추가해보세요.';

  @override
  String get vnEditAddTurnButton => '턴 추가하기';

  @override
  String get vnEditSceneTypeDialogue => '대화형';

  @override
  String get vnEditSceneTypeDirection => '연출형';

  @override
  String get vnEditSpeakerNarratorLabel => '내레이터';

  @override
  String get vnEditNoChangeLabel => '변화 없음';

  @override
  String get vnEditIntroContentHint => '내용을 입력해주세요';

  @override
  String get vnEditDirectionCaptionHint => '짧은 연출 문구를 입력해주세요';

  @override
  String vnEditChoicesSectionTitle(int count) {
    return '선택지 $count/4';
  }

  @override
  String get vnEditAddChoiceButton => '선택지 추가';

  @override
  String get vnEditChoiceContentHint => '선택지 내용을 입력해주세요';

  @override
  String get vnEditUseDiceLabel => '주사위 사용';

  @override
  String get vnEditDifficultyEasy => '쉬움';

  @override
  String get vnEditDifficultyMedium => '중간';

  @override
  String get vnEditDifficultyHard => '어려움';

  @override
  String get vnEditCoverTitle => '커버';

  @override
  String get vnEditCoverImagePlaceholder => '커버 이미지';

  @override
  String get vnEditShortIntroLabel => '짧은 소개';

  @override
  String get vnEditShortIntroHint => '제목과 함께 보일 짧은 소개를 입력해주세요';

  @override
  String get vnEditPlaySettingsSectionTitle => '플레이 방식';

  @override
  String get vnEditInputModeLabel => '기본 입력 방식';

  @override
  String get vnEditInputModeChoice => '선택지';

  @override
  String get vnEditInputModeFreeText => '직접 입력';

  @override
  String get vnEditInputModeChoiceDescription => '미리 준비된 선택지 중 하나를 골라 답변해요';

  @override
  String get vnEditInputModeFreeTextDescription => '플레이어가 직접 답변을 입력해요';

  @override
  String get vnEditAiAssistLabel => 'AI 입력 어시스트';

  @override
  String get vnEditAiAssistDescription =>
      'AI가 플레이어의 입력을 다듬어 주고, 플레이어블 캐릭터 이미지를 함께 표시해요.';

  @override
  String get vnEditDiceEventLabel => '주사위 이벤트';

  @override
  String get vnEditDiceEventDescription =>
      '중요한 순간에 플레이어가 직접 주사위를 굴려요.\n결과에 따라 성공 여부가 결정돼요.';

  @override
  String get vnPlayAddPlayableCharacterCardTitle => '새 플레이어블\n캐릭터';

  @override
  String get vnPlayAiAssistTooltip => 'AI 입력 도움받기';

  @override
  String get vnPlayBackToChoicesButton => '선택지로 돌아가기';

  @override
  String get vnPlayBackTooltip => '뒤로';

  @override
  String get vnPlayCancelGenerationTooltip => '생성 중지';

  @override
  String get vnPlayCharacterPickerTitle => '플레이할 캐릭터를 선택해주세요';

  @override
  String get vnPlayDefaultCharacterName => '캐릭터';

  @override
  String get vnPlayDeleteSessionConfirmMessage => '이 대화를 삭제할까요? 되돌릴 수 없어요.';

  @override
  String get vnPlayDeleteSessionMenuItem => '삭제';

  @override
  String get vnPlayDiceBonusLabel => '보너스';

  @override
  String get vnPlayDiceConfirmButton => '확인';

  @override
  String get vnPlayDiceGoalLabel => '목표';

  @override
  String vnPlayDiceResultDetail(int roll, int bonus, int total, int target) {
    return '$roll + $bonus = $total / 목표 $target';
  }

  @override
  String get vnPlayDiceResultFailure => '실패...';

  @override
  String get vnPlayDiceResultSuccess => '성공!';

  @override
  String get vnPlayDiceRollButton => '운명의 주사위를 던진다';

  @override
  String get vnPlayDiceSheetTitle => '운명의 주사위';

  @override
  String get vnPlayDiceTargetLabel => '성공 기준';

  @override
  String get vnPlayEditCharacterTooltip => '캐릭터 수정';

  @override
  String get vnPlayEmptyStateMessage => '아직 이야기가 시작되지 않았어요';

  @override
  String get vnPlayFreeInputHint => '행동이나 대사를 입력하세요...';

  @override
  String vnPlayGenerateFailureMessage(Object error) {
    return '이야기를 만드는 데 실패했어요: $error';
  }

  @override
  String get vnPlayGeneratingIndicator => '이야기를 만드는 중...';

  @override
  String get vnPlayHistoryEmptyMessage => '아직 대화 기록이 없어요';

  @override
  String get vnPlayHistoryMenuItem => '히스토리 보기';

  @override
  String get vnPlayProfileMenuItem => '대화 프로필';

  @override
  String get vnPlayProfileSheetTitle => '대화 프로필 선택';

  @override
  String get vnPlayProfileSheetEmpty => '비주얼 노벨에서 쓸 수 있는 프로필이 없어요';

  @override
  String get vnPlayHistoryNarratorLabel => '내레이션';

  @override
  String get vnPlayHistoryCharacterPickLabel => '캐릭터 선택';

  @override
  String get vnPlayHistorySheetTitle => '대화 기록';

  @override
  String get vnPlayHistoryTooltip => '히스토리';

  @override
  String get vnPlayJumpToPlotDetailMenuItem => '플롯 상세페이지 바로가기';

  @override
  String get vnPlayManualInputToggle => '직접 입력';

  @override
  String get vnPlayPresetDropdownPlaceholder => '프리셋 선택';

  @override
  String get vnPlayPresetManageLink => '프리셋 설정';

  @override
  String get vnPlayPresetSheetDescription =>
      '선택한 프리셋의 설정으로 이야기가 진행돼요. 프리셋은 마이페이지에서 관리할 수 있어요.';

  @override
  String get vnPlayPresetSheetEmpty => '아직 만든 프리셋이 없어요';

  @override
  String get vnPlayPresetSheetTitle => 'AI 프리셋';

  @override
  String get vnPlayRegenerateSuggestionsTooltip => '다시 제안받기';

  @override
  String get vnPlaySelectCharacterButton => '선택';

  @override
  String get vnPlaySelectPresetMessage => 'AI 프리셋을 먼저 선택해주세요';

  @override
  String get vnPlaySessionLoadFailedMessage => '세션을 불러오지 못했어요';

  @override
  String get vnPlaySettingsSheetTitle => '설정';

  @override
  String get vnPlaySettingsTooltip => '설정';

  @override
  String get vnPlayStartFreshMenuItem => '새로하기';

  @override
  String get vnPlayStepBackTooltip => '이전';

  @override
  String get vnPlayStepForwardTooltip => '다음';

  @override
  String get vnPlaySuggestionEditTooltip => '수정';

  @override
  String get vnPlaySuggestionsEmptyMessage => '제안할 선택지가 없어요';

  @override
  String get vnPlaySuggestionsLoadingLabel => '다음 행동을 생각하는 중...';

  @override
  String get vnPlayUntitledPlotTitle => '제목 없음';

  @override
  String get gamesHomeTitle => '게임';

  @override
  String get gamesHomeChessTitle => '체스';

  @override
  String get gamesHomeChessSubtitle => '캐릭터와 겨루는 체스 한 판';

  @override
  String get gamesHomeOmokTitle => '오목';

  @override
  String get gamesHomeOmokSubtitle => '5개를 먼저 이으면 승리';

  @override
  String get gamesHomeUnoTitle => '우노';

  @override
  String get gamesHomeUnoSubtitle => '손패를 먼저 비우면 승리';

  @override
  String get gamesHomeLiarsBarTitle => '라이어스 바';

  @override
  String get gamesHomeLiarsBarSubtitle => '블러핑으로 상대의 생명을 뺏는 카드 게임';

  @override
  String gamesHomeRecordSummary(Object wins, Object losses, Object draws) {
    return '$wins승 $losses패 $draws무';
  }

  @override
  String get gamesHomeNoRecord => '아직 플레이 기록이 없어요';

  @override
  String get gameOpponentPickerTitle => '상대 캐릭터 선택';

  @override
  String get gameOpponentPickerDifficultyLabel => '난이도';

  @override
  String get gameOpponentPickerEmptyMessage =>
      '선택할 수 있는 캐릭터가 없어요.\n먼저 플롯에서 캐릭터를 만들어주세요';

  @override
  String get gameOpponentPickerUseLlmLabel => 'LLM으로 상대 판단';

  @override
  String get gameOpponentPickerUseLlmDescription =>
      '켜면 CPU 알고리즘 대신 AI 프리셋(마이페이지 기본 프리셋)이 상대의 수를 판단해요. 실패하면 자동으로 기존 방식으로 진행돼요.';

  @override
  String get gameOpponentPickerSpeakEveryMoveLabel => '매 수마다 대사';

  @override
  String get gameOpponentPickerSpeakEveryMoveDescription =>
      '켜면 상대가 수를 둘 때마다 캐릭터 성격에 맞는 짧은 대사를 말해요.';

  @override
  String get gameYouLabel => '나';

  @override
  String get gameYourTurnLabel => '내 차례';

  @override
  String get gameOpponentTurnLabel => '상대 차례';

  @override
  String get gameResignButton => '기권';

  @override
  String get gameResignConfirmMessage => '정말 기권할까요?';

  @override
  String get gamePlayAgainButton => '다시하기';

  @override
  String get gameBackToListButton => '게임 목록으로';

  @override
  String get gameYouWinTitle => '승리!';

  @override
  String get gameYouLoseTitle => '패배';

  @override
  String get gameDrawTitle => '무승부';

  @override
  String get chessCheckLabel => '체크';

  @override
  String get chessCheckmateMessage => '체크메이트예요';

  @override
  String get chessStalemateMessage => '스테일메이트, 무승부예요';

  @override
  String get chessPromotionTitle => '승진시킬 기물을 고르세요';

  @override
  String get chessCapturedByYouLabel => '내가 잡은 기물';

  @override
  String get chessCapturedByOpponentLabel => '상대가 잡은 기물';

  @override
  String get omokWinMessage => '5개를 이었어요!';

  @override
  String get unoYourHandLabel => '내 손패';

  @override
  String get unoOpponentHandLabel => '상대 손패';

  @override
  String get unoDrawPileTooltip => '카드 뽑기';

  @override
  String get unoChooseColorTitle => '낼 색상을 고르세요';

  @override
  String get unoUnoCalloutLabel => 'UNO!';

  @override
  String get unoCannotPlayMessage => '낼 수 있는 카드가 없어서 한 장 뽑았어요';

  @override
  String get liarsBarTargetCardLabel => '이번 라운드 목표 카드';

  @override
  String get liarsBarYourHandLabel => '내 손패';

  @override
  String get liarsBarSelectHint => '낼 카드를 1~3장 골라주세요';

  @override
  String get liarsBarPlayButton => '제출';

  @override
  String get liarsBarBelieveButton => '믿는다';

  @override
  String get liarsBarChallengeButton => '의심한다';

  @override
  String get liarsBarRevealTrueMessage => '진짜였어요';

  @override
  String get liarsBarRevealBluffMessage => '블러핑이었어요';

  @override
  String get liarsBarLifeLabel => '생명';

  @override
  String liarsBarOpponentClaimLabel(Object count) {
    return '상대가 $count장을 냈어요';
  }

  @override
  String get apiKeyGuideNanoGptReferralNote =>
      '이 링크로 가입하면 요금이 5% 할인돼요. (일반 라우팅 사용량은 추천인에게 10%, 구독은 5% 리베이트)';

  @override
  String get imageAdjustTitle => '이미지 위치·확대 조절';

  @override
  String get imageAdjustAspectOriginal => '원본';

  @override
  String get imageAdjustReset => '초기화';

  @override
  String get conversationTabBasicLabel => '기본';

  @override
  String get apiKeyGuideTabRecommended => '추천';

  @override
  String get apiKeyGuideTabGeneral => '일반';

  @override
  String get apiKeyGuideTabKorea => '국내';

  @override
  String get apiKeyGuideOrcaRouterDescription =>
      '150종 이상 모델을 하나의 키로 쓰고 프롬프트에 맞는 모델로 자동 라우팅해주는 게이트웨이예요.';

  @override
  String get apiKeyGuideRefuselessDescription =>
      '검열을 걷어낸(abliterated) 오픈 모델을 전용 API로 제공하는 서비스예요.';

  @override
  String get apiKeyGuideKtTokenFactoryDescription =>
      'KT가 국내 인프라에서 70종 이상 모델을 하나의 API·원화 정산으로 제공하는 기업용 게이트웨이예요.';

  @override
  String get apiKeyGuideBizRouterDescription =>
      'GPT·Claude·국산 모델 50종 이상을 단일 청구서·원화 결제·개인정보 마스킹으로 묶은 국내 기업용 라우터예요.';

  @override
  String get apiKeyGuideCafe24Description =>
      '120종 이상 모델을 자동 라우팅으로 묶고 가입 시 1,000원 크레딧을 주는 OpenAI 호환 라우터예요.';

  @override
  String get basicListEmpty => '아직 시작한 기본 대화가 없어요';

  @override
  String get basicNewChatButton => '새 대화';

  @override
  String get basicChatTitle => '기본';

  @override
  String get basicChatEmptyHint => '궁금한 걸 물어보세요. 사진이나 문서를 함께 보낼 수도 있어요.';

  @override
  String get basicInstructionsTitle => 'Instructions';

  @override
  String get basicInstructionsHint =>
      'AI가 매 답변 전에 참고할 지침을 적어주세요 (예: 3줄 이내로 답해줘)';

  @override
  String get basicInstructionPresetTitle => 'Instructions 프리셋';

  @override
  String get basicInstructionPresetNameHint => '프리셋 이름 (예: 요약 스타일)';

  @override
  String get basicInstructionPresetSaveButton => '현재 내용으로 저장';

  @override
  String get basicInstructionPresetEmpty => '저장된 프리셋이 없어요';

  @override
  String get basicDeleteConfirmTitle => '기본 대화 삭제';

  @override
  String get basicDeleteConfirmContent => '선택한 대화를 삭제할까요? 되돌릴 수 없어요.';

  @override
  String get basicNoPresetMessage => '먼저 AI 프리셋을 골라주세요.';

  @override
  String get basicInstructionsSavedMessage => '저장했어요.';

  @override
  String get basicCopiedMessage => '복사했어요.';

  @override
  String get lorebookEntryEnabledTooltip => '항목 켜기/끄기';

  @override
  String get lorebookEntryDisabledBadge => '꺼짐';

  @override
  String get lorebookEntryConstantLabel => '항상 활성';

  @override
  String get lorebookEntryConstantDescription => '키워드가 나오지 않아도 항상 AI에게 전달해요.';

  @override
  String get lorebookEntryAdvancedTitle => '활성화 조건';

  @override
  String get lorebookEntrySecondaryKeywordsLabel => '보조 키워드';

  @override
  String get lorebookEntrySecondaryKeywordsHint =>
      '위 키워드가 나온 뒤 한 번 더 확인할 키워드 (쉼표로 구분)';

  @override
  String get lorebookEntryLogicLabel => '보조 키워드 조건';

  @override
  String get lorebookEntryLogicAndAny => '하나라도 있으면';

  @override
  String get lorebookEntryLogicAndAll => '전부 있으면';

  @override
  String get lorebookEntryLogicNotAny => '하나도 없으면';

  @override
  String get lorebookEntryLogicNotAll => '하나라도 빠지면';

  @override
  String get lorebookEntryCaseSensitiveLabel => '대소문자 구분';

  @override
  String get lorebookEntryWholeWordsLabel => '단어 단위로 일치';

  @override
  String get lorebookScanDepthLabel => '스캔 깊이';

  @override
  String get lorebookScanDepthHint => '비우면 대화 전체';

  @override
  String get lorebookScanDepthDescription =>
      '최근 메시지 몇 개에서 키워드를 찾을지 정해요. 작게 하면 오래전에 언급된 항목이 빠져서 토큰을 아낄 수 있어요.';

  @override
  String get lorebookEntryScanDepthHint => '비우면 로어북 설정';

  @override
  String get lorebookEntryOrderLabel => '삽입 순서';

  @override
  String get lorebookEntryOrderHint => '클수록 뒤쪽';

  @override
  String get plotInstructionsTitle => '고급 지침';

  @override
  String get plotInstructionsDescription =>
      'SillyTavern 카드를 가져오면 카드에 담긴 지침이 여기에 들어가요. 비워 둬도 괜찮아요.';

  @override
  String get plotInstructionsSystemPromptLabel => '시스템 프롬프트';

  @override
  String get plotInstructionsSystemPromptHint => '기본 시스템 프롬프트 뒤에 덧붙여요';

  @override
  String get plotInstructionsPostHistoryLabel => '대화 기록 뒤 지침';

  @override
  String get plotInstructionsPostHistoryHint => '답변 직전에 전달돼서 가장 강하게 반영돼요';

  @override
  String get plotInstructionsDepthPromptLabel => '대화 중간 지침';

  @override
  String get plotInstructionsDepthPromptHint => '최근 메시지 사이에 끼워 넣어요';

  @override
  String get instructionDepthLabel => '삽입 위치 (최근 메시지 몇 개 앞)';

  @override
  String get chatDrawerAuthorNoteTitle => '작가 노트';

  @override
  String get chatAuthorNoteOn => '사용 중';

  @override
  String get chatAuthorNoteDescription =>
      '이 대화방에서만 쓰는 지침이에요. 최근 메시지 사이에 끼워 넣어서, 대화가 길어져도 문체나 전개 방향이 유지돼요.';

  @override
  String get chatAuthorNoteHint => '예: 묘사를 줄이고 대사 위주로 써줘. 지금은 비 오는 밤이야.';

  @override
  String get chatSheetSaveButton => '저장';

  @override
  String get chatMemoryEditDescription =>
      '직접 고친 내용은 자동 요약이 덮어쓰지 않아요. 이후의 대화만 뒤에 덧붙여요.';

  @override
  String get chatMemoryRegenerateButton => '다시 만들기';

  @override
  String get chatMemoryRegenerateConfirm =>
      '직접 고친 내용을 버리고 대화 원본에서 요약을 다시 만들까요?';

  @override
  String get chatMemoryRegenerateNothing => '요약할 만큼 대화가 길지 않거나 요약 기능이 꺼져 있어요.';

  @override
  String get chatDrawerExportTitle => '대화 내보내기';

  @override
  String get chatDrawerImportTitle => '대화 가져오기';

  @override
  String get chatDrawerImportSubtitle => 'SillyTavern 대화 파일(.jsonl)';

  @override
  String get chatExportJsonlOption => 'SillyTavern 형식 (.jsonl)';

  @override
  String get chatExportTextOption => '텍스트 (.txt)';

  @override
  String get chatExportSuccessMessage => '대화를 내보냈어요.';

  @override
  String get chatImportConfirm => '파일의 대화로 새 대화방을 만들어요. 지금 대화는 \'이어하기\'에 보관돼요.';

  @override
  String get chatContinueTooltip => '이어쓰기';

  @override
  String get aiPresetMinPHint => '0~1 (비우면 미적용)';

  @override
  String get aiPresetRepetitionPenaltyHint => '예: 1.1 (비우면 미적용)';

  @override
  String get aiPresetSeedHint => '비우면 무작위';

  @override
  String get aiPresetExtraSamplerDescription =>
      'Min P와 Repetition Penalty는 OpenRouter 등 일부 서버만 지원해요. 지원하지 않는 서버는 요청을 거부할 수 있어요.';

  @override
  String get aiPresetStopLabel => '중단 문자열';

  @override
  String get aiPresetStopHint => '한 줄에 하나씩, 최대 4개. 줄바꿈은 \\n으로 적어요';

  @override
  String get aiPresetContextTokensLabel => '컨텍스트 토큰 상한';

  @override
  String get aiPresetContextTokensHint => '예: 32000 (비우면 제한 없음)';

  @override
  String get aiPresetContextTokensDescription =>
      '답변까지 합친 길이가 이 값을 넘지 않게 오래된 메시지부터 빼요. 토큰 수는 추정치라서 모델 한도보다 조금 작게 적는 게 안전해요.';

  @override
  String get plotEditTabPlugin => '플러그인';

  @override
  String get pluginCategoryStoryEvents => '전개 이벤트';

  @override
  String get pluginCategoryWorld => '배경 설정';

  @override
  String get pluginTabTitle => '플러그인';

  @override
  String get pluginTabDescription =>
      '켠 플러그인은 이 플롯의 스토리챗 대화에 적용돼요.\nAI가 응답에 숨긴 태그로 상태를 바꾸므로, 지시를 잘 따르는 모델일수록 정확하게 동작해요.';

  @override
  String get pluginSuddenEventTitle => '돌발 이벤트';

  @override
  String get pluginSuddenEventDescription =>
      '설정한 상황에서 이벤트가 시작돼요. 제한된 턴 안에 게이지 목표에 도전할 수 있어요.';

  @override
  String get pluginSuddenEventTriggersTitle => '발동 상황 (선택)';

  @override
  String pluginSuddenEventTriggersDescription(Object max) {
    return '이벤트가 시작될 상황을 최대 $max개까지 적을 수 있어요.';
  }

  @override
  String get pluginSuddenEventTriggersEmpty =>
      '적어 둔 상황이 없어요. 원하는 시점에 이벤트를 열고 싶다면 상황을 적어 주세요.';

  @override
  String get pluginSuddenEventAddTrigger => '상황 추가';

  @override
  String get pluginSuddenEventTriggerHint => '예: 플레이어의 거짓말이 들통날 위기에 처했을 때';

  @override
  String get pluginEndingTitle => '엔딩';

  @override
  String get pluginEndingDescription => '이야기가 결말에 닿으면 엔딩 카드와 에필로그를 볼 수 있어요.';

  @override
  String get pluginDiceTitle => '주사위 이벤트';

  @override
  String get pluginDiceDescription =>
      '중요한 순간에 플레이어가 직접 주사위를 굴려요. 그 결과에 따라 성공 여부가 결정돼요.';

  @override
  String get pluginDiceFrequent => '자주 등장';

  @override
  String get pluginDiceCritical => '결정적 순간에만';

  @override
  String get pluginDiceFrequentCaption => '결과가 불확실한 행동을 할 때마다 주사위가 자주 등장해요';

  @override
  String get pluginDiceCriticalCaption => '스토리의 핵심 분기점이나 위기 상황에만 주사위가 등장해요';

  @override
  String get pluginDiceThemeTitle => '주사위 테마';

  @override
  String get pluginDicePreview => '미리보기';

  @override
  String get diceThemeBasic => '기본';

  @override
  String get diceThemeSchoolDesk => '학교 책상';

  @override
  String get diceThemeSpace => '우주 탐험';

  @override
  String get diceThemeOccult => '오컬트';

  @override
  String get diceThemePancakeButter => '팬케이크 버터';

  @override
  String get diceThemeRomanticRose => '로맨틱 로즈';

  @override
  String get pluginQuestTitle => '퀘스트';

  @override
  String get pluginQuestDescription =>
      'AI가 이야기 흐름에 맞춰 목표를 추가하고 완료해요.\n플레이어는 원하지 않는 목표를 목록에서 없앨 수 있어요.';

  @override
  String get pluginQuestIntroHint => '인트로 탭에서 초기 퀘스트를 설정할 수 있어요.';

  @override
  String get pluginClockTitle => '달력·시계';

  @override
  String get pluginClockDescription =>
      '이야기 속 날짜와 시간을 화면 위에 계속 보여줘요. 대화가 흘러가면 시간도 함께 흘러가요.';

  @override
  String get pluginClockDisplayItems => '표시할 항목';

  @override
  String get pluginClockShowYear => '연도 표시';

  @override
  String get pluginClockShowMonthDay => '월/일';

  @override
  String get pluginClockShowWeekday => '요일 표시';

  @override
  String get pluginClockShowTime => '시간';

  @override
  String get pluginClockIntroHint => '인트로 탭에서 초기 날짜, 시간을 설정할 수 있어요.';

  @override
  String get pluginTierListTitle => '티어 리스트';

  @override
  String get pluginTierListDescription =>
      '설정한 기준과 대화 내용에 따라 캐릭터의 티어가 달라져요. 플레이어는 티어 리스트에서 자신과 캐릭터들의 현재 티어를 한눈에 확인할 수 있어요.';

  @override
  String get pluginTierListIntroHint => '인트로 탭에서 티어 리스트를 반드시 설정해 주세요.';

  @override
  String get pluginLovelineTitle => '러브라인';

  @override
  String get pluginLovelineDescription =>
      '대화에 따라 달라지는 캐릭터들의 러브라인을 한눈에 확인할 수 있어요.';

  @override
  String get pluginLovelineIntroHint => '인트로 탭에서 초기 러브라인을 설정할 수 있어요.';

  @override
  String get pluginSuddenEventHelp =>
      '⚔️ 제한된 턴 안에 목표를 달성하세요\n플레이 중 결정적 순간이 오면 돌발 이벤트가 시작돼요.\n• 이벤트가 시작되면 목표와 게이지가 화면에 나타나요. 제한된 턴 수 안에 목표를 달성하면 성공! (예: 3턴 안에 의심도를 20 이하로 / 5턴 안에 설득을 70 이상으로)\n• 목표 게이지는 상황에 맞게 매번 새로 만들어져요. 의심도, 집착도, 설득, 체력 등등 — 낮춰야 성공하는 판도, 올려야 성공하는 판도 있어요.\n• 매 턴 나의 대답에 따라 게이지가 오르내리고, 왜 움직였는지 이유도 함께 보여줘요.\n• 게이지가 극단에 닿으면 턴이 남아 있어도 곧바로 실패이니, 신중하게 대답해 보세요!\n\n🎭 결과에 따라 이야기가 갈라져요\n이벤트 결과는 다음 스토리에 즉시 반영돼요. 무사히 넘어갔는지, 모든 걸 들켜버렸는지에 따라 이후 캐릭터의 태도와 전개가 갈려요.';

  @override
  String get pluginEndingHelp =>
      '🏁 엔딩 감상하기\n① AI 자동 제안: 이야기가 자연스럽게 결말에 다다르면 AI가 먼저 엔딩을 제안해요. 제안을 수락해 엔딩을 보거나 무시하고 계속 플레이할 수 있어요.\n② 직접 엔딩 보기: 제안을 기다리지 않고 원하는 순간에 끝맺고 싶다면, 입력창 왼쪽의 \'+\' 버튼 > \'엔딩\'에서 \'이야기 마무리하기\'를 선택해 보세요.\n\n📖 엔딩 카드 & 에필로그 모아보기\n엔딩 보기를 선택하면 \'엔딩 카드\'와 그 후의 이야기를 다룬 \'에필로그\'가 제공돼요. 한번 감상한 엔딩도 \'엔딩 모음\'에서 언제든 다시 꺼내볼 수 있어요.\n\n자동 제안을 원치 않으면 채팅 메뉴 > \'엔딩 자동 제안\'에서 끌 수 있어요.';

  @override
  String get pluginDiceHelp =>
      '🎲 주사위로 이야기의 운명을 결정해 보세요\n위험한 공격을 피하거나, 숨겨진 단서를 찾거나, 누군가를 설득해야 하는 결정적인 순간에 20면체 주사위 판정이 등장해요.\n• 주사위 값과 보정치를 더해 목표값 이상이 나오면 성공이에요.\n• 20이 나오면 대성공, 1이 나오면 대실패!\n• 실패해도 다시 도전하거나, 결과를 받아들이고 이야기를 계속 이어갈 수 있어요.\n• 작품의 분위기에 어울리는 특별한 주사위 테마를 지정할 수 있어요.\n어떤 결과가 나올지 알 수 없는 긴장감 속에서, 선택의 순간을 한층 더 흥미진진하게 즐겨보세요.';

  @override
  String get pluginQuestHelp =>
      '📋 퀘스트를 확인하고 달성하기\n• 스토리 진행에 따라 AI가 퀘스트를 추가하고, 달성한 퀘스트는 완료로 옮겨요.\n• 최근에 등록된 퀘스트 하나가 플레이 화면 상단에 표시되며, 여기를 탭해서 지금 진행 중인 퀘스트와 완료된 퀘스트를 모두 확인할 수 있어요.\n• 원하지 않는 퀘스트는 ✕ 버튼을 눌러 제거할 수 있어요.';

  @override
  String get pluginClockHelp =>
      '⏰ 달력·시계 기능이란?\n이야기 속 날짜와 시간을 채팅 화면 맨 위에 항상 띄워두는 기능이에요. 대화를 거슬러 올라가지 않아도 지금 이야기가 언제인지 바로 확인할 수 있어요.\n\n⏳ 이야기가 흘러가면 시간도 함께 흘러가요\n날짜와 시간은 크리에이터가 정해둔 시점에서 출발해 이야기가 진행되는 대로 저절로 움직여요.\n• 잠들었다 깨어나거나, 먼 길을 이동하거나, 식사를 마치는 것처럼 시간이 걸리는 장면을 지나면 그만큼 시간이 지나요.\n※ 이야기 속 날짜와 시간은 실제 시각과 관계없이 대화 내용에 따라 흘러가요. AI가 대화를 읽고 진행시키기 때문에 장면과 맞지 않는 시점이 표시될 수 있어요. 이 경우 대화에서 시점을 다시 알려주시면 이후 답변에 반영돼요.';

  @override
  String get pluginTierListHelp =>
      '📈 대화가 진행되면 티어가 실시간으로 바뀌어요\n대화가 이어지고 사건이 벌어질 때마다, 인물의 자리가 저절로 움직여요.\n• 이야기의 흐름에 따라 인물의 티어가 자동으로 오르내려요.\n• 승급이나 강등이 일어나면 대화 화면에서 바로 알려드려요.\n• 언제든 입력창 왼쪽의 \'+\' 버튼 > \'티어 리스트\'를 열어 지금 인물들이 어디에 서 있는지 확인할 수 있어요.\n내 선택이 누군가를 끌어올리고, 또 누군가를 끌어내리는 순간을 직접 확인해 보세요.';

  @override
  String get pluginLovelineHelp =>
      '💞 시시각각 달라지는 캐릭터들의 관계 변화를 한눈에 확인해 보세요.\n이야기의 흐름을 바탕으로 AI가 관계 변화를 파악해 현재 두 캐릭터가 어떤 사이인지 자동으로 반영해 줘요.\n• 러브라인 확인하기: 입력창 왼쪽의 \'+\' 버튼 > \'러브라인\'에서 현재 관계를 언제든 확인할 수 있어요. 이야기가 진행되면서 관계가 달라지면 러브라인에 자연스럽게 반영돼요.';

  @override
  String get pluginIntroSetupTitle => '플러그인 초기 설정';

  @override
  String get pluginIntroSetupDescription =>
      '이 인트로로 시작할 때의 상태예요. 인트로 버전마다 따로 정해요.';

  @override
  String get pluginIntroClockLabel => '시작 날짜·시간';

  @override
  String get pluginIntroQuestsLabel => '초기 퀘스트';

  @override
  String pluginIntroCount(Object count) {
    return '$count개';
  }

  @override
  String pluginIntroTierListSummary(Object title, Object count) {
    return '$title · 티어 $count개';
  }

  @override
  String get pluginIntroRequired => '설정 필요';

  @override
  String get pluginIntroLovelineLabel => '초기 러브라인';

  @override
  String get pluginIntroNotSet => '없음';

  @override
  String get pluginQuestEditorHint => '예: 🏰 길드 접수원에게 모험가 등록하기';

  @override
  String get pluginQuestEditorAdd => '퀘스트 추가';

  @override
  String get pluginTierEditorTitle => '티어 리스트 설정';

  @override
  String get pluginTierEditorNameLabel => '제목';

  @override
  String get pluginTierEditorNameHint => '예: 마왕 군단';

  @override
  String get pluginTierEditorCriteriaLabel => '티어 기준';

  @override
  String get pluginTierEditorCriteriaHint =>
      '예: 마왕에게 인정받은 정도와 군단 내 영향력. 큰 공을 세우면 승급하고, 실패하거나 배신하면 강등돼요.';

  @override
  String get pluginTierEditorTiersLabel => '티어 (높은 순)';

  @override
  String get pluginTierEditorTierHint => '티어 이름';

  @override
  String get pluginTierEditorAddTier => '티어 추가';

  @override
  String get pluginTierEditorMembersLabel => '인물 배치';

  @override
  String get pluginTierEditorMembersDescription =>
      '티어 리스트에 올릴 인물의 처음 티어를 골라 주세요.';

  @override
  String get pluginTierEditorUnplaced => '미배치';

  @override
  String get pluginTierEditorNeedTiers => '티어를 먼저 추가해 주세요.';

  @override
  String get pluginPlayerLabel => '플레이어 (나)';

  @override
  String get pluginLoveEditorAdd => '관계 추가';

  @override
  String get pluginLoveEditorRelationLabel => '관계';

  @override
  String get pluginLoveEditorRelationHint => '예: 소꿉친구, 썸, 짝사랑';

  @override
  String pluginLoveEditorScoreLabel(Object score) {
    return '호감도 $score';
  }

  @override
  String get pluginLoveEditorEmpty =>
      '아직 관계가 없어요. AI가 이야기 흐름에 따라 새 관계를 추가할 수도 있어요.';

  @override
  String pluginQuestCurrentGoal(Object count) {
    return '현재 목표 ($count)';
  }

  @override
  String get pluginQuestTabActive => '진행 중';

  @override
  String get pluginQuestTabDone => '완료';

  @override
  String get pluginQuestEmptyActive => '진행 중인 퀘스트가 없어요.';

  @override
  String get pluginQuestEmptyDone => '완료한 퀘스트가 없어요.';

  @override
  String pluginEventTurnsLeft(Object count) {
    return '$count턴 남음';
  }

  @override
  String get pluginEventSuccess => '성공';

  @override
  String get pluginEventFail => '실패';

  @override
  String get pluginNoticeEventStart => '돌발 이벤트 시작';

  @override
  String pluginNoticeEventSuccess(Object goal) {
    return '돌발 이벤트 성공 · $goal';
  }

  @override
  String pluginNoticeEventFail(Object goal) {
    return '돌발 이벤트 실패 · $goal';
  }

  @override
  String pluginNoticeTierUp(Object name, Object from, Object to) {
    return '$name 승급 · $from → $to';
  }

  @override
  String pluginNoticeTierDown(Object name, Object from, Object to) {
    return '$name 강등 · $from → $to';
  }

  @override
  String pluginNoticeTierPlaced(Object name, Object tier) {
    return '$name · $tier';
  }

  @override
  String pluginNoticeQuestAdded(Object title) {
    return '새 퀘스트 · $title';
  }

  @override
  String pluginNoticeQuestDone(Object title) {
    return '퀘스트 완료 · $title';
  }

  @override
  String pluginNoticeLoveChanged(Object a, Object b, Object relation) {
    return '$a ♥ $b · $relation';
  }

  @override
  String get pluginDiceGoalLabel => '목표';

  @override
  String get pluginDiceTargetLabel => '성공 기준';

  @override
  String get pluginDiceBonusLabel => '보너스';

  @override
  String get pluginDiceRollButton => '운명의 주사위를 던진다';

  @override
  String get pluginDiceRerollButton => '다시 굴리기';

  @override
  String get pluginDiceAcceptButton => '결과로 이어가기';

  @override
  String get pluginDiceCriticalSuccess => '대성공!';

  @override
  String get pluginDiceSuccess => '성공';

  @override
  String get pluginDiceFailure => '실패';

  @override
  String get pluginDiceCriticalFailure => '대실패...';

  @override
  String get pluginDiceSkipped => '주사위를 굴리지 않고 넘어갔어요';

  @override
  String pluginDiceResultMessage(
    Object goal,
    Object outcome,
    Object roll,
    Object bonus,
    Object total,
    Object target,
  ) {
    return '$goal — $outcome (주사위 $roll $bonus = $total / 성공 기준 $target)';
  }

  @override
  String get pluginDicePreviewGoal => '고대 봉인을 해제한다';

  @override
  String get pluginDicePreviewBonusReason => '별의 인도와 마법 도구';

  @override
  String get pluginMenuTitle => '플러그인';

  @override
  String get pluginEndingSuggestTitle => '이야기가 결말에 다다랐어요';

  @override
  String get pluginEndingSuggestBody => '지금 엔딩을 보거나, 무시하고 이야기를 계속할 수 있어요.';

  @override
  String get pluginEndingSuggestView => '엔딩 보기';

  @override
  String get pluginEndingSuggestContinue => '계속하기';

  @override
  String get pluginEndingFinishButton => '이야기 마무리하기';

  @override
  String get pluginEndingGenerating => '엔딩을 쓰는 중...';

  @override
  String get pluginEndingCollection => '엔딩 모음';

  @override
  String pluginEndingCollectionCount(Object count) {
    return '$count개 보관';
  }

  @override
  String get pluginEndingCollectionEmpty => '아직 감상한 엔딩이 없어요.';

  @override
  String get pluginEndingTapToRead => '탭하여 에필로그 읽기 ›';

  @override
  String get pluginEndingContinueTitle => '이어하기';

  @override
  String get pluginEndingContinueDescription => '선택한 시점에서부터 이어서 플레이할 수 있어요.';

  @override
  String get pluginEndingAfterEpilogue => '에필로그 이후부터';

  @override
  String get pluginEndingBeforeEnding => '엔딩 직전 시점부터';

  @override
  String pluginEndingFailure(Object error) {
    return '엔딩을 만들지 못했어요: $error';
  }

  @override
  String get pluginEndingDeleteConfirm => '이 엔딩을 엔딩 모음에서 지울까요?';

  @override
  String get pluginEndingAutoSuggest => '엔딩 자동 제안';

  @override
  String get pluginOn => '켜짐';

  @override
  String get pluginOff => '꺼짐';

  @override
  String get pluginTierListEmpty => '티어 리스트가 설정되지 않았어요.';

  @override
  String get pluginLovelineBanner => '달라지는 관계를 한눈에';

  @override
  String get pluginLovelineEmpty => '아직 이어진 러브라인이 없어요.';

  @override
  String pluginLovelineScore(Object score) {
    return '호감도 $score';
  }

  @override
  String get pluginEpilogueTitle => '에필로그';
}
