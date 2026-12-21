// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'AllCheck';

  @override
  String get newChecklist => '새 체크리스트';

  @override
  String get editChecklist => '체크리스트 편집';

  @override
  String get titleLabel => '제목';

  @override
  String get actionLabel => '작업';

  @override
  String get titlePlaceholder => '이메일 보내기';

  @override
  String get actionPlaceholder => '이메일 보내기';

  @override
  String get itemsHeading => '항목';

  @override
  String get itemPlaceholder => '확인 항목';

  @override
  String get add => '추가';

  @override
  String get save => '저장';

  @override
  String get delete => '삭제';

  @override
  String get cancel => '취소';

  @override
  String get duplicate => '복제';

  @override
  String get startOver => '처음부터 다시 시작';

  @override
  String get startOverChecklistQuestion => '이 체크리스트를 처음부터 다시 시작할까요?';

  @override
  String get edit => '편집';

  @override
  String get ready => '준비 완료';

  @override
  String get notReady => '아직 준비되지 않음';

  @override
  String get deleteChecklistQuestion => '체크리스트를 삭제할까요?';

  @override
  String get cannotUndo => '이 작업은 되돌릴 수 없습니다.';

  @override
  String get saveChangesQuestion => '변경 사항을 저장할까요?';

  @override
  String get unsavedChangesBody => '저장하지 않은 변경 사항이 있습니다.';

  @override
  String get discard => '버리기';

  @override
  String get createFirstChecklist => '첫 번째 체크리스트 만들기';

  @override
  String get libraryEmptyBody => '반복할 절차를 만들고 실행한 뒤, 안심하고 다음으로 넘어가세요.';

  @override
  String get addAtLeastOneItem => '항목을 하나 이상 추가하세요.';

  @override
  String get reminderHeading => '미리 알림';

  @override
  String get remindersHeading => '미리 알림';

  @override
  String get remindMe => '알림 받기';

  @override
  String reminderNumber(int number) {
    return '미리 알림 $number';
  }

  @override
  String get addAnotherReminder => '미리 알림 더 추가';

  @override
  String get addReminder => '미리 알림 추가';

  @override
  String get removeReminder => '미리 알림 제거';

  @override
  String get deleteReminder => '미리 알림 삭제';

  @override
  String monthlyReminderSummary(int day) {
    return '매월 $day일';
  }

  @override
  String yearlyReminderSummary(String date) {
    return '매년 $date';
  }

  @override
  String get repeatLabel => '반복';

  @override
  String get repeatNever => '한 번만';

  @override
  String get repeatDaily => '매일';

  @override
  String get repeatWeekly => '매주';

  @override
  String get repeatMonthly => '매월';

  @override
  String get repeatYearly => '매년';

  @override
  String get chooseDate => '날짜 선택';

  @override
  String get chooseTime => '시간 선택';

  @override
  String get dayLabel => '일';

  @override
  String get monthLabel => '월';

  @override
  String get weekdayMondayShort => '월';

  @override
  String get weekdayTuesdayShort => '화';

  @override
  String get weekdayWednesdayShort => '수';

  @override
  String get weekdayThursdayShort => '목';

  @override
  String get weekdayFridayShort => '금';

  @override
  String get weekdaySaturdayShort => '토';

  @override
  String get weekdaySundayShort => '일';

  @override
  String get reminderMustBeFuture => '한 번만 울리는 미리 알림에는 미래의 날짜와 시간을 지정해야 합니다.';

  @override
  String get reminderPermissionTitle => '알림이 꺼져 있습니다';

  @override
  String get reminderPermissionBody =>
      '미리 알림은 저장되었지만 시스템 설정에서 알림을 허용하기 전까지 AllCheck가 알림을 보낼 수 없습니다. Android에서는 정확한 알람 권한도 필요할 수 있습니다.';

  @override
  String get ok => '확인';

  @override
  String get checklistDuplicated => '체크리스트를 복제했습니다';

  @override
  String progressLabel(int checked, int total) {
    return '전체 $total개 중 $checked개 선택';
  }

  @override
  String get completionHistory => '완료 기록';

  @override
  String completionCount(int count) {
    return '$count회 완료';
  }

  @override
  String get noCompletionsYet => '아직 완료 기록이 없습니다.';

  @override
  String get stateUntouched => '시작하지 않음';

  @override
  String get stateInProgress => '진행 중';

  @override
  String get settings => '설정';

  @override
  String get settingsPreferences => '환경설정';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsLanguageDescription => '앱 언어를 선택하거나 시스템 설정을 따릅니다.';

  @override
  String get settingsLanguageSystem => '시스템 설정 따르기';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageChinese => '中文';

  @override
  String get settingsLanguageJapanese => '日本語';

  @override
  String get settingsLanguageKorean => '한국어';

  @override
  String get settingsResetBehavior => '초기화 방법';

  @override
  String get settingsResetBehaviorDescription =>
      '자동은 지원되는 휴대폰에서 흔들기를 사용하고, 그 외에는 길게 누르기를 사용합니다.';

  @override
  String get settingsResetBehaviorAutomatic => '자동';

  @override
  String get settingsResetBehaviorShake => '흔들기';

  @override
  String get settingsResetBehaviorLongPress => '길게 누르기';

  @override
  String get settingsICloud => 'iCloud';

  @override
  String get settingsICloudSync => '체크리스트 동기화';

  @override
  String get settingsICloudWaiting => '대기 중';

  @override
  String get settingsICloudSyncing => '동기화 중…';

  @override
  String get settingsICloudUpToDate => '최신 상태';

  @override
  String get settingsICloudTryAgain => '탭하여 다시 시도';

  @override
  String get settingsICloudSignIn => 'iCloud에 로그인';

  @override
  String get settingsICloudRestricted => '제한됨';

  @override
  String get settingsICloudTemporarilyUnavailable => '일시적으로 사용할 수 없음';

  @override
  String get settingsICloudUnsupported => '지원되지 않음';

  @override
  String get settingsICloudUnavailable => '사용할 수 없음';

  @override
  String get settingsOnboarding => '시작하기';

  @override
  String get settingsReplayOnboarding => '예제로 연습하기';

  @override
  String get settingsReplayOnboardingDescription => '예제 목록을 사용해 보세요.';

  @override
  String get settingsReplayOnboardingQuestion => '예제로 연습할까요?';

  @override
  String get settingsReplayOnboardingBody =>
      '별도의 예제 목록을 사용하므로 진행 상황과 기록은 그대로 유지됩니다.';

  @override
  String get settingsReplay => '다시 보기';

  @override
  String get settingsAbout => '정보';

  @override
  String get settingsAboutDescription =>
      '반복되는 절차와 준비 여부 판단을 위한 로컬 우선 체크리스트입니다.';

  @override
  String get settingsPrivacyPolicy => '개인정보 처리방침';

  @override
  String get settingsPrivacyPolicyDescription =>
      'AllCheck가 데이터와 권한을 처리하는 방법을 확인합니다.';

  @override
  String get settingsSupport => '지원';

  @override
  String get settingsSupportDescription => '문제 해결 방법과 도움을 요청할 때 포함할 정보를 확인합니다.';

  @override
  String get settingsMoreProjects => '다른 앱';

  @override
  String get moreProjectsTitle => '다른 앱';

  @override
  String get moreProjectsOpenProject => '앱 열기';

  @override
  String get settingsVersion => '버전';

  @override
  String get settingsStoredLocally =>
      '반복 목록은 비공개 iCloud로 동기화됩니다. 기록과 미리 알림은 이 기기에 저장됩니다.';

  @override
  String get privacyPolicyStoredLocally =>
      '반복 목록은 비공개 iCloud로 동기화됩니다. 기록과 미리 알림은 이 기기에 저장됩니다.';

  @override
  String get privacyPolicyNoAccounts =>
      'AllCheck는 계정이나 로그인 정보를 요구하거나 수집하지 않습니다.';

  @override
  String get privacyPolicyNoTracking => 'AllCheck에는 광고, 분석 또는 제3자 추적 기능이 없습니다.';

  @override
  String get privacyPolicyMotion =>
      '동작 접근 권한은 지원되는 iPhone에서 선택적으로 흔들어 초기화하는 기능에만 사용됩니다.';

  @override
  String get privacyPolicyNotifications =>
      '알림 접근 권한은 사용자가 예약한 체크리스트 미리 알림에만 사용됩니다.';

  @override
  String get privacyPolicyDevices =>
      '일회성 항목을 포함한 현재 목록이 페어링된 Apple Watch에 전송됩니다. iPhone 앱 아이콘 메뉴에 처음 네 개의 목록 이름이 표시됩니다.';

  @override
  String get supportVersionContext => '문제가 생기면 앱 버전과 당시 하던 작업을 함께 알려 주세요.';

  @override
  String get supportChecklistContext => '열었던 체크리스트와 실패한 단계를 설명해 주세요.';

  @override
  String get supportResetContext => '초기화 방법이 자동, 흔들기, 길게 누르기 중 무엇이었는지 알려 주세요.';

  @override
  String get supportFlowContext => '문제가 튜토리얼, 편집 또는 일반 실행 중 어디에서 발생했는지 알려 주세요.';

  @override
  String get restartTooltip => '처음부터 다시 시작';

  @override
  String get reorderItemTooltip => '항목 순서 변경';

  @override
  String get removeItemTooltip => '항목 제거';

  @override
  String get onboardingWelcome =>
      'AllCheck에 오신 것을 환영합니다. 첫 체크리스트인 ‘외출 전’을 탭해 보세요.';

  @override
  String get onboardingFirstCheck => '먼저 항목 하나를 선택하세요.';

  @override
  String get onboardingUncheck => '생각이 바뀌었나요? 다시 탭하면 선택이 해제됩니다.';

  @override
  String get onboardingFinishList => '모든 항목을 선택하세요.';

  @override
  String get onboardingReadyState => '외출할 준비가 되었습니다.';

  @override
  String get onboardingResetInstruction =>
      '다시 시작하고 싶나요? 휴대폰을 흔들거나 초기화 버튼을 탭해 처음부터 다시 시작하세요.';

  @override
  String get onboardingBackToLibrary => '체크리스트로 돌아가세요.';

  @override
  String get onboardingCreatePrompt => '이제 나만의 체크리스트를 만들어 보세요.';

  @override
  String get onboardingFinalFinish => '모든 준비가 끝났습니다!';

  @override
  String get onboardingFinalPrompt => '준비가 되면 나만의 체크리스트를 만들어 보세요.';

  @override
  String get onboardingReadyContinue => '계속';

  @override
  String get onboardingAccessibleWelcomeAction => '외출 전 열기';

  @override
  String get onboardingAccessibleFirstCheckAction => '첫 번째 항목 선택';

  @override
  String get onboardingAccessibleUncheckAction => '첫 번째 항목 선택 해제';

  @override
  String get onboardingAccessibleFinishListAction => '모든 항목 선택';

  @override
  String get onboardingAccessibleResetAction => '처음부터 다시 시작';

  @override
  String get onboardingAccessibleCreateAction => '나만의 체크리스트 만들기';

  @override
  String readyTo(Object action) {
    return '준비 완료: $action';
  }

  @override
  String notReadyTo(Object action) {
    return '아직 준비되지 않음: $action';
  }

  @override
  String get requiredField => '필수 항목입니다';

  @override
  String duplicateChecklistTitle(String title) {
    return '$title 사본';
  }

  @override
  String get reminderChannelName => '체크리스트 미리 알림';

  @override
  String get reminderChannelDescription => '특정 체크리스트를 열고 완료하도록 알려 주는 미리 알림입니다.';

  @override
  String get starterLeaveHomeTitle => '외출 전';

  @override
  String get starterLeaveHomeAction => '외출하기';

  @override
  String get starterLeaveHomeKeys => '열쇠';

  @override
  String get starterLeaveHomeWallet => '지갑';

  @override
  String get starterLeaveHomePhone => '휴대폰';

  @override
  String get starterLeaveHomeHeadphones => '이어폰';

  @override
  String get starterSendEmailTitle => '이메일 보내기';

  @override
  String get starterSendEmailAction => '이메일 보내기';

  @override
  String get starterSendEmailSenderMailbox => '보내는 메일함';

  @override
  String get starterSendEmailRecipient => '받는 사람';

  @override
  String get starterSendEmailCcAndBcc => '참조 및 숨은 참조';

  @override
  String get starterSendEmailSubjectLine => '제목';

  @override
  String get starterSendEmailAttachment => '첨부 파일';

  @override
  String get starterSendDocumentTitle => '문서 보내기';

  @override
  String get starterSendDocumentAction => '문서 보내기';

  @override
  String get starterSendDocumentCorrectFileName => '파일 이름 확인';

  @override
  String get starterSendDocumentHeaderAndPageNumber => '머리글과 페이지 번호';

  @override
  String get starterSendDocumentCommentsRemoved => '주석 삭제';

  @override
  String get starterSendDocumentFootnotesReviewed => '각주 검토';

  @override
  String get starterSendDocumentFontChecked => '글꼴 확인';

  @override
  String get addItem => '항목 추가';

  @override
  String get thisTimeOnly => '이번만';

  @override
  String get thisTime => '이번만';

  @override
  String get everyTime => '매번';

  @override
  String get viewRecord => '기록 보기';

  @override
  String get addFuture => '다음부터 추가';

  @override
  String get futureHint => '다음부터 적용됩니다. 이 기록은 바뀌지 않습니다.';

  @override
  String get futureEdit => '항목 변경은 다음부터 적용됩니다.';

  @override
  String get futureSaved => '다음부터 포함됩니다';

  @override
  String get alreadyOnList => '이미 있는 항목입니다';

  @override
  String get checkAgain => '다시 확인';

  @override
  String get startCheck => '시작';

  @override
  String get resumeCheck => '이어서 확인';

  @override
  String leftToCheck(int count) {
    return '$count개 남음';
  }

  @override
  String lastChecked(String when) {
    return '$when 확인 완료';
  }

  @override
  String startedCheck(String when) {
    return '$when 시작';
  }

  @override
  String get dateOnly => '시간만 기록됨';

  @override
  String get restarted => '다시 시작했습니다';

  @override
  String get undo => '실행 취소';

  @override
  String get closeDemo => '안내 종료';

  @override
  String get actionOptional => '선택 사항';

  @override
  String get listChanged => '체크리스트가 변경되었습니다. 다시 열어 주세요.';
}
