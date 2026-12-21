// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => '妥妥单';

  @override
  String get newChecklist => '新建清单';

  @override
  String get editChecklist => '编辑清单';

  @override
  String get titleLabel => '标题';

  @override
  String get actionLabel => '动作';

  @override
  String get titlePlaceholder => '发送邮件';

  @override
  String get actionPlaceholder => '发送邮件';

  @override
  String get itemsHeading => '项目';

  @override
  String get itemPlaceholder => '检查项目';

  @override
  String get add => '添加';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get cancel => '取消';

  @override
  String get duplicate => '复制';

  @override
  String get startOver => '重置';

  @override
  String get startOverChecklistQuestion => '要重置这份清单吗？';

  @override
  String get edit => '编辑';

  @override
  String get ready => '可';

  @override
  String get notReady => '还不能';

  @override
  String get deleteChecklistQuestion => '删除清单？';

  @override
  String get cannotUndo => '此操作无法撤销。';

  @override
  String get saveChangesQuestion => '保存修改？';

  @override
  String get unsavedChangesBody => '你有尚未保存的修改。';

  @override
  String get discard => '放弃修改';

  @override
  String get createFirstChecklist => '创建你的第一份清单';

  @override
  String get libraryEmptyBody => '把重复动作做成清单，检查完就走，心里更有底。';

  @override
  String get addAtLeastOneItem => '至少添加一项。';

  @override
  String get reminderHeading => '提醒';

  @override
  String get remindersHeading => '提醒';

  @override
  String get remindMe => '提醒我';

  @override
  String reminderNumber(int number) {
    return '提醒 $number';
  }

  @override
  String get addAnotherReminder => '再添加一个提醒';

  @override
  String get addReminder => '添加提醒';

  @override
  String get removeReminder => '移除提醒';

  @override
  String get deleteReminder => '删除提醒';

  @override
  String monthlyReminderSummary(int day) {
    return '每月 $day 日';
  }

  @override
  String yearlyReminderSummary(String date) {
    return '每年 $date';
  }

  @override
  String get repeatLabel => '重复';

  @override
  String get repeatNever => '一次';

  @override
  String get repeatDaily => '每天';

  @override
  String get repeatWeekly => '每周';

  @override
  String get repeatMonthly => '每月';

  @override
  String get repeatYearly => '每年';

  @override
  String get chooseDate => '选择日期';

  @override
  String get chooseTime => '选择时间';

  @override
  String get dayLabel => '日期';

  @override
  String get monthLabel => '月份';

  @override
  String get weekdayMondayShort => '一';

  @override
  String get weekdayTuesdayShort => '二';

  @override
  String get weekdayWednesdayShort => '三';

  @override
  String get weekdayThursdayShort => '四';

  @override
  String get weekdayFridayShort => '五';

  @override
  String get weekdaySaturdayShort => '六';

  @override
  String get weekdaySundayShort => '日';

  @override
  String get reminderMustBeFuture => '单次提醒需要选择未来的日期和时间。';

  @override
  String get reminderPermissionTitle => '通知尚未开启';

  @override
  String get reminderPermissionBody =>
      '提醒已保存，但需要先在系统设置中允许通知，妥妥单才能通知你。在 Android 上，可能还需要允许精确闹钟。';

  @override
  String get ok => '好';

  @override
  String get checklistDuplicated => '已复制清单';

  @override
  String progressLabel(int checked, int total) {
    return '已勾选 $checked / $total';
  }

  @override
  String get completionHistory => '完成记录';

  @override
  String completionCount(int count) {
    return '已完成 $count 次';
  }

  @override
  String get noCompletionsYet => '还没有完成记录。';

  @override
  String get stateUntouched => '未开始';

  @override
  String get stateInProgress => '进行中';

  @override
  String get settings => '设置';

  @override
  String get settingsPreferences => '偏好';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsLanguageDescription => '选择应用语言，或跟随系统设置。';

  @override
  String get settingsLanguageSystem => '跟随系统';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageChinese => '中文';

  @override
  String get settingsLanguageJapanese => '日本語';

  @override
  String get settingsLanguageKorean => '한국어';

  @override
  String get settingsResetBehavior => '重置方式';

  @override
  String get settingsResetBehaviorDescription => '自动模式会在支持的手机上使用摇一摇，其他设备上改为长按。';

  @override
  String get settingsResetBehaviorAutomatic => '自动';

  @override
  String get settingsResetBehaviorShake => '摇一摇';

  @override
  String get settingsResetBehaviorLongPress => '长按';

  @override
  String get settingsICloud => 'iCloud';

  @override
  String get settingsICloudSync => '清单同步';

  @override
  String get settingsICloudWaiting => '等待同步';

  @override
  String get settingsICloudSyncing => '正在同步…';

  @override
  String get settingsICloudUpToDate => '已同步';

  @override
  String get settingsICloudTryAgain => '点按重试';

  @override
  String get settingsICloudSignIn => '请登录 iCloud';

  @override
  String get settingsICloudRestricted => '使用受限';

  @override
  String get settingsICloudTemporarilyUnavailable => '暂时不可用';

  @override
  String get settingsICloudUnsupported => '不支持';

  @override
  String get settingsICloudUnavailable => '不可用';

  @override
  String get settingsOnboarding => '引导';

  @override
  String get settingsReplayOnboarding => '试用示例清单';

  @override
  String get settingsReplayOnboardingDescription => '用示例清单练习。';

  @override
  String get settingsReplayOnboardingQuestion => '试用示例清单？';

  @override
  String get settingsReplayOnboardingBody => '示例清单独立使用，不会影响你的检查进度和记录。';

  @override
  String get settingsReplay => '重新开始';

  @override
  String get settingsAbout => '关于';

  @override
  String get settingsAboutDescription => '本地优先的清单工具，适合反复执行的流程和是否就绪的判断。';

  @override
  String get settingsPrivacyPolicy => '隐私政策';

  @override
  String get settingsPrivacyPolicyDescription => '查看妥妥单如何处理数据和权限。';

  @override
  String get settingsSupport => '支持';

  @override
  String get settingsSupportDescription => '排查问题时，建议一并提供的信息。';

  @override
  String get settingsMoreProjects => '更多作品';

  @override
  String get moreProjectsTitle => '更多作品';

  @override
  String get moreProjectsOpenProject => '打开作品';

  @override
  String get settingsVersion => '版本';

  @override
  String get settingsStoredLocally => '常用清单通过私有 iCloud 同步。完成记录和提醒保存在本机。';

  @override
  String get privacyPolicyStoredLocally => '常用清单通过私有 iCloud 同步。完成记录和提醒保存在本机。';

  @override
  String get privacyPolicyNoAccounts => '妥妥单不需要账号，也不会收集登录信息。';

  @override
  String get privacyPolicyNoTracking => '妥妥单不包含广告、分析或第三方追踪。';

  @override
  String get privacyPolicyMotion => '动作权限只用于在支持的 iPhone 上启用可选的摇一摇重置。';

  @override
  String get privacyPolicyNotifications => '通知权限只用于你主动设置的清单提醒。';

  @override
  String get privacyPolicyDevices =>
      '当前清单（包括临时项目）会同步到配对的 Apple Watch。长按 iPhone 上的应用图标可看到前四个清单的名称。';

  @override
  String get supportVersionContext => '如果哪里不对劲，请附上应用版本号和你当时正在做什么。';

  @override
  String get supportChecklistContext => '说明你打开的是哪份清单，以及卡在了哪一步。';

  @override
  String get supportResetContext => '说明重置方式当时是自动、摇一摇，还是长按。';

  @override
  String get supportFlowContext => '说明问题发生在引导、编辑，还是正常执行清单时。';

  @override
  String get restartTooltip => '重置';

  @override
  String get reorderItemTooltip => '拖动排序';

  @override
  String get removeItemTooltip => '删除项目';

  @override
  String get onboardingWelcome => '欢迎来到妥妥单。点一下 Leave Home，试试你的第一份清单。';

  @override
  String get onboardingFirstCheck => '先勾选一项。';

  @override
  String get onboardingUncheck => '改主意了？再点一下就能取消勾选。';

  @override
  String get onboardingFinishList => '把所有项目都勾选。';

  @override
  String get onboardingReadyState => '你已经可以出门了。';

  @override
  String get onboardingResetInstruction => '想重新来一遍？摇一摇手机，或者点重置按钮重新开始。';

  @override
  String get onboardingBackToLibrary => '回到你的清单。';

  @override
  String get onboardingCreatePrompt => '现在做一个你自己的。';

  @override
  String get onboardingFinalFinish => '都准备好了！';

  @override
  String get onboardingFinalPrompt => '准备好了的话，就创建一份你自己的清单吧。';

  @override
  String get onboardingReadyContinue => '继续';

  @override
  String get onboardingAccessibleWelcomeAction => '打开 Leave Home';

  @override
  String get onboardingAccessibleFirstCheckAction => '勾选第一项';

  @override
  String get onboardingAccessibleUncheckAction => '取消第一项勾选';

  @override
  String get onboardingAccessibleFinishListAction => '勾选所有项目';

  @override
  String get onboardingAccessibleResetAction => '重新开始';

  @override
  String get onboardingAccessibleCreateAction => '创建你自己的清单';

  @override
  String readyTo(Object action) {
    return '可$action';
  }

  @override
  String notReadyTo(Object action) {
    return '还不能$action';
  }

  @override
  String get requiredField => '必填项';

  @override
  String duplicateChecklistTitle(String title) {
    return '$title 副本';
  }

  @override
  String get reminderChannelName => '清单提醒';

  @override
  String get reminderChannelDescription => '提醒你打开并完成特定清单。';

  @override
  String get starterLeaveHomeTitle => '出门前';

  @override
  String get starterLeaveHomeAction => '出门';

  @override
  String get starterLeaveHomeKeys => '钥匙';

  @override
  String get starterLeaveHomeWallet => '钱包';

  @override
  String get starterLeaveHomePhone => '手机';

  @override
  String get starterLeaveHomeHeadphones => '耳机';

  @override
  String get starterSendEmailTitle => '发送邮件';

  @override
  String get starterSendEmailAction => '发送邮件';

  @override
  String get starterSendEmailSenderMailbox => '发件邮箱';

  @override
  String get starterSendEmailRecipient => '收件人';

  @override
  String get starterSendEmailCcAndBcc => '抄送和密送';

  @override
  String get starterSendEmailSubjectLine => '主题';

  @override
  String get starterSendEmailAttachment => '附件';

  @override
  String get starterSendDocumentTitle => '发送文件';

  @override
  String get starterSendDocumentAction => '发送文件';

  @override
  String get starterSendDocumentCorrectFileName => '文件名正确';

  @override
  String get starterSendDocumentHeaderAndPageNumber => '页眉和页码';

  @override
  String get starterSendDocumentCommentsRemoved => '已删除批注';

  @override
  String get starterSendDocumentFootnotesReviewed => '已检查脚注';

  @override
  String get starterSendDocumentFontChecked => '已检查字体';

  @override
  String get addItem => '添加项目';

  @override
  String get thisTimeOnly => '仅这次';

  @override
  String get thisTime => '这次';

  @override
  String get everyTime => '每次';

  @override
  String get viewRecord => '查看记录';

  @override
  String get addFuture => '添加到今后的清单';

  @override
  String get futureHint => '从下次开始生效，本次记录不变。';

  @override
  String get futureEdit => '清单项目的修改从下次开始生效。';

  @override
  String get futureSaved => '已添加到今后的清单';

  @override
  String get alreadyOnList => '清单中已有此项';

  @override
  String get checkAgain => '再检查一次';

  @override
  String get startCheck => '开始';

  @override
  String get resumeCheck => '继续';

  @override
  String leftToCheck(int count) {
    return '还剩 $count 项';
  }

  @override
  String lastChecked(String when) {
    return '$when 已完成';
  }

  @override
  String startedCheck(String when) {
    return '$when 开始';
  }

  @override
  String get dateOnly => '仅有完成时间';

  @override
  String get restarted => '已重新开始';

  @override
  String get undo => '撤销';

  @override
  String get closeDemo => '结束演示';

  @override
  String get actionOptional => '可选';

  @override
  String get listChanged => '清单已更改，请重新打开。';
}
