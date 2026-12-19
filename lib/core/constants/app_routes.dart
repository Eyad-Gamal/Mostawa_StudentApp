/// Typed route constants for GoRouter navigation across all 43 screens.
class AppRoutes {
  AppRoutes._();

  // Auth & Entry
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String otpVerification = '/otp-verification';
  static const String setNewPassword = '/set-new-password';

  // Bottom Navigation Shell Tabs
  static const String home = '/home';
  static const String schedule = '/schedule';
  static const String grades = '/grades';
  static const String attendance = '/attendance';
  static const String profile = '/profile';

  // Home Sub-routes
  static const String notifications = '/notifications';
  static const String qrScanner = '/qr-scanner';
  static const String learningGaps = '/learning-gaps';

  // Assignments
  static const String assignments = '/assignments';
  static const String assignmentDetails = '/assignments/:id';
  static String assignmentDetailsPath(String id) => '/assignments/$id';

  // Quizzes
  static const String quizzes = '/quizzes';
  static const String quizDetails = '/quizzes/:id';
  static const String activeQuiz = '/quizzes/:id/active';
  static const String quizSubmitted = '/quizzes/:id/submitted';
  static const String quizResult = '/quizzes/:id/result';
  static const String quizReview = '/quizzes/:id/review';

  static String quizDetailsPath(String id) => '/quizzes/$id';
  static String activeQuizPath(String id) => '/quizzes/$id/active';
  static String quizSubmittedPath(String id) => '/quizzes/$id/submitted';
  static String quizResultPath(String id) => '/quizzes/$id/result';
  static String quizReviewPath(String id) => '/quizzes/$id/review';

  // Grades Sub-routes
  static const String subjectGrades = '/grades/subject/:id';
  static String subjectGradesPath(String id) => '/grades/subject/$id';

  // Attendance Sub-routes
  static const String attendanceDetails = '/attendance/details';

  // Profile Sub-routes
  static const String settings = '/profile/settings';
  static const String changePassword = '/profile/change-password';
  static const String helpSupport = '/profile/help-support';
  static const String aboutMostawa = '/profile/about';
}
