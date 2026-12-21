import 'dart:convert';
import '../data/local_json_file.dart';

import 'package:path_provider/path_provider.dart';

class SyncMetadataRepository {
  SyncMetadataRepository._({this.basePath, this.inMemoryValue});

  final String? basePath;
  String? inMemoryValue;
  late final _file = LocalJsonFile<String>(
    '$basePath/checklist_sync_metadata.json',
    (raw) {
      if (jsonDecode(raw) is! Map) {
        throw const FormatException('Invalid sync data');
      }
      return raw;
    },
  );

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

    return _file.read();
  }

  Future<void> save(String value) async {
    if (basePath == 'memory') {
      inMemoryValue = value;
      return;
    }
    await _file.write(value);
  }
}
