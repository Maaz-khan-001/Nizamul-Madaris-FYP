import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GoogleSignInConfigurationException implements Exception {
  const GoogleSignInConfigurationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class GoogleSignInHelper {
  GoogleSignInHelper._();

  static bool _initialized = false;

  static Future<String?> signInAndGetIdToken() async {
    return null;
  }

  static Future<void> signOut() async {
    if (!_initialized) return;
    await GoogleSignIn.instance.signOut();
  }
}

typedef GoogleIdTokenGetter = Future<String?> Function();

final googleIdTokenGetterProvider = Provider<GoogleIdTokenGetter>(
  (ref) => GoogleSignInHelper.signInAndGetIdToken,
);

String googleSignInErrorMessage(Object error) {
  return '';
}
