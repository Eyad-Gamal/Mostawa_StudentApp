import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/response_unwrap.dart';
import '../../domain/entities/student_user.dart';
import '../../domain/repositories/auth_repository.dart';

class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository(this._dio);

  final Dio _dio;

  @override
  Future<AuthSession> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.login,
        data: {'identifier': identifier.trim(), 'password': password},
      );
      final data = unwrapApiMap(response.data);
      final token =
          (data['token'] ?? data['access_token'] ?? '').toString().trim();
      final mustChangePassword = data['must_change_password'] == true;
      final userRaw = data['user'] ?? data['student'];
      if (token.isEmpty || userRaw is! Map<String, dynamic>) {
        throw const ApiException(
          message: 'Invalid login response from server.',
          statusCode: 401,
        );
      }
      final user = StudentUser.fromJson(userRaw);
      if (user.id.trim().isEmpty) {
        throw const ApiException(
          message: 'Invalid user profile returned by server.',
          statusCode: 401,
        );
      }
      return AuthSession(
        token: token,
        user: user,
        mustChangePassword: mustChangePassword,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dio.post<void>(ApiEndpoints.logout);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> sendForgotPasswordOtp({required String phone}) async {
    try {
      await _dio.post<void>(
        ApiEndpoints.passwordOtpRequest,
        data: {'phone': phone.trim()},
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<String> verifyOtp({
    required String phone,
    required String code,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.passwordOtpVerify,
        data: {'phone': phone.trim(), 'code': code.trim()},
      );
      final data = unwrapApiMap(response.data);
      final verified = data['verified'];
      final resetToken = (data['reset_token'] ?? '').toString();
      if (verified == false || resetToken.isEmpty) {
        throw const ApiException(
          message: 'The verification code is invalid or expired.',
          statusCode: 422,
        );
      }
      return resetToken;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> resetPassword({
    required String phone,
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      await _dio.post<void>(
        ApiEndpoints.passwordReset,
        data: {
          'phone': phone.trim(),
          'reset_token': resetToken,
          'password': newPassword,
          'password_confirmation': confirmPassword,
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      await _dio.put<void>(
        ApiEndpoints.profilePassword,
        data: {
          'current_password': currentPassword,
          'password': newPassword,
          'password_confirmation': confirmPassword,
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<StudentUser> fetchCurrentUser() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.profile);
      final data = unwrapApiMap(response.data);
      return StudentUser.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
