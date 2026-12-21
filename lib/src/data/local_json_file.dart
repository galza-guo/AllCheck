import 'dart:io';

/// One writer per file. Keep a verified previous generation and replace the
/// live file only after the new contents have been flushed and decoded.
class LocalJsonFile<T> {
  LocalJsonFile(String path, this.decode) : file = File(path);
  final File file;
  final T Function(String) decode;
  File get backup => File('${file.path}.bak');
  Future<void> _tail = Future.value();

  Future<T?> read() async {
    await _tail;
    if (await file.exists()) {
      try {
        return decode(await file.readAsString());
      } catch (_) {
        if (!await backup.exists()) rethrow;
      }
    }
    if (!await backup.exists()) return null;
    final contents = await backup.readAsString();
    final value = decode(contents);
    await _replace(file, contents);
    return value;
  }

  Future<void> write(String contents) {
    final task = _tail.then((_) async {
      if (await file.exists()) {
        final previous = await file.readAsString();
        if (previous == contents) return;
        await _replace(backup, previous);
      } else {
        await _replace(backup, contents);
      }
      await _replace(file, contents);
    });
    _tail = task.catchError((Object _) {});
    return task;
  }

  Future<void> _replace(File target, String contents) async {
    final tmp = File('${target.path}.tmp');
    await tmp.writeAsString(contents, flush: true);
    decode(await tmp.readAsString());
    await tmp.rename(target.path);
  }
}
