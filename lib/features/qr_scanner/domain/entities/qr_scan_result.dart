enum QrValidationStatus {
  recorded,
  alreadyRecorded,
  sessionClosed, // HTTP 410
  expired, // HTTP 422
  wrongClass, // HTTP 403
  deviceAlreadyUsed, // HTTP 409
  rateLimited, // HTTP 429
}

class QrScanResult {
  const QrScanResult({
    required this.status,
    required this.message,
    this.classTitle,
    this.recordedAt,
    this.sessionId,
  });

  final QrValidationStatus status;
  final String message;
  final String? classTitle;
  final String? recordedAt;
  final String? sessionId;

  bool get isSuccess =>
      status == QrValidationStatus.recorded ||
      status == QrValidationStatus.alreadyRecorded;

  factory QrScanResult.fromJson(Map<String, dynamic> json) {
    final raw = (json['status'] ?? 'recorded').toString().toLowerCase().trim();
    final status = switch (raw) {
      'present' || 'recorded' || 'ok' || 'success' => QrValidationStatus.recorded,
      'already_recorded' => QrValidationStatus.alreadyRecorded,
      'session_closed' => QrValidationStatus.sessionClosed,
      'wrong_class' || 'forbidden' => QrValidationStatus.wrongClass,
      'device_already_used' => QrValidationStatus.deviceAlreadyUsed,
      'expired' => QrValidationStatus.expired,
      'rate_limited' => QrValidationStatus.rateLimited,
      _ => QrValidationStatus.recorded,
    };

    return QrScanResult(
      status: status,
      message: (json['message'] ?? '').toString(),
      classTitle: (json['class_title'] ?? json['subject'])?.toString(),
      recordedAt: (json['recorded_at'] ?? json['scanned_at'])?.toString(),
      sessionId: json['session_id']?.toString(),
    );
  }
}
