import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/repositories/remote_quizzes_repository.dart';
import '../../domain/entities/learning_gap.dart';
import '../../domain/entities/quiz.dart';
import '../../domain/repositories/quizzes_repository.dart';

final quizzesRepositoryProvider = Provider<QuizzesRepository>((ref) {
  return RemoteQuizzesRepository(ref.watch(dioProvider));
});

final selectedQuizFilterProvider = StateProvider<String>((ref) => 'All');

final quizzesListProvider = FutureProvider<List<Quiz>>((ref) {
  final filter = ref.watch(selectedQuizFilterProvider);
  return ref.watch(quizzesRepositoryProvider).getQuizzes(status: filter);
});

final quizDetailProvider = FutureProvider.family<Quiz, String>((ref, id) {
  return ref.watch(quizzesRepositoryProvider).getQuizDetails(id);
});

final quizResultProvider = FutureProvider.family<QuizResult, String>((ref, id) {
  return ref.watch(quizzesRepositoryProvider).getQuizResult(id);
});

final quizReviewProvider =
    FutureProvider.family<List<QuizReviewItem>, String>((ref, id) {
  return ref.watch(quizzesRepositoryProvider).getQuizReview(id);
});

final learningGapsProvider = FutureProvider<List<LearningGap>>((ref) {
  return ref.watch(quizzesRepositoryProvider).getLearningGaps();
});

final learningGapsBySubjectProvider =
    FutureProvider.family<List<LearningGap>, String>((ref, subjectId) {
  return ref
      .watch(quizzesRepositoryProvider)
      .getLearningGapsBySubject(subjectId);
});
