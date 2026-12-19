import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/repositories/remote_home_repository.dart';
import '../../domain/entities/home_dashboard.dart';
import '../../domain/entities/notification_item.dart';
import '../../domain/repositories/home_repository.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return RemoteHomeRepository(ref.watch(dioProvider));
});

class HomeDashboardNotifier extends AsyncNotifier<HomeDashboard> {
  @override
  Future<HomeDashboard> build() => ref.watch(homeRepositoryProvider).getDashboard();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(homeRepositoryProvider).getDashboard());
  }
}

final homeDashboardProvider =
    AsyncNotifierProvider<HomeDashboardNotifier, HomeDashboard>(
  HomeDashboardNotifier.new,
);

class NotificationsNotifier extends AsyncNotifier<List<NotificationItem>> {
  @override
  Future<List<NotificationItem>> build() =>
      ref.watch(homeRepositoryProvider).getNotifications();

  Future<void> markAllAsRead() async {
    await ref.read(homeRepositoryProvider).markAllAsRead();
    final updated = await ref.read(homeRepositoryProvider).getNotifications();
    state = AsyncData(updated);
    ref.invalidate(homeDashboardProvider);
  }

  Future<void> markAsRead(String id) async {
    await ref.read(homeRepositoryProvider).markAsRead(id);
    final updated = await ref.read(homeRepositoryProvider).getNotifications();
    state = AsyncData(updated);
    ref.invalidate(homeDashboardProvider);
  }

  Future<void> deleteNotification(String id) async {
    await ref.read(homeRepositoryProvider).deleteNotification(id);
    final updated = await ref.read(homeRepositoryProvider).getNotifications();
    state = AsyncData(updated);
    ref.invalidate(homeDashboardProvider);
  }
}

final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<NotificationItem>>(
  NotificationsNotifier.new,
);
