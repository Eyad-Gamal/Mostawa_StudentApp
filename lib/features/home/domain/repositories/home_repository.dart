import '../entities/home_dashboard.dart';
import '../entities/notification_item.dart';

abstract class HomeRepository {
  Future<HomeDashboard> getDashboard();
  Future<List<NotificationItem>> getNotifications();
  Future<void> markAllAsRead();
  Future<void> markAsRead(String notificationId, {String? ackStatus});
  Future<void> deleteNotification(String notificationId);
}
