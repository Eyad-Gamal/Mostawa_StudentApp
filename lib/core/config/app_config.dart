/// Global runtime configuration for the Mostawa Student App.
class AppConfig {
  AppConfig._();

  /// Base URL of the centralized Laravel 12 REST API (v1).
  /// Defaults to the live Mostawa production HTTPS server.
  /// Override via `--dart-define=API_BASE_URL=https://...`.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://scorpio-server.tail7c581d.ts.net:8443/api/v1',
  );

  /// Public health check URL for server reachability diagnostics.
  static const String healthCheckUrl =
      'https://scorpio-server.tail7c581d.ts.net:8443/up';

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 30);

  /// Attendance percentage below which an early-warning banner is shown.
  static const int attendanceWarningThreshold = 75;

  /// Quiz pass threshold percentage below which an AI learning gap is flagged.
  static const int quizPassThresholdPercent = 60;

  static const String appVersion = '1.0.0';
}
