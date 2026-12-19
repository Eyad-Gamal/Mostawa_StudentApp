import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../data/repositories/remote_auth_repository.dart';
import '../../domain/entities/student_user.dart';
import '../../domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return RemoteAuthRepository(ref.watch(dioProvider));
});

/// Holds the phone number during the OTP password-reset flow so
/// `SetNewPasswordScreen` can send `{ phone, reset_token, password, password_confirmation }`
/// without requiring changes to `app_router.dart`.
final pendingResetPhoneProvider = StateProvider<String?>((ref) => null);

enum AuthStatus { unknown, onboarding, unauthenticated, authenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.mustChangePassword = false,
    this.isSubmitting = false,
    this.errorMessage,
  });

  final AuthStatus status;
  final StudentUser? user;
  final bool mustChangePassword;
  final bool isSubmitting;
  final String? errorMessage;

  AuthState copyWith({
    AuthStatus? status,
    StudentUser? user,
    bool? mustChangePassword,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      mustChangePassword: mustChangePassword ?? this.mustChangePassword,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    ref.listen<int>(unauthorizedEventProvider, (previous, next) {
      if (previous != null && next > previous) {
        forceUnauthenticated();
      }
    });
    return const AuthState(status: AuthStatus.unknown);
  }

  Future<void> initialize() async {
    final local = ref.read(localStorageProvider);
    final secure = ref.read(secureStorageProvider);
    final repo = ref.read(authRepositoryProvider);

    await Future<void>.delayed(const Duration(milliseconds: 900));

    if (!local.isOnboardingSeen) {
      state = const AuthState(status: AuthStatus.onboarding);
      return;
    }

    final token = await secure.readToken();
    if (token == null || token.isEmpty) {
      state = const AuthState(status: AuthStatus.unauthenticated);
      return;
    }

    try {
      final user = await repo.fetchCurrentUser();
      if (!user.isStudent) {
        await secure.clearToken();
        state = const AuthState(status: AuthStatus.unauthenticated);
        return;
      }
      state = AuthState(status: AuthStatus.authenticated, user: user);
    } catch (_) {
      await secure.clearToken();
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> completeOnboarding() async {
    await ref.read(localStorageProvider).setOnboardingSeen(true);
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<bool> login({
    required String identifier,
    required String password,
    required String studentOnlyErrorMessage,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final session = await ref.read(authRepositoryProvider).login(
            identifier: identifier.trim(),
            password: password,
          );

      // Guard: enforce student-only accounts as required by the backend contract.
      if (!session.user.isStudent) {
        await ref.read(secureStorageProvider).clearToken();
        state = state.copyWith(
          isSubmitting: false,
          errorMessage: studentOnlyErrorMessage,
        );
        return false;
      }

      await ref.read(secureStorageProvider).saveToken(session.token);
      await ref.read(localStorageProvider).setOnboardingSeen(true);
      state = AuthState(
        status: AuthStatus.authenticated,
        user: session.user,
        mustChangePassword: session.mustChangePassword,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: e
            .toString()
            .replaceFirst(RegExp(r'^ApiException\([^)]*\):\s*'), ''),
      );
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await ref.read(authRepositoryProvider).logout();
    } catch (_) {
      // Clear local session even if remote logout fails.
    }
    await ref.read(secureStorageProvider).clearToken();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void forceUnauthenticated() {
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
