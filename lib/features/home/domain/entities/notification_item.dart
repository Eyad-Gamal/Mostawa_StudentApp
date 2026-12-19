enum NotificationType {
  newAssignment,
  attendanceReminder,
  quizResult,
  learningGapAlert,
  scheduleUpdate,
}

String _formatRelativeTime(dynamic raw) {
  if (raw == null) return '';
  final s = raw.toString().trim();
  if (s.isEmpty) return '';
  final dt = DateTime.tryParse(s) ?? DateTime.tryParse(s.replaceFirst(' ', 'T'));
  if (dt == null) return s;
  final diff = DateTime.now().difference(dt.toLocal());
  if (diff.inSeconds < 60) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 30) return '${diff.inDays}d ago';
  final months = (diff.inDays / 30).floor();
  return '${months}mo ago';
}

String? _extractTargetId(
  Map<String, dynamic> json,
  Map<String, dynamic>? payload,
  String? deepLink,
) {
  final direct = json['target_id']?.toString().trim();
  if (direct != null && direct.isNotEmpty) return direct;

  if (payload != null) {
    final candidate = payload['assignment_id'] ??
        payload['quiz_id'] ??
        payload['target_id'] ??
        payload['entity_id'];
    if (candidate != null && candidate.toString().trim().isNotEmpty) {
      return candidate.toString().trim();
    }
  }

  if (deepLink != null && deepLink.trim().isNotEmpty) {
    final match = RegExp(r'/(\d+)(?:$|[/?#])').firstMatch(deepLink);
    if (match != null) return match.group(1);
  }

  return null;
}

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.isRead,
    this.targetId,
    this.deepLink,
    this.ackStatus,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final String timeAgo;
  final bool isRead;
  final String? targetId;
  final String? deepLink;
  final String? ackStatus;

  NotificationItem copyWith({bool? isRead, String? ackStatus}) {
    return NotificationItem(
      id: id,
      type: type,
      title: title,
      body: body,
      timeAgo: timeAgo,
      isRead: isRead ?? this.isRead,
      targetId: targetId,
      deepLink: deepLink,
      ackStatus: ackStatus ?? this.ackStatus,
    );
  }

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final rawType = (json['type'] ?? '').toString().toLowerCase();
    final type = switch (rawType) {
      'att' || 'attendance' || 'attendance_reminder' =>
        NotificationType.attendanceReminder,
      'quiz' || 'quiz_result' => NotificationType.quizResult,
      'learning_gap' || 'gap' || 'risk' || 'learning_gap_alert' =>
        NotificationType.learningGapAlert,
      'schedule' || 'schedule_update' => NotificationType.scheduleUpdate,
      _ => NotificationType.newAssignment,
    };

    final payload = json['payload'] is Map<String, dynamic>
        ? json['payload'] as Map<String, dynamic>
        : null;
    final deepLink = json['deep_link']?.toString();
    final explicitTimeAgo = json['time_ago']?.toString().trim();
    final timeAgo = (explicitTimeAgo != null && explicitTimeAgo.isNotEmpty)
        ? explicitTimeAgo
        : _formatRelativeTime(json['created_at']);

    return NotificationItem(
      id: (json['id'] ?? '').toString(),
      type: type,
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      timeAgo: timeAgo,
      isRead: json['is_read'] == true,
      targetId: _extractTargetId(json, payload, deepLink),
      deepLink: deepLink,
      ackStatus: json['ack_status']?.toString(),
    );
  }
}
