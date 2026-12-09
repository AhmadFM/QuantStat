import 'package:flutter/foundation.dart';

class ApiConstants {
  // Injected at build time via: flutter build --dart-define=API_BASE_URL=https://...
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  // Injected at build time via: flutter build --dart-define=API_KEY=...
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

  /// Root URL server (tanpa /api/v1) untuk probe /health saat warmup di CoverScreen.
  static String get healthUrl {
    final cleaned = baseUrl.replaceFirst(RegExp(r'/+$'), '');
    if (cleaned.endsWith('/api/v1')) {
      return '${cleaned.substring(0, cleaned.length - 7)}/health';
    }
    return '$cleaned/health';
  }

  static String get apiKey => _envApiKey;

  static const String banksEndpoint = '/banks';
  static const String sectorOverviewEndpoint = '/banks/overview';
  static String marketQuoteEndpoint(String ticker) => '/market/quote/$ticker';
  static String profilerEndpoint(String ticker) => '/profiler/$ticker';
  static const String riskSimulateEndpoint = '/risk/simulate';
}
