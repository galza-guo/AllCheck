import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../state/app_state.dart';

class WatchConnectivityBridge {
  WatchConnectivityBridge({required AppState appState}) : _appState = appState;

  static const _channel = MethodChannel('allcheck/watch_connectivity');

  final AppState _appState;
  String? _lastPublishedSnapshot;
  bool _publishScheduled = false;

  Future<void> initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }

    _channel.setMethodCallHandler(_handleNativeCall);
    _appState.addListener(_schedulePublish);
    try {
      await _channel.invokeMethod<void>('activate');
      await publishSnapshot(force: true);
    } on PlatformException {
      // The iPhone app remains fully usable if Watch Connectivity is absent.
    } on MissingPluginException {
      // This is expected in tests and builds without the native watch bridge.
    }
  }

  Future<Map<String, Object?>> _handleNativeCall(MethodCall call) async {
    final arguments = Map<String, Object?>.from(
      call.arguments as Map<dynamic, dynamic>? ?? const <dynamic, dynamic>{},
    );
    var applied = true;
    final runId = arguments['runId'] as String?;
    final changedAt = DateTime.tryParse(
      arguments['changedAt'] as String? ?? '',
    );

    switch (call.method) {
      case 'setItemChecked':
        applied =
            changedAt != null &&
            runId != null &&
            !_appState.isPracticing &&
            await _appState.setItemChecked(
              arguments['checklistId'] as String? ?? '',
              arguments['itemId'] as String? ?? '',
              arguments['isChecked'] as bool? ?? false,
              changedAt: changedAt,
              runId: runId,
              rejectStaleChange: true,
            );
      case 'refresh':
        await _appState.syncNow();
      case 'resetChecklist':
        applied =
            changedAt != null &&
            runId != null &&
            !_appState.isPracticing &&
            await _appState.resetChecklistFromWatch(
              arguments['checklistId'] as String? ?? '',
              changedAt: changedAt,
              runId: runId,
              nextRunId: arguments['nextRunId'] as String?,
            );
      default:
        applied = false;
    }

    final snapshot = _buildSnapshot();

    return <String, Object?>{
      'applied': applied,
      'operationId': arguments['operationId'],
      'snapshot': snapshot,
    };
  }

  void _schedulePublish() {
    if (_publishScheduled) {
      return;
    }
    _publishScheduled = true;
    scheduleMicrotask(() async {
      _publishScheduled = false;
      await publishSnapshot();
    });
  }

  Future<void> publishSnapshot({bool force = false}) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    await _publish(_buildSnapshot(), force: force);
  }

  Future<void> _publish(
    Map<String, Object?> snapshot, {
    required bool force,
  }) async {
    final fingerprint = jsonEncode(snapshot);
    if (!force && fingerprint == _lastPublishedSnapshot) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('publishSnapshot', <String, Object?>{
        'snapshot': snapshot,
      });
      _lastPublishedSnapshot = fingerprint;
    } on PlatformException {
      // A later state change or app launch will retry the latest snapshot.
    } on MissingPluginException {
      // This is expected in tests and builds without the native watch bridge.
    }
  }

  Map<String, Object?> _buildSnapshot() {
    final requestedLocale =
        _appState.locale ?? PlatformDispatcher.instance.locale;
    final l10n = resolveAppLocalizations(requestedLocale);
    return <String, Object?>{
      'schemaVersion': 2,
      'locale': l10n.localeName,
      'appName': l10n.appName,
      'requiresPhoneSetup': false,
      'checklists': <Map<String, Object?>>[
        for (final checklist in _appState.deviceLibrary)
          <String, Object?>{
            'id': checklist.id,
            'runId': checklist.run.id,
            'title': checklist.runTitle,
            'actionLabel': checklist.runAction,
            'readyMessage': checklist.runAction.isEmpty
                ? l10n.ready
                : l10n.readyTo(checklist.runAction),
            'nextTitle': checklist.title,
            'nextActionLabel': checklist.actionLabel,
            'nextReadyMessage': checklist.actionLabel.isEmpty
                ? l10n.ready
                : l10n.readyTo(checklist.actionLabel),
            'nextItems': [
              for (final item in checklist.items)
                {'id': item.id, 'label': item.label, 'isChecked': false},
            ],
            'checkedCount': checklist.checkedCount,
            'totalCount': checklist.runItems.length,
            'isReady': checklist.isReady,
            'updatedAt': checklist.run.updatedAt.toUtc().toIso8601String(),
            'items': <Map<String, Object?>>[
              for (final item in checklist.runItems)
                <String, Object?>{
                  'id': item.id,
                  'label': item.label,
                  'isChecked': checklist.run.checkedItemIds.contains(item.id),
                },
            ],
          },
      ],
    };
  }
}
