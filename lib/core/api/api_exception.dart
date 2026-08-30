/// Every failure the API layer can produce, in one shape the UI can render.
///
/// The backend always answers with either
///   {"success": true,  "data": ..., "meta": ...}
/// or
///   {"success": false, "message": "...", "errors": {"field": "..."}}
/// so `message` is normally already a Bengali sentence fit for display.
class ApiException implements Exception {
  ApiException(
    this.message, {
    this.statusCode,
    this.errors = const <String, String>{},
    this.kind = ApiErrorKind.server,
  });

  final String message;
  final int? statusCode;

  /// Field-level validation errors, e.g. {"email": "এই ইমেইলে অ্যাকাউন্ট আছে।"}
  final Map<String, String> errors;

  final ApiErrorKind kind;

  bool get isNetwork => kind == ApiErrorKind.network;
  bool get isTimeout => kind == ApiErrorKind.timeout;

  /// 401 — token missing/expired. The app should log the user out.
  bool get isUnauthorized => statusCode == 401;

  /// 403 — account inactive or banned.
  bool get isForbidden => statusCode == 403;

  bool get isNotFound => statusCode == 404;

  bool get hasFieldErrors => errors.isNotEmpty;

  /// First field error, useful for a single-line form message.
  String? get firstFieldError =>
      errors.isEmpty ? null : errors.values.first;

  /// Message for the given field, if the server flagged it.
  String? fieldError(String field) => errors[field];

  factory ApiException.network() => ApiException(
        'ইন্টারনেট সংযোগ পাওয়া যাচ্ছে না। সংযোগ দেখে আবার চেষ্টা করুন।',
        kind: ApiErrorKind.network,
      );

  factory ApiException.timeout() => ApiException(
        'সার্ভার সাড়া দিতে দেরি করছে। একটু পরে আবার চেষ্টা করুন।',
        kind: ApiErrorKind.timeout,
      );

  factory ApiException.unknown() => ApiException(
        'কিছু একটা সমস্যা হয়েছে। আবার চেষ্টা করুন।',
        kind: ApiErrorKind.unknown,
      );

  @override
  String toString() => 'ApiException($statusCode, $kind): $message';
}

enum ApiErrorKind { network, timeout, server, parse, unknown }
