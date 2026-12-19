import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/local_storage_service.dart';
import '../../domain/entities/app_settings.dart';
import 'profile_provider.dart';

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final local = ref.watch(localStorageProvider);
    final sizeOption = switch (local.textScaleOption) {
      'small' => AppTextSize.small,
      'large' => AppTextSize.large,
      _ => AppTextSize.medium,
    };

    return AppSettings(
      notificationsEnabled: local.notificationsEnabled,
      isDarkMode: local.isDarkMode,
      textSize: sizeOption,
      languageCode: local.languageCode,
      notificationPreferences: NotificationPreferences(
        pushEnabled: local.notificationsEnabled,
      ),
    );
  }

  /// Hydrates notification preferences from `GET /profile/notification-preferences`
  /// (safe no-op if offline or unauthenticated).
  Future<void> syncFromServer() async {
    try {
      final prefs =
          await ref.read(profileRepositoryProvider).getNotificationPreferences();
      state = state.copyWith(
        notificationsEnabled: prefs.pushEnabled,
        notificationPreferences: prefs,
      );
      await ref
          .read(localStorageProvider)
          .setNotificationsEnabled(prefs.pushEnabled);
    } catch (_) {
      // Keep local device preferences if offline or unauthenticated.
    }
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final updatedPrefs = state.notificationPreferences.copyWith(
      pushEnabled: enabled,
    );
    state = state.copyWith(
      notificationsEnabled: enabled,
      notificationPreferences: updatedPrefs,
    );
    await ref.read(localStorageProvider).setNotificationsEnabled(enabled);

    try {
      final serverPrefs = await ref
          .read(profileRepositoryProvider)
          .updateNotificationPreferences(updatedPrefs);
      state = state.copyWith(
        notificationsEnabled: serverPrefs.pushEnabled,
        notificationPreferences: serverPrefs,
      );
    } catch (_) {
      // Preferences remain persisted locally even when offline.
    }
  }

  Future<void> updateNotificationPreference(
    NotificationPreferences preferences,
  ) async {
    state = state.copyWith(
      notificationsEnabled: preferences.pushEnabled,
      notificationPreferences: preferences,
    );
    await ref
        .read(localStorageProvider)
        .setNotificationsEnabled(preferences.pushEnabled);

    try {
      final serverPrefs = await ref
          .read(profileRepositoryProvider)
          .updateNotificationPreferences(preferences);
      state = state.copyWith(
        notificationsEnabled: serverPrefs.pushEnabled,
        notificationPreferences: serverPrefs,
      );
    } catch (_) {
      // Preferences remain persisted locally even when offline.
    }
  }

  Future<void> setDarkMode(bool enabled) async {
    state = state.copyWith(isDarkMode: enabled);
    await ref.read(localStorageProvider).setDarkMode(enabled);
  }

  Future<void> setTextSize(AppTextSize size) async {
    state = state.copyWith(textSize: size);
    await ref.read(localStorageProvider).setTextScaleOption(size.name);
  }

  Future<void> setLanguage(String code) async {
    final normalized = code == 'ar' ? 'ar' : 'en';
    state = state.copyWith(languageCode: normalized);
    await ref.read(localStorageProvider).setLanguageCode(normalized);

    try {
      await ref.read(profileRepositoryProvider).updateLocale(normalized);
    } catch (_) {
      // Language remains persisted locally even when offline.
    }
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
