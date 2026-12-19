import 'package:flutter/material.dart';

enum AppTextSize { small, medium, large }

/// Server-synced notification opt-in preferences matching
/// `GET/PATCH /api/v1/profile/notification-preferences`.
class NotificationPreferences {
  const NotificationPreferences({
    this.pushEnabled = true,
    this.assignments = true,
    this.quizzes = true,
    this.attendance = true,
    this.schedule = true,
    this.learningGaps = true,
    this.fees = true,
  });

  final bool pushEnabled;
  final bool assignments;
  final bool quizzes;
  final bool attendance;
  final bool schedule;
  final bool learningGaps;
  final bool fees;

  NotificationPreferences copyWith({
    bool? pushEnabled,
    bool? assignments,
    bool? quizzes,
    bool? attendance,
    bool? schedule,
    bool? learningGaps,
    bool? fees,
  }) {
    return NotificationPreferences(
      pushEnabled: pushEnabled ?? this.pushEnabled,
      assignments: assignments ?? this.assignments,
      quizzes: quizzes ?? this.quizzes,
      attendance: attendance ?? this.attendance,
      schedule: schedule ?? this.schedule,
      learningGaps: learningGaps ?? this.learningGaps,
      fees: fees ?? this.fees,
    );
  }

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    bool parseBool(String key, bool fallback) {
      final v = json[key];
      if (v is bool) return v;
      if (v is num) return v != 0;
      if (v is String) return v.toLowerCase() == 'true' || v == '1';
      return fallback;
    }

    return NotificationPreferences(
      pushEnabled: parseBool('push_enabled', true),
      assignments: parseBool('assignments', true),
      quizzes: parseBool('quizzes', true),
      attendance: parseBool('attendance', true),
      schedule: parseBool('schedule', true),
      learningGaps: parseBool('learning_gaps', true),
      fees: parseBool('fees', true),
    );
  }

  Map<String, dynamic> toJson() => {
        'push_enabled': pushEnabled,
        'assignments': assignments,
        'quizzes': quizzes,
        'attendance': attendance,
        'schedule': schedule,
        'learning_gaps': learningGaps,
        'fees': fees,
      };
}

class AppSettings {
  const AppSettings({
    required this.notificationsEnabled,
    required this.isDarkMode,
    required this.textSize,
    required this.languageCode,
    this.notificationPreferences = const NotificationPreferences(),
  });

  final bool notificationsEnabled;
  final bool isDarkMode;
  final AppTextSize textSize;
  final String languageCode; // 'en' or 'ar'
  final NotificationPreferences notificationPreferences;

  Locale get locale => Locale(languageCode);

  ThemeMode get themeMode => isDarkMode ? ThemeMode.dark : ThemeMode.light;

  double get textScale => switch (textSize) {
        AppTextSize.small => 0.90,
        AppTextSize.medium => 1.00,
        AppTextSize.large => 1.15,
      };

  AppSettings copyWith({
    bool? notificationsEnabled,
    bool? isDarkMode,
    AppTextSize? textSize,
    String? languageCode,
    NotificationPreferences? notificationPreferences,
  }) {
    return AppSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      textSize: textSize ?? this.textSize,
      languageCode: languageCode ?? this.languageCode,
      notificationPreferences:
          notificationPreferences ?? this.notificationPreferences,
    );
  }

  Map<String, dynamic> toJson() => {
        'notifications_enabled': notificationsEnabled,
        'dark_mode': isDarkMode,
        'text_size': textSize.name,
        'language': languageCode,
        'notification_preferences': notificationPreferences.toJson(),
      };
}
