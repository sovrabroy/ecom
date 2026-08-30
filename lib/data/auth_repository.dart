import '../core/api/api_client.dart';
import '../core/api/api_config.dart';
import '../core/storage/auth_store.dart';
import '../models/models.dart';

/// Register, login, logout, profile and device-token calls.
///
/// Persisting the token is handled here so callers never touch [AuthStore]
/// directly for auth flows.
class AuthRepository {
  AuthRepository({ApiClient? client, AuthStore? store})
    : _client = client ?? ApiClient.instance,
      _store = store ?? AuthStore.instance;

  final ApiClient _client;
  final AuthStore _store;

  bool get isLoggedIn => _store.isLoggedIn;

  /// The user cached at last sign-in, so the profile tab can render instantly
  /// before `/me` comes back.
  AppUser? get cachedUser {
    final raw = _store.user;
    return raw == null ? null : AppUser.fromJson(raw);
  }

  Future<AuthSession> register({
    required String name,
    required String password,
    String? email,
    String? phone,
  }) async {
    final res = await _client.post(
      ApiConfig.register,
      body: {
        'name': name.trim(),
        'email': email?.trim(),
        'phone': phone?.trim(),
        'password': password,
      },
    );
    return _persist(AuthSession.fromJson(res.map));
  }

  /// `identifier` is the email or phone number — the server accepts either.
  Future<AuthSession> login({
    required String identifier,
    required String password,
  }) async {
    final value = identifier.trim();
    final looksLikeEmail = value.contains('@');
    final res = await _client.post(
      ApiConfig.login,
      body: {
        'email': looksLikeEmail ? value : null,
        'phone': looksLikeEmail ? null : value,
        // Sent as well so the server can match on either column.
        'identifier': value,
        'password': password,
      },
    );
    return _persist(AuthSession.fromJson(res.map));
  }

  /// Revokes the token server-side, then clears local state regardless of the
  /// network result — the user must always end up signed out.
  Future<void> logout() async {
    try {
      await _client.post(ApiConfig.logout);
    } catch (_) {
      // Ignore: the local token is dropped either way.
    } finally {
      await _store.clear();
    }
  }

  Future<void> forgotPassword({String? email, String? phone}) async {
    await _client.post(
      ApiConfig.forgotPassword,
      body: {'email': email?.trim(), 'phone': phone?.trim()},
    );
  }

  Future<UserProfile> me() async {
    final res = await _client.get(ApiConfig.me);
    final profile = UserProfile.fromJson(res.map);
    await _store.saveUser(profile.user.toJson());
    return profile;
  }

  Future<UserProfile> updateProfile({
    String? name,
    String? email,
    String? phone,
  }) async {
    final res = await _client.post(
      ApiConfig.me,
      body: {
        'name': name?.trim(),
        'email': email?.trim(),
        'phone': phone?.trim(),
      },
    );
    final profile = UserProfile.fromJson(res.map);
    await _store.saveUser(profile.user.toJson());
    return profile;
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _client.post(
      ApiConfig.changePassword,
      body: {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': newPassword,
      },
    );
  }

  /// Registers the FCM token for push. Skipped when the same token was already
  /// sent, so this is safe to call on every launch.
  Future<void> saveDeviceToken(
    String fcmToken, {
    String? deviceName,
    bool force = false,
  }) async {
    if (fcmToken.isEmpty) return;
    if (!force && _store.sentFcmToken == fcmToken) return;
    await _client.post(
      ApiConfig.device,
      body: {
        'token': fcmToken,
        'fcm_token': fcmToken,
        'name': deviceName,
        'platform': ApiConfig.platform,
        'app_version': ApiConfig.appVersion,
      },
    );
    await _store.saveSentFcmToken(fcmToken);
  }

  Future<AuthSession> _persist(AuthSession session) async {
    await _store.saveToken(session.token);
    await _store.saveUser(session.user.toJson());
    return session;
  }
}
