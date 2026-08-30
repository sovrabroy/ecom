import 'package:flutter/foundation.dart';

import '../core/api/api_exception.dart';
import '../data/auth_repository.dart';
import '../data/catalog_repository.dart';
import '../models/models.dart';

/// Whether the app knows who the user is yet.
enum AuthStatus { unknown, signedOut, signedIn }

/// App-wide session + shop settings.
///
/// Screens read the signed-in user and the shop settings from here instead of
/// each one calling `/me` and `/settings` again. Everything is still fetched
/// from the API — this only avoids duplicate round-trips.
class SessionController extends ChangeNotifier {
  SessionController({AuthRepository? auth, CatalogRepository? catalog})
    : _auth = auth ?? AuthRepository(),
      catalog = catalog ?? CatalogRepository();

  final AuthRepository _auth;

  /// Shared so the catalogue cache (settings, categories) is reused app-wide.
  final CatalogRepository catalog;

  AuthStatus _status = AuthStatus.unknown;
  UserProfile? _profile;
  ShopSettings? _settings;
  String? _bootError;

  AuthStatus get status => _status;
  bool get isSignedIn => _status == AuthStatus.signedIn;
  UserProfile? get profile => _profile;
  AppUser? get user => _profile?.user ?? _auth.cachedUser;
  UserCounts get counts => _profile?.counts ?? const UserCounts();
  ShopSettings? get settings => _settings;
  ShopInfo? get shop => _settings?.shop;
  String? get bootError => _bootError;

  /// Called once from the splash screen: loads shop settings and, when a token
  /// is stored, refreshes the profile to check the token is still valid.
  Future<void> boot() async {
    _bootError = null;
    try {
      _settings = await catalog.settings();
    } on ApiException catch (e) {
      // Settings failing should not block browsing — record it and move on.
      _bootError = e.message;
    }

    if (!_auth.isLoggedIn) {
      _status = AuthStatus.signedOut;
      notifyListeners();
      return;
    }

    try {
      _profile = await _auth.me();
      _status = AuthStatus.signedIn;
    } on ApiException catch (e) {
      // A revoked or expired token: drop it and continue as a guest.
      if (e.isUnauthorized || e.isForbidden) {
        await _auth.logout();
        _status = AuthStatus.signedOut;
      } else {
        // Network trouble — keep the stored session, the profile tab retries.
        _status = AuthStatus.signedIn;
      }
    }
    notifyListeners();
  }

  Future<void> signIn({
    required String identifier,
    required String password,
  }) async {
    final session = await _auth.login(
      identifier: identifier,
      password: password,
    );
    _profile = session.profile;
    _status = AuthStatus.signedIn;
    notifyListeners();
  }

  Future<void> signUp({
    required String name,
    required String password,
    String? email,
    String? phone,
  }) async {
    final session = await _auth.register(
      name: name,
      password: password,
      email: email,
      phone: phone,
    );
    _profile = session.profile;
    _status = AuthStatus.signedIn;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _auth.logout();
    _profile = null;
    _status = AuthStatus.signedOut;
    notifyListeners();
  }

  /// Pull-to-refresh on the profile tab.
  Future<void> refreshProfile() async {
    if (!_auth.isLoggedIn) return;
    _profile = await _auth.me();
    notifyListeners();
  }

  Future<void> updateProfile({String? name, String? email, String? phone}) async {
    _profile = await _auth.updateProfile(name: name, email: email, phone: phone);
    notifyListeners();
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _auth.changePassword(
    currentPassword: currentPassword,
    newPassword: newPassword,
  );

  Future<void> forgotPassword({String? email, String? phone}) =>
      _auth.forgotPassword(email: email, phone: phone);
}
