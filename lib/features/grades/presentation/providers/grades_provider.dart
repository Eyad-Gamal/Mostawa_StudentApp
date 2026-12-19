import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/repositories/remote_grades_repository.dart';
import '../../domain/entities/grade_models.dart';
import '../../domain/repositories/grades_repository.dart';

final gradesRepositoryProvider = Provider<GradesRepository>((ref) {
  return RemoteGradesRepository(ref.watch(dioProvider));
});

final selectedGradePeriodProvider = StateProvider<String>((ref) => 'This Month');

final gradesOverviewProvider = FutureProvider<GradesOverview>((ref) {
  final period = ref.watch(selectedGradePeriodProvider);
  return ref.watch(gradesRepositoryProvider).getGradesOverview(period: period);
});

final subjectGradesProvider =
    FutureProvider.family<SubjectGradesDetail, String>((ref, subjectId) {
  final period = ref.watch(selectedGradePeriodProvider);
  return ref
      .watch(gradesRepositoryProvider)
      .getSubjectGrades(subjectId: subjectId, period: period);
});

final tasksAndGradesProvider = FutureProvider<List<GradedActivity>>((ref) {
  return ref.watch(gradesRepositoryProvider).getTasksAndGrades();
});
