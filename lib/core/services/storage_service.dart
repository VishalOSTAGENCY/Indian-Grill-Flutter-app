import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper over secure storage (for the JWT) and shared preferences
/// (for non-sensitive state like the cached user and onboarding flags).
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;
  final FlutterSecureStorage _secure = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _kToken = 'auth_token';
  static const _kUser = 'auth_user';

  /// Async factory so callers can obtain the SharedPreferences instance once.
  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // --- JWT (secure) ---
  Future<void> saveToken(String token) =>
      _secure.write(key: _kToken, value: token);

  Future<String?> readToken() => _secure.read(key: _kToken);

  Future<void> clearToken() => _secure.delete(key: _kToken);

  // --- Cached user JSON (contains PII: name/email/phone) → secure storage ---
  Future<void> saveUser(String userJson) =>
      _secure.write(key: _kUser, value: userJson);

  Future<String?> readUser() => _secure.read(key: _kUser);

  Future<void> clearUser() => _secure.delete(key: _kUser);

  // --- Generic helpers ---
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);
  String? getString(String key) => _prefs.getString(key);
}
