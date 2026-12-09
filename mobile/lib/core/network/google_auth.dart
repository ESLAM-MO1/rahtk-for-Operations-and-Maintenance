import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../config/app_config.dart';
import '../error/app_failure.dart';

final class GoogleAuth {
  const GoogleAuth._();

  static bool get isConfigured => AppConfig.googleClientId.isNotEmpty;

  static Future<void>? _initialized;

  static Future<GoogleSignIn> _signIn() async {
    final GoogleSignIn signIn = GoogleSignIn.instance;
    try {
      Future<void>? pending = _initialized;
      if (pending == null) {
        pending = signIn.initialize(serverClientId: AppConfig.googleClientId);
        _initialized = pending;
      }
      await pending;
    } catch (_) {
      _initialized = null;
      throw const ServerFailure(
        code: 'google_unavailable',
        message: 'تعذر تجهيز دخول Google على هذا الجهاز',
      );
    }
    return signIn;
  }

  static Future<String?> authenticate() async {
    if (!isConfigured || kIsWeb) {
      return null;
    }

    try {
      final GoogleSignIn signIn = await _signIn();
      final GoogleSignInAccount account = await signIn.authenticate();
      return account.authentication.idToken;
    } on GoogleSignInException catch (error) {
      return switch (error.code) {
        GoogleSignInExceptionCode.canceled ||
        GoogleSignInExceptionCode.interrupted ||
        GoogleSignInExceptionCode.uiUnavailable => null,
        _ => throw const ServerFailure(
          code: 'google_unavailable',
          message: 'تعذر فتح شاشة الدخول لحساب Google',
        ),
      };
    }
  }
}
