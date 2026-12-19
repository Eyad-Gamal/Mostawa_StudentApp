import 'package:flutter_test/flutter_test.dart';
import 'package:mostawa_student_app/core/config/app_config.dart';
import 'package:mostawa_student_app/features/assignments/domain/entities/assignment.dart';
import 'package:mostawa_student_app/features/attendance/domain/entities/attendance_models.dart';
import 'package:mostawa_student_app/features/auth/domain/entities/student_user.dart';
import 'package:mostawa_student_app/features/grades/data/repositories/remote_grades_repository.dart';
import 'package:mostawa_student_app/features/grades/domain/entities/grade_models.dart';
import 'package:mostawa_student_app/features/home/domain/entities/home_dashboard.dart';
import 'package:mostawa_student_app/features/home/domain/entities/notification_item.dart';
import 'package:mostawa_student_app/features/quizzes/domain/entities/learning_gap.dart';
import 'package:mostawa_student_app/features/quizzes/domain/entities/quiz.dart';
import 'package:mostawa_student_app/features/schedule/domain/entities/schedule_class.dart';
import 'package:mostawa_student_app/features/schedule/domain/services/schedule_state_resolver.dart';

void main() {
  group('Production AppConfig', () {
    test('apiBaseUrl points to live Mostawa production HTTPS API v1', () {
      expect(
        AppConfig.apiBaseUrl,
        'https://scorpio-server.tail7c581d.ts.net:8443/api/v1',
      );
      expect(AppConfig.attendanceWarningThreshold, 75);
      expect(AppConfig.quizPassThresholdPercent, 60);
    });
  });

  group('ScheduleStateResolver', () {
    test('computes attended, inProgress, upcoming, and notAvailable accurately',
        () {
      final now = DateTime(2026, 11, 24, 10, 45);

      final attended = ScheduleStateResolver.resolve(
        startsAt: DateTime(2026, 11, 24, 9, 0),
        endsAt: DateTime(2026, 11, 24, 10, 0),
        hasAttendanceRecord: true,
        now: now,
      );
      expect(attended.$1, ScheduleClassStatus.attended);
      expect(attended.$2, ClassAttendanceState.attended);

      final inProgress = ScheduleStateResolver.resolve(
        startsAt: DateTime(2026, 11, 24, 10, 30),
        endsAt: DateTime(2026, 11, 24, 11, 30),
        hasAttendanceRecord: false,
        now: now,
      );
      expect(inProgress.$1, ScheduleClassStatus.inProgress);
      expect(inProgress.$2, ClassAttendanceState.scanOpen);

      final upcoming = ScheduleStateResolver.resolve(
        startsAt: DateTime(2026, 11, 24, 12, 0),
        endsAt: DateTime(2026, 11, 24, 13, 0),
        hasAttendanceRecord: false,
        now: now,
      );
      expect(upcoming.$1, ScheduleClassStatus.upcoming);
      expect(upcoming.$2, ClassAttendanceState.notOpenYet);

      final notAvailable = ScheduleStateResolver.resolve(
        startsAt: DateTime(2026, 11, 24, 8, 0),
        endsAt: DateTime(2026, 11, 24, 9, 0),
        hasAttendanceRecord: false,
        now: now,
      );
      expect(notAvailable.$1, ScheduleClassStatus.notAvailable);
      expect(notAvailable.$2, ClassAttendanceState.notOpenYet);
    });
  });

  group('Live Laravel API v1 Defensive Parsers', () {
    test('StudentUser.fromJson parses /auth/login and /profile payloads', () {
      final user = StudentUser.fromJson({
        'id': 42,
        'student_code': 'S260042',
        'full_name': 'Omar Tarek',
        'username': 'omar.tarek',
        'role': 'student',
        'email': 'omar.tarek@school.edu',
        'whatsapp_phone': '+201009998877',
        'date_of_birth': '2010-05-14',
        'locale': 'ar',
        'avatar_url': '/api/v1/avatars/42',
        'student_profile': {
          'overall_att_rate': 93.5,
          'classroom': {
            'id': 5,
            'name': 'Class 10-B',
            'grade_level': 'Grade 10',
          },
        },
      });

      expect(user.id, '42');
      expect(user.studentCode, 'S260042');
      expect(user.firstName, 'Omar');
      expect(user.lastName, 'Tarek');
      expect(user.fullName, 'Omar Tarek');
      expect(user.isStudent, isTrue);
      expect(user.email, 'omar.tarek@school.edu');
      expect(user.phone, '+201009998877');
      expect(user.dateOfBirth, '2010-05-14');
      expect(user.grade, 'Grade 10');
      expect(user.className, 'Class 10-B');
      expect(user.overallAttRate, 93.5);
      expect(user.avatarUrl, '/api/v1/avatars/42');
    });

    test('HomeDashboard & NotificationItem parse /student/home & /notifications',
        () {
      final home = HomeDashboard.fromJson({
        'student': {
          'id': 4,
          'full_name': 'Omar Tarek',
          'student_code': 'S200001',
        },
        'today_lectures': [
          {'id': 1},
        ],
        'due_today_assignments': [
          {
            'id': 10,
            'title': 'Fractions Sheet',
            'subject': 'Mathematics',
            'teacher_name': 'Dr. Ali',
            'due_at': '2026-12-19 18:00:00',
            'state': 'pending',
          },
        ],
        'open_quizzes': [
          {
            'id': 3,
            'title': 'Algebra Quick Check',
            'ends_at': '2026-12-20 12:00:00',
            'state': 'open',
          },
        ],
        'lessons_to_review': [
          {'concept_tag_id': 7, 'lesson_title': 'Fractions', 'wrong_count': 2},
        ],
        'attendance': {'overall': 94.5},
        'unread_notifications_count': 2,
        'quick_access': {
          'has_learning_gaps': true,
          'open_attendance_session': {'attendance_session_id': 99},
        },
      });

      expect(home.studentFirstName, 'Omar');
      expect(home.dueToday?.id, '10');
      expect(home.upcomingTasks.length, 2);
      expect(home.unreadNotificationsCount, 2);
      expect(home.learningGapAlertCount, 1);
      expect(home.hasOpenAttendanceSession, isTrue);

      final notif = NotificationItem.fromJson({
        'id': 55,
        'title': 'Gap Found',
        'body': 'Review Fractions',
        'type': 'learning_gap',
        'payload': {'assignment_id': 10},
        'is_read': false,
        'created_at': DateTime.now()
            .subtract(const Duration(hours: 2))
            .toIso8601String(),
      });
      expect(notif.type, NotificationType.learningGapAlert);
      expect(notif.targetId, '10');
      expect(notif.timeAgo, contains('h ago'));
    });

    test(
        'Assignment.fromJson parses nested attachment, submission, and question_breakdown',
        () {
      final assignment = Assignment.fromJson({
        'id': 12,
        'title': 'Lab Report',
        'description': 'Write titration equations.',
        'type': 'homework',
        'subject': 'Chemistry',
        'teacher_name': 'Dr. Omar',
        'due_at': '2026-12-25 18:00:00',
        'max_score': 100,
        'state': 'graded',
        'attachment': {
          'file_name': 'Template.pdf',
          'download_url': '/api/v1/student/assignments/12/attachment',
        },
        'submission': {
          'id': 5,
          'file_name': 'Report.pdf',
          'download_url': '/api/v1/student/assignments/12/submission/download',
          'submitted_at': '2026-12-24 15:00:00',
          'status': 'graded',
          'score': 90,
          'letter_grade': 'A',
          'feedback': 'Well structured!',
          'graded_by': 'Dr. Omar',
          'question_breakdown': [
            {
              'assignment_question_id': 1,
              'is_correct': true,
              'score_awarded': 50,
            },
            {
              'assignment_question_id': 2,
              'is_correct': false,
              'score_awarded': 40,
            },
          ],
        },
      });

      expect(assignment.status, AssignmentStatus.submitted);
      expect(assignment.attachment?.name, 'Template.pdf');
      expect(assignment.submittedFileName, 'Report.pdf');
      expect(assignment.gradeResult?.score, 90);
      expect(assignment.gradeResult?.totalQuestions, 2);
      expect(assignment.gradeResult?.correctQuestions, 1);
      expect(assignment.gradeResult?.needsReviewQuestions, 1);
      expect(assignment.gradeResult?.gradeLetter, 'Grade A');
    });

    test(
        'Quiz, QuizQuestion, QuizResult, and LearningGap.parseResponse parse live payloads',
        () {
      final q = QuizQuestion.fromJson({
        'id': 'q99',
        'text': '2 + 2 = ?',
        'options': {'A': '3', 'B': '4', 'C': '5', 'D': '6'},
        'correct_option_id': 'B',
      });
      expect(q.options.length, 4);
      expect(q.options[1].id, 'B');
      expect(q.options[1].text, '4');

      final quiz = Quiz.fromJson({
        'id': 7,
        'title': 'Unit 3 Quiz',
        'subject': 'Mathematics',
        'teacher_name': 'Mr. Karim',
        'questions_count': 10,
        'duration_minutes': 20,
        'pass_mark': 60,
        'max_attempts': 2,
        'attempts_used': 1,
        'remaining_attempts': 1,
        'state': 'expired',
        'display_state': 'Completed',
        'score': 8,
      });
      expect(quiz.status, QuizStatus.completed);
      expect(quiz.passMark, 60);
      expect(quiz.effectiveRemainingAttempts, 1);
      expect(quiz.teacherName, 'Mr. Karim');

      final result = QuizResult.fromJson({
        'quiz_id': 7,
        'title': 'Unit 3 Quiz',
        'total_score': 3,
        'max_score': 5,
        'percentage': 60,
        'pass_mark': 50,
        'passed': false,
        'lessons_to_review': [
          {'concept_tag_id': 2, 'lesson_title': 'Fractions', 'wrong_count': 2},
        ],
        'questions': [
          {
            'question_id': 100,
            'question_text': '2 + 2 = ?',
            'options': [
              {'id': 1, 'key': 'A', 'text': '4'},
              {'id': 2, 'key': 'B', 'text': '5'},
            ],
            'selected_option_id': 1,
            'correct_option_id': 1,
            'is_correct': true,
          },
        ],
      });
      expect(result.score, 3);
      expect(result.totalQuestions, 5);
      expect(result.hasLearningGap, isTrue);
      expect(result.reviewItems.first.prompt, '2 + 2 = ?');
      expect(result.reviewItems.first.isCorrect, isTrue);

      final gaps = LearningGap.parseResponse({
        'has_gap': true,
        'total_incorrect_count': 4,
        'subjects': [
          {
            'subject_id': 1,
            'subject_name': 'Mathematics',
            'incorrect_count': 4,
            'has_gap': true,
            'chapters': [
              {
                'chapter': 'Chapter 3',
                'incorrect_count': 4,
                'has_gap': true,
                'concepts': [
                  {
                    'concept_tag_id': 9,
                    'lesson_title': 'Fractions',
                    'review_summary': 'Practice common denominators',
                    'incorrect_count': 4,
                    'has_gap': true,
                  },
                ],
              },
            ],
          },
        ],
        'study_plan_3_steps': ['Step 1', 'Step 2', 'Step 3'],
      });
      expect(gaps.length, 1);
      expect(gaps.first.subject, 'Mathematics');
      expect(gaps.first.studyPlanSteps.length, 3);

      final emptyGaps = LearningGap.parseResponse({
        'has_gap': false,
        'total_incorrect_count': 0,
        'subjects': [],
        'study_plan_3_steps': [],
      });
      expect(emptyGaps, isEmpty);
    });

    test('GradesOverview & RemoteGradesRepository parse /student/grades cleanly',
        () {
      expect(RemoteGradesRepository.mapPeriodToApi('This Month'), 'this_month');
      expect(RemoteGradesRepository.mapPeriodToApi('This Term'), 'last_term');
      expect(RemoteGradesRepository.mapPeriodToApi('All'), 'all');

      final overview = GradesOverview.fromJson({
        'period': 'this_month',
        'overall': {
          'percentage': 88.6,
          'letter_grade': 'B+',
          'total_items': 6,
          'breakdown': {
            'assignments': {'average_percentage': 92.0},
            'quizzes': {'average_percentage': 85.4},
            'exams': {'average_percentage': 88.0},
          },
        },
        'period_comparison': {'delta': 4.2},
        'subjects': [
          {
            'subject_id': 1,
            'subject_name': 'Mathematics',
            'percentage': 91.2,
            'letter_grade': 'A-',
            'total_items': 3,
            'assignments_avg': 94.0,
            'quizzes_avg': 89.0,
            'exams_avg': 90.0,
          },
        ],
        'recent_activity': [
          {
            'id': 15,
            'type': 'quiz',
            'title': 'Algebra Quiz',
            'subject_id': 1,
            'subject_name': 'Mathematics',
            'score': 18,
            'max_score': 20,
            'graded_at': '2026-03-10 14:30:00',
          },
        ],
      });

      expect(overview.overallPercentage, 89);
      expect(overview.letterGrade, 'B+');
      expect(overview.trendLabel, '+4% vs. last term');
      expect(overview.breakdown.assignmentsPercent, 92);
      expect(overview.breakdown.quizzesPercent, 85);
      expect(overview.breakdown.examsPercent, 88);
      expect(overview.subjects.length, 1);
      expect(overview.subjects.first.name, 'Mathematics');
      expect(overview.recentActivities.length, 1);
      expect(overview.recentActivities.first.scoreLabel, '18 / 20');

      final emptyOverview = GradesOverview.fromJson({
        'overall': {'percentage': 0, 'total_items': 0},
        'subjects': [],
        'recent_activity': [],
      });
      expect(emptyOverview.subjects, isEmpty);
      expect(emptyOverview.recentActivities, isEmpty);
    });

    test('AttendanceOverview parses /student/attendance payloads cleanly', () {
      final overview = AttendanceOverview.fromJson({
        'overall_rate': 91.4,
        'counts': {
          'present': 18,
          'absent': 2,
          'late': 1,
          'excused': 1,
          'total': 22,
        },
        'subjects': [
          {
            'subject_id': 3,
            'subject': 'Physics',
            'sessions': 10,
            'attended': 9,
            'rate': 90.0,
            'present': 8,
            'late': 1,
            'absent': 1,
          },
        ],
        'recent_activity': [
          {
            'id': 101,
            'date': '2026-03-11',
            'subject_id': 3,
            'subject': 'Physics',
            'scheduled_start': '09:00:00',
            'scheduled_end': '09:45:00',
            'status': 'present',
            'recorded_by': 'scan',
          },
        ],
        'per_day': [
          {
            'date': '2026-03-11',
            'records': [
              {
                'id': 101,
                'date': '2026-03-11',
                'subject_id': 3,
                'subject': 'Physics',
                'scheduled_start': '09:00:00',
                'scheduled_end': '09:45:00',
                'status': 'present',
                'recorded_by': 'scan',
              },
            ],
          },
        ],
      });

      expect(overview.overallPercentage, 91);
      expect(overview.presentCount, 18);
      expect(overview.absentCount, 2);
      expect(overview.lateCount, 1);
      expect(overview.excusedCount, 1);
      expect(overview.totalCount, 22);
      expect(overview.subjects.length, 1);
      expect(overview.subjects.first.subject, 'Physics');
      expect(overview.recentRecords.length, 1);
      expect(overview.recentRecords.first.status, AttendanceRecordStatus.present);
      expect(overview.recentRecords.first.classLabel, 'QR Check-in');
      expect(overview.perDayRecords['2026-03-11']?.length, 1);
    });

    test('ScheduleClass.fromJson parses live lecture_instances payloads', () {
      final cls = ScheduleClass.fromJson({
        'lecture_instance_id': 88,
        'date': '2026-03-15',
        'starts_at': '09:00:00',
        'ends_at': '09:45:00',
        'subject_id': 2,
        'subject': 'Physics',
        'teacher': 'Dr. Nadia',
        'room_name': 'Lab 204',
        'status': 'scheduled',
        'state': 'in_progress',
        'attendance_open': true,
        'attendance_session_id': 501,
        'chapter': 'Chapter 2',
        'lesson_topic': 'Kinematics',
      });

      expect(cls.id, '88');
      expect(cls.subject, 'Physics');
      expect(cls.teacherName, 'Dr. Nadia');
      expect(cls.room, 'Lab 204');
      expect(cls.status, ScheduleClassStatus.inProgress);
      expect(cls.attendanceState, ClassAttendanceState.scanOpen);
      expect(cls.attendanceSessionId, '501');
      expect(cls.lessonTitle, 'Chapter 2 – Kinematics');
    });
  });
}
