import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_routes.dart';
import '../core/widgets/mostawa_bottom_nav.dart';
import '../features/assignments/presentation/screens/assignment_details_screen.dart';
import '../features/assignments/presentation/screens/assignments_list_screen.dart';
import '../features/attendance/presentation/screens/attendance_details_screen.dart';
import '../features/attendance/presentation/screens/attendance_overview_screen.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/onboarding_screen.dart';
import '../features/auth/presentation/screens/otp_verification_screen.dart';
import '../features/auth/presentation/screens/set_new_password_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/grades/presentation/screens/grades_screen.dart';
import '../features/grades/presentation/screens/subject_grades_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/home/presentation/screens/notifications_screen.dart';
import '../features/profile/presentation/screens/about_mostawa_screen.dart';
import '../features/profile/presentation/screens/change_password_screen.dart';
import '../features/profile/presentation/screens/help_support_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/profile/presentation/screens/settings_screen.dart';
import '../features/qr_scanner/presentation/screens/qr_scanner_screen.dart';
import '../features/quizzes/presentation/screens/active_quiz_screen.dart';
import '../features/quizzes/presentation/screens/learning_gap_insights_screen.dart';
import '../features/quizzes/presentation/screens/quiz_details_screen.dart';
import '../features/quizzes/presentation/screens/quiz_result_screen.dart';
import '../features/quizzes/presentation/screens/quiz_submitted_screen.dart';
import '../features/quizzes/presentation/screens/quizzes_list_screen.dart';
import '../features/quizzes/presentation/screens/review_answers_screen.dart';
import '../features/schedule/presentation/screens/schedule_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

class _RouterRefreshListenable extends ChangeNotifier {
  _RouterRefreshListenable(Ref ref) {
    _sub = ref.listen<AuthState>(authProvider, (_, __) => notifyListeners());
  }

  late final ProviderSubscription<AuthState> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = _RouterRefreshListenable(ref);
  ref.onDispose(refreshListenable.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final authStatus = ref.read(authProvider).status;
      final loc = state.matchedLocation;

      const publicAuthRoutes = {
        AppRoutes.login,
        AppRoutes.forgotPassword,
        AppRoutes.otpVerification,
        AppRoutes.setNewPassword,
      };

      switch (authStatus) {
        case AuthStatus.unknown:
          return loc == AppRoutes.splash ? null : AppRoutes.splash;
        case AuthStatus.onboarding:
          return loc == AppRoutes.onboarding ? null : AppRoutes.onboarding;
        case AuthStatus.unauthenticated:
          if (publicAuthRoutes.contains(loc)) return null;
          return AppRoutes.login;
        case AuthStatus.authenticated:
          if (loc == AppRoutes.splash ||
              loc == AppRoutes.onboarding ||
              publicAuthRoutes.contains(loc)) {
            return AppRoutes.home;
          }
          return null;
      }
    },
    routes: [
      // Entry & Auth Routes (01-08)
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.otpVerification,
        builder: (_, state) => OtpVerificationScreen(
          phone: (state.extra as String?) ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.setNewPassword,
        builder: (_, state) => SetNewPasswordScreen(
          resetToken: (state.extra as String?) ?? '',
        ),
      ),

      // 5-Tab Persistent Bottom Navigation Shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: MostawaBottomNav(
              currentIndex: navigationShell.currentIndex,
              onTap: (index) => navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              ),
            ),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, __) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.schedule,
                builder: (_, __) => const ScheduleScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.grades,
                builder: (_, __) => const GradesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.attendance,
                builder: (_, __) => const AttendanceOverviewScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (_, __) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Home Sub-routes (29, 30-31, 27-28)
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.notifications,
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.qrScanner,
        builder: (_, state) => QrScannerScreen(
          classSessionId: state.extra as String?,
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.learningGaps,
        builder: (_, __) => const LearningGapInsightsScreen(),
      ),

      // Assignments (10-15)
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.assignments,
        builder: (_, __) => const AssignmentsListScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.assignmentDetails,
        builder: (_, state) => AssignmentDetailsScreen(
          assignmentId: state.pathParameters['id'] ?? 'asgn_1',
        ),
      ),

      // Quizzes (16-26)
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.quizzes,
        builder: (_, __) => const QuizzesListScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.quizDetails,
        builder: (_, state) => QuizDetailsScreen(
          quizId: state.pathParameters['id'] ?? 'quiz_1',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.activeQuiz,
        builder: (_, state) => ActiveQuizScreen(
          quizId: state.pathParameters['id'] ?? 'quiz_1',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.quizSubmitted,
        builder: (_, state) => QuizSubmittedScreen(
          quizId: state.pathParameters['id'] ?? 'quiz_1',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.quizResult,
        builder: (_, state) => QuizResultScreen(
          quizId: state.pathParameters['id'] ?? 'quiz_1',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.quizReview,
        builder: (_, state) => ReviewAnswersScreen(
          quizId: state.pathParameters['id'] ?? 'quiz_1',
        ),
      ),

      // Grades Subject Detail (37)
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.subjectGrades,
        builder: (_, state) => SubjectGradesScreen(
          subjectId: state.pathParameters['id'] ?? 'math',
        ),
      ),

      // Attendance Details Calendar (39-40)
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.attendanceDetails,
        builder: (_, __) => const AttendanceDetailsScreen(),
      ),

      // Profile & Settings Sub-routes (43 + menu destinations)
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.settings,
        builder: (_, __) => const SettingsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.changePassword,
        builder: (_, __) => const ChangePasswordScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.helpSupport,
        builder: (_, __) => const HelpSupportScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.aboutMostawa,
        builder: (_, __) => const AboutMostawaScreen(),
      ),
    ],
  );
});
