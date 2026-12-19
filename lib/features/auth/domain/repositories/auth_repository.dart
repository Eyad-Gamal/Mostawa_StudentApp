import '../entities/student_user.dart';

/// Contract for student authentication & password recovery operations
/// aligned with Mostawa Laravel 12 REST API v1.
abstract class AuthRepository {
  /// `POST /api/v1/auth/login` with `{ identifier, password }`.
  Future<AuthSession> login({
    required String identifier,
    required String password,
  });

  /// `POST /api/v1/auth/logout`.
  Future<void> logout();

  /// `POST /api/v1/auth/password/otp/request` with `{ phone }`.
  Future<void> sendForgotPasswordOtp({required String phone});

  /// `POST /api/v1/auth/password/otp/verify` with `{ phone, code }`.
  /// Returns `reset_token` on verification.
  Future<String> verifyOtp({
    required String phone,
    required String code,
  });

  /// `POST /api/v1/auth/password/reset` with
  /// `{ phone, reset_token, password, password_confirmation }` (min 10 chars).
  Future<void> resetPassword({
    required String phone,
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  });

  /// `PUT /api/v1/profile/password` with
  /// `{ current_password, password, password_confirmation }` (min 10 chars).
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  });

  /// `GET /api/v1/profile`.
  Future<StudentUser> fetchCurrentUser();
}
