import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists the bearer token (and a cached copy of the user) on the device.
///
/// The plaintext token is only ever returned once by the API, so it must be
/// stored here — the server keeps nothing but its SHA-256 hash.
class AuthStore {
  AuthStore._(this._prefs);

  static const String _kToken = 'auth_token';
  static const String _kUser = 'auth_user';
  static const String _kFcm = 'fcm_token_sent';

  final SharedPreferences _prefs;

  static AuthStore? _instance;

  /// Call once during app start-up.
  static Future<AuthStore> init() async {
    _instance ??= AuthStore._(await SharedPreferences.getInstance());
    return _instance!;
  }

  /// Available after [init]. Throws if used too early, which keeps mistakes loud.
  static AuthStore get instance {
    final store = _instance;
    if (store == null) {
      throw StateError('AuthStore.init() age call korte hobe.');
    }
    return store;
  }

  // ---------------------------------------------------------------- token
  String? get token {
    final value = _prefs.getString(_kToken);
    return (value == null || value.isEmpty) ? null : value;
  }

  bool get isLoggedIn => token != null;

  Future<void> saveToken(String token) => _prefs.setString(_kToken, token);

  // ----------------------------------------------------------------- user
  Map<String, dynamic>? get user {
    final raw = _prefs.getString(_kUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser(Map<String, dynamic> user) =>
      _prefs.setString(_kUser, jsonEncode(user));

  // ------------------------------------------------------------------ fcm
  /// Remembers which FCM token was already pushed to the server so the app
  /// does not re-send the same one on every launch.
  String? get sentFcmToken => _prefs.getString(_kFcm);

  Future<void> saveSentFcmToken(String token) => _prefs.setString(_kFcm, token);

  // ---------------------------------------------------------------- clear
  Future<void> clear() async {
    await _prefs.remove(_kToken);
    await _prefs.remove(_kUser);
    await _prefs.remove(_kFcm);
  }
}
