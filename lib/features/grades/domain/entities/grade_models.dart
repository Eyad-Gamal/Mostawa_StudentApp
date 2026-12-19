import 'package:intl/intl.dart';

enum GradeActivityType { quiz, exam, assignment }

class SubjectGradeSummary {
  const SubjectGradeSummary({
    required this.id,
    required this.name,
    required this.percentage,
    required this.trendLabel,
    this.code,
    this.letterGrade,
    this.totalItems = 0,
    this.assignmentsAvg,
    this.quizzesAvg,
    this.examsAvg,
  });

  final String id;
  final String name;
  final int percentage;
  final String trendLabel;
  final String? code;
  final String? letterGrade;
  final int totalItems;
  final double? assignmentsAvg;
  final double? quizzesAvg;
  final double? examsAvg;

  factory SubjectGradeSummary.fromJson(
    Map<String, dynamic> json, {
    String? fallbackTrend,
  }) {
    final letter = json['letter_grade']?.toString().trim();
    final hasLetter = letter != null && letter.isNotEmpty;
    final rawTrend = json['trend_label']?.toString().trim();
    final trendLabel = (rawTrend != null && rawTrend.isNotEmpty)
        ? rawTrend
        : (fallbackTrend != null && fallbackTrend.isNotEmpty)
            ? fallbackTrend
            : (hasLetter ? 'Grade $letter' : 'Current Term');

    return SubjectGradeSummary(
      id: (json['subject_id'] ?? json['id'] ?? '').toString(),
      name: (json['subject_name'] ?? json['name'] ?? '').toString(),
      percentage: (json['percentage'] as num?)?.round() ?? 0,
      trendLabel: trendLabel,
      code: (json['subject_code'] ?? json['code'])?.toString(),
      letterGrade: hasLetter ? letter : null,
      totalItems: (json['total_items'] as num?)?.toInt() ?? 0,
      assignmentsAvg: (json['assignments_avg'] as num?)?.toDouble(),
      quizzesAvg: (json['quizzes_avg'] as num?)?.toDouble(),
      examsAvg: (json['exams_avg'] as num?)?.toDouble(),
    );
  }
}

class GradeBreakdown {
  const GradeBreakdown({
    required this.assignmentsPercent,
    required this.quizzesPercent,
    required this.examsPercent,
  });

  final int assignmentsPercent;
  final int quizzesPercent;
  final int examsPercent;

  factory GradeBreakdown.fromJson(Map<String, dynamic> json) {
    int parseCategory(String nestedKey, String flatKey, String avgKey) {
      final nested = json[nestedKey];
      if (nested is Map) {
        final avg = nested['average_percentage'] ?? nested['percentage'];
        if (avg is num) return avg.round().clamp(0, 100);
      } else if (nested is num) {
        return nested.round().clamp(0, 100);
      }
      final flat = json[flatKey] ?? json[avgKey];
      if (flat is num) return flat.round().clamp(0, 100);
      return 0;
    }

    return GradeBreakdown(
      assignmentsPercent: parseCategory(
        'assignments',
        'assignments_percent',
        'assignments_avg',
      ),
      quizzesPercent: parseCategory(
        'quizzes',
        'quizzes_percent',
        'quizzes_avg',
      ),
      examsPercent: parseCategory(
        'exams',
        'exams_percent',
        'exams_avg',
      ),
    );
  }
}

class GradedActivity {
  const GradedActivity({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.subject,
    required this.score,
    required this.maxScore,
    required this.type,
    this.subjectId,
    this.percentage,
    this.letterGrade,
  });

  final String id;
  final String title;
  final String dateLabel;
  final String subject;
  final int score;
  final int maxScore;
  final GradeActivityType type;
  final String? subjectId;
  final double? percentage;
  final String? letterGrade;

  String get scoreLabel => '$score / $maxScore';

  factory GradedActivity.fromJson(
    Map<String, dynamic> json, {
    GradeActivityType? defaultType,
  }) {
    final rawType =
        (json['type'] ?? json['kind'] ?? defaultType?.name ?? 'quiz')
            .toString()
            .toLowerCase()
            .trim();
    final type = switch (rawType) {
      'exam' || 'exams' => GradeActivityType.exam,
      'assignment' || 'assignments' || 'homework' || 'project' || 'worksheet' =>
        GradeActivityType.assignment,
      _ => GradeActivityType.quiz,
    };

    final rawDateLabel = (json['date_label'] ?? '').toString().trim();
    final rawIsoDate = (json['date'] ??
            json['graded_at'] ??
            json['submitted_at'] ??
            json['due_at'] ??
            json['ends_at'] ??
            '')
        .toString()
        .trim();
    final dateLabel = rawDateLabel.isNotEmpty
        ? rawDateLabel
        : _formatDateLabel(rawIsoDate);

    final scoreNum = (json['score'] ?? json['total_score']) as num?;
    final maxScoreNum = (json['max_score'] ?? json['total_points']) as num?;
    final pctNum = json['percentage'] as num?;

    final resolvedMax = (maxScoreNum != null && maxScoreNum > 0)
        ? maxScoreNum.round()
        : 100;
    final resolvedScore = scoreNum != null
        ? scoreNum.round()
        : (pctNum != null ? ((pctNum / 100.0) * resolvedMax).round() : 0);

    final letterRaw = json['letter_grade']?.toString().trim();

    return GradedActivity(
      id: (json['id'] ?? json['quiz_id'] ?? json['assignment_id'] ?? '')
          .toString(),
      title: (json['title'] ?? '').toString(),
      dateLabel: dateLabel,
      subject: (json['subject_name'] ?? json['subject'] ?? '').toString(),
      score: resolvedScore,
      maxScore: resolvedMax,
      type: type,
      subjectId: json['subject_id']?.toString(),
      percentage: pctNum?.toDouble(),
      letterGrade:
          (letterRaw != null && letterRaw.isNotEmpty) ? letterRaw : null,
    );
  }

  static String _formatDateLabel(String raw) {
    if (raw.isEmpty) return '';
    final normalized = raw.contains(' ') && !raw.contains('T')
        ? raw.replaceFirst(' ', 'T')
        : raw;
    final parsed = DateTime.tryParse(normalized);
    if (parsed != null) {
      return DateFormat.yMMMd().format(parsed);
    }
    return raw.length >= 10 ? raw.substring(0, 10) : raw;
  }
}

class GradesOverview {
  const GradesOverview({
    required this.overallPercentage,
    required this.trendLabel,
    required this.subjects,
    required this.breakdown,
    required this.recentActivities,
    this.letterGrade,
    this.totalItems = 0,
    this.period,
  });

  final int overallPercentage;
  final String trendLabel;
  final List<SubjectGradeSummary> subjects;
  final GradeBreakdown breakdown;
  final List<GradedActivity> recentActivities;
  final String? letterGrade;
  final int totalItems;
  final String? period;

  factory GradesOverview.fromJson(Map<String, dynamic> json) {
    final overallMap = json['overall'] is Map
        ? Map<String, dynamic>.from(json['overall'] as Map)
        : null;
    final periodComp = json['period_comparison'] is Map
        ? Map<String, dynamic>.from(json['period_comparison'] as Map)
        : null;

    final pctNum =
        (overallMap?['percentage'] ?? json['overall_percentage']) as num?;
    final overallPercentage = pctNum?.round() ?? 0;

    final rawLetter =
        (overallMap?['letter_grade'] ?? json['letter_grade'])?.toString().trim();
    final letterGrade =
        (rawLetter != null && rawLetter.isNotEmpty) ? rawLetter : null;

    final totalItems =
        ((overallMap?['total_items'] ?? json['total_items']) as num?)
                ?.toInt() ??
            0;

    final delta = (periodComp?['delta'] as num?)?.toDouble();
    final rawTrend = json['trend_label']?.toString().trim();
    final String trendLabel;
    if (rawTrend != null && rawTrend.isNotEmpty) {
      trendLabel = rawTrend;
    } else if (delta != null) {
      final rounded = delta.round();
      final sign = rounded >= 0 ? '+' : '';
      trendLabel = '$sign$rounded% vs. last term';
    } else if (letterGrade != null) {
      trendLabel = 'Grade $letterGrade';
    } else {
      trendLabel = 'Current Term';
    }

    final breakdownMap = overallMap?['breakdown'] is Map
        ? Map<String, dynamic>.from(overallMap!['breakdown'] as Map)
        : (json['breakdown'] is Map
            ? Map<String, dynamic>.from(json['breakdown'] as Map)
            : <String, dynamic>{});

    final rawRecent = json['recent_activity'] ?? json['recent_activities'];
    final recentList = (rawRecent is List ? rawRecent : const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(GradedActivity.fromJson)
        .toList();

    final rawSubjects = json['subjects'];
    final subjectsList = (rawSubjects is List ? rawSubjects : const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(
          (m) => SubjectGradeSummary.fromJson(
            m,
            fallbackTrend: delta != null ? trendLabel : null,
          ),
        )
        .toList();

    return GradesOverview(
      overallPercentage: overallPercentage,
      trendLabel: trendLabel,
      subjects: subjectsList,
      breakdown: GradeBreakdown.fromJson(breakdownMap),
      recentActivities: recentList,
      letterGrade: letterGrade,
      totalItems: totalItems,
      period: json['period']?.toString(),
    );
  }
}

class SubjectGradesDetail {
  const SubjectGradesDetail({
    required this.subjectId,
    required this.subjectName,
    required this.percentage,
    required this.trendLabel,
    required this.breakdown,
    required this.activities,
    this.letterGrade,
  });

  final String subjectId;
  final String subjectName;
  final int percentage;
  final String trendLabel;
  final GradeBreakdown breakdown;
  final List<GradedActivity> activities;
  final String? letterGrade;

  factory SubjectGradesDetail.fromJson(Map<String, dynamic> json) {
    final letterRaw = json['letter_grade']?.toString().trim();
    final rawActivities =
        json['activities'] ?? json['recent_activity'] ?? json['recent_activities'];
    return SubjectGradesDetail(
      subjectId: (json['subject_id'] ?? json['id'] ?? '').toString(),
      subjectName: (json['subject_name'] ?? json['name'] ?? '').toString(),
      percentage: (json['percentage'] as num?)?.round() ?? 0,
      trendLabel: (json['trend_label'] ??
              (letterRaw != null && letterRaw.isNotEmpty
                  ? 'Grade $letterRaw'
                  : 'Current Term'))
          .toString(),
      breakdown: GradeBreakdown.fromJson(
        (json['breakdown'] as Map<String, dynamic>?) ?? json,
      ),
      activities: (rawActivities is List ? rawActivities : const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(GradedActivity.fromJson)
          .toList(),
      letterGrade:
          (letterRaw != null && letterRaw.isNotEmpty) ? letterRaw : null,
    );
  }
}
