import 'dart:async';

import 'package:dio/dio.dart';

import '../storage/secure_storage_service.dart';
import 'api_endpoints.dart';

/// Attaches standard Mostawa API headers (`Accept`, `Accept-Language`,
/// `Authorization: Bearer <token>`), avoids forcing JSON `Content-Type` on
/// multipart [FormData] requests, and performs single-flight HTTP 401 token
/// rotation via `POST /auth/refresh` before clearing tokens and triggering logout.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio dio,
    required SecureStorageService secureStorage,
    required void Function() onUnauthorized,
    String Function()? readLanguageCode,
  })  : _dio = dio,
        _secureStorage = secureStorage,
        _onUnauthorized = onUnauthorized,
        _readLanguageCode = readLanguageCode ?? _defaultLanguageCode;

  final Dio _dio;
  final SecureStorageService _secureStorage;
  final void Function() _onUnauthorized;
  final String Function() _readLanguageCode;

  Completer<String?>? _refreshCompleter;

  static String _defaultLanguageCode() => 'en';

  bool _isSkipRefreshEndpoint(String path) {
    return path.contains(ApiEndpoints.login) ||
        path.contains(ApiEndpoints.refresh) ||
        path.contains(ApiEndpoints.logout) ||
        path.contains(ApiEndpoints.logoutAll) ||
        path.contains(ApiEndpoints.passwordOtpRequest) ||
        path.contains(ApiEndpoints.passwordOtpVerify) ||
        path.contains(ApiEndpoints.passwordReset);
  }

  String _normalizedLanguage() {
    final code = _readLanguageCode().trim().toLowerCase();
    return (code == 'ar' || code == 'en') ? code : 'en';
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.readToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    options.headers.putIfAbsent('Accept', () => 'application/json');
    options.headers['Accept-Language'] = _normalizedLanguage();

    if (options.data is FormData) {
      // Never force application/json on multipart FormData uploads; let Dio
      // emit `multipart/form-data; boundary=...` automatically.
      options.headers.removeWhere((k, _) => k.toLowerCase() == 'content-type');
      options.contentType = null;
    } else if (options.contentType == null &&
        !options.headers.keys.any((k) => k.toLowerCase() == 'content-type')) {
      options.contentType = Headers.jsonContentType;
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final reqOptions = err.requestOptions;
    final alreadyRetried = reqOptions.extra['auth_retried'] == true;
    final skipRefresh = _isSkipRefreshEndpoint(reqOptions.path);

    if (statusCode == 401 && !alreadyRetried && !skipRefresh) {
      final newToken = await _refreshTokenSingleFlight();

      if (newToken != null && newToken.isNotEmpty) {
        try {
          final retryOptions = reqOptions.copyWith(
            data: reqOptions.data is FormData
                ? (reqOptions.data as FormData).clone()
                : reqOptions.data,
            headers: <String, dynamic>{
              ...reqOptions.headers,
              'Authorization': 'Bearer $newToken',
              'Accept': reqOptions.headers['Accept'] ?? 'application/json',
              'Accept-Language': _normalizedLanguage(),
            },
            extra: <String, dynamic>{
              ...reqOptions.extra,
              'auth_retried': true,
            },
          );
          if (retryOptions.data is FormData) {
            retryOptions.headers
                .removeWhere((k, _) => k.toLowerCase() == 'content-type');
            retryOptions.contentType = null;
          }
          final retriedResponse = await _dio.fetch<dynamic>(retryOptions);
          handler.resolve(retriedResponse);
          return;
        } on DioException catch (retryErr) {
          if (retryErr.response?.statusCode == 401) {
            await _secureStorage.clearToken();
            _onUnauthorized();
          }
          handler.next(retryErr);
          return;
        }
      }

      handler.next(err);
      return;
    }

    if (statusCode == 401 && !skipRefresh && alreadyRetried) {
      await _secureStorage.clearToken();
      _onUnauthorized();
    }

    handler.next(err);
  }

  /// Coordinates concurrent 401 responses so only one `POST /auth/refresh`
  /// request runs at a time, sharing the rotated token with all waiting callers.
  Future<String?> _refreshTokenSingleFlight() async {
    final existing = _refreshCompleter;
    if (existing != null) {
      return existing.future;
    }

    final completer = Completer<String?>();
    _refreshCompleter = completer;

    String? rotatedToken;
    Dio? refreshDio;
    try {
      final currentToken = await _secureStorage.readToken();
      if (currentToken != null && currentToken.isNotEmpty) {
        refreshDio = Dio(
          BaseOptions(
            baseUrl: _dio.options.baseUrl,
            connectTimeout: _dio.options.connectTimeout,
            receiveTimeout: _dio.options.receiveTimeout,
            sendTimeout: _dio.options.sendTimeout,
            headers: <String, dynamic>{
              'Accept': 'application/json',
              'Accept-Language': _normalizedLanguage(),
              'Authorization': 'Bearer $currentToken',
            },
          ),
        );
        final refreshRes = await refreshDio.post<Map<String, dynamic>>(
          ApiEndpoints.refresh,
        );
        final body = refreshRes.data ?? const <String, dynamic>{};
        final data = (body['data'] is Map<String, dynamic>)
            ? body['data'] as Map<String, dynamic>
            : body;
        final tokenCandidate =
            (data['token'] ?? data['access_token'] ?? '').toString().trim();

        if (tokenCandidate.isNotEmpty) {
          await _secureStorage.saveToken(tokenCandidate);
          rotatedToken = tokenCandidate;
        }
      }
    } catch (_) {
      rotatedToken = null;
    } finally {
      refreshDio?.close(force: false);
      if (rotatedToken == null) {
        await _secureStorage.clearToken();
        _onUnauthorized();
      }
      if (!completer.isCompleted) {
        completer.complete(rotatedToken);
      }
      _refreshCompleter = null;
    }

    return rotatedToken;
  }
}
