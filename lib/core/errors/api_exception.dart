import 'package:dio/dio.dart';

/// Clean, typed exception class mapping network, server, validation, conflict,
/// rate-limit, and auth errors returned by the Mostawa Laravel 12 API v1.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.errorCode,
    this.fieldErrors,
    this.retryAfterSeconds,
  });

  final String message;
  final int? statusCode;
  final String? errorCode;
  final Map<String, List<String>>? fieldErrors;
  final int? retryAfterSeconds;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isGone => statusCode == 410;
  bool get isValidationError => statusCode == 422;
  bool get isRateLimited => statusCode == 429;
  bool get isServerError => statusCode != null && statusCode! >= 500;
  bool get isNetworkError => statusCode == null;

  /// First validation error message across all fields, if any.
  String? get firstFieldError {
    final errors = fieldErrors;
    if (errors == null || errors.isEmpty) return null;
    for (final list in errors.values) {
      if (list.isNotEmpty) return list.first;
    }
    return null;
  }

  /// First validation error message for [field], if present.
  String? fieldError(String field) {
    final list = fieldErrors?[field];
    if (list == null || list.isEmpty) return null;
    return list.first;
  }

  factory ApiException.fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message:
              'Connection timed out. Please check your internet and try again.',
          errorCode: 'TIMEOUT',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          message:
              'Unable to reach Mostawa servers. Please check your connection.',
          errorCode: 'NO_CONNECTION',
        );
      case DioExceptionType.cancel:
        return const ApiException(
          message: 'Request was cancelled.',
          errorCode: 'CANCELLED',
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'Secure connection could not be verified.',
          errorCode: 'BAD_CERTIFICATE',
        );
      case DioExceptionType.badResponse:
        return _fromResponse(error.response);
      case DioExceptionType.unknown:
      default:
        if (error.response != null) {
          return _fromResponse(error.response);
        }
        return ApiException(
          message: error.message ?? 'An unexpected error occurred.',
          errorCode: 'UNKNOWN',
        );
    }
  }

  static ApiException _fromResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;
    final retryAfter = int.tryParse(
      response?.headers.value('retry-after') ?? '',
    );

    String? serverMessage;
    String? errorCode;
    Map<String, List<String>>? fieldErrors;

    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final rawMsg = map['message'];
      if (rawMsg is String && rawMsg.trim().isNotEmpty) {
        serverMessage = rawMsg.trim();
      }
      final rawCode = map['code'] ?? map['error_code'];
      if (rawCode is String && rawCode.trim().isNotEmpty) {
        errorCode = rawCode.trim();
      }
      final rawErrors = map['errors'];
      if (rawErrors is Map) {
        final parsed = <String, List<String>>{};
        rawErrors.forEach((key, value) {
          final k = key.toString();
          if (value is List) {
            final msgs = value
                .map((e) => e.toString().trim())
                .where((s) => s.isNotEmpty)
                .toList();
            if (msgs.isNotEmpty) parsed[k] = msgs;
          } else if (value != null && value.toString().trim().isNotEmpty) {
            parsed[k] = [value.toString().trim()];
          }
        });
        if (parsed.isNotEmpty) {
          fieldErrors = parsed;
        }
      }
    }

    errorCode ??= _defaultErrorCodeForStatus(statusCode);

    final firstValidationMsg = fieldErrors?.values
        .expand((list) => list)
        .cast<String?>()
        .firstWhere((e) => e != null && e.isNotEmpty, orElse: () => null);

    final String message;
    if (statusCode == 422 &&
        firstValidationMsg != null &&
        (serverMessage == null ||
            serverMessage.toLowerCase() == 'the given data was invalid.')) {
      message = firstValidationMsg;
    } else if (serverMessage != null) {
      message = serverMessage;
    } else if (firstValidationMsg != null) {
      message = firstValidationMsg;
    } else {
      message = _defaultMessageForStatus(statusCode);
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      errorCode: errorCode,
      fieldErrors: fieldErrors,
      retryAfterSeconds: retryAfter,
    );
  }

  static String? _defaultErrorCodeForStatus(int? statusCode) {
    switch (statusCode) {
      case 401:
        return 'UNAUTHORIZED';
      case 403:
        return 'FORBIDDEN';
      case 404:
        return 'NOT_FOUND';
      case 409:
        return 'CONFLICT';
      case 410:
        return 'GONE';
      case 422:
        return 'VALIDATION_ERROR';
      case 429:
        return 'RATE_LIMITED';
      default:
        if (statusCode != null && statusCode >= 500) {
          return 'SERVER_ERROR';
        }
        return null;
    }
  }

  static String _defaultMessageForStatus(int? statusCode) {
    switch (statusCode) {
      case 401:
        return 'Your session has expired. Please log in again.';
      case 403:
        return 'You do not have permission to perform this action.';
      case 404:
        return 'The requested resource was not found.';
      case 409:
        return 'This action could not be completed due to a conflict.';
      case 410:
        return 'This code or session has expired.';
      case 422:
        return 'Please check the submitted information and try again.';
      case 429:
        return 'Too many attempts. Please wait a moment and try again.';
      default:
        if (statusCode != null && statusCode >= 500) {
          return 'Server error. Please try again later.';
        }
        return 'Something went wrong. Please try again.';
    }
  }

  @override
  String toString() => 'ApiException($statusCode, $errorCode): $message';
}
