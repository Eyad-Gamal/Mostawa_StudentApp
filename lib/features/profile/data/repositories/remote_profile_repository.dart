import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/response_unwrap.dart';
import '../../../auth/domain/entities/student_user.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/profile_repository.dart';

class RemoteProfileRepository implements ProfileRepository {
  RemoteProfileRepository(this._dio);

  final Dio _dio;

  static const Set<String> _allowedAvatarExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
  };
  static const int _maxAvatarBytes = 2 * 1024 * 1024; // 2 MB

  @override
  Future<StudentUser> getProfile() async {
    try {
      final response = await _dio.get<dynamic>(ApiEndpoints.profile);
      return StudentUser.fromJson(unwrapApiMap(response.data));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<StudentUser> updateProfile({
    String? fullName,
    String? whatsappPhone,
    String? email,
    String? locale,
    String? dateOfBirth,
  }) async {
    try {
      final payload = <String, dynamic>{
        if (fullName != null) 'full_name': fullName,
        if (whatsappPhone != null) 'whatsapp_phone': whatsappPhone,
        if (email != null) 'email': email,
        if (locale != null) 'locale': locale,
        if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
      };
      final response = await _dio.patch<dynamic>(
        ApiEndpoints.profile,
        data: payload,
      );
      return StudentUser.fromJson(unwrapApiMap(response.data));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> updateLocale(String locale) async {
    final normalized = locale == 'ar' ? 'ar' : 'en';
    try {
      await _dio.patch<dynamic>(
        ApiEndpoints.profileLocale,
        data: {'locale': normalized},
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
      await _dio.put<dynamic>(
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
  Future<StudentUser> uploadAvatar({
    required String filePath,
    String? fileName,
  }) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw const ApiException(
        message: 'Selected image file could not be found.',
        statusCode: 422,
        errorCode: 'FILE_NOT_FOUND',
      );
    }

    final resolvedName =
        (fileName != null && fileName.trim().isNotEmpty)
            ? fileName.trim()
            : filePath.split(RegExp(r'[/\\]')).last;
    final ext = resolvedName.contains('.')
        ? resolvedName.split('.').last.toLowerCase()
        : '';

    if (!_allowedAvatarExtensions.contains(ext)) {
      throw const ApiException(
        message: 'Avatar must be a JPG, JPEG, PNG, or WEBP image.',
        statusCode: 422,
        errorCode: 'INVALID_AVATAR_TYPE',
      );
    }

    final sizeBytes = await file.length();
    if (sizeBytes > _maxAvatarBytes) {
      throw const ApiException(
        message: 'Avatar image must be 2 MB or smaller.',
        statusCode: 422,
        errorCode: 'AVATAR_TOO_LARGE',
      );
    }

    try {
      final formData = FormData.fromMap({
        'avatar': await MultipartFile.fromFile(
          filePath,
          filename: resolvedName,
        ),
      });

      final response = await _dio.post<dynamic>(
        ApiEndpoints.profileAvatar,
        data: formData,
      );

      final body = unwrapApiMap(response.data);
      final userJson = body['user'];
      if (userJson is Map<String, dynamic>) {
        return StudentUser.fromJson(userJson);
      }
      if (userJson is Map) {
        return StudentUser.fromJson(Map<String, dynamic>.from(userJson));
      }
      return await getProfile();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> deleteAvatar() async {
    try {
      await _dio.delete<dynamic>(ApiEndpoints.profileAvatar);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<Uint8List?> fetchAvatarBytes(String userId) async {
    if (userId.trim().isEmpty) return null;
    try {
      final response = await _dio.get<List<int>>(
        ApiEndpoints.avatar(userId),
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) return null;
      return Uint8List.fromList(bytes);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      return null;
    }
  }

  @override
  Future<NotificationPreferences> getNotificationPreferences() async {
    try {
      final response = await _dio.get<dynamic>(
        ApiEndpoints.profileNotificationPreferences,
      );
      return NotificationPreferences.fromJson(unwrapApiMap(response.data));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<NotificationPreferences> updateNotificationPreferences(
    NotificationPreferences preferences,
  ) async {
    try {
      final response = await _dio.patch<dynamic>(
        ApiEndpoints.profileNotificationPreferences,
        data: preferences.toJson(),
      );
      return NotificationPreferences.fromJson(unwrapApiMap(response.data));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> updateSettings(AppSettings settings) async {
    await updateLocale(settings.languageCode);
    await updateNotificationPreferences(
      settings.notificationPreferences.copyWith(
        pushEnabled: settings.notificationsEnabled,
      ),
    );
  }
}
