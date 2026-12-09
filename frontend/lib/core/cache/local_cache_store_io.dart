import 'dart:io';

final Map<String, String> _memory = {};

File _fileFor(String key) {
  final safeKey = key.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_');
  return File('${Directory.systemTemp.path}${Platform.pathSeparator}quantstat_$safeKey.json');
}

Future<void> writeCacheString(String key, String value) async {
  _memory[key] = value;
  try {
    await _fileFor(key).writeAsString(value, flush: true);
  } catch (_) {
    // Tetap gunakan cache memori jika sistem file sedang read-only
  }
}

Future<String?> readCacheString(String key) async {
  if (_memory.containsKey(key)) return _memory[key];
  try {
    final file = _fileFor(key);
    if (await file.exists()) {
      final raw = await file.readAsString();
      _memory[key] = raw;
      return raw;
    }
  } catch (_) {
    return null;
  }
  return null;
}
