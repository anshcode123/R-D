import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _tokenKey = 'auth_token';
  static const String _themeKey = 'theme_mode';
  static const String _accentColorKey = 'accent_color';

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> saveThemeMode(String themeMode) async {
    await _storage.write(key: _themeKey, value: themeMode);
  }

  Future<String?> getThemeMode() async {
    return await _storage.read(key: _themeKey);
  }

  Future<void> saveAccentColor(String accentColor) async {
    await _storage.write(key: _accentColorKey, value: accentColor);
  }

  Future<String?> getAccentColor() async {
    return await _storage.read(key: _accentColorKey);
  }
}
