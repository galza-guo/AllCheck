import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../models/checklist.dart';
import '../models/checklist_item.dart';
import '../models/checklist_run.dart';

List<Checklist> starterChecklists([AppLocalizations? localizations]) {
  final l10n = localizations ?? lookupAppLocalizations(const Locale('en'));
  final seededAt = DateTime.fromMillisecondsSinceEpoch(0);

  Checklist buildChecklist({
    required String id,
    required String title,
    required String actionLabel,
    required List<String> labels,
  }) {
    return Checklist(
      id: id,
      title: title,
      actionLabel: actionLabel,
      items: [
        for (var index = 0; index < labels.length; index += 1)
          ChecklistItem(id: '$id-item-$index', label: labels[index]),
      ],
      run: ChecklistRun(checkedItemIds: <String>{}, updatedAt: seededAt),
    );
  }

  return [
    buildChecklist(
      id: 'leave-home',
      title: l10n.starterLeaveHomeTitle,
      actionLabel: l10n.starterLeaveHomeAction,
      labels: [
        l10n.starterLeaveHomeKeys,
        l10n.starterLeaveHomeWallet,
        l10n.starterLeaveHomePhone,
        l10n.starterLeaveHomeHeadphones,
      ],
    ),
    buildChecklist(
      id: 'send-email',
      title: l10n.starterSendEmailTitle,
      actionLabel: l10n.starterSendEmailAction,
      labels: [
        l10n.starterSendEmailSenderMailbox,
        l10n.starterSendEmailRecipient,
        l10n.starterSendEmailCcAndBcc,
        l10n.starterSendEmailSubjectLine,
        l10n.starterSendEmailAttachment,
      ],
    ),
    buildChecklist(
      id: 'send-document',
      title: l10n.starterSendDocumentTitle,
      actionLabel: l10n.starterSendDocumentAction,
      labels: [
        l10n.starterSendDocumentCorrectFileName,
        l10n.starterSendDocumentHeaderAndPageNumber,
        l10n.starterSendDocumentCommentsRemoved,
        l10n.starterSendDocumentFootnotesReviewed,
        l10n.starterSendDocumentFontChecked,
      ],
    ),
  ];
}
