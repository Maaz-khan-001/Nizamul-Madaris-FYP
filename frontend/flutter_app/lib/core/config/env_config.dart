import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EnvConfig {
  EnvConfig._();

  static const _overrideKey = 'dev_api_base_url_override';
  static String _override = '';

  static Future<void> loadOverride() async {
    if (isProduction) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _override = prefs.getString(_overrideKey)?.trim() ?? '';
    } catch (_) {
      _override = '';
    }
  }

  static Future<void> saveOverride(String value) async {
    if (isProduction) return;
    var v = value.trim();
    while (v.endsWith('/')) {
      v = v.substring(0, v.length - 1);
    }
    _override = v;
    final prefs = await SharedPreferences.getInstance();
    if (v.isEmpty) {
      await prefs.remove(_overrideKey);
    } else {
      await prefs.setString(_overrideKey, v);
    }
  }

  static String get apiBaseUrl => _override.isNotEmpty
      ? _override
      : resolveApiBaseUrl(
          configuredUrl: const String.fromEnvironment('API_BASE_URL'),
          isWeb: kIsWeb,
        );

  static const String appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static bool get isDevelopment => appEnv == 'development';
  static bool get isProduction => appEnv == 'production';

  static String get googleServerClientId {
    const fromDefine = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
    if (fromDefine.isNotEmpty && !fromDefine.contains('REPLACE')) {
      return fromDefine;
    }
    if (isDevelopment) {
      return '';
    }
    return '';
  }

  static bool get enableLogging => !isProduction;
}

@visibleForTesting
String resolveApiBaseUrl({required String configuredUrl, required bool isWeb}) {
  final normalized = configuredUrl.trim();
  if (normalized.isNotEmpty) return normalized;
  return isWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000';
}
