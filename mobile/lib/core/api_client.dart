import "package:dio/dio.dart";
import "package:flutter/foundation.dart";

class ApiClient {
  ApiClient({String? baseUrl})
      : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? _defaultBaseUrl(),
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 12)
          )
        );

  final Dio _dio;

  static String _defaultBaseUrl() {
    if (kIsWeb) return "http://localhost:4000/api";
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return "http://10.0.2.2:4000/api";
      default:
        return "http://localhost:4000/api";
    }
  }

  Future<Map<String, dynamic>> getDeprem() async {
    final res = await _dio.get("/deprem");
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> getHava(String sehir) async {
    final res = await _dio.get("/hava", queryParameters: {"sehir": sehir});
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> getAqi() async {
    final res = await _dio.get("/kalite");
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> getNamaz(String sehir) async {
    final res = await _dio.get("/namaz", queryParameters: {"sehir": sehir});
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> getDoviz() async {
    final res = await _dio.get("/doviz");
    return Map<String, dynamic>.from(res.data as Map);
  }
}
