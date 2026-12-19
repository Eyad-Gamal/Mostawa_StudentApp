import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../storage/local_storage_service.dart';
import '../storage/secure_storage_service.dart';
import 'auth_interceptor.dart';

/// Signal provider incremented whenever the API returns HTTP 401 Unauthorized
/// after a failed refresh attempt.
final unauthorizedEventProvider = StateProvider<int>((ref) => 0);

/// Configured Dio client ready for the centralized Mostawa Laravel 12 REST API v1.
///
/// Sets `Accept: application/json`, dynamically attaches `Accept-Language`
/// (`en` / `ar`) and `Authorization: Bearer <token>`, preserves clean
/// `multipart/form-data` boundaries on [FormData] uploads, and handles 401
/// token rotation via `POST /auth/refresh`.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      sendTimeout: AppConfig.sendTimeout,
      headers: const <String, dynamic>{
        'Accept': 'application/json',
      },
    ),
  );

  final secureStorage = ref.watch(secureStorageProvider);

  String readLanguageCode() {
    try {
      return ref.read(localStorageProvider).languageCode;
    } catch (_) {
      return 'en';
    }
  }

  dio.interceptors.add(
    AuthInterceptor(
      dio: dio,
      secureStorage: secureStorage,
      readLanguageCode: readLanguageCode,
      onUnauthorized: () {
        ref.read(unauthorizedEventProvider.notifier).state++;
      },
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: false,
        responseHeader: false,
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => debugPrint(_redactSensitiveLog(obj.toString())),
      ),
    );
  }

  return dio;
});

final RegExp _bearerPattern = RegExp(
  r'Bearer\s+[A-Za-z0-9\-._~+/]+=*',
  caseSensitive: false,
);
final RegExp _sensitiveJsonFieldPattern = RegExp(
  r'("(?:password|current_password|new_password|password_confirmation|token|access_token|refresh_token|reset_token)"\s*:\s*")([^"]*)(")',
  caseSensitive: false,
);

String _redactSensitiveLog(String input) {
  return input
      .replaceAll(_bearerPattern, 'Bearer [REDACTED]')
      .replaceAllMapped(
        _sensitiveJsonFieldPattern,
        (m) => '${m.group(1)}[REDACTED]${m.group(3)}',
      );
}
