import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app_scope.dart';
import '../l10n.dart';
import '../models/checklist_reminder.dart';
import '../onboarding/onboarding_keys.dart';
import '../theme/app_layout.dart';
import '../widgets/app_page.dart';

enum EditScreenResult { deleted }

class EditScreen extends StatefulWidget {
  const EditScreen({super.key, this.checklistId});

  final String? checklistId;

  static const titleFieldKey = ValueKey<String>('checklist-title-field');
  static const actionFieldKey = ValueKey<String>('checklist-action-field');
  static const saveButtonKey = ValueKey<String>('edit-save-button');
  static const deleteButtonKey = ValueKey<String>('edit-delete-button');
  static const reminderSwitchKey = ValueKey<String>('reminder-enabled-0');
  static const reminderDateKey = ValueKey<String>('reminder-date');
  static const reminderTimeKey = ValueKey<String>('reminder-time');
  static const reminderRepeatKey = ValueKey<String>('reminder-repeat');
  static const addReminderKey = ValueKey<String>('add-reminder');

  static Key reminderDateKeyAt(int index) =>
      index == 0 ? reminderDateKey : ValueKey<String>('reminder-date-$index');

  static Key reminderTimeKeyAt(int index) =>
      index == 0 ? reminderTimeKey : ValueKey<String>('reminder-time-$index');

  static Key reminderRepeatKeyAt(int index) => index == 0
      ? reminderRepeatKey
      : ValueKey<String>('reminder-repeat-$index');

  static Key reminderEnabledKeyAt(int index) => index == 0
      ? reminderSwitchKey
      : ValueKey<String>('reminder-enabled-$index');

  static Key reminderRowKeyAt(int index) =>
      ValueKey<String>('reminder-row-$index');

  static Key reminderDeleteKeyAt(int index) =>
      ValueKey<String>('reminder-delete-$index');

  static Key reminderWeekdayKeyAt(int index, int weekday) =>
      ValueKey<String>('reminder-weekday-$index-$weekday');

  static Key reminderMonthlyDayKeyAt(int index) =>
      ValueKey<String>('reminder-monthly-day-$index');

  static Key reminderYearlyMonthKeyAt(int index) =>
      ValueKey<String>('reminder-yearly-month-$index');

  static Key reminderYearlyDayKeyAt(int index, int month) =>
      ValueKey<String>('reminder-yearly-day-$index-$month');

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditableItem {
  _EditableItem({required this.id, required this.controller});

  final String id;
  final TextEditingController controller;
}

enum _PendingExitAction { save, discard, cancel }

class _EditScreenState extends State<EditScreen> {
  static Widget _reorderProxyDecorator(
    Widget child,
    int index,
    Animation<double> animation,
  ) => Material(type: MaterialType.transparency, child: child);

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _actionController = TextEditingController();
  final List<_EditableItem> _items = [];

  bool _didLoad = false;
  bool _saving = false;
  bool _futureOnly = false;
  bool _showItemError = false;
  bool _showReminderError = false;
  bool _allowPop = false;
  int _itemCounter = 0;
  late String _initialTitle;
  late String _initialAction;
  late List<String> _initialItems;
  final List<ChecklistReminder> _reminders = [];
  late List<String> _initialReminderValues;
  int _reminderCounter = 0;
  String? _expandedReminderId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didLoad) {
      return;
    }

    _didLoad = true;
    if (widget.checklistId != null) {
      final checklist = AppScope.of(context).checklistById(widget.checklistId!);
      _futureOnly = checklist.run.started;
      _titleController.text = checklist.title;
      _actionController.text = checklist.actionLabel;
      _reminders.addAll(checklist.reminders.map(_normalizeReminderForEditor));
      for (final item in checklist.items) {
        _items.add(
          _EditableItem(
            id: item.id,
            controller: TextEditingController(text: item.label),
          ),
        );
      }
    }

    if (_items.isEmpty) {
      _items.add(_newItem());
    }

    _captureInitialSnapshot();
  }

  ChecklistReminder _normalizeReminderForEditor(ChecklistReminder reminder) {
    if (reminder.repeat != ReminderRepeat.daily) {
      return reminder;
    }
    return reminder.copyWith(
      repeat: ReminderRepeat.weekly,
      weekdays: const {
        DateTime.monday,
        DateTime.tuesday,
        DateTime.wednesday,
        DateTime.thursday,
        DateTime.friday,
        DateTime.saturday,
        DateTime.sunday,
      },
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _actionController.dispose();
    for (final item in _items) {
      item.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.checklistId != null;
    final theme = Theme.of(context);

    return PopScope<EditScreenResult>(
      canPop: _allowPop || !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          return;
        }
        await _confirmExit();
      },
      child: Scaffold(
        appBar: AllCheckAppBar(
          title: Text(
            isEditing ? context.l10n.editChecklist : context.l10n.newChecklist,
          ),
          actions: [
            if (isEditing)
              IconButton(
                key: EditScreen.deleteButtonKey,
                tooltip: context.l10n.delete,
                onPressed: _deleteChecklist,
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
        body: SafeArea(
          child: AppContentFrame(
            child: Form(
              key: _formKey,
              child: ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppLayout.gutter,
                  AppLayout.space12,
                  AppLayout.gutter,
                  AppLayout.space32,
                ),
                buildDefaultDragHandles: false,
                proxyDecorator: _reorderProxyDecorator,
                header: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_futureOnly)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppLayout.space16,
                        ),
                        child: Text(
                          context.l10n.futureEdit,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    KeyedSubtree(
                      key: OnboardingKeys.editTitleRow,
                      child: _CompactFieldRow(
                        label: context.l10n.titleLabel,
                        child: TextFormField(
                          key: EditScreen.titleFieldKey,
                          controller: _titleController,
                          decoration: InputDecoration(
                            hintText: context.l10n.titlePlaceholder,
                          ),
                          validator: (value) =>
                              _requiredField(value, context.l10n.requiredField),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppLayout.space16),
                    _CompactFieldRow(
                      label: context.l10n.actionLabel,
                      child: TextFormField(
                        key: EditScreen.actionFieldKey,
                        controller: _actionController,
                        decoration: InputDecoration(
                          hintText:
                              '${context.l10n.actionPlaceholder} (${context.l10n.actionOptional})',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(height: AppLayout.space24),
                    SizedBox(
                      width: _CompactFieldRow.labelWidth,
                      child: Text(
                        context.l10n.itemsHeading,
                        textAlign: TextAlign.end,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: AppLayout.space12),
                  ],
                ),
                footer: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_showItemError)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: 4,
                          bottom: AppLayout.space12,
                        ),
                        child: Text(
                          context.l10n.addAtLeastOneItem,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: _addItem,
                        style: const ButtonStyle(
                          padding: WidgetStatePropertyAll(EdgeInsets.zero),
                          minimumSize: WidgetStatePropertyAll(
                            Size(0, AppLayout.headerHitTarget),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: _CompactFieldRow.labelWidth,
                              child: const Align(
                                alignment: Alignment.centerRight,
                                child: Icon(
                                  Icons.add,
                                  size: AppLayout.compactIconSize,
                                ),
                              ),
                            ),
                            const SizedBox(width: _CompactFieldRow.gap),
                            Text(context.l10n.add),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: AppLayout.space32),
                    Text(
                      context.l10n.remindersHeading,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppLayout.space8),
                    for (final entry in _reminders.indexed)
                      _buildReminderCard(entry.$1),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        key: EditScreen.addReminderKey,
                        onPressed: _addReminder,
                        icon: const Icon(Icons.add_alarm_outlined),
                        label: Text(
                          _reminders.isEmpty
                              ? context.l10n.addReminder
                              : context.l10n.addAnotherReminder,
                        ),
                      ),
                    ),
                    if (_showReminderError)
                      Padding(
                        padding: const EdgeInsets.only(top: AppLayout.space12),
                        child: Text(
                          context.l10n.reminderMustBeFuture,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    const SizedBox(height: AppLayout.space12),
                    Align(
                      alignment: Alignment.center,
                      child: _GhostCircleIconButton(
                        buttonKey: EditScreen.saveButtonKey,
                        tooltip: context.l10n.save,
                        icon: Icons.check_rounded,
                        onPressed: _save,
                      ),
                    ),
                    const SizedBox(height: AppLayout.space8),
                  ],
                ),
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return Padding(
                    key: ValueKey<String>(item.id),
                    padding: const EdgeInsets.only(bottom: AppLayout.space12),
                    child: _ItemEditorRow(
                      index: index,
                      item: item,
                      onChanged: () => setState(() {}),
                      onRemove: _items.length == 1
                          ? null
                          : () => _removeItem(index),
                    ),
                  );
                },
                onReorder: _reorderItems,
              ),
            ),
          ),
        ),
      ),
    );
  }

  _EditableItem _newItem([String text = '']) {
    _itemCounter += 1;
    return _EditableItem(
      id: 'draft-$_itemCounter',
      controller: TextEditingController(text: text),
    );
  }

  String? _requiredField(String? value, String requiredLabel) {
    if (value == null || value.trim().isEmpty) {
      return requiredLabel;
    }

    return null;
  }

  void _addItem() {
    setState(() {
      _items.add(_newItem());
    });
  }

  void _removeItem(int index) {
    final item = _items.removeAt(index);
    item.controller.dispose();
    setState(() {});
  }

  void _reorderItems(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = _items.removeAt(oldIndex);
      _items.insert(newIndex, item);
    });
  }

  Future<void> _save({bool shouldPop = false}) async {
    if (_saving) return;
    final hasItem = _items.any(
      (item) => item.controller.text.trim().isNotEmpty,
    );
    final isValid = _formKey.currentState?.validate() ?? false;

    final reminderIsValid = _reminders.every(
      (reminder) =>
          !reminder.isEnabled ||
          reminder.repeat != ReminderRepeat.none ||
          reminder.scheduledAt.isAfter(DateTime.now()),
    );
    if (!hasItem || !isValid || !reminderIsValid) {
      setState(() {
        _showItemError = !hasItem;
        _showReminderError = !reminderIsValid;
      });
      return;
    }

    final state = AppScope.of(context);
    final itemLabels = _items
        .map((item) => item.controller.text.trim())
        .where((label) => label.isNotEmpty)
        .toList();

    if (widget.checklistId != null &&
        !state.checklists.any((c) => c.id == widget.checklistId)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.listChanged)));
      return;
    }
    _saving = true;
    late String savedChecklistId;
    if (widget.checklistId == null) {
      final checklist = await state.createChecklist(
        title: _titleController.text,
        actionLabel: _actionController.text,
        itemLabels: itemLabels,
      );
      savedChecklistId = checklist.id;
    } else {
      savedChecklistId = widget.checklistId!;
      await state.updateChecklist(
        checklistId: savedChecklistId,
        itemIds: [
          for (final i in _items)
            if (i.controller.text.trim().isNotEmpty) i.id,
        ],
        title: _titleController.text,
        actionLabel: _actionController.text,
        itemLabels: itemLabels,
      );
    }

    var reminderScheduled = true;
    if (widget.checklistId == null || _reminderChanged) {
      reminderScheduled = await state.setReminders(
        savedChecklistId,
        _reminders,
      );
    }

    if (!mounted) {
      return;
    }

    _captureInitialSnapshot();
    if (!reminderScheduled) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(context.l10n.reminderPermissionTitle),
          content: Text(context.l10n.reminderPermissionBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(context.l10n.ok),
            ),
          ],
        ),
      );
      if (!mounted) {
        return;
      }
    }
    if (shouldPop) {
      _allowPop = true;
    }
    Navigator.of(context).pop();
  }

  Future<void> _deleteChecklist() async {
    final state = AppScope.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(context.l10n.deleteChecklistQuestion),
          content: Text(context.l10n.cannotUndo),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(context.l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: Text(context.l10n.delete),
            ),
          ],
        );
      },
    );

    if (confirmed != true || widget.checklistId == null) {
      return;
    }

    await state.deleteChecklist(widget.checklistId!);
    if (!mounted) {
      return;
    }

    _allowPop = true;
    navigator.pop(EditScreenResult.deleted);
  }

  Future<void> _confirmExit() async {
    if (!_hasUnsavedChanges) {
      _allowPop = true;
      if (mounted) {
        Navigator.of(context).pop();
      }
      return;
    }

    final action = await showDialog<_PendingExitAction>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(context.l10n.saveChangesQuestion),
          content: Text(context.l10n.unsavedChangesBody),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_PendingExitAction.cancel),
              child: Text(context.l10n.cancel),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_PendingExitAction.discard),
              child: Text(context.l10n.discard),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_PendingExitAction.save),
              child: Text(context.l10n.save),
            ),
          ],
        );
      },
    );

    switch (action) {
      case _PendingExitAction.save:
        await _save(shouldPop: true);
        return;
      case _PendingExitAction.discard:
        _allowPop = true;
        if (mounted) {
          Navigator.of(context).pop();
        }
        return;
      case _PendingExitAction.cancel:
      case null:
        return;
    }
  }

  bool get _hasUnsavedChanges {
    return _titleController.text != _initialTitle ||
        _actionController.text != _initialAction ||
        !listEquals(_currentItemValues, _initialItems) ||
        _reminderChanged;
  }

  bool get _reminderChanged {
    return !listEquals(_reminderValues, _initialReminderValues);
  }

  List<String> get _reminderValues => [
    for (final reminder in _reminders)
      '${reminder.id}|${reminder.date.toIso8601String()}|${reminder.hour}:${reminder.minute}|${reminder.repeat.name}|${(reminder.weekdays.toList()..sort()).join(',')}|${reminder.dayOfMonth}|${reminder.monthOfYear}|${reminder.isEnabled}',
  ];

  List<String> get _currentItemValues {
    return _items.map((item) => item.controller.text).toList();
  }

  void _captureInitialSnapshot() {
    _initialTitle = _titleController.text;
    _initialAction = _actionController.text;
    _initialItems = _currentItemValues;
    _initialReminderValues = _reminderValues;
  }

  ChecklistReminder _newReminder({ChecklistReminder? basedOn}) {
    _reminderCounter += 1;
    final now = DateTime.now();
    late DateTime scheduledAt;
    if (basedOn == null) {
      final tomorrow = now.add(const Duration(days: 1));
      scheduledAt = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 9);
    } else if (basedOn.repeat == ReminderRepeat.none) {
      scheduledAt = DateTime(
        basedOn.date.year,
        basedOn.date.month,
        basedOn.date.day,
        basedOn.hour,
        basedOn.minute,
      ).add(const Duration(hours: 8));
    } else {
      scheduledAt = DateTime(
        2000,
        1,
        1,
        basedOn.hour,
        basedOn.minute,
      ).add(const Duration(hours: 8));
    }
    return ChecklistReminder(
      id: 'reminder-${now.microsecondsSinceEpoch}-$_reminderCounter',
      scheduledAt: scheduledAt,
      repeat: basedOn?.repeat ?? ReminderRepeat.none,
      date: basedOn?.repeat == ReminderRepeat.none
          ? scheduledAt
          : basedOn?.date ?? scheduledAt,
      weekdays: basedOn?.weekdays,
      dayOfMonth: basedOn?.dayOfMonth,
      monthOfYear: basedOn?.monthOfYear,
    );
  }

  void _addReminder() {
    setState(() {
      final reminder = _newReminder(
        basedOn: _reminders.isEmpty ? null : _reminders.last,
      );
      _reminders.add(reminder);
      _expandedReminderId = reminder.id;
      _showReminderError = false;
    });
  }

  void _removeReminder(int index) {
    setState(() {
      final reminder = _reminders.removeAt(index);
      if (_expandedReminderId == reminder.id) {
        _expandedReminderId = null;
      }
      _showReminderError = false;
    });
  }

  Future<void> _pickReminderDate(int index) async {
    final now = DateTime.now();
    final currentReminder = _reminders[index];
    final current = currentReminder.date;
    final date = await showDatePicker(
      context: context,
      initialDate: current.isBefore(DateTime(now.year, now.month, now.day))
          ? now
          : current,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 10, 12, 31),
    );
    if (date == null || !mounted) {
      return;
    }
    setState(() {
      _reminders[index] = _reminders[index].copyWith(date: date);
      _showReminderError = false;
    });
  }

  Future<void> _pickReminderTime(int index) async {
    final current = _reminders[index];
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (time == null || !mounted) {
      return;
    }
    setState(() {
      _reminders[index] = _reminders[index].copyWith(
        hour: time.hour,
        minute: time.minute,
      );
      _showReminderError = false;
    });
  }

  Future<void> _pickReminderRepeat(int index) async {
    const choices = <ReminderRepeat>[
      ReminderRepeat.none,
      ReminderRepeat.weekly,
      ReminderRepeat.monthly,
      ReminderRepeat.yearly,
    ];
    final current = _reminders[index];
    final repeat = await showDialog<ReminderRepeat>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(context.l10n.repeatLabel),
        children: [
          for (final choice in choices)
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(choice),
              child: Row(
                children: [
                  Expanded(child: Text(_labelForRepeat(choice))),
                  if (current.repeat == choice)
                    Icon(
                      Icons.check_rounded,
                      color: Theme.of(dialogContext).colorScheme.primary,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
    if (repeat == null || !mounted) {
      return;
    }
    var updated = current.copyWith(repeat: repeat);
    if (repeat == ReminderRepeat.none &&
        !updated.scheduledAt.isAfter(DateTime.now())) {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      updated = updated.copyWith(
        date: DateTime(tomorrow.year, tomorrow.month, tomorrow.day),
      );
    }
    setState(() {
      _reminders[index] = updated;
      _showReminderError = false;
    });
  }

  Future<void> _pickMonthlyReminderDay(int index) async {
    final day = await _showGridPicker<int>(
      title: context.l10n.dayLabel,
      values: List<int>.generate(31, (index) => index + 1),
      selected: _reminders[index].dayOfMonth,
      labelFor: (value) => '$value',
      columns: 7,
      circular: true,
    );
    if (day != null && mounted) {
      _setMonthlyReminderDay(index, day);
    }
  }

  Future<void> _pickYearlyReminderMonth(int index) async {
    final month = await _showGridPicker<int>(
      title: context.l10n.monthLabel,
      values: List<int>.generate(12, (index) => index + 1),
      selected: _reminders[index].monthOfYear,
      labelFor: _monthLabel,
      columns: 3,
    );
    if (month != null && mounted) {
      _setYearlyReminderMonth(index, month);
    }
  }

  Future<void> _pickYearlyReminderDay(int index) async {
    final reminder = _reminders[index];
    final day = await _showGridPicker<int>(
      title: context.l10n.dayLabel,
      values: List<int>.generate(
        _daysInSelectorMonth(reminder.monthOfYear),
        (index) => index + 1,
      ),
      selected: reminder.dayOfMonth,
      labelFor: (value) => '$value',
      columns: 7,
      circular: true,
    );
    if (day != null && mounted) {
      _setYearlyReminderDay(index, day);
    }
  }

  Future<T?> _showGridPicker<T>({
    required String title,
    required List<T> values,
    required T selected,
    required String Function(T value) labelFor,
    required int columns,
    bool circular = false,
  }) {
    return showDialog<T>(
      context: context,
      builder: (dialogContext) {
        final colorScheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: 320,
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: columns,
              childAspectRatio: circular ? 1 : 2.2,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              children: [
                for (final value in values)
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(value),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: circular
                          ? const CircleBorder()
                          : RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppLayout.smallRadius,
                              ),
                            ),
                      backgroundColor: value == selected
                          ? colorScheme.primary
                          : Colors.transparent,
                      foregroundColor: value == selected
                          ? colorScheme.onPrimary
                          : colorScheme.onSurface,
                    ),
                    child: Text(labelFor(value)),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formattedReminderDate(ChecklistReminder reminder) {
    return DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(reminder.date);
  }

  String _formattedReminderTime(ChecklistReminder reminder) {
    return MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay(hour: reminder.hour, minute: reminder.minute));
  }

  Widget _buildReminderCard(int index) {
    final reminder = _reminders[index];
    final theme = Theme.of(context);
    final isExpanded = _expandedReminderId == reminder.id;
    final summaryColor = theme.colorScheme.onSurface.withValues(
      alpha: reminder.isEnabled ? 1 : 0.45,
    );
    final secondarySummaryColor = theme.colorScheme.onSurface.withValues(
      alpha: reminder.isEnabled ? 0.72 : 0.35,
    );
    return Card(
      key: ValueKey<String>('reminder-card-${reminder.id}'),
      margin: const EdgeInsets.only(bottom: AppLayout.space12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppLayout.compactRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppLayout.space12,
          AppLayout.space8,
          AppLayout.space12,
          AppLayout.space12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    key: EditScreen.reminderRowKeyAt(index),
                    borderRadius: BorderRadius.circular(AppLayout.smallRadius),
                    onTap: () {
                      setState(() {
                        _expandedReminderId = isExpanded ? null : reminder.id;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formattedReminderTime(reminder),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: summaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _reminderSummary(reminder),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: secondarySummaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Switch(
                  key: EditScreen.reminderEnabledKeyAt(index),
                  value: reminder.isEnabled,
                  onChanged: (enabled) => _setReminderEnabled(index, enabled),
                ),
              ],
            ),
            if (isExpanded) ...[
              const Divider(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    key: EditScreen.reminderTimeKeyAt(index),
                    onPressed: () => _pickReminderTime(index),
                    icon: const Icon(Icons.schedule_outlined),
                    label: Text(_formattedReminderTime(reminder)),
                  ),
                  OutlinedButton.icon(
                    key: EditScreen.reminderRepeatKeyAt(index),
                    onPressed: () => _pickReminderRepeat(index),
                    icon: const Icon(Icons.repeat_rounded),
                    label: Text(_labelForRepeat(reminder.repeat)),
                  ),
                  if (reminder.repeat == ReminderRepeat.none)
                    OutlinedButton.icon(
                      key: EditScreen.reminderDateKeyAt(index),
                      onPressed: () => _pickReminderDate(index),
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(_formattedReminderDate(reminder)),
                    ),
                  if (reminder.repeat == ReminderRepeat.monthly)
                    OutlinedButton(
                      key: EditScreen.reminderMonthlyDayKeyAt(index),
                      onPressed: () => _pickMonthlyReminderDay(index),
                      child: Text('${reminder.dayOfMonth}'),
                    ),
                  if (reminder.repeat == ReminderRepeat.yearly) ...[
                    OutlinedButton(
                      key: EditScreen.reminderYearlyMonthKeyAt(index),
                      onPressed: () => _pickYearlyReminderMonth(index),
                      child: Text(_monthLabel(reminder.monthOfYear)),
                    ),
                    OutlinedButton(
                      key: EditScreen.reminderYearlyDayKeyAt(
                        index,
                        reminder.monthOfYear,
                      ),
                      onPressed: () => _pickYearlyReminderDay(index),
                      child: Text('${reminder.dayOfMonth}'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppLayout.space12),
              if (reminder.repeat == ReminderRepeat.weekly) ...[
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (
                        var weekday = DateTime.monday;
                        weekday <= DateTime.sunday;
                        weekday += 1
                      )
                        SizedBox.square(
                          dimension: AppLayout.headerHitTarget,
                          child: OutlinedButton(
                            key: EditScreen.reminderWeekdayKeyAt(
                              index,
                              weekday,
                            ),
                            onPressed: () => _setReminderWeekday(
                              index,
                              weekday,
                              !reminder.weekdays.contains(weekday),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              shape: const CircleBorder(),
                              backgroundColor:
                                  reminder.weekdays.contains(weekday)
                                  ? theme.colorScheme.primary
                                  : Colors.transparent,
                              foregroundColor:
                                  reminder.weekdays.contains(weekday)
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSurface,
                            ),
                            child: Text(_shortWeekdayLabel(weekday)),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppLayout.space12),
              ],
              const SizedBox(height: AppLayout.space8),
              TextButton(
                key: EditScreen.reminderDeleteKeyAt(index),
                onPressed: () => _removeReminder(index),
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                child: Text(context.l10n.deleteReminder),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _setReminderEnabled(int index, bool enabled) {
    setState(() {
      _reminders[index] = _reminders[index].copyWith(isEnabled: enabled);
      _showReminderError = false;
    });
  }

  String _reminderSummary(ChecklistReminder reminder) {
    return switch (reminder.repeat) {
      ReminderRepeat.none => _formattedReminderDate(reminder),
      ReminderRepeat.daily => context.l10n.repeatDaily,
      ReminderRepeat.weekly =>
        reminder.weekdays.length == 7
            ? context.l10n.repeatDaily
            : (reminder.weekdays.toList()..sort())
                  .map(_shortWeekdayLabel)
                  .join(', '),
      ReminderRepeat.monthly => context.l10n.monthlyReminderSummary(
        reminder.dayOfMonth,
      ),
      ReminderRepeat.yearly => context.l10n.yearlyReminderSummary(
        DateFormat.MMMd(
          Localizations.localeOf(context).toLanguageTag(),
        ).format(DateTime(2024, reminder.monthOfYear, reminder.dayOfMonth)),
      ),
    };
  }

  void _setReminderWeekday(int index, int weekday, bool selected) {
    final current = _reminders[index];
    final weekdays = Set<int>.from(current.weekdays);
    if (selected) {
      weekdays.add(weekday);
    } else if (weekdays.length > 1) {
      weekdays.remove(weekday);
    } else {
      return;
    }
    setState(() {
      _reminders[index] = current.copyWith(weekdays: weekdays);
    });
  }

  void _setMonthlyReminderDay(int index, int day) {
    final current = _reminders[index];
    setState(() {
      _reminders[index] = current.copyWith(dayOfMonth: day);
    });
  }

  void _setYearlyReminderMonth(int index, int month) {
    final current = _reminders[index];
    final maxDay = _daysInSelectorMonth(month);
    final day = current.dayOfMonth > maxDay ? maxDay : current.dayOfMonth;
    setState(() {
      _reminders[index] = current.copyWith(monthOfYear: month, dayOfMonth: day);
    });
  }

  void _setYearlyReminderDay(int index, int day) {
    final current = _reminders[index];
    setState(() {
      _reminders[index] = current.copyWith(dayOfMonth: day);
    });
  }

  int _daysInSelectorMonth(int month) => DateTime(2024, month + 1, 0).day;

  String _monthLabel(int month) {
    return DateFormat.MMM(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(DateTime(2024, month));
  }

  String _shortWeekdayLabel(int weekday) {
    return switch (weekday) {
      DateTime.monday => context.l10n.weekdayMondayShort,
      DateTime.tuesday => context.l10n.weekdayTuesdayShort,
      DateTime.wednesday => context.l10n.weekdayWednesdayShort,
      DateTime.thursday => context.l10n.weekdayThursdayShort,
      DateTime.friday => context.l10n.weekdayFridayShort,
      DateTime.saturday => context.l10n.weekdaySaturdayShort,
      DateTime.sunday => context.l10n.weekdaySundayShort,
      _ => throw ArgumentError.value(weekday, 'weekday'),
    };
  }

  String _labelForRepeat(ReminderRepeat repeat) {
    return switch (repeat) {
      ReminderRepeat.none => context.l10n.repeatNever,
      ReminderRepeat.daily => context.l10n.repeatDaily,
      ReminderRepeat.weekly => context.l10n.repeatWeekly,
      ReminderRepeat.monthly => context.l10n.repeatMonthly,
      ReminderRepeat.yearly => context.l10n.repeatYearly,
    };
  }
}

class _GhostCircleIconButton extends StatelessWidget {
  const _GhostCircleIconButton({
    required this.buttonKey,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final Key buttonKey;
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Tooltip(
      message: tooltip,
      child: OutlinedButton(
        key: buttonKey,
        onPressed: onPressed,
        style: ButtonStyle(
          fixedSize: const WidgetStatePropertyAll(
            Size.square(AppLayout.primaryActionSize),
          ),
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          side: WidgetStateProperty.resolveWith((states) {
            final color = states.contains(WidgetState.disabled)
                ? theme.colorScheme.outlineVariant.withValues(alpha: 0.45)
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.9);
            return BorderSide(color: color, width: 1.2);
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.disabled)
                ? theme.colorScheme.outline.withValues(alpha: 0.4)
                : theme.colorScheme.outline.withValues(alpha: 0.82);
          }),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (!states.contains(WidgetState.pressed) &&
                !states.contains(WidgetState.hovered) &&
                !states.contains(WidgetState.focused)) {
              return Colors.transparent;
            }
            return theme.colorScheme.outlineVariant.withValues(alpha: 0.12);
          }),
          shape: const WidgetStatePropertyAll(CircleBorder()),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        child: Icon(icon, size: AppLayout.primaryActionIconSize),
      ),
    );
  }
}

class _CompactFieldRow extends StatelessWidget {
  const _CompactFieldRow({required this.label, required this.child});

  static const labelWidth = 60.0;
  static const gap = AppLayout.space12;

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: labelWidth,
          child: Text(
            label,
            textAlign: TextAlign.end,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: gap),
        Expanded(child: child),
      ],
    );
  }
}

class _ItemEditorRow extends StatelessWidget {
  const _ItemEditorRow({
    required this.index,
    required this.item,
    required this.onChanged,
    required this.onRemove,
  });

  final int index;
  final _EditableItem item;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: _CompactFieldRow.labelWidth,
          child: Text(
            '${index + 1}',
            key: ValueKey<String>('item-number-${item.id}'),
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        const SizedBox(width: _CompactFieldRow.gap),
        Expanded(
          child: TextFormField(
            key: ValueKey<String>('item-field-$index'),
            controller: item.controller,
            decoration: InputDecoration(hintText: context.l10n.itemPlaceholder),
            onChanged: (_) => onChanged(),
          ),
        ),
        const SizedBox(width: 4),
        ReorderableDragStartListener(
          key: ValueKey<String>('item-drag-${item.id}'),
          index: index,
          child: Tooltip(
            message: context.l10n.reorderItemTooltip,
            child: const SizedBox.square(
              dimension: AppLayout.headerHitTarget,
              child: Icon(Icons.reorder),
            ),
          ),
        ),
        Tooltip(
          message: context.l10n.removeItemTooltip,
          child: InkResponse(
            key: ValueKey<String>('item-remove-${item.id}'),
            onTap: onRemove,
            radius: AppLayout.headerHitTarget / 2,
            child: const SizedBox.square(
              dimension: AppLayout.headerHitTarget,
              child: Icon(Icons.delete),
            ),
          ),
        ),
      ],
    );
  }
}
