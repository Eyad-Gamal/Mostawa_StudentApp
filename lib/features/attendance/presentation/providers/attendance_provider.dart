import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/repositories/remote_attendance_repository.dart';
import '../../domain/entities/attendance_models.dart';
import '../../domain/repositories/attendance_repository.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return RemoteAttendanceRepository(ref.watch(dioProvider));
});

final attendanceOverviewProvider = FutureProvider<AttendanceOverview>((ref) {
  return ref.watch(attendanceRepositoryProvider).getAttendanceOverview();
});

final attendanceBySubjectProvider =
    FutureProvider<List<SubjectAttendanceRate>>((ref) {
  return ref.watch(attendanceRepositoryProvider).getAttendanceBySubject();
});

final selectedAttendanceSubjectProvider = StateProvider<String>((ref) => 'All');

final selectedAttendanceSubjectIdProvider = StateProvider<String?>((ref) => null);

final selectedAttendanceMonthProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, 1);
});

final attendanceDetailsProvider =
    FutureProvider<List<AttendanceSessionRecord>>((ref) {
  final subject = ref.watch(selectedAttendanceSubjectProvider);
  final subjectId = ref.watch(selectedAttendanceSubjectIdProvider);
  final month = ref.watch(selectedAttendanceMonthProvider);
  return ref.watch(attendanceRepositoryProvider).getAttendanceDetails(
        subject: subject,
        month: month,
        subjectId: subjectId,
      );
});
