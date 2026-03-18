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
  String get share => '分享';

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
  String get checklistDuplicated => '已复制清单';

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
  String get onboardingFinishList => '把剩下的都勾完。';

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
  String get onboardingAccessibleFinishListAction => '勾选剩余项目';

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
}
