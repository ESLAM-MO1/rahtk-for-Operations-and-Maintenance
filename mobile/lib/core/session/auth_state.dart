import 'package:flutter/foundation.dart';

import 'session_store.dart';

final class AuthState {
  static final ValueNotifier<bool> loggedIn = ValueNotifier<bool>(
    SessionStore.isLoggedIn,
  );

  static Future<void> save(String token) async {
    await SessionStore.save(token);
    loggedIn.value = true;
  }

  static Future<void> clear() async {
    await SessionStore.clear();
    loggedIn.value = false;
  }
}
