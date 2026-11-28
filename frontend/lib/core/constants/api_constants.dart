import 'package:flutter/foundation.dart';

class ApiConstants {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Uses `API_BASE_URL` when supplied via `--dart-define`, otherwise picks
  /// Android emulator host (`10.0.2.2`) on Android and `127.0.0.1` elsewhere.
  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/v1';
    }
    return 'http://127.0.0.1:8000/api/v1';
  }

  static String profilerEndpoint(String ticker) => '/profiler/$ticker';
  static const String riskSimulateEndpoint = '/risk/simulate';
}
