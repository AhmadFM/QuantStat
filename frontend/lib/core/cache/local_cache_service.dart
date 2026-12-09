import 'dart:convert';

import 'local_cache_store_stub.dart'
    if (dart.library.js_interop) 'local_cache_store_web.dart'
    if (dart.library.io) 'local_cache_store_io.dart' as store;

/// Cache lokal ringan tanpa dependensi eksternal:
/// - Android / Desktop: file JSON di app cache directory (dart:io)
/// - Web: browser localStorage (package:web)
class LocalCacheService {
  static const String _banksKey = 'quantstat_cache_banks_v1';
  static String _overviewKey(String period) => 'quantstat_cache_overview_${period}_v1';
  static String _profilerKey(String ticker, String period) =>
      'quantstat_cache_profiler_${ticker}_${period}_v1';

  Future<void> saveJson(String key, Map<String, dynamic> data) async {
    try {
      await store.writeCacheString(key, jsonEncode(data));
    } catch (_) {
      // Abaikan error storage agar tidak mengganggu alur utama aplikasi
    }
  }

  Future<Map<String, dynamic>?> readJson(String key) async {
    try {
      final raw = await store.readCacheString(key);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> saveBanks(Map<String, dynamic> json) => saveJson(_banksKey, json);
  Future<Map<String, dynamic>?> readBanks() => readJson(_banksKey);

  Future<void> saveSectorOverview(String period, Map<String, dynamic> json) =>
      saveJson(_overviewKey(period), json);
  Future<Map<String, dynamic>?> readSectorOverview(String period) =>
      readJson(_overviewKey(period));

  Future<void> saveProfiler(String ticker, String period, Map<String, dynamic> json) =>
      saveJson(_profilerKey(ticker, period), json);
  Future<Map<String, dynamic>?> readProfiler(String ticker, String period) =>
      readJson(_profilerKey(ticker, period));
}
