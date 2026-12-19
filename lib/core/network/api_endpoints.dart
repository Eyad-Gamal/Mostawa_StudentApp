/// Centralized Mostawa Laravel 12 REST API v1 endpoint contract.
///
/// Aligned 100% with `MOSTAWA_API_REFERENCE.md` Sections 1, 2, and 3
/// (`https://scorpio-server.tail7c581d.ts.net:8443/api/v1`).
class ApiEndpoints {
  ApiEndpoints._();

  // ---------------------------------------------------------------------------
  // 1. Authentication, OTP Password Reset & Push Device Tokens
  // ---------------------------------------------------------------------------
  static const String login = '/auth/login'; // POST
  static const String passwordOtpRequest = '/auth/password/otp/request'; // POST
  static const String passwordOtpVerify = '/auth/password/otp/verify'; // POST
  static const String passwordReset = '/auth/password/reset'; // POST
  static const String refresh = '/auth/refresh'; // POST
  static const String logout = '/auth/logout'; // POST
  static const String logoutAll = '/auth/logout-all'; // POST
  static const String deviceTokens = '/device-tokens'; // GET, POST, DELETE
  static String deviceToken(String id) => '/device-tokens/$id'; // DELETE

  // Backward-compatible auth aliases
  static const String forgotPassword = passwordOtpRequest;
  static const String verifyOtp = passwordOtpVerify;
  static const String resetPassword = passwordReset;
  static const String currentUser = profile;
  static const String changePassword = profilePassword;

  // ---------------------------------------------------------------------------
  // 2. Shared Profile, Avatar, Notifications & Concept Tags
  // ---------------------------------------------------------------------------
  static const String profile = '/profile'; // GET, PATCH
  static const String profileLocale = '/profile/locale'; // PATCH
  static const String profilePassword = '/profile/password'; // PUT
  static const String profileAvatar = '/profile/avatar'; // POST, DELETE
  static String avatar(String userId) => '/avatars/$userId'; // GET
  static const String profileNotificationPreferences =
      '/profile/notification-preferences'; // GET, PATCH

  static const String notifications = '/notifications'; // GET
  static const String notificationsReadAll = '/notifications/read-all'; // PATCH
  static String notificationRead(String id) =>
      '/notifications/$id/read'; // PATCH
  static String notification(String id) => '/notifications/$id'; // DELETE
  static String notificationDelete(String id) => notification(id); // DELETE
  static const String conceptTags = '/concept-tags'; // GET

  // Backward-compatible notifications alias
  static const String notificationsMarkAllRead = notificationsReadAll;

  // ---------------------------------------------------------------------------
  // 3.1 Student Home, Schedule & Calendar
  // ---------------------------------------------------------------------------
  static const String studentHome = '/student/home'; // GET
  static const String schedule = '/student/schedule'; // GET
  static const String calendar = '/student/calendar'; // GET

  // ---------------------------------------------------------------------------
  // 3.2 Student Attendance & Dynamic QR
  // ---------------------------------------------------------------------------
  static const String attendance = '/student/attendance'; // GET
  static const String attendanceBySubject =
      '/student/attendance/by-subject'; // GET
  static const String scanQrAttendance = '/student/attendance/scan-qr'; // POST

  // Backward-compatible attendance alias
  static const String attendanceDetails = attendance;

  // ---------------------------------------------------------------------------
  // 3.3 Student Quizzes (Anti-Cheat, Autosave & Review)
  // ---------------------------------------------------------------------------
  static const String quizzes = '/student/quizzes'; // GET
  static String quizDetail(String id) => '/student/quizzes/$id'; // GET
  static String quizStart(String id) => '/student/quizzes/$id/start'; // POST
  static String quizAutosave(String id) =>
      '/student/quizzes/$id/autosave'; // PATCH
  static String quizFocusLost(String attemptId) =>
      '/student/quiz-attempts/$attemptId/focus-lost'; // POST
  static String quizSubmit(String id) => '/student/quizzes/$id/submit'; // POST
  static String quizResults(String id) => '/student/quizzes/$id/results'; // GET
  static String quizReview(String id) => '/student/quizzes/$id/review'; // GET

  // Backward-compatible quiz result alias (points to live plural `/results`)
  static String quizResult(String id) => quizResults(id);

  // ---------------------------------------------------------------------------
  // 3.4 Student Assignments
  // ---------------------------------------------------------------------------
  static const String assignments = '/student/assignments'; // GET
  static String assignmentDetail(String id) =>
      '/student/assignments/$id'; // GET
  static String assignmentSubmit(String id) =>
      '/student/assignments/$id/submit'; // POST
  static String assignmentSubmission(String id) =>
      '/student/assignments/$id/submission'; // PUT, DELETE
  static String assignmentAttachment(String id) =>
      '/student/assignments/$id/attachment'; // GET
  static String assignmentSubmissionDownload(String id) =>
      '/student/assignments/$id/submission/download'; // GET

  // Backward-compatible assignment withdraw alias
  static String assignmentWithdraw(String id) => assignmentSubmission(id);

  // ---------------------------------------------------------------------------
  // 3.5 Student Grades, Tasks, Learning Gaps & Tuition
  // ---------------------------------------------------------------------------
  static const String grades = '/student/grades'; // GET
  static const String tasksAndGrades = '/student/tasks-and-grades'; // GET
  static const String learningGaps = '/student/learning-gaps'; // GET
  static String learningGapsBySubject(String subjectId) =>
      '/student/learning-gaps/subjects/$subjectId'; // GET
  static const String tuition = '/student/tuition'; // GET

  // Backward-compatible grades aliases (all live grade queries use `/student/grades`)
  static const String gradesRaw = grades;
  static const String gradesOverview = grades;
  static String gradesSubject(String id) => grades;
}
