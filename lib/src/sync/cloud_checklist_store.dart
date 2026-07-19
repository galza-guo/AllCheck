import 'package:flutter/services.dart';

enum CloudAccountStatus {
  available,
  noAccount,
  restricted,
  temporarilyUnavailable,
  unsupported,
  unknown,
}

class CloudSaveResult {
  const CloudSaveResult({required this.saved, this.serverPayload});

  final bool saved;
  final String? serverPayload;
}

abstract class CloudChecklistStore {
  Future<CloudAccountStatus> accountStatus();

  Future<String?> fetchLibrary();

  Future<CloudSaveResult> saveLibrary(
    String payload, {
    String? expectedPayload,
  });
}

class MethodChannelCloudChecklistStore implements CloudChecklistStore {
  const MethodChannelCloudChecklistStore();

  static const _channel = MethodChannel('allcheck/cloudkit_sync');

  @override
  Future<CloudAccountStatus> accountStatus() async {
    try {
      final value = await _channel.invokeMethod<String>('accountStatus');
      return CloudAccountStatus.values.firstWhere(
        (candidate) => candidate.name == value,
        orElse: () => CloudAccountStatus.unknown,
      );
    } on MissingPluginException {
      return CloudAccountStatus.unsupported;
    }
  }

  @override
  Future<String?> fetchLibrary() async {
    return _channel.invokeMethod<String>('fetchLibrary');
  }

  @override
  Future<CloudSaveResult> saveLibrary(
    String payload, {
    String? expectedPayload,
  }) async {
    final value = await _channel.invokeMapMethod<String, dynamic>(
      'saveLibrary',
      <String, dynamic>{
        'payload': payload,
        'expectedPayload': ?expectedPayload,
      },
    );
    return CloudSaveResult(
      saved: value?['saved'] as bool? ?? false,
      serverPayload: value?['serverPayload'] as String?,
    );
  }
}
