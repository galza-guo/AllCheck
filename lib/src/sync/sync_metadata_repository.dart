import 'dart:io';

import 'package:path_provider/path_provider.dart';

class SyncMetadataRepository {
  SyncMetadataRepository._({this.basePath, this.inMemoryValue});

  final String? basePath;
  String? inMemoryValue;

  static Future<SyncMetadataRepository> create() async {
    final directory = await getApplicationDocumentsDirectory();
    return SyncMetadataRepository._(basePath: directory.path);
  }

  factory SyncMetadataRepository.forTesting(String path) {
    return SyncMetadataRepository._(basePath: path);
  }

  factory SyncMetadataRepository.inMemory([String? value]) {
    return SyncMetadataRepository._(inMemoryValue: value, basePath: 'memory');
  }

  Future<String?> load() async {
    if (basePath == 'memory') {
      return inMemoryValue;
    }

    final file = _storageFile();
    if (!await file.exists()) {
      return null;
    }
    return file.readAsString();
  }

  Future<void> save(String value) async {
    if (basePath == 'memory') {
      inMemoryValue = value;
      return;
    }
    await _storageFile().writeAsString(value);
  }

  File _storageFile() {
    final targetPath = basePath;
    if (targetPath == null) {
      throw StateError('A repository base path is required for sync metadata.');
    }
    return File('$targetPath/checklist_sync_metadata.json');
  }
}
