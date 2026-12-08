import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final class SessionStore {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static String? _token;

  static String? get token => _token;

  static bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  static Future<void> load() async {
    _token = await _storage.read(key: 'rahtk_token');
  }

  static Future<void> save(String token) async {
    _token = token;
    await _storage.write(key: 'rahtk_token', value: token);
  }

  static Future<void> clear() async {
    _token = null;
    await _storage.delete(key: 'rahtk_token');
  }
}
