import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/app_localizations.dart';
import '../models/checklist.dart';
import '../models/checklist_reminder.dart';

class ReminderTapController extends ChangeNotifier {
  String? _pendingChecklistId;

  void selectChecklist(String? checklistId) {
    if (checklistId == null || checklistId.isEmpty) {
      return;
    }
    _pendingChecklistId = checklistId;
    notifyListeners();
  }

  String? takePendingChecklistId() {
    final checklistId = _pendingChecklistId;
    _pendingChecklistId = null;
    return checklistId;
  }
}

abstract class ChecklistReminderScheduler {
  Future<void> initialize();

  Future<bool> replace(
    Checklist previous,
    Checklist next, {
    bool requestPermission = true,
  });

  Future<void> cancel(Checklist checklist);

  Future<void> restoreAll(List<Checklist> checklists);
}

class NoopChecklistReminderScheduler implements ChecklistReminderScheduler {
  const NoopChecklistReminderScheduler();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> replace(
    Checklist previous,
    Checklist next, {
    bool requestPermission = true,
  }) async => true;

  @override
  Future<void> cancel(Checklist checklist) async {}

  @override
  Future<void> restoreAll(List<Checklist> checklists) async {}
}

class LocalChecklistReminderScheduler implements ChecklistReminderScheduler {
  LocalChecklistReminderScheduler({
    required ReminderTapController tapController,
    required AppLocalizations localizations,
    FlutterLocalNotificationsPlugin? plugin,
  }) : _tapController = tapController,
       _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _notificationTitle = localizations.appName,
       _channelName = localizations.reminderChannelName,
       _channelDescription = localizations.reminderChannelDescription;

  static const _channelId = 'checklist_reminders';

  final ReminderTapController _tapController;
  final FlutterLocalNotificationsPlugin _plugin;
  final String _notificationTitle;
  final String _channelName;
  final String _channelDescription;
  bool _isSupported = false;

  @override
  Future<void> initialize() async {
    _isSupported =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS);
    if (!_isSupported) {
      return;
    }

    tz_data.initializeTimeZones();
    final timezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezone.identifier));

    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestSoundPermission: false,
      requestBadgePermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: darwinSettings,
        macOS: darwinSettings,
      ),
      onDidReceiveNotificationResponse: (response) {
        _tapController.selectChecklist(response.payload);
      },
    );

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      _tapController.selectChecklist(
        launchDetails?.notificationResponse?.payload,
      );
    }
  }

  @override
  Future<bool> replace(
    Checklist previous,
    Checklist next, {
    bool requestPermission = true,
  }) async {
    if (!_isSupported) {
      return !next.hasActiveReminders;
    }
    if (next.hasActiveReminders) {
      final hasPermission = requestPermission
          ? await _requestPermission()
          : await _hasPermission();
      if (!hasPermission) {
        return false;
      }
    }

    await cancel(previous);
    for (final reminder in next.reminders) {
      if (!reminder.isEnabled) {
        continue;
      }
      for (final occurrence in nextReminderOccurrences(
        reminder,
        DateTime.now(),
      )) {
        final scheduledAt = occurrence.scheduledAt;
        final zonedDate = tz.TZDateTime(
          tz.local,
          scheduledAt.year,
          scheduledAt.month,
          scheduledAt.day,
          scheduledAt.hour,
          scheduledAt.minute,
        );
        await _plugin.zonedSchedule(
          id: _notificationId(next.id, reminder.id, occurrence.notificationKey),
          title: _notificationTitle,
          body: next.title,
          payload: next.id,
          scheduledDate: zonedDate,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              _channelId,
              _channelName,
              channelDescription: _channelDescription,
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: const DarwinNotificationDetails(),
            macOS: const DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          matchDateTimeComponents: _componentsFor(reminder.repeat),
        );
      }
    }
    return true;
  }

  @override
  Future<void> cancel(Checklist checklist) async {
    if (!_isSupported) {
      return;
    }
    for (final reminder in checklist.reminders) {
      await _plugin.cancel(id: _notificationId(checklist.id, reminder.id));
      if (reminder.repeat == ReminderRepeat.weekly) {
        for (
          var weekday = DateTime.monday;
          weekday <= DateTime.sunday;
          weekday += 1
        ) {
          await _plugin.cancel(
            id: _notificationId(checklist.id, reminder.id, 'weekday-$weekday'),
          );
        }
      }
    }
  }

  @override
  Future<void> restoreAll(List<Checklist> checklists) async {
    for (final checklist in checklists) {
      if (!checklist.hasActiveReminders) {
        continue;
      }
      try {
        await replace(
          checklist.copyWith(reminders: const <ChecklistReminder>[]),
          checklist,
          requestPermission: false,
        );
      } catch (_) {
        // Keep the saved setting so it can resume if OS permissions return.
      }
    }
  }

  Future<bool> _requestPermission() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final notificationsAllowed = await android
          ?.requestNotificationsPermission();
      if (notificationsAllowed == false) {
        return false;
      }
      return await android?.requestExactAlarmsPermission() ?? true;
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, sound: true) ??
          true;
    }

    return await _plugin
            .resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true) ??
        true;
  }

  Future<bool> _hasPermission() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final notificationsAllowed = await android?.areNotificationsEnabled();
      final exactAllowed = await android?.canScheduleExactNotifications();
      return notificationsAllowed != false && exactAllowed != false;
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final permissions = await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.checkPermissions();
      return permissions?.isEnabled ?? true;
    }

    final permissions = await _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >()
        ?.checkPermissions();
    return permissions?.isEnabled ?? true;
  }

  DateTimeComponents? _componentsFor(ReminderRepeat repeat) {
    return switch (repeat) {
      ReminderRepeat.none => null,
      ReminderRepeat.daily => DateTimeComponents.time,
      ReminderRepeat.weekly => DateTimeComponents.dayOfWeekAndTime,
      ReminderRepeat.monthly => DateTimeComponents.dayOfMonthAndTime,
      ReminderRepeat.yearly => DateTimeComponents.dateAndTime,
    };
  }

  int _notificationId(
    String checklistId,
    String reminderId, [
    String? occurrenceKey,
  ]) {
    var hash = 0x811c9dc5;
    final source = occurrenceKey == null
        ? '$checklistId:$reminderId'
        : '$checklistId:$reminderId:$occurrenceKey';
    for (final codeUnit in source.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }
}

List<({String? notificationKey, DateTime scheduledAt})> nextReminderOccurrences(
  ChecklistReminder reminder,
  DateTime now,
) {
  DateTime atTime(DateTime date) =>
      DateTime(date.year, date.month, date.day, reminder.hour, reminder.minute);

  switch (reminder.repeat) {
    case ReminderRepeat.none:
      final scheduledAt = DateTime(
        reminder.date.year,
        reminder.date.month,
        reminder.date.day,
        reminder.hour,
        reminder.minute,
      );
      return scheduledAt.isAfter(now)
          ? [(notificationKey: null, scheduledAt: scheduledAt)]
          : const [];
    case ReminderRepeat.daily:
      final today = atTime(now);
      final scheduledAt = today.isAfter(now)
          ? today
          : DateTime(
              now.year,
              now.month,
              now.day + 1,
              reminder.hour,
              reminder.minute,
            );
      return [(notificationKey: null, scheduledAt: scheduledAt)];
    case ReminderRepeat.weekly:
      final weekdays = reminder.weekdays.toList()..sort();
      return [
        for (final weekday in weekdays)
          (
            notificationKey: 'weekday-$weekday',
            scheduledAt: _nextWeeklyOccurrence(reminder, weekday, now),
          ),
      ];
    case ReminderRepeat.monthly:
      for (var offset = 0; offset < 24; offset += 1) {
        final monthIndex = now.month - 1 + offset;
        final year = now.year + monthIndex ~/ 12;
        final month = monthIndex % 12 + 1;
        if (reminder.dayOfMonth > _daysInMonth(year, month)) {
          continue;
        }
        final candidate = DateTime(
          year,
          month,
          reminder.dayOfMonth,
          reminder.hour,
          reminder.minute,
        );
        if (candidate.isAfter(now)) {
          return [(notificationKey: null, scheduledAt: candidate)];
        }
      }
      throw StateError('Could not find the next monthly reminder.');
    case ReminderRepeat.yearly:
      for (var year = now.year; year <= now.year + 8; year += 1) {
        if (reminder.dayOfMonth > _daysInMonth(year, reminder.monthOfYear)) {
          continue;
        }
        final candidate = DateTime(
          year,
          reminder.monthOfYear,
          reminder.dayOfMonth,
          reminder.hour,
          reminder.minute,
        );
        if (candidate.isAfter(now)) {
          return [(notificationKey: null, scheduledAt: candidate)];
        }
      }
      throw StateError('Could not find the next yearly reminder.');
  }
}

DateTime nextReminderOccurrence(ChecklistReminder reminder, DateTime now) {
  final occurrences = nextReminderOccurrences(reminder, now);
  if (occurrences.isEmpty) {
    return reminder.scheduledAt;
  }
  return occurrences
      .map((occurrence) => occurrence.scheduledAt)
      .reduce((left, right) => left.isBefore(right) ? left : right);
}

DateTime _nextWeeklyOccurrence(
  ChecklistReminder reminder,
  int weekday,
  DateTime now,
) {
  final daysUntil = (weekday - now.weekday) % 7;
  var candidate = DateTime(
    now.year,
    now.month,
    now.day + daysUntil,
    reminder.hour,
    reminder.minute,
  );
  if (!candidate.isAfter(now)) {
    candidate = DateTime(
      candidate.year,
      candidate.month,
      candidate.day + 7,
      reminder.hour,
      reminder.minute,
    );
  }
  return candidate;
}

int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;
