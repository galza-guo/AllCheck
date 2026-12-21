// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'AllCheck';

  @override
  String get newChecklist => '新しいチェックリスト';

  @override
  String get editChecklist => 'チェックリストを編集';

  @override
  String get titleLabel => 'タイトル';

  @override
  String get actionLabel => 'アクション';

  @override
  String get titlePlaceholder => 'メールを送信';

  @override
  String get actionPlaceholder => 'メールを送信する';

  @override
  String get itemsHeading => '項目';

  @override
  String get itemPlaceholder => '確認項目';

  @override
  String get add => '追加';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get cancel => 'キャンセル';

  @override
  String get duplicate => '複製';

  @override
  String get startOver => '最初からやり直す';

  @override
  String get startOverChecklistQuestion => 'このチェックリストを最初からやり直しますか？';

  @override
  String get edit => '編集';

  @override
  String get ready => '準備完了';

  @override
  String get notReady => '未準備';

  @override
  String get deleteChecklistQuestion => 'チェックリストを削除しますか？';

  @override
  String get cannotUndo => 'この操作は元に戻せません。';

  @override
  String get saveChangesQuestion => '変更を保存しますか？';

  @override
  String get unsavedChangesBody => '未保存の変更があります。';

  @override
  String get discard => '破棄';

  @override
  String get createFirstChecklist => '最初のチェックリストを作成';

  @override
  String get libraryEmptyBody => '繰り返し使える手順を作成し、実行して、安心して次へ進みましょう。';

  @override
  String get addAtLeastOneItem => '少なくとも1つの項目を追加してください。';

  @override
  String get reminderHeading => 'リマインダー';

  @override
  String get remindersHeading => 'リマインダー';

  @override
  String get remindMe => '通知する';

  @override
  String reminderNumber(int number) {
    return 'リマインダー $number';
  }

  @override
  String get addAnotherReminder => '別のリマインダーを追加';

  @override
  String get addReminder => 'リマインダーを追加';

  @override
  String get removeReminder => 'リマインダーを削除';

  @override
  String get deleteReminder => 'リマインダーを削除';

  @override
  String monthlyReminderSummary(int day) {
    return '毎月 $day 日';
  }

  @override
  String yearlyReminderSummary(String date) {
    return '毎年 $date';
  }

  @override
  String get repeatLabel => '繰り返し';

  @override
  String get repeatNever => '1回のみ';

  @override
  String get repeatDaily => '毎日';

  @override
  String get repeatWeekly => '毎週';

  @override
  String get repeatMonthly => '毎月';

  @override
  String get repeatYearly => '毎年';

  @override
  String get chooseDate => '日付を選択';

  @override
  String get chooseTime => '時刻を選択';

  @override
  String get dayLabel => '日';

  @override
  String get monthLabel => '月';

  @override
  String get weekdayMondayShort => '月';

  @override
  String get weekdayTuesdayShort => '火';

  @override
  String get weekdayWednesdayShort => '水';

  @override
  String get weekdayThursdayShort => '木';

  @override
  String get weekdayFridayShort => '金';

  @override
  String get weekdaySaturdayShort => '土';

  @override
  String get weekdaySundayShort => '日';

  @override
  String get reminderMustBeFuture => '1回限りのリマインダーには、未来の日時を指定してください。';

  @override
  String get reminderPermissionTitle => '通知がオフです';

  @override
  String get reminderPermissionBody =>
      'リマインダーは保存されましたが、システム設定で通知を許可するまで AllCheck は通知できません。Android では正確なアラームの許可も必要になる場合があります。';

  @override
  String get ok => 'OK';

  @override
  String get checklistDuplicated => 'チェックリストを複製しました';

  @override
  String progressLabel(int checked, int total) {
    return '全 $total 件中 $checked 件をチェック';
  }

  @override
  String get completionHistory => '完了履歴';

  @override
  String completionCount(int count) {
    return '$count 回完了';
  }

  @override
  String get noCompletionsYet => 'まだ完了履歴はありません。';

  @override
  String get stateUntouched => '未着手';

  @override
  String get stateInProgress => '進行中';

  @override
  String get settings => '設定';

  @override
  String get settingsPreferences => '環境設定';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsLanguageDescription => 'アプリの言語を選ぶか、システム設定に従います。';

  @override
  String get settingsLanguageSystem => 'システム設定に従う';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageChinese => '中文';

  @override
  String get settingsLanguageJapanese => '日本語';

  @override
  String get settingsLanguageKorean => '한국어';

  @override
  String get settingsResetBehavior => 'リセット方法';

  @override
  String get settingsResetBehaviorDescription =>
      '自動では、対応するスマートフォンでは振る操作、それ以外では長押しを使います。';

  @override
  String get settingsResetBehaviorAutomatic => '自動';

  @override
  String get settingsResetBehaviorShake => '振る';

  @override
  String get settingsResetBehaviorLongPress => '長押し';

  @override
  String get settingsICloud => 'iCloud';

  @override
  String get settingsICloudSync => 'チェックリストを同期';

  @override
  String get settingsICloudWaiting => '待機中';

  @override
  String get settingsICloudSyncing => '同期中…';

  @override
  String get settingsICloudUpToDate => '最新です';

  @override
  String get settingsICloudTryAgain => 'タップして再試行';

  @override
  String get settingsICloudSignIn => 'iCloud にサインイン';

  @override
  String get settingsICloudRestricted => '制限されています';

  @override
  String get settingsICloudTemporarilyUnavailable => '一時的に利用できません';

  @override
  String get settingsICloudUnsupported => 'サポートされていません';

  @override
  String get settingsICloudUnavailable => '利用できません';

  @override
  String get settingsOnboarding => 'はじめに';

  @override
  String get settingsReplayOnboarding => '使い方を試す';

  @override
  String get settingsReplayOnboardingDescription => 'サンプルリストで練習します。';

  @override
  String get settingsReplayOnboardingQuestion => '使い方を試しますか？';

  @override
  String get settingsReplayOnboardingBody => '専用のサンプルを使うので、チェック状況や履歴は変わりません。';

  @override
  String get settingsReplay => 'もう一度見る';

  @override
  String get settingsAbout => 'このアプリについて';

  @override
  String get settingsAboutDescription =>
      '繰り返しの手順や、準備できたかの判断のためのローカル優先チェックリストです。';

  @override
  String get settingsPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get settingsPrivacyPolicyDescription => 'AllCheck のデータと権限の取り扱いを確認します。';

  @override
  String get settingsSupport => 'サポート';

  @override
  String get settingsSupportDescription => '問題の対処方法と、問い合わせ時に必要な情報を確認します。';

  @override
  String get settingsMoreProjects => 'その他のアプリ';

  @override
  String get moreProjectsTitle => 'その他のアプリ';

  @override
  String get moreProjectsOpenProject => 'アプリを開く';

  @override
  String get settingsVersion => 'バージョン';

  @override
  String get settingsStoredLocally =>
      'いつものリストはプライベートな iCloud で同期されます。履歴とリマインダーはこのデバイスに保存されます。';

  @override
  String get privacyPolicyStoredLocally =>
      'いつものリストはプライベートな iCloud で同期されます。履歴とリマインダーはこのデバイスに保存されます。';

  @override
  String get privacyPolicyNoAccounts => 'AllCheck はアカウントを必要とせず、サインイン情報も収集しません。';

  @override
  String get privacyPolicyNoTracking => 'AllCheck には広告、分析、第三者による追跡は含まれていません。';

  @override
  String get privacyPolicyMotion =>
      'モーションへのアクセスは、対応する iPhone で任意の振ってリセット操作にのみ使われます。';

  @override
  String get privacyPolicyNotifications =>
      '通知へのアクセスは、あなたが設定したチェックリストのリマインダーにのみ使われます。';

  @override
  String get privacyPolicyDevices =>
      '今回のみの項目も含め、現在のリストはペアリングした Apple Watch と同期します。iPhone のアプリアイコンのメニューには先頭の4件のリスト名が表示されます。';

  @override
  String get supportVersionContext =>
      '問題が起きた場合は、アプリのバージョンとそのときにしていたことをお知らせください。';

  @override
  String get supportChecklistContext => '開いたチェックリストと、失敗した手順を説明してください。';

  @override
  String get supportResetContext => 'リセット方法が自動、振る、長押しのどれだったかをお知らせください。';

  @override
  String get supportFlowContext => '問題がチュートリアル中、編集時、通常の実行中のどこで起きたかをお知らせください。';

  @override
  String get restartTooltip => '最初からやり直す';

  @override
  String get reorderItemTooltip => '項目を並べ替える';

  @override
  String get removeItemTooltip => '項目を削除';

  @override
  String get onboardingWelcome =>
      'AllCheck へようこそ。最初のチェックリスト「外出前」をタップして試してみましょう。';

  @override
  String get onboardingFirstCheck => 'まず1つの項目をチェックしてください。';

  @override
  String get onboardingUncheck => '気が変わりましたか？もう一度タップするとチェックを外せます。';

  @override
  String get onboardingFinishList => 'すべての項目をチェックしてください。';

  @override
  String get onboardingReadyState => '外出の準備ができました。';

  @override
  String get onboardingResetInstruction =>
      'もう一度始めますか？スマートフォンを振るか、リセットボタンをタップして最初からやり直してください。';

  @override
  String get onboardingBackToLibrary => 'チェックリストに戻りましょう。';

  @override
  String get onboardingCreatePrompt => '次は自分用のものを作りましょう。';

  @override
  String get onboardingFinalFinish => 'これで準備完了です！';

  @override
  String get onboardingFinalPrompt => '準備ができたら、自分用のチェックリストを作りましょう。';

  @override
  String get onboardingReadyContinue => '続ける';

  @override
  String get onboardingAccessibleWelcomeAction => '外出前を開く';

  @override
  String get onboardingAccessibleFirstCheckAction => '最初の項目をチェック';

  @override
  String get onboardingAccessibleUncheckAction => '最初の項目のチェックを外す';

  @override
  String get onboardingAccessibleFinishListAction => 'すべての項目をチェック';

  @override
  String get onboardingAccessibleResetAction => '最初からやり直す';

  @override
  String get onboardingAccessibleCreateAction => '自分用のチェックリストを作る';

  @override
  String readyTo(Object action) {
    return '準備完了: $action';
  }

  @override
  String notReadyTo(Object action) {
    return '未準備: $action';
  }

  @override
  String get requiredField => '必須項目です';

  @override
  String duplicateChecklistTitle(String title) {
    return '$title のコピー';
  }

  @override
  String get reminderChannelName => 'チェックリストのリマインダー';

  @override
  String get reminderChannelDescription => '特定のチェックリストを開いて完了するためのリマインダーです。';

  @override
  String get starterLeaveHomeTitle => '外出前';

  @override
  String get starterLeaveHomeAction => '外出する';

  @override
  String get starterLeaveHomeKeys => '鍵';

  @override
  String get starterLeaveHomeWallet => '財布';

  @override
  String get starterLeaveHomePhone => 'スマートフォン';

  @override
  String get starterLeaveHomeHeadphones => 'イヤホン';

  @override
  String get starterSendEmailTitle => 'メールを送信';

  @override
  String get starterSendEmailAction => 'メールを送信する';

  @override
  String get starterSendEmailSenderMailbox => '送信元のメールボックス';

  @override
  String get starterSendEmailRecipient => '宛先';

  @override
  String get starterSendEmailCcAndBcc => 'CC と BCC';

  @override
  String get starterSendEmailSubjectLine => '件名';

  @override
  String get starterSendEmailAttachment => '添付ファイル';

  @override
  String get starterSendDocumentTitle => '書類を送る';

  @override
  String get starterSendDocumentAction => '書類を送る';

  @override
  String get starterSendDocumentCorrectFileName => '正しいファイル名';

  @override
  String get starterSendDocumentHeaderAndPageNumber => 'ヘッダーとページ番号';

  @override
  String get starterSendDocumentCommentsRemoved => 'コメントを削除した';

  @override
  String get starterSendDocumentFootnotesReviewed => '脚注を確認した';

  @override
  String get starterSendDocumentFontChecked => 'フォントを確認した';

  @override
  String get addItem => '項目を追加';

  @override
  String get thisTimeOnly => '今回のみ';

  @override
  String get thisTime => '今回';

  @override
  String get everyTime => '毎回';

  @override
  String get viewRecord => '記録を見る';

  @override
  String get addFuture => '次回以降に追加';

  @override
  String get futureHint => '次回から適用されます。この記録は変わりません。';

  @override
  String get futureEdit => '項目の変更は次回から適用されます。';

  @override
  String get futureSaved => '次回以降に追加しました';

  @override
  String get alreadyOnList => '追加済みの項目です';

  @override
  String get checkAgain => 'もう一度';

  @override
  String get startCheck => '開始';

  @override
  String get resumeCheck => '再開';

  @override
  String leftToCheck(int count) {
    return '残り$count件';
  }

  @override
  String lastChecked(String when) {
    return '$whenに確認済み';
  }

  @override
  String startedCheck(String when) {
    return '$whenに開始';
  }

  @override
  String get dateOnly => '時刻のみ';

  @override
  String get restarted => '最初からやり直しました';

  @override
  String get undo => '元に戻す';

  @override
  String get closeDemo => 'ガイドを終了';

  @override
  String get actionOptional => '任意';

  @override
  String get listChanged => 'リストが変更されました。開き直してください。';
}
