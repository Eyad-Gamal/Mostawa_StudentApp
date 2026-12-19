import 'dart:typed_data';

import '../../../auth/domain/entities/student_user.dart';
import '../entities/app_settings.dart';

abstract class ProfileRepository {
  Future<StudentUser> getProfile();

  Future<StudentUser> updateProfile({
    String? fullName,
    String? whatsappPhone,
    String? email,
    String? locale,
    String? dateOfBirth,
  });

  Future<void> updateLocale(String locale);

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  });

  /// Uploads profile avatar (`jpg/jpeg/png/webp`, max 2MB) via `POST /profile/avatar`.
  Future<StudentUser> uploadAvatar({
    required String filePath,
    String? fileName,
  });

  /// Deletes current user's avatar via `DELETE /profile/avatar`.
  Future<void> deleteAvatar();

  /// Downloads authenticated avatar bytes (`GET /avatars/{userId}`) or returns null.
  Future<Uint8List?> fetchAvatarBytes(String userId);

  Future<NotificationPreferences> getNotificationPreferences();

  Future<NotificationPreferences> updateNotificationPreferences(
    NotificationPreferences preferences,
  );

  Future<void> updateSettings(AppSettings settings);
}
