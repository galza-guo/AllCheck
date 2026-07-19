import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/checklist.dart';
import '../models/checklist_item.dart';
import '../models/checklist_run.dart';
import 'cloud_checklist_store.dart';
import 'sync_metadata_repository.dart';

enum ChecklistSyncState { idle, syncing, synced, unavailable, error }

class ChecklistSyncCoordinator extends ChangeNotifier {
  ChecklistSyncCoordinator({
    required CloudChecklistStore cloudStore,
    required SyncMetadataRepository metadataRepository,
    DateTime Function()? clock,
  }) : _cloudStore = cloudStore,
       _metadataRepository = metadataRepository,
       _clock = clock ?? DateTime.now;

  static Future<ChecklistSyncCoordinator> create() async {
    return ChecklistSyncCoordinator(
      cloudStore: const MethodChannelCloudChecklistStore(),
      metadataRepository: await SyncMetadataRepository.create(),
    );
  }

  final CloudChecklistStore _cloudStore;
  final SyncMetadataRepository _metadataRepository;
  final DateTime Function() _clock;

  ChecklistSyncState _state = ChecklistSyncState.idle;
  CloudAccountStatus _accountStatus = CloudAccountStatus.unknown;
  DateTime? _lastSyncedAt;

  ChecklistSyncState get state => _state;
  CloudAccountStatus get accountStatus => _accountStatus;
  DateTime? get lastSyncedAt => _lastSyncedAt;

  Future<List<Checklist>> synchronize(
    List<Checklist> currentChecklists, {
    required bool freshInstall,
  }) async {
    _setState(ChecklistSyncState.syncing);
    final now = _clock().toUtc();

    try {
      final storedValue = await _metadataRepository.load();
      final storedEnvelope = storedValue == null
          ? null
          : ChecklistSyncEnvelope.fromJsonString(storedValue);
      final localEnvelope = storedEnvelope == null
          ? ChecklistSyncEnvelope.fromChecklists(currentChecklists, now)
          : storedEnvelope.captureLocalChanges(currentChecklists, now);

      // Persist local intent before contacting iCloud so offline edits can be
      // merged the next time the account and network are available.
      await _metadataRepository.save(localEnvelope.toJsonString());

      _accountStatus = await _cloudStore.accountStatus();
      if (_accountStatus != CloudAccountStatus.available) {
        _setState(ChecklistSyncState.unavailable);
        return currentChecklists;
      }

      final remoteValue = await _cloudStore.fetchLibrary();
      final remoteEnvelope = remoteValue == null
          ? null
          : ChecklistSyncEnvelope.fromJsonString(remoteValue);

      var mergedEnvelope = switch ((remoteEnvelope, storedEnvelope)) {
        (null, _) => localEnvelope,
        (final remote?, null) when freshInstall => remote,
        (final remote?, _) => localEnvelope.merge(remote),
      };

      if (remoteEnvelope == null ||
          mergedEnvelope.toJsonString() != remoteEnvelope.toJsonString()) {
        final saveResult = await _cloudStore.saveLibrary(
          mergedEnvelope.toJsonString(),
          expectedPayload: remoteEnvelope?.toJsonString(),
        );
        if (!saveResult.saved && saveResult.serverPayload != null) {
          final latestRemote = ChecklistSyncEnvelope.fromJsonString(
            saveResult.serverPayload!,
          );
          mergedEnvelope = mergedEnvelope.merge(latestRemote);
          await _cloudStore.saveLibrary(
            mergedEnvelope.toJsonString(),
            expectedPayload: latestRemote.toJsonString(),
          );
        }
      }

      await _metadataRepository.save(mergedEnvelope.toJsonString());
      _lastSyncedAt = _clock();
      _setState(ChecklistSyncState.synced);
      return mergedEnvelope.applyTo(currentChecklists, _clock());
    } catch (_) {
      _setState(ChecklistSyncState.error);
      return currentChecklists;
    }
  }

  void _setState(ChecklistSyncState nextState) {
    _state = nextState;
    notifyListeners();
  }
}

class ChecklistSyncEnvelope {
  ChecklistSyncEnvelope({
    required List<SyncedChecklistDefinition> checklists,
    required Map<String, DateTime> tombstones,
  }) : checklists = List<SyncedChecklistDefinition>.unmodifiable(checklists),
       tombstones = Map<String, DateTime>.unmodifiable(tombstones);

  static const schemaVersion = 1;

  final List<SyncedChecklistDefinition> checklists;
  final Map<String, DateTime> tombstones;

  factory ChecklistSyncEnvelope.fromChecklists(
    List<Checklist> checklists,
    DateTime updatedAt,
  ) {
    return ChecklistSyncEnvelope(
      checklists: [
        for (var index = 0; index < checklists.length; index += 1)
          SyncedChecklistDefinition.fromChecklist(
            checklists[index],
            position: index,
            updatedAt: updatedAt,
          ),
      ],
      tombstones: const <String, DateTime>{},
    );
  }

  factory ChecklistSyncEnvelope.fromJsonString(String value) {
    final decoded = jsonDecode(value);
    if (decoded is! Map<String, dynamic> ||
        decoded['schemaVersion'] != schemaVersion) {
      throw const FormatException('Unsupported checklist sync data.');
    }
    return ChecklistSyncEnvelope(
      checklists: (decoded['checklists'] as List<dynamic>)
          .map(
            (item) => SyncedChecklistDefinition.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
      tombstones: (decoded['tombstones'] as Map<String, dynamic>? ?? {}).map(
        (id, deletedAt) =>
            MapEntry(id, DateTime.parse(deletedAt as String).toUtc()),
      ),
    );
  }

  String toJsonString() {
    final orderedChecklists = List<SyncedChecklistDefinition>.from(checklists)
      ..sort(_compareDefinitions);
    final orderedTombstoneIds = tombstones.keys.toList()..sort();
    return jsonEncode(<String, dynamic>{
      'schemaVersion': schemaVersion,
      'checklists': [
        for (final checklist in orderedChecklists) checklist.toJson(),
      ],
      'tombstones': <String, String>{
        for (final id in orderedTombstoneIds)
          id: tombstones[id]!.toUtc().toIso8601String(),
      },
    });
  }

  ChecklistSyncEnvelope captureLocalChanges(
    List<Checklist> currentChecklists,
    DateTime changedAt,
  ) {
    final previousById = {for (final item in checklists) item.id: item};
    final currentIds = currentChecklists.map((item) => item.id).toSet();
    final nextTombstones = Map<String, DateTime>.from(tombstones);
    final nextDefinitions = <SyncedChecklistDefinition>[];

    for (var index = 0; index < currentChecklists.length; index += 1) {
      final checklist = currentChecklists[index];
      final previous = previousById[checklist.id];
      final unchanged =
          previous != null && previous.matches(checklist, position: index);
      nextDefinitions.add(
        SyncedChecklistDefinition.fromChecklist(
          checklist,
          position: index,
          updatedAt: unchanged ? previous.updatedAt : changedAt,
        ),
      );
      if (!unchanged) {
        nextTombstones.remove(checklist.id);
      }
    }

    for (final previous in checklists) {
      if (!currentIds.contains(previous.id)) {
        nextTombstones[previous.id] = changedAt;
      }
    }

    return ChecklistSyncEnvelope(
      checklists: nextDefinitions,
      tombstones: nextTombstones,
    );
  }

  ChecklistSyncEnvelope merge(ChecklistSyncEnvelope other) {
    final localById = {for (final item in checklists) item.id: item};
    final remoteById = {for (final item in other.checklists) item.id: item};
    final allIds = <String>{
      ...localById.keys,
      ...remoteById.keys,
      ...tombstones.keys,
      ...other.tombstones.keys,
    };
    final mergedDefinitions = <SyncedChecklistDefinition>[];
    final mergedTombstones = <String, DateTime>{};

    for (final id in allIds) {
      final events = <_SyncEvent>[
        if (localById[id] case final definition?)
          _SyncEvent.definition(definition),
        if (remoteById[id] case final definition?)
          _SyncEvent.definition(definition),
        if (tombstones[id] case final deletedAt?)
          _SyncEvent.tombstone(id, deletedAt),
        if (other.tombstones[id] case final deletedAt?)
          _SyncEvent.tombstone(id, deletedAt),
      ]..sort(_compareEvents);
      final winner = events.last;
      if (winner.definition case final definition?) {
        mergedDefinitions.add(definition);
      } else {
        mergedTombstones[id] = winner.changedAt;
      }
    }

    mergedDefinitions.sort(_compareDefinitions);
    return ChecklistSyncEnvelope(
      checklists: mergedDefinitions,
      tombstones: mergedTombstones,
    );
  }

  List<Checklist> applyTo(List<Checklist> local, DateTime now) {
    final localById = {for (final checklist in local) checklist.id: checklist};
    final definitions = List<SyncedChecklistDefinition>.from(checklists)
      ..sort(_compareDefinitions);
    return [
      for (final definition in definitions)
        definition.applyTo(localById[definition.id], now),
    ];
  }
}

class SyncedChecklistDefinition {
  SyncedChecklistDefinition({
    required this.id,
    required this.title,
    required this.actionLabel,
    required List<ChecklistItem> items,
    required this.position,
    required this.updatedAt,
  }) : items = List<ChecklistItem>.unmodifiable(items);

  final String id;
  final String title;
  final String actionLabel;
  final List<ChecklistItem> items;
  final int position;
  final DateTime updatedAt;

  factory SyncedChecklistDefinition.fromChecklist(
    Checklist checklist, {
    required int position,
    required DateTime updatedAt,
  }) {
    return SyncedChecklistDefinition(
      id: checklist.id,
      title: checklist.title,
      actionLabel: checklist.actionLabel,
      items: checklist.items,
      position: position,
      updatedAt: updatedAt.toUtc(),
    );
  }

  factory SyncedChecklistDefinition.fromJson(Map<String, dynamic> json) {
    return SyncedChecklistDefinition(
      id: json['id'] as String,
      title: json['title'] as String,
      actionLabel: json['actionLabel'] as String,
      items: (json['items'] as List<dynamic>)
          .map((item) => ChecklistItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      position: json['position'] as int,
      updatedAt: DateTime.parse(json['updatedAt'] as String).toUtc(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'actionLabel': actionLabel,
    'items': items.map((item) => item.toJson()).toList(),
    'position': position,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  bool matches(Checklist checklist, {required int position}) {
    if (id != checklist.id ||
        title != checklist.title ||
        actionLabel != checklist.actionLabel ||
        this.position != position ||
        items.length != checklist.items.length) {
      return false;
    }
    for (var index = 0; index < items.length; index += 1) {
      if (items[index].id != checklist.items[index].id ||
          items[index].label != checklist.items[index].label) {
        return false;
      }
    }
    return true;
  }

  Checklist applyTo(Checklist? local, DateTime now) {
    if (local == null) {
      return Checklist(
        id: id,
        title: title,
        actionLabel: actionLabel,
        items: items,
        run: ChecklistRun(checkedItemIds: <String>{}, updatedAt: now),
      );
    }

    final checkedLabels = <String, int>{};
    for (final item in local.items) {
      if (local.run.checkedItemIds.contains(item.id)) {
        checkedLabels.update(
          item.label,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }
    }
    final nextCheckedIds = <String>{};
    for (final item in items) {
      final remaining = checkedLabels[item.label] ?? 0;
      if (remaining > 0) {
        nextCheckedIds.add(item.id);
        checkedLabels[item.label] = remaining - 1;
      }
    }

    return local.copyWith(
      title: title,
      actionLabel: actionLabel,
      items: items,
      run: ChecklistRun(
        checkedItemIds: nextCheckedIds,
        updatedAt: local.run.updatedAt,
        completedAt: local.run.completedAt,
      ),
    );
  }
}

class _SyncEvent {
  const _SyncEvent._({
    required this.id,
    required this.changedAt,
    this.definition,
  });

  factory _SyncEvent.definition(SyncedChecklistDefinition definition) {
    return _SyncEvent._(
      id: definition.id,
      changedAt: definition.updatedAt,
      definition: definition,
    );
  }

  factory _SyncEvent.tombstone(String id, DateTime deletedAt) {
    return _SyncEvent._(id: id, changedAt: deletedAt);
  }

  final String id;
  final DateTime changedAt;
  final SyncedChecklistDefinition? definition;
}

int _compareDefinitions(
  SyncedChecklistDefinition left,
  SyncedChecklistDefinition right,
) {
  final position = left.position.compareTo(right.position);
  return position != 0 ? position : left.id.compareTo(right.id);
}

int _compareEvents(_SyncEvent left, _SyncEvent right) {
  final changedAt = left.changedAt.compareTo(right.changedAt);
  if (changedAt != 0) {
    return changedAt;
  }
  // Deletion wins an exact timestamp tie, avoiding accidental resurrection.
  final leftIsDeletion = left.definition == null;
  final rightIsDeletion = right.definition == null;
  if (leftIsDeletion != rightIsDeletion) {
    return leftIsDeletion ? 1 : -1;
  }
  return left.id.compareTo(right.id);
}
