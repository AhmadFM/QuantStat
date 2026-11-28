class ApiConstants {
  // 127.0.0.1 bekerja langsung untuk Windows Desktop & Chrome Web
  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';

  static String profilerEndpoint(String ticker) => '/profiler/$ticker';
  static const String riskSimulateEndpoint = '/risk/simulate';
}