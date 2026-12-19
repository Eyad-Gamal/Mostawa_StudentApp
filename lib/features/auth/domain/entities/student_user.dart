/// Authenticated student entity aligned with Mostawa Laravel 12 `/auth/login` & `/profile`.
class StudentUser {
  const StudentUser({
    required this.id,
    required this.studentCode,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.dateOfBirth,
    required this.grade,
    required this.className,
    this.username = '',
    this.role = 'student',
    this.locale = 'en',
    this.overallAttRate,
    this.avatarUrl,
  });

  final String id;
  final String studentCode;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String dateOfBirth;
  final String grade;
  final String className;
  final String username;
  final String role;
  final String locale;
  final double? overallAttRate;
  final String? avatarUrl;

  String get fullName => '$firstName $lastName'.trim();
  String get gradeAndClass {
    final parts = [grade.trim(), className.trim()]
        .where((s) => s.isNotEmpty)
        .toList();
    return parts.isNotEmpty ? parts.join(' · ') : '—';
  }
  bool get isStudent => role.toLowerCase() == 'student';

  factory StudentUser.fromJson(Map<String, dynamic> json) {
    final fullNameRaw = (json['full_name'] ?? '').toString().trim();
    final parts = fullNameRaw.isNotEmpty
        ? fullNameRaw.split(RegExp(r'\s+'))
        : <String>[];
    final first = (json['first_name']?.toString().isNotEmpty == true)
        ? json['first_name'].toString()
        : (parts.isNotEmpty ? parts.first : '');
    final last = (json['last_name']?.toString().isNotEmpty == true)
        ? json['last_name'].toString()
        : (parts.length > 1 ? parts.sublist(1).join(' ') : '');

    final studentProfile = json['student_profile'] is Map<String, dynamic>
        ? json['student_profile'] as Map<String, dynamic>
        : null;
    final classroomRaw = studentProfile?['classroom'] ?? json['classroom'];
    final classroomMap =
        classroomRaw is Map<String, dynamic> ? classroomRaw : null;
    final classroomLabel = (classroomMap?['name'] ??
            (classroomRaw is String && classroomRaw.trim().isNotEmpty
                ? classroomRaw
                : null) ??
            studentProfile?['classroom_name'] ??
            json['class_name'] ??
            '')
        .toString();
    final gradeLabel = (json['grade'] ??
            classroomMap?['grade_level'] ??
            studentProfile?['grade_level'] ??
            '')
        .toString();
    final dobRaw = json['date_of_birth']?.toString().trim();

    return StudentUser(
      id: (json['id'] ?? '').toString(),
      studentCode:
          (json['student_code'] ?? json['student_id'] ?? '').toString(),
      firstName: first,
      lastName: last,
      email: (json['email'] ?? '').toString(),
      phone: (json['whatsapp_phone'] ?? json['phone'] ?? '').toString(),
      dateOfBirth: (dobRaw != null && dobRaw.isNotEmpty) ? dobRaw : '—',
      grade: gradeLabel,
      className: classroomLabel,
      username: (json['username'] ?? '').toString(),
      role: (json['role'] ?? 'student').toString(),
      locale: (json['locale'] ?? 'en').toString(),
      overallAttRate:
          (studentProfile?['overall_att_rate'] as num?)?.toDouble(),
      avatarUrl: json['avatar_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'student_code': studentCode,
        'full_name': fullName,
        'first_name': firstName,
        'last_name': lastName,
        'username': username,
        'role': role,
        'email': email,
        'whatsapp_phone': phone,
        'date_of_birth': dateOfBirth,
        'grade': grade,
        'class_name': className,
        'locale': locale,
        'avatar_url': avatarUrl,
      };
}

class AuthSession {
  const AuthSession({
    required this.token,
    required this.user,
    this.mustChangePassword = false,
  });

  final String token;
  final StudentUser user;
  final bool mustChangePassword;
}
