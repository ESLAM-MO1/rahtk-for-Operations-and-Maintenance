import 'dart:convert';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'build_dio.dart';

final class SiteApi {
  SiteApi({Dio? dio}) : _dio = dio ?? buildDio(baseUrl: AppConfig.apiBaseUrl);

  final Dio _dio;

  Future<Map<String, dynamic>?> fetchBootstrap() async {
    try {
      final Response<dynamic> response = await _dio
          .get<dynamic>(
            '/bootstrap',
            options: Options(receiveTimeout: const Duration(seconds: 8)),
          )
          .timeout(const Duration(seconds: 10));
      return _asMap(response.data);
    } catch (_) {
      return null;
    }
  }

  Future<String?> submitQuote({
    required String name,
    required String phone,
    required String service,
    required String note,
  }) async {
    try {
      final Response<dynamic> response = await _dio
          .post<dynamic>(
            '/quote',
            data: <String, dynamic>{
              'contactName': name,
              'phone': phone,
              'service': service,
              'note': note,
            },
          )
          .timeout(const Duration(seconds: 12));
      final Map<String, dynamic>? body = _asMap(response.data);
      if (body == null || body['ok'] != true) {
        return null;
      }
      return body['number'] as String?;
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic>? _asMap(Object? data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is String) {
      try {
        final Object? decoded = jsonDecode(data);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}
