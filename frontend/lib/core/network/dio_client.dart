import 'package:dio/dio.dart';
import '../constants/api_constants.dart';

class DioClient {
  final Dio dio;

  DioClient()
      : dio = Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 20),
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
        return 'Gagal terhubung ke server FastAPI. Pastikan uvicorn aktif di port 8000.';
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
