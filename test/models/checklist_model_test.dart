import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/checklist_item.dart';
import 'package:checklist/src/models/checklist_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('serializes and deserializes a checklist with run state', () {
    final checklist = Checklist(
      id: 'leave-home',
      title: 'Leave Home',
      actionLabel: 'leave home',
      items: const [
        ChecklistItem(id: 'keys', label: 'Keys'),
        ChecklistItem(id: 'wallet', label: 'Wallet'),
      ],
      run: ChecklistRun(
        checkedItemIds: {'keys'},
        updatedAt: DateTime(2026, 3, 16),
      ),
    );

    final json = checklist.toJson();
    final roundTrip = Checklist.fromJson(json);

    expect(roundTrip.id, 'leave-home');
    expect(roundTrip.title, 'Leave Home');
    expect(roundTrip.actionLabel, 'leave home');
    expect(roundTrip.items, hasLength(2));
    expect(roundTrip.run.checkedItemIds, {'keys'});
    expect(roundTrip.run.updatedAt, DateTime(2026, 3, 16));
  });
}
