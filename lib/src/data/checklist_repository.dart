import 'dart:convert';

import 'package:path_provider/path_provider.dart';

import '../models/checklist.dart';
import 'local_json_file.dart';

class ChecklistRepository {
  ChecklistRepository._({this.basePath, List<Checklist>? inMemoryChecklists})
    : _inMemoryChecklists = inMemoryChecklists;

  final String? basePath;
  bool _initialized = false;
  bool get initialized => _initialized;
  late final _file = LocalJsonFile<List<Checklist>>(
    '$basePath/checklists.json',
    (raw) {
      final list = (jsonDecode(raw) as List)
          .map((e) => Checklist.fromJson(e as Map<String, dynamic>))
          .toList();
      if (list.map((c) => c.id).toSet().length != list.length) {
        throw const FormatException('Duplicate checklist ID');
      }
      return list;
    },
  );
  List<Checklist>? _inMemoryChecklists;

  static Future<ChecklistRepository> create() async {
    final directory = await getApplicationDocumentsDirectory();
    return ChecklistRepository._(basePath: directory.path);
  }

  factory ChecklistRepository.forTesting(String path) {
    return ChecklistRepository._(basePath: path);
  }

  factory ChecklistRepository.inMemory([List<Checklist>? checklists]) {
    return ChecklistRepository._(
      inMemoryChecklists: checklists == null
          ? <Checklist>[]
          : List<Checklist>.from(checklists),
    ).._initialized = checklists != null;
  }

  Future<List<Checklist>> loadAll() async {
    if (_inMemoryChecklists != null) {
      return List<Checklist>.from(_inMemoryChecklists!);
    }

    final stored = await _file.read();
    _initialized = stored != null;
    return stored ?? <Checklist>[];
  }

  Future<void> saveAll(List<Checklist> checklists) async {
    if (_inMemoryChecklists != null) {
      _inMemoryChecklists = List.of(checklists);
    } else {
      await _file.write(jsonEncode(checklists.map((e) => e.toJson()).toList()));
    }
    _initialized = true;
  }
}
