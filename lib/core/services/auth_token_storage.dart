import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// يخزّن ويقرأ رمز المصادقة من SharedPreferences تحت المفتاح [authTokenKey].
class AuthTokenStorage {
  static const String authTokenKey = 'auth_token';
  static const String userNameKey = 'user_name';

  static Future<void> saveToken(String token, {String? userName}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(authTokenKey, token);
    if (userName != null) {
      await prefs.setString(userNameKey, userName);
    }
    debugPrint('Auth token received and saved: $token');
    if (userName != null) {
      debugPrint('User name saved: $userName');
    }
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(authTokenKey);
    if (token == null || token.isEmpty) {
      debugPrint('Auth token missing — API calls may fail (401).');
    }
    return token;
  }
}
