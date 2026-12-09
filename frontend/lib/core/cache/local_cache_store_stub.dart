final Map<String, String> _memory = {};

Future<void> writeCacheString(String key, String value) async {
  _memory[key] = value;
}

Future<String?> readCacheString(String key) async {
  return _memory[key];
}
