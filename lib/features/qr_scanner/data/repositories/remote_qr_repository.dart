import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/response_unwrap.dart';
import '../../domain/entities/qr_scan_result.dart';
import '../../domain/repositories/qr_repository.dart';

class RemoteQrRepository implements QrRepository {
  RemoteQrRepository(this._dio);

  final Dio _dio;

  @override
  Future<QrScanResult> submitQrAttendance({
    required String qrToken,
    required String deviceFingerprint,
    String? classSessionId,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final payload = <String, dynamic>{
        'token': qrToken.trim(),
        'device_fingerprint': deviceFingerprint,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };

      final response = await _dio.post<dynamic>(
        ApiEndpoints.scanQrAttendance,
        data: payload,
      );

      final statusCode = response.statusCode ?? 200;
      if (statusCode == 200 || statusCode == 201) {
        return QrScanResult.fromJson(unwrapApiMap(response.data));
      }

      return QrScanResult.fromJson(unwrapApiMap(response.data));
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final apiEx = ApiException.fromDioException(e);
      final serverMessage = apiEx.message;

      // Exact HTTP status mapping from Mostawa API v1 `POST /student/attendance/scan-qr`:
      // 403 -> wrong class / not enrolled / outside geofence
      // 409 -> device already checked in another student
      // 410 -> attendance session closed
      // 422 -> invalid/expired token or missing required location coordinates
      // 429 -> qr-scan rate limit exceeded
      return switch (code) {
        403 => QrScanResult(
            status: QrValidationStatus.wrongClass,
            message: serverMessage,
          ),
        409 => QrScanResult(
            status: QrValidationStatus.deviceAlreadyUsed,
            message: serverMessage,
          ),
        410 => QrScanResult(
            status: QrValidationStatus.sessionClosed,
            message: serverMessage,
          ),
        422 => QrScanResult(
            status: QrValidationStatus.expired,
            message: serverMessage,
          ),
        429 => QrScanResult(
            status: QrValidationStatus.rateLimited,
            message: apiEx.retryAfterSeconds != null
                ? '$serverMessage (${apiEx.retryAfterSeconds}s)'
                : serverMessage,
          ),
        _ => throw apiEx,
      };
    }
  }
}
