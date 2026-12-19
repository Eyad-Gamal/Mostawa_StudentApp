import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/repositories/remote_assignments_repository.dart';
import '../../domain/entities/assignment.dart';
import '../../domain/repositories/assignments_repository.dart';

final assignmentsRepositoryProvider = Provider<AssignmentsRepository>((ref) {
  return RemoteAssignmentsRepository(ref.watch(dioProvider));
});

final selectedAssignmentSubjectProvider = StateProvider<String>((ref) => 'Recent');

/// Fetches all assignments for the authenticated student so subject filter chips
/// stay populated dynamically from the student's actual subjects.
final allAssignmentsProvider = FutureProvider<List<Assignment>>((ref) {
  return ref.watch(assignmentsRepositoryProvider).getAssignments();
});

final assignmentsListProvider = FutureProvider<List<Assignment>>((ref) async {
  final all = await ref.watch(allAssignmentsProvider.future);
  final subject = ref.watch(selectedAssignmentSubjectProvider);
  if (subject == 'Recent') {
    return all;
  }
  final filterLower = subject.toLowerCase();
  return all.where((a) => a.subject.trim().toLowerCase() == filterLower).toList();
});

final assignmentDetailProvider =
    FutureProvider.family<Assignment, String>((ref, id) {
  return ref.watch(assignmentsRepositoryProvider).getAssignmentDetails(id);
});
