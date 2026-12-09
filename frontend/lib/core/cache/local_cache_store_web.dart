import 'dart:js_interop';

@JS('window.localStorage')
external _WebStorage? get _localStorage;

extension type _WebStorage(JSObject _) implements JSObject {
  external String? getItem(String key);
  external void setItem(String key, String value);
}

final Map<String, String> _memory = {};

Future<void> writeCacheString(String key, String value) async {
  _memory[key] = value;
  try {
    _localStorage?.setItem(key, value);
  } catch (_) {
    // Abaikan jika browser membatasi localStorage (mode incognito ketat)
  }
}

Future<String?> readCacheString(String key) async {
  if (_memory.containsKey(key)) return _memory[key];
  try {
    final raw = _localStorage?.getItem(key);
    if (raw != null) _memory[key] = raw;
    return raw;
  } catch (_) {
    return null;
  }
}
