import 'package:dio/dio.dart';
import '../constants/api_constants.dart';

class DioClient {
  final Dio dio;

  DioClient()
      : dio = Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: const Duration(seconds: 60),
            receiveTimeout: const Duration(seconds: 60),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              // X-API-Key dikirim otomatis ke setiap request (injeksi lewat dart-define)
              'X-API-Key': ApiConstants.apiKey,
            },
          ),
        );

  String parseError(Object error) {
    if (error is DioException) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.connectionError) {
        return 'Gagal terhubung ke server API. Jika baru pertama kali diakses, server Render mungkin sedang bangun (cold start ±30-50 detik); silakan coba lagi.';
      }
      final data = error.response?.data;
      if (data is Map<String, dynamic> && data.containsKey('detail')) {
        final detail = data['detail'];
        if (detail is List && detail.isNotEmpty) {
          return detail
              .map((e) => e is Map && e['msg'] != null ? e['msg'].toString() : e.toString())
              .join('; ');
        }
        return detail.toString();
      }
      return 'Server error (${error.response?.statusCode ?? 'unknown'})';
    }
    return error.toString();
  }
}
