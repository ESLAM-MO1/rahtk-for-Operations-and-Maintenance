import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../error/app_failure.dart';
import '../error/failure_mapper.dart';
import '../models/catalog.dart';
import '../session/session_store.dart';
import 'build_dio.dart';

final class SiteApi {
  SiteApi({Dio? dio}) : _dio = dio ?? buildDio(baseUrl: AppConfig.apiBaseUrl);

  final Dio _dio;
  final FailureMapper _failureMapper = const FailureMapper();

  Options get _authOptions => Options(
    headers: <String, dynamic>{
      if (SessionStore.isLoggedIn)
        'Authorization': 'Bearer ${SessionStore.token}',
    },
  );

  Future<Bootstrap> fetchBootstrap() async {
    return _guard(() async {
      final Response<dynamic> response = await _dio.get<dynamic>('/bootstrap');
      return Bootstrap.fromJson(_map(response.data));
    });
  }

  Future<List<SiteProduct>> fetchProducts({
    String? query,
    String? category,
  }) async {
    return _guard(() async {
      final Response<dynamic> response = await _dio.get<dynamic>(
        '/products',
        queryParameters: <String, dynamic>{
          if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
          if (category != null && category.trim().isNotEmpty)
            'category': category.trim(),
        },
      );
      final Map<String, dynamic> body = _map(response.data);
      return ((body['products'] as List<Object?>?) ?? const <Object?>[])
          .whereType<Map<String, dynamic>>()
          .map(SiteProduct.fromJson)
          .toList(growable: false);
    });
  }

  Future<AuthSession> authenticate({
    required String action,
    required String email,
    required String password,
    String? name,
    String? phone,
    String? companyName,
    String? companyType,
    String? taxNumber,
  }) async {
    return _guard(() async {
      final Response<dynamic> response = await _dio.post<dynamic>(
        '/auth',
        data: <String, dynamic>{
          'action': action,
          'email': email,
          'password': password,
          if (name != null) 'name': name,
          if (phone != null) 'phone': phone,
          if (companyName != null) 'companyName': companyName,
          if (companyType != null) 'companyType': companyType,
          if (taxNumber != null) 'taxNumber': taxNumber,
        },
      );
      final Map<String, dynamic> body = _map(response.data);
      return AuthSession(
        token: (body['token'] ?? '').toString(),
        user: AccountUser.fromJson(_map(body['user'])),
      );
    });
  }

  Future<AuthSession> authenticateWithGoogle(String idToken) async {
    return _guard(() async {
      final Response<dynamic> response = await _dio.post<dynamic>(
        '/auth/google',
        data: <String, dynamic>{'idToken': idToken},
      );
      final Map<String, dynamic> body = _map(response.data);
      return AuthSession(
        token: (body['token'] ?? '').toString(),
        user: AccountUser.fromJson(_map(body['user'])),
      );
    });
  }

  Future<AccountData> fetchAccount() async {
    return _guard(() async {
      final Response<dynamic> response = await _dio.get<dynamic>(
        '/account',
        options: _authOptions,
      );
      return AccountData.fromJson(_map(response.data));
    });
  }

  Future<void> updateAvatar(String dataUrl) async {
    await _guard(() async {
      await _dio.patch<dynamic>(
        '/account',
        data: <String, dynamic>{'avatarUrl': dataUrl},
        options: _authOptions,
      );
    });
  }

  Future<String> createOrder({
    required List<Map<String, dynamic>> lines,
    required String address,
    String note = '',
    String paymentMethod = 'cod',
  }) async {
    return _guard(() async {
      final Response<dynamic> response = await _dio.post<dynamic>(
        '/orders',
        data: <String, dynamic>{
          'lines': lines,
          'address': address,
          'note': note,
          'paymentMethod': paymentMethod,
        },
        options: _authOptions,
      );
      final Map<String, dynamic> body = _map(response.data);
      return (body['number'] ?? '').toString();
    });
  }

  Future<List<ChatMessage>> fetchMessages() async {
    return _guard(() async {
      final Response<dynamic> response = await _dio.get<dynamic>(
        '/chat',
        options: _authOptions,
      );
      final Map<String, dynamic> body = _map(response.data);
      return ((body['messages'] as List<Object?>?) ?? const <Object?>[])
          .whereType<Map<String, dynamic>>()
          .map(ChatMessage.fromJson)
          .toList(growable: false);
    });
  }

  Future<void> sendMessage(String text) async {
    return _guard(() async {
      await _dio.post<dynamic>(
        '/chat',
        data: <String, dynamic>{'body': text},
        options: _authOptions,
      );
    });
  }

  Future<void> sendLead({
    required String name,
    required String phone,
    required String message,
    required String source,
  }) async {
    return _guard(() async {
      await _dio.post<dynamic>(
        '/leads',
        data: <String, dynamic>{
          'name': name,
          'phone': phone,
          'message': message,
          'source': source,
        },
      );
    });
  }

  Future<String> submitQuote({
    required String name,
    required String phone,
    required String service,
    required String note,
  }) async {
    return _guard(() async {
      final Response<dynamic> response = await _dio.post<dynamic>(
        '/quote',
        data: <String, dynamic>{
          'contactName': name,
          'phone': phone,
          'service': service,
          'note': note,
        },
      );
      final Map<String, dynamic> body = _map(response.data);
      return (body['number'] ?? '').toString();
    });
  }

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on DioException catch (error) {
      throw _failureMapper.map(error);
    } on AppFailure {
      rethrow;
    } catch (_) {
      throw const ServerFailure(
        code: 'unexpected',
        message: 'حدث خطأ غير متوقع',
      );
    }
  }

  Map<String, dynamic> _map(Object? data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    return <String, dynamic>{};
  }
}

final class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final AccountUser user;
}

final class AccountUser {
  const AccountUser({
    required this.name,
    required this.email,
    required this.phone,
    this.avatarUrl,
  });
  factory AccountUser.fromJson(Map<String, dynamic> json) => AccountUser(
    name: (json['name'] ?? '').toString(),
    email: (json['email'] ?? '').toString(),
    phone: json['phone']?.toString(),
    avatarUrl: json['avatarUrl']?.toString(),
  );

  final String name;
  final String email;
  final String? phone;
  final String? avatarUrl;
}

final class OrderSummary {
  const OrderSummary({
    required this.number,
    required this.status,
    required this.total,
    required this.createdAt,
    required this.items,
  });

  factory OrderSummary.fromJson(Map<String, dynamic> json) => OrderSummary(
    number: (json['number'] ?? '').toString(),
    status: (json['status'] ?? '').toString(),
    total: (json['total'] as num?)?.toInt() ?? 0,
    createdAt:
        DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
        DateTime.now(),
    items: ((json['items'] as List<Object?>?) ?? const <Object?>[])
        .whereType<Map<String, dynamic>>()
        .map(OrderItemSummary.fromJson)
        .toList(growable: false),
  );

  final String number;
  final String status;
  final int total;
  final DateTime createdAt;
  final List<OrderItemSummary> items;
}

final class OrderItemSummary {
  const OrderItemSummary({
    required this.nameAr,
    required this.qty,
    required this.lineTotal,
  });
  factory OrderItemSummary.fromJson(Map<String, dynamic> json) =>
      OrderItemSummary(
        nameAr: (json['nameAr'] ?? '').toString(),
        qty: (json['qty'] as num?)?.toInt() ?? 0,
        lineTotal: (json['lineTotal'] as num?)?.toInt() ?? 0,
      );

  final String nameAr;
  final int qty;
  final int lineTotal;
}

final class QuoteSummary {
  const QuoteSummary({
    required this.number,
    required this.status,
    required this.note,
    required this.createdAt,
    required this.hasContract,
  });

  factory QuoteSummary.fromJson(Map<String, dynamic> json) => QuoteSummary(
    number: (json['number'] ?? '').toString(),
    status: (json['status'] ?? '').toString(),
    note: (json['note'] ?? '').toString(),
    createdAt:
        DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
        DateTime.now(),
    hasContract: json['contract'] is Map<String, dynamic>,
  );

  final String number;
  final String status;
  final String note;
  final DateTime createdAt;
  final bool hasContract;
}

final class NotificationItem {
  const NotificationItem({
    required this.title,
    required this.body,
    required this.read,
    required this.createdAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) =>
      NotificationItem(
        title: (json['title'] ?? '').toString(),
        body: (json['body'] ?? '').toString(),
        read: json['read'] == true,
        createdAt:
            DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
            DateTime.now(),
      );

  final String title;
  final String body;
  final bool read;
  final DateTime createdAt;
}

final class SubscriptionSummary {
  const SubscriptionSummary({
    required this.status,
    required this.interval,
    required this.nextRunAt,
    required this.price,
  });

  factory SubscriptionSummary.fromJson(Map<String, dynamic> json) =>
      SubscriptionSummary(
        status: (json['status'] ?? '').toString(),
        interval: (json['interval'] ?? '').toString(),
        nextRunAt:
            DateTime.tryParse((json['nextRunAt'] ?? '').toString()) ??
            DateTime.now(),
        price: (json['price'] as num?)?.toInt() ?? 0,
      );

  final String status;
  final String interval;
  final DateTime nextRunAt;
  final int price;
}

final class AccountData {
  const AccountData({
    required this.user,
    required this.points,
    required this.orders,
    required this.quotes,
    required this.notifications,
    required this.subscriptions,
  });

  factory AccountData.fromJson(Map<String, dynamic> json) => AccountData(
    user: AccountUser.fromJson(_castMap(json['user'])),
    points: (json['points'] as num?)?.toInt() ?? 0,
    orders: _list(json['orders'], OrderSummary.fromJson),
    quotes: _list(json['quotes'], QuoteSummary.fromJson),
    notifications: _list(json['notifications'], NotificationItem.fromJson),
    subscriptions: _list(json['subscriptions'], SubscriptionSummary.fromJson),
  );

  final AccountUser user;
  final int points;
  final List<OrderSummary> orders;
  final List<QuoteSummary> quotes;
  final List<NotificationItem> notifications;
  final List<SubscriptionSummary> subscriptions;

  static Map<String, dynamic> _castMap(Object? value) =>
      value is Map<String, dynamic> ? value : <String, dynamic>{};

  static List<T> _list<T>(
    Object? raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    return ((raw as List<Object?>?) ?? const <Object?>[])
        .whereType<Map<String, dynamic>>()
        .map(fromJson)
        .toList(growable: false);
  }
}

final class ChatMessage {
  const ChatMessage({
    required this.body,
    required this.fromAdmin,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    body: (json['body'] ?? '').toString(),
    fromAdmin: json['authorRole'] == 'admin' || json['fromAdmin'] == true,
    createdAt:
        DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
        DateTime.now(),
  );

  final String body;
  final bool fromAdmin;
  final DateTime createdAt;
}
