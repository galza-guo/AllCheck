enum ReminderRepeat { none, daily, weekly, monthly, yearly }

class ChecklistReminder {
  ChecklistReminder({
    required this.id,
    required DateTime scheduledAt,
    this.repeat = ReminderRepeat.none,
    this.isEnabled = true,
    DateTime? date,
    int? hour,
    int? minute,
    Set<int>? weekdays,
    int? dayOfMonth,
    int? monthOfYear,
  }) : date = DateTime(
         (date ?? scheduledAt).year,
         (date ?? scheduledAt).month,
         (date ?? scheduledAt).day,
       ),
       hour = hour ?? scheduledAt.hour,
       minute = minute ?? scheduledAt.minute,
       weekdays = Set<int>.unmodifiable(
         weekdays == null || weekdays.isEmpty
             ? <int>{scheduledAt.weekday}
             : weekdays,
       ),
       dayOfMonth = dayOfMonth ?? scheduledAt.day,
       monthOfYear = monthOfYear ?? scheduledAt.month;

  final String id;
  final ReminderRepeat repeat;
  final bool isEnabled;
  final DateTime date;
  final int hour;
  final int minute;
  final Set<int> weekdays;
  final int dayOfMonth;
  final int monthOfYear;

  DateTime get scheduledAt {
    return switch (repeat) {
      ReminderRepeat.none => DateTime(
        date.year,
        date.month,
        date.day,
        hour,
        minute,
      ),
      ReminderRepeat.daily => DateTime(2000, 1, 1, hour, minute),
      ReminderRepeat.weekly => DateTime(
        2024,
        1,
        (weekdays.toList()..sort()).first,
        hour,
        minute,
      ),
      ReminderRepeat.monthly => DateTime(2024, 1, dayOfMonth, hour, minute),
      ReminderRepeat.yearly => DateTime(
        2024,
        monthOfYear,
        dayOfMonth,
        hour,
        minute,
      ),
    };
  }

  ChecklistReminder copyWith({
    String? id,
    DateTime? scheduledAt,
    ReminderRepeat? repeat,
    bool? isEnabled,
    DateTime? date,
    int? hour,
    int? minute,
    Set<int>? weekdays,
    int? dayOfMonth,
    int? monthOfYear,
  }) {
    return ChecklistReminder(
      id: id ?? this.id,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      repeat: repeat ?? this.repeat,
      isEnabled: isEnabled ?? this.isEnabled,
      date: date ?? scheduledAt ?? this.date,
      hour: hour ?? scheduledAt?.hour ?? this.hour,
      minute: minute ?? scheduledAt?.minute ?? this.minute,
      weekdays:
          weekdays ??
          (scheduledAt == null ? this.weekdays : <int>{scheduledAt.weekday}),
      dayOfMonth: dayOfMonth ?? scheduledAt?.day ?? this.dayOfMonth,
      monthOfYear: monthOfYear ?? scheduledAt?.month ?? this.monthOfYear,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'scheduledAt': scheduledAt.toIso8601String(),
    'repeat': repeat.name,
    'isEnabled': isEnabled,
    'date': date.toIso8601String(),
    'hour': hour,
    'minute': minute,
    'weekdays': (weekdays.toList()..sort()),
    'dayOfMonth': dayOfMonth,
    'monthOfYear': monthOfYear,
  };

  factory ChecklistReminder.fromJson(
    Map<String, dynamic> json, {
    String fallbackId = 'legacy',
  }) {
    final repeatName = json['repeat'] as String?;
    final repeat = ReminderRepeat.values.firstWhere(
      (candidate) => candidate.name == repeatName,
      orElse: () => ReminderRepeat.none,
    );

    final scheduledAt = DateTime.parse(json['scheduledAt'] as String);
    final storedWeekdays = (json['weekdays'] as List<dynamic>?)
        ?.map((weekday) => weekday as int)
        .where(
          (weekday) => weekday >= DateTime.monday && weekday <= DateTime.sunday,
        )
        .toSet();
    return ChecklistReminder(
      id: json['id'] as String? ?? fallbackId,
      scheduledAt: scheduledAt,
      repeat: repeat,
      isEnabled: json['isEnabled'] as bool? ?? true,
      date: json['date'] == null
          ? scheduledAt
          : DateTime.parse(json['date'] as String),
      hour: json['hour'] as int?,
      minute: json['minute'] as int?,
      weekdays: storedWeekdays,
      dayOfMonth: json['dayOfMonth'] as int?,
      monthOfYear: json['monthOfYear'] as int?,
    );
  }
}
