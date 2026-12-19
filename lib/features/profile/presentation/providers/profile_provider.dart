import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../auth/domain/entities/student_user.dart';
import '../../data/repositories/remote_profile_repository.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return RemoteProfileRepository(ref.watch(dioProvider));
});

final studentProfileProvider = FutureProvider<StudentUser>((ref) {
  return ref.watch(profileRepositoryProvider).getProfile();
});

final profileAvatarBytesProvider =
    FutureProvider.family<Uint8List?, String>((ref, userId) {
  if (userId.isEmpty) {
    return Future<Uint8List?>.value(null);
  }
  return ref.watch(profileRepositoryProvider).fetchAvatarBytes(userId);
});

final notificationPreferencesProvider =
    FutureProvider<NotificationPreferences>((ref) {
  return ref.watch(profileRepositoryProvider).getNotificationPreferences();
});
