import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/response_unwrap.dart';
import '../../domain/entities/home_dashboard.dart';
import '../../domain/entities/notification_item.dart';
import '../../domain/repositories/home_repository.dart';

class RemoteHomeRepository implements HomeRepository {
  RemoteHomeRepository(this._dio);

  final Dio _dio;

  @override
  Future<HomeDashboard> getDashboard() async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>(ApiEndpoints.studentHome);
      return HomeDashboard.fromJson(unwrapApiMap(response.data));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<List<NotificationItem>> getNotifications() async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>(ApiEndpoints.notifications);
      return unwrapApiList(response.data).map(NotificationItem.fromJson).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> markAllAsRead() async {
    try {
      // Live Laravel 12 endpoint uses PATCH /api/v1/notifications/read-all.
      await _dio.patch<void>(ApiEndpoints.notificationsReadAll);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> markAsRead(String notificationId, {String? ackStatus}) async {
    try {
      // Live Laravel 12 endpoint uses PATCH /api/v1/notifications/{id}/read.
      await _dio.patch<void>(
        ApiEndpoints.notificationRead(notificationId),
        data: ackStatus != null ? {'ack_status': ackStatus} : null,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    try {
      // Live Laravel 12 endpoint uses DELETE /api/v1/notifications/{id}.
      await _dio.delete<void>(ApiEndpoints.notification(notificationId));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
