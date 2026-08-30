import '../core/api/json.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.status = 'active',
    this.createdAt,
  });

  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String status;
  final DateTime? createdAt;

  bool get isActive => status == 'active';

  /// First letter for the avatar circle; works for Bengali names too.
  String get initial => name.isEmpty ? '?' : name.trim().substring(0, 1);

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: J.intOf(json['id']),
    name: J.str(json['name']),
    email: J.strOrNull(json['email']),
    phone: J.strOrNull(json['phone']),
    status: J.str(json['status'], 'active'),
    createdAt: J.dateOf(json['created_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'status': status,
    'created_at': createdAt?.toIso8601String(),
  };
}

/// Badge counts shown on the profile tab.
class UserCounts {
  const UserCounts({this.orders = 0, this.wishlist = 0, this.addresses = 0});

  final int orders;
  final int wishlist;
  final int addresses;

  factory UserCounts.fromJson(Map<String, dynamic> json) => UserCounts(
    orders: J.intOf(json['orders']),
    wishlist: J.intOf(json['wishlist']),
    addresses: J.intOf(json['addresses']),
  );
}

/// The registered push device. Null until `/me/device` has been called.
class UserDevice {
  const UserDevice({required this.id, this.name, this.platform});

  final int id;
  final String? name;
  final String? platform;

  factory UserDevice.fromJson(Map<String, dynamic> json) => UserDevice(
    id: J.intOf(json['id']),
    name: J.strOrNull(json['name']),
    platform: J.strOrNull(json['platform']),
  );
}

/// `/me` and the body of a successful register/login.
class UserProfile {
  const UserProfile({
    required this.user,
    this.counts = const UserCounts(),
    this.device,
  });

  final AppUser user;
  final UserCounts counts;
  final UserDevice? device;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final device = J.map(json['device']);
    return UserProfile(
      user: AppUser.fromJson(J.map(json['user'])),
      counts: UserCounts.fromJson(J.map(json['counts'])),
      device: device.isEmpty ? null : UserDevice.fromJson(device),
    );
  }
}

/// Register / login response: a one-time plaintext bearer token plus the
/// profile, so the app never needs a second round-trip after signing in.
class AuthSession {
  const AuthSession({
    required this.token,
    required this.profile,
    this.tokenType = 'Bearer',
    this.expiresIn,
  });

  final String token;
  final UserProfile profile;
  final String tokenType;

  /// Lifetime in seconds (180 days on the server).
  final int? expiresIn;

  AppUser get user => profile.user;

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
    token: J.str(json['token']),
    profile: UserProfile.fromJson(json),
    tokenType: J.str(json['token_type'], 'Bearer'),
    expiresIn: J.intOrNull(json['expires_in']),
  );
}
