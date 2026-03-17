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
  String readyTo(Object action) {
    return '可$action';
  }

  @override
  String notReadyTo(Object action) {
    return '还不能$action';
  }
}
