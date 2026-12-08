import 'dart:convert';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../session/session_store.dart';
import 'build_dio.dart';

final class CartLine {
  const CartLine({
    required this.variantId,
    required this.nameAr,
    required this.qty,
    required this.unitPrice,
  });

  final String variantId;
  final String nameAr;
  final int qty;
  final int unitPrice;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'variantId': variantId,
    'nameAr': nameAr,
    'qty': qty,
    'unitPrice': unitPrice,
  };
}

final class SiteApi {
  SiteApi({Dio? dio}) : _dio = dio ?? buildDio(baseUrl: AppConfig.apiBaseUrl);

  final Dio _dio;

  Options get _authOptions => Options(
    headers: <String, dynamic>{
      if (SessionStore.isLoggedIn)
        'Authorization': 'Bearer ${SessionStore.token}',
    },
  );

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

  Future<Map<String, dynamic>?> authenticate({
    required String action,
    required String email,
    required String password,
    String? name,
    String? phone,
  }) async {
    try {
      final Response<dynamic> response = await _dio
          .post<dynamic>(
            '/auth',
            data: <String, dynamic>{
              'action': action,
              'email': email,
              'password': password,
              if (name != null) 'name': name,
              if (phone != null) 'phone': phone,
            },
          )
          .timeout(const Duration(seconds: 12));
      return _asMap(response.data);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchAccount() async {
    try {
      final Response<dynamic> response = await _dio
          .get<dynamic>('/account', options: _authOptions)
          .timeout(const Duration(seconds: 12));
      return _asMap(response.data);
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchProducts({
    String? query,
    String? category,
  }) async {
    try {
      final Response<dynamic> response = await _dio
          .get<dynamic>(
            '/products',
            queryParameters: <String, dynamic>{
              if (query != null && query.isNotEmpty) 'q': query,
              if (category != null && category.isNotEmpty) 'category': category,
            },
          )
          .timeout(const Duration(seconds: 12));
      final Map<String, dynamic>? body = _asMap(response.data);
      if (body == null) {
        return <Map<String, dynamic>>[];
      }
      return _asMaps(body['products']);
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  Future<String?> createOrder({
    required List<CartLine> lines,
    required String address,
    String? note,
  }) async {
    try {
      final Response<dynamic> response = await _dio
          .post<dynamic>(
            '/orders',
            data: <String, dynamic>{
              'lines': lines.map((CartLine line) => line.toJson()).toList(),
              'address': address,
              'note': note ?? '',
              'paymentMethod': 'cod',
            },
            options: _authOptions,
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

  Future<List<Map<String, dynamic>>> fetchMessages() async {
    try {
      final Response<dynamic> response = await _dio
          .get<dynamic>('/chat', options: _authOptions)
          .timeout(const Duration(seconds: 12));
      final Map<String, dynamic>? body = _asMap(response.data);
      if (body == null || body['ok'] != true) {
        return <Map<String, dynamic>>[];
      }
      return _asMaps(body['messages']);
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  Future<bool> sendMessage(String text) async {
    try {
      final Response<dynamic> response = await _dio
          .post<dynamic>(
            '/chat',
            data: <String, dynamic>{'body': text},
            options: _authOptions,
          )
          .timeout(const Duration(seconds: 12));
      final Map<String, dynamic>? body = _asMap(response.data);
      return body != null && body['ok'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> sendLead({
    required String name,
    required String phone,
    required String message,
    required String source,
  }) async {
    try {
      final Response<dynamic> response = await _dio
          .post<dynamic>(
            '/leads',
            data: <String, dynamic>{
              'name': name,
              'phone': phone,
              'message': message,
              'source': source,
            },
          )
          .timeout(const Duration(seconds: 12));
      final Map<String, dynamic>? body = _asMap(response.data);
      return body != null && body['ok'] == true;
    } catch (_) {
      return false;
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

  List<Map<String, dynamic>> _asMaps(Object? data) {
    if (data is! List<Object?>) {
      return <Map<String, dynamic>>[];
    }
    return data.whereType<Map<String, dynamic>>().toList(growable: false);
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
