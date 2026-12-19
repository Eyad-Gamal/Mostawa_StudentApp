import '../entities/qr_scan_result.dart';

abstract class QrRepository {
  /// Sends `{"token": ..., "device_fingerprint": ..., "latitude"?: ..., "longitude"?: ...}`
  /// to `POST /api/v1/student/attendance/scan-qr`.
  Future<QrScanResult> submitQrAttendance({
    required String qrToken,
    required String deviceFingerprint,
    String? classSessionId,
    double? latitude,
    double? longitude,
  });
}
