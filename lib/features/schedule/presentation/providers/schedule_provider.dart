import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/repositories/remote_schedule_repository.dart';
import '../../domain/entities/schedule_class.dart';
import '../../domain/repositories/schedule_repository.dart';

final scheduleRepositoryProvider = Provider<ScheduleRepository>((ref) {
  return RemoteScheduleRepository(ref.watch(dioProvider));
});

List<ScheduleDay> _buildRollingFiveDays() {
  final now = DateTime.now();
  final todayOnly = DateTime(now.year, now.month, now.day);

  return List.generate(5, (i) {
    final d = todayOnly.add(Duration(days: i - 2));
    final iso = DateFormat('yyyy-MM-dd').format(d);
    final isToday = i == 2;
    final formatted = DateFormat('EEEE, MMM d').format(d);
    return ScheduleDay(
      isoDate: iso,
      dayShort: DateFormat('EEE').format(d),
      dayNumber: d.day.toString(),
      fullDateLabel: isToday ? 'Today, $formatted' : formatted,
    );
  });
}

final activeScheduleWeekDaysProvider = Provider<List<ScheduleDay>>((ref) {
  return _buildRollingFiveDays();
});

final selectedScheduleDayIndexProvider = StateProvider<int>((ref) => 2);

final scheduleClassesProvider = FutureProvider<List<ScheduleClass>>((ref) {
  final days = ref.watch(activeScheduleWeekDaysProvider);
  final index = ref.watch(selectedScheduleDayIndexProvider).clamp(0, days.length - 1);
  final day = days[index];
  return ref.watch(scheduleRepositoryProvider).getScheduleForDate(
        day.isoDate,
        weekStart: days.first.isoDate,
      );
});

final scheduleCalendarMonthProvider =
    FutureProvider.family<Map<String, List<ScheduleClass>>, String>(
  (ref, yearMonth) {
    return ref.watch(scheduleRepositoryProvider).getCalendarMonth(yearMonth);
  },
);
