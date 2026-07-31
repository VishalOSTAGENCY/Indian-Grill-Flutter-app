import '../config/app_config.dart';
import '../models/user.dart';
import '../services/api_client.dart';
import '../services/storage_service.dart';

/// Result of a successful auth call: the JWT and the user it belongs to.
class AuthResult {
  AuthResult({required this.token, required this.user});
  final String token;
  final AppUser user;
}

/// Wraps `ig-app/v1/auth/*` and persists the JWT + user via [StorageService].
class AuthRepository {
  AuthRepository(this._api, this._storage);

  final ApiClient _api;
  final StorageService _storage;

  Future<AuthResult> login({
    required String identifier,
    required String password,
  }) async {
    final data = await _api.postEnvelope(
      '${AppConfig.igApp}/auth/login',
      body: {
        // The API accepts either `username` or `email`; send both keys.
        'username': identifier,
        'email': identifier,
        'password': password,
      },
    );
    return _persist(data as Map);
  }

  Future<AuthResult> register({
    required String email,
    required String password,
    String? firstName,
    String? lastName,
    String? phone,
  }) async {
    final data = await _api.postEnvelope(
      '${AppConfig.igApp}/auth/register',
      body: {
        'email': email,
        'password': password,
        if (firstName != null) 'first_name': firstName,
        if (lastName != null) 'last_name': lastName,
        if (phone != null) 'phone': phone,
      },
    );
    return _persist(data as Map);
  }

  /// Update the signed-in user's profile; persists and returns the fresh user.
  Future<AppUser> updateProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
  }) async {
    final data = await _api.postEnvelope(
      '${AppConfig.igApp}/auth/update-profile',
      body: {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'phone': phone,
      },
    );
    final user = AppUser.fromJson(
      (((data as Map)['user'] as Map?) ?? const {}).cast<String, dynamic>(),
    );
    await _storage.saveUser(user.encode());
    return user;
  }

  /// Change password (requires the current password). The API returns a fresh
  /// token (password change invalidates sessions), so we persist token + user.
  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final data = await _api.postEnvelope(
      '${AppConfig.igApp}/auth/change-password',
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );
    return _persist(data as Map);
  }

  /// Request a password-reset code be emailed. Resolves on success; throws
  /// [ApiException] otherwise. The API intentionally returns success even for
  /// unknown emails, so a successful call doesn't confirm the account exists.
  Future<void> requestPasswordReset(String email) async {
    await _api.postEnvelope(
      '${AppConfig.igApp}/auth/forgot-password',
      body: {'email': email},
    );
  }

  /// Complete a reset with the emailed code + new password. On success the API
  /// returns a fresh token + user, so we persist them (the user is signed in).
  Future<AuthResult> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async {
    final data = await _api.postEnvelope(
      '${AppConfig.igApp}/auth/reset-password',
      body: {
        'email': email,
        'code': code,
        'password': password,
      },
    );
    return _persist(data as Map);
  }

  /// Validate a stored token on app start; returns the user or null.
  Future<AppUser?> validate() async {
    final token = await _storage.readToken();
    if (token == null || token.isEmpty) return null;
    try {
      final data = await _api.getEnvelope('${AppConfig.igApp}/auth/validate');
      final userJson = (data as Map)['user'];
      if (userJson is Map) {
        final user = AppUser.fromJson(userJson.cast<String, dynamic>());
        await _storage.saveUser(user.encode());
        return user;
      }
    } catch (_) {
      // Token invalid/expired — fall through to logout.
    }
    return null;
  }

  Future<void> logout() async {
    await _storage.clearToken();
    await _storage.clearUser();
  }

  Future<AppUser?> cachedUser() async {
    final raw = await _storage.readUser();
    if (raw == null) return null;
    try {
      return AppUser.decode(raw);
    } catch (_) {
      return null;
    }
  }

  Future<AuthResult> _persist(Map data) async {
    final token = (data['token'] ?? '').toString();
    final user = AppUser.fromJson(
      ((data['user'] as Map?) ?? const {}).cast<String, dynamic>(),
    );
    await _storage.saveToken(token);
    await _storage.saveUser(user.encode());
    return AuthResult(token: token, user: user);
  }
}
