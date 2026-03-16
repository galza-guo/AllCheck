import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/checklist.dart';

class ChecklistRepository {
  ChecklistRepository._({
    this.basePath,
    List<Checklist>? inMemoryChecklists,
  }) : _inMemoryChecklists = inMemoryChecklists;

  final String? basePath;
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
    );
  }

  Future<List<Checklist>> loadAll() async {
    if (_inMemoryChecklists != null) {
      return List<Checklist>.from(_inMemoryChecklists!);
    }

    final file = await _storageFile();
    if (!await file.exists()) {
      return <Checklist>[];
    }

    final decoded = jsonDecode(await file.readAsString()) as List<dynamic>;
    return decoded
        .map((item) => Checklist.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAll(List<Checklist> checklists) async {
    if (_inMemoryChecklists != null) {
      _inMemoryChecklists = List<Checklist>.from(checklists);
      return;
    }

    final file = await _storageFile();
    await file.writeAsString(
      jsonEncode(
        checklists.map((checklist) => checklist.toJson()).toList(),
      ),
    );
  }

  Future<File> _storageFile() async {
    final targetPath = basePath;
    if (targetPath == null) {
      throw StateError('A repository base path is required for disk storage.');
    }

    return File('$targetPath/checklists.json');
  }
}
