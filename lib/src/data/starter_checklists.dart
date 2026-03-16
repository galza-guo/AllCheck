import '../models/checklist.dart';
import '../models/checklist_item.dart';
import '../models/checklist_run.dart';

List<Checklist> starterChecklists() {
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
          ChecklistItem(
            id: '$id-item-$index',
            label: labels[index],
          ),
      ],
      run: ChecklistRun(
        checkedItemIds: <String>{},
        updatedAt: seededAt,
      ),
    );
  }

  return [
    buildChecklist(
      id: 'leave-home',
      title: 'Leave Home',
      actionLabel: 'leave home',
      labels: const ['Keys', 'Wallet', 'Phone', 'Headphones'],
    ),
    buildChecklist(
      id: 'send-email',
      title: 'Send Email',
      actionLabel: 'send email',
      labels: const [
        'Sender mailbox',
        'Recipient',
        'CC and BCC',
        'Subject line',
        'Attachment',
      ],
    ),
    buildChecklist(
      id: 'send-document',
      title: 'Send Document',
      actionLabel: 'send document',
      labels: const [
        'Correct file name',
        'Header and page number',
        'Comments removed',
        'Footnotes reviewed',
        'Font checked',
      ],
    ),
  ];
}
