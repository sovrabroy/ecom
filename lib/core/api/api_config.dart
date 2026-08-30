/// Backend endpoints for the Eco Shop app.
///
/// The PHP API lives beside the storefront at `/api` and is completely
/// stateless (bearer token, no cookies, no CSRF).
class ApiConfig {
  const ApiConfig._();

  /// Change this one line if the shop moves to https or another domain.
  static const String host = 'http://eco.sovrabroy.online';

  static const String baseUrl = '$host/api';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 25);

  /// Sent so the server can tell app traffic apart from browser traffic.
  static const String platform = 'android';
  static const String appVersion = '1.0.0';

  // ------------------------------------------------------------- catalogue
  static const String settings = '/settings';
  static const String home = '/home';
  static const String categories = '/categories';
  static const String brands = '/brands';
  static const String products = '/products';
  static const String suggest = '/search/suggest';

  static String product(String slug) => '/products/$slug';
  static String productReviews(String slug) => '/products/$slug/reviews';

  // ------------------------------------------------------------------ auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';

  // --------------------------------------------------------------- profile
  static const String me = '/me';
  static const String changePassword = '/me/password';
  static const String device = '/me/device';
}
