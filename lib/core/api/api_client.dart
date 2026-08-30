import 'package:dio/dio.dart';

import '../storage/auth_store.dart';
import 'api_config.dart';
import 'api_exception.dart';

/// A successful envelope: `{"success": true, "data": ..., "meta": ...}`
class ApiResponse {
  const ApiResponse(this.data, this.meta);

  final dynamic data;
  final Map<String, dynamic> meta;

  Map<String, dynamic> get map =>
      data is Map<String, dynamic> ? data as Map<String, dynamic> : const {};

  List<dynamic> get list => data is List ? data as List<dynamic> : const [];
}

/// Thin wrapper over Dio that speaks the shop API's envelope and turns every
/// failure into an [ApiException].
class ApiClient {
  ApiClient._() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        // We validate `success` ourselves, so let 4xx bodies through.
        validateStatus: (_) => true,
        headers: {
          'Accept': 'application/json',
          'X-App-Platform': ApiConfig.platform,
          'X-App-Version': ApiConfig.appVersion,
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = AuthStore.instance.token;
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._();

  late final Dio _dio;

  /// Called when the server reports 401 so the app can drop the stale token.
  void Function()? onUnauthorized;

  Future<ApiResponse> get(
    String path, {
    Map<String, dynamic>? query,
  }) =>
      _send(() => _dio.get(path, queryParameters: _clean(query)));

  Future<ApiResponse> post(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send(() => _dio.post(path, data: _clean(body)));

  // --------------------------------------------------------------- internals

  Map<String, dynamic>? _clean(Map<String, dynamic>? input) {
    if (input == null) return null;
    final out = <String, dynamic>{};
    input.forEach((key, value) {
      if (value != null) out[key] = value;
    });
    return out;
  }

  Future<ApiResponse> _send(Future<Response<dynamic>> Function() run) async {
    late Response<dynamic> res;
    try {
      res = await run();
    } on DioException catch (e) {
      throw _fromDio(e);
    } catch (_) {
      throw ApiException.unknown();
    }

    final body = res.data;
    if (body is! Map) {
      throw ApiException(
        'সার্ভার থেকে অপ্রত্যাশিত উত্তর এসেছে।',
        statusCode: res.statusCode,
        kind: ApiErrorKind.parse,
      );
    }

    final map = Map<String, dynamic>.from(body);
    final ok = map['success'] == true;

    if (ok) {
      return ApiResponse(
        map['data'],
        map['meta'] is Map
            ? Map<String, dynamic>.from(map['meta'] as Map)
            : const <String, dynamic>{},
      );
    }

    if (res.statusCode == 401) {
      onUnauthorized?.call();
    }

    throw ApiException(
      (map['message'] as String?)?.trim().isNotEmpty == true
          ? map['message'] as String
          : 'অনুরোধটি সম্পন্ন করা যায়নি।',
      statusCode: res.statusCode,
      errors: _fieldErrors(map['errors']),
    );
  }

  Map<String, String> _fieldErrors(dynamic raw) {
    if (raw is! Map) return const {};
    final out = <String, String>{};
    raw.forEach((key, value) {
      if (value is String) {
        out[key.toString()] = value;
      } else if (value is List && value.isNotEmpty) {
        out[key.toString()] = value.first.toString();
      }
    });
    return out;
  }

  ApiException _fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException.timeout();
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        return ApiException.network();
      case DioExceptionType.cancel:
        return ApiException('অনুরোধ বাতিল হয়েছে।', kind: ApiErrorKind.unknown);
      default:
        return ApiException.unknown();
    }
  }
}
