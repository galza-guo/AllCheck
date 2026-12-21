import 'dart:convert';

import 'package:checklist/src/app.dart';
import 'package:checklist/src/data/starter_checklists.dart';
import 'package:checklist/src/models/checklist.dart';
import 'package:checklist/src/models/app_settings.dart';
import 'package:checklist/src/screens/run_screen.dart';
import 'package:checklist/src/screens/record_screen.dart';
import 'package:checklist/src/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Exercise the release path with isolated data, including a restart from
/// exactly the format saved to disk.
Future<void> repeatCheck(WidgetTester tester) async {
  const id = 'leave-home';
  var state = AppState.initialForTesting([
    starterChecklists().first,
  ], hiddenResetMode: HiddenResetMode.longPress);
  Checklist current() => state.checklistById(id);
  Future<void> tap(Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> enterItem(String text) async {
    await tester.enterText(find.byKey(const ValueKey('run-item-input')), text);
    await tester.pumpAndSettle();
    await tap(find.byKey(const ValueKey('save-run-item')));
  }

  Future<void> launch() async {
    await tester.pumpWidget(ChecklistApp(appState: state));
    await tester.pumpAndSettle();
  }

  await launch();
  await tap(find.text('Leave Home'));
  expect(find.byType(RunScreen), findsOneWidget);
  await tap(find.text('Keys'));
  await tap(find.byKey(const ValueKey('add-run-item')));
  expect(
    tester
        .widget<SegmentedButton<bool>>(find.byType(SegmentedButton<bool>))
        .selected,
    {false},
  );
  await enterItem('Gift for Sam');
  expect(current().items, hasLength(4));
  expect(current().remaining, 4);

  final saved = jsonEncode(current().toJson());
  await tester.pumpWidget(const SizedBox());
  state = AppState.initialForTesting([
    Checklist.fromJson(jsonDecode(saved) as Map<String, dynamic>),
  ], hiddenResetMode: HiddenResetMode.longPress);
  await launch();
  await tap(find.text('Resume'));
  expect(current().checkedCount, 1);
  for (final label in ['Wallet', 'Phone', 'Headphones', 'Gift for Sam']) {
    await tap(find.text(label));
  }
  expect(current().isReady, isTrue);
  expect(current().completionCount, 1);

  await tap(find.byKey(const ValueKey('add-run-item')));
  await tap(find.text('Every time'));
  await enterItem('Lock back door');
  expect(current().isReady, isFalse);
  expect(current().completionCount, 0);
  await tap(find.text('Lock back door'));
  await tap(find.text('View record'));
  expect(find.byType(RecordScreen), findsOneWidget);
  await tester.scrollUntilVisible(
    find.text('Add to future checks'),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tap(find.text('Add to future checks'));
  await enterItem('Windows');
  expect(current().records.single.items.last.label, 'Lock back door');
  expect(find.text('Windows'), findsNothing);
  await tap(find.text('Check again'));
  expect(find.text('Added to future checks'), findsNothing);
  expect(current().checkedCount, 0);
  expect(find.text('Gift for Sam'), findsNothing);
  expect(find.text('Lock back door'), findsOneWidget);
  expect(find.text('Windows'), findsOneWidget);
  expect(
    current().records.single.items.map((i) => i.label),
    contains('Gift for Sam'),
  );
}
