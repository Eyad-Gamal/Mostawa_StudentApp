import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistent local preferences for onboarding, theme mode, language, text scale, and notifications.
class LocalStorageService {
  LocalStorageService(this._prefs);

  static const _onboardingSeenKey = 'mostawa_onboarding_seen';
  static const _darkModeKey = 'mostawa_dark_mode';
  static const _languageCodeKey = 'mostawa_language_code';
  static const _textScaleKey = 'mostawa_text_scale';
  static const _notificationsEnabledKey = 'mostawa_notifications_enabled';

  final SharedPreferences _prefs;

  bool get isOnboardingSeen => _prefs.getBool(_onboardingSeenKey) ?? false;
  Future<void> setOnboardingSeen(bool value) =>
      _prefs.setBool(_onboardingSeenKey, value);

  bool get isDarkMode => _prefs.getBool(_darkModeKey) ?? false;
  Future<void> setDarkMode(bool value) => _prefs.setBool(_darkModeKey, value);

  String get languageCode => _prefs.getString(_languageCodeKey) ?? 'en';
  Future<void> setLanguageCode(String code) =>
      _prefs.setString(_languageCodeKey, code);

  /// Supported values: 'small', 'medium', 'large'
  String get textScaleOption => _prefs.getString(_textScaleKey) ?? 'medium';
  Future<void> setTextScaleOption(String option) =>
      _prefs.setString(_textScaleKey, option);

  bool get notificationsEnabled =>
      _prefs.getBool(_notificationsEnabledKey) ?? true;
  Future<void> setNotificationsEnabled(bool enabled) =>
      _prefs.setBool(_notificationsEnabledKey, enabled);
}

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider must be overridden in main()'),
);

final localStorageProvider = Provider<LocalStorageService>(
  (ref) => LocalStorageService(ref.watch(sharedPreferencesProvider)),
);
