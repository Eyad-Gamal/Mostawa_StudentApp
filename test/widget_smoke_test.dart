import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mostawa_student_app/app.dart';
import 'package:mostawa_student_app/core/storage/local_storage_service.dart';
import 'package:mostawa_student_app/features/auth/domain/entities/student_user.dart';
import 'package:mostawa_student_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:mostawa_student_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-test Riverpod fake keeping widget tests hermetic with zero mock files in `lib/`.
class _FakeAuthRepository implements AuthRepository {
  static const _testStudent = StudentUser(
    id: 'test_1',
    studentCode: 'S100001',
    firstName: 'Test',
    lastName: 'Student',
    email: 'student@school.edu',
    phone: '+201000000000',
    dateOfBirth: '2010-01-01',
    grade: 'Grade 10',
    className: 'Class A',
  );

  @override
  Future<AuthSession> login({
    required String identifier,
    required String password,
  }) async {
    return const AuthSession(token: 'test-token', user: _testStudent);
  }

  @override
  Future<void> logout() async {}

  @override
  Future<void> sendForgotPasswordOtp({required String phone}) async {}

  @override
  Future<String> verifyOtp({
    required String phone,
    required String code,
  }) async {
    return 'reset-token';
  }

  @override
  Future<void> resetPassword({
    required String phone,
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {}

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {}

  @override
  Future<StudentUser> fetchCurrentUser() async => _testStudent;
}

void main() {
  testWidgets('MostawaApp boots cleanly to Splash and routes to Onboarding',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
        ],
        child: const MostawaApp(),
      ),
    );

    expect(find.byType(MaterialApp), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Track Your Progress'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Instant Notifications'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('AI Learning Insights'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
