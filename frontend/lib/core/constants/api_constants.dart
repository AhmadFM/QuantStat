import 'package:flutter/foundation.dart';

class ApiConstants {
  // Injected at build time via: flutter build --dart-define=API_BASE_URL=https://...
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  // Injected at build time via: flutter build --dart-define=API_KEY=...
  // Default ke dev fallback key agar local development tidak butuh konfigurasi tambahan.
  static const String _envApiKey = String.fromEnvironment(
    'API_KEY',
    defaultValue: 'dev-insecure-key-change-me',
  );

  /// Production URL diinjeksi lewat --dart-define=API_BASE_URL saat build.
  /// Fallback: Android emulator → 10.0.2.2, lainnya → 127.0.0.1.
  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/v1';
    }
    return 'http://127.0.0.1:8000/api/v1';
  }

  /// API key yang dikirim sebagai header X-API-Key pada setiap request.
  static String get apiKey => _envApiKey;

  static String profilerEndpoint(String ticker) => '/profiler/$ticker';
  static const String riskSimulateEndpoint = '/risk/simulate';
}
