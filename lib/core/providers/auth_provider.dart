import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../repository/auth_repository.dart';
import '../services/api_exception.dart';

/// Holds the authenticated session and exposes login/register/logout.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repo);

  final AuthRepository _repo;

  AppUser? _user;
  bool _busy = false;
  String? _error;

  AppUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get busy => _busy;
  String? get error => _error;

  /// Restore session from storage at startup, then validate against the server.
  Future<void> bootstrap() async {
    _user = await _repo.cachedUser();
    notifyListeners();
    final validated = await _repo.validate();
    if (validated != null) {
      _user = validated;
    } else if (_user != null) {
      // Cached token was rejected — drop the stale session.
      await _repo.logout();
      _user = null;
    }
    notifyListeners();
  }

  Future<bool> login(String identifier, String password) {
    return _run(() => _repo.login(identifier: identifier, password: password));
  }

  Future<bool> register({
    required String email,
    required String password,
    String? firstName,
    String? lastName,
    String? phone,
  }) {
    return _run(() => _repo.register(
          email: email,
          password: password,
          firstName: firstName,
          lastName: lastName,
          phone: phone,
        ));
  }

  /// Step 1 of reset: ask the server to email a code. Returns true if the
  /// request was accepted (does not set a session).
  Future<bool> forgotPassword(String email) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await _repo.requestPasswordReset(email);
      _busy = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = ApiException.from(e).message;
      _busy = false;
      notifyListeners();
      return false;
    }
  }

  /// Step 2 of reset: submit the code + new password. On success the user is
  /// signed in (the API returns a fresh token + user).
  Future<bool> resetPassword({
    required String email,
    required String code,
    required String password,
  }) {
    return _run(() =>
        _repo.resetPassword(email: email, code: code, password: password));
  }

  /// Update profile (name/email/phone). Sets the new user on success.
  Future<bool> updateProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
  }) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _repo.updateProfile(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
      );
      _busy = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = ApiException.from(e).message;
      _busy = false;
      notifyListeners();
      return false;
    }
  }

  /// Change password (verifies the current one). Keeps the user signed in.
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _run(() => _repo.changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
        ));
  }

  Future<void> logout() async {
    await _repo.logout();
    _user = null;
    notifyListeners();
  }

  Future<bool> _run(Future<AuthResult> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final result = await action();
      _user = result.user;
      _busy = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = ApiException.from(e).message;
      _busy = false;
      notifyListeners();
      return false;
    }
  }
}
