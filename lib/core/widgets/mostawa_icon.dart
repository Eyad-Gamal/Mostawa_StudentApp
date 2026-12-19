import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';

/// Curated Figma SVG icon registry extracted from `icons/`.
class MostawaIcons {
  MostawaIcons._();

  static const String _base = 'assets/icons/';

  // Bottom Navigation (5 tabs: filled + outline)
  static const String navHomeFilled = '${_base}nav_home_filled.svg';
  static const String navHomeOutline = '${_base}nav_home_outline.svg';
  static const String navScheduleFilled = '${_base}nav_schedule_filled.svg';
  static const String navScheduleOutline = '${_base}nav_schedule_outline.svg';
  static const String navGradesFilled = '${_base}nav_grades_filled.svg';
  static const String navGradesOutline = '${_base}nav_grades_outline.svg';
  static const String navAttendanceFilled = '${_base}nav_attendance_filled.svg';
  static const String navAttendanceOutline = '${_base}nav_attendance.svg';
  static const String navProfileFilled = '${_base}nav_profile_filled.svg';
  static const String navProfileOutline = '${_base}nav_profile.svg';

  // Subjects
  static const String subjectMath = '${_base}subject_math.svg';
  static const String subjectEnglish = '${_base}subject_english.svg';
  static const String subjectScience = '${_base}subject_science.svg';
  static const String subjectPhysics = '${_base}subject_physics.svg';
  static const String subjectSocial = '${_base}subject_social.svg';

  // Navigation & Arrows
  static const String chevronBack = '${_base}chevron_back.svg';
  static const String chevronRight = '${_base}chevron_right.svg';
  static const String chevronDown = '${_base}chevron_down.svg';
  static const String arrowForward = '${_base}arrow_forward.svg';
  static const String arrowBack = '${_base}arrow_back.svg';
  static const String calendarPrev = '${_base}calendar_prev.svg';
  static const String calendarNext = '${_base}calendar_next.svg';
  static const String closeX = '${_base}close_x.svg';

  // Home, Notifications & QR
  static const String bellOutline = '${_base}bell_outline.svg';
  static const String bellFilled = '${_base}bell_filled.svg';
  static const String qrCode = '${_base}qr_code.svg';
  static const String qrScanFrame = '${_base}qr_scan_frame.svg';
  static const String brainAi = '${_base}brain_ai.svg';
  static const String document = '${_base}document.svg';
  static const String quizBubble = '${_base}quiz_bubble.svg';
  static const String clipboardCheck = '${_base}clipboard_check.svg';
  static const String clipboardGradient = '${_base}clipboard_gradient.svg';
  static const String calendarQuiz = '${_base}calendar_quiz.svg';
  static const String calendarGradient = '${_base}calendar_gradient.svg';
  static const String calendarNavy = '${_base}calendar_navy.svg';
  static const String clockFilledRed = '${_base}clock_filled_red.svg';

  // Assignments
  static const String eye = '${_base}eye.svg';
  static const String infoOutline = '${_base}info_outline.svg';
  static const String infoFilled = '${_base}info_filled.svg';
  static const String cloudUpload = '${_base}cloud_upload.svg';
  static const String download = '${_base}download.svg';
  static const String replaceSwap = '${_base}replace_swap.svg';
  static const String medalGold = '${_base}medal_gold.svg';
  static const String feedbackChat = '${_base}feedback_chat.svg';

  // Status & Semantic
  static const String clockAmber = '${_base}clock_amber.svg';
  static const String clockRed = '${_base}clock_red.svg';
  static const String clockSky = '${_base}clock_sky.svg';
  static const String clockOutline = '${_base}clock_outline.svg';
  static const String hourglassAmber = '${_base}hourglass_amber.svg';
  static const String hourglassRed = '${_base}hourglass_red.svg';
  static const String checkFilledGreen = '${_base}check_filled_green.svg';
  static const String checkCircleGreen = '${_base}check_circle_green.svg';
  static const String checkSimple = '${_base}check_simple.svg';
  static const String warningTriangleRed = '${_base}warning_triangle_red.svg';
  static const String warningFilledRed = '${_base}warning_filled_red.svg';
  static const String presentCircle = '${_base}present_circle.svg';
  static const String absentCircle = '${_base}absent_circle.svg';

  // Schedule & Class Detail
  static const String personOutline = '${_base}person_outline.svg';
  static const String teacherSky = '${_base}teacher_sky.svg';
  static const String locationPin = '${_base}location_pin.svg';
  static const String locationSky = '${_base}location_sky.svg';
  static const String usersGroup = '${_base}users_group.svg';
  static const String lightbulb = '${_base}lightbulb.svg';

  // Grades & Attendance
  static const String trendUp = '${_base}trend_up.svg';
  static const String fileDocSky = '${_base}file_doc_sky.svg';
  static const String medalSky = '${_base}medal_sky.svg';
  static const String assignmentCheckSky = '${_base}assignment_check_sky.svg';
  static const String calendarAttendance = '${_base}calendar_attendance.svg';
  static const String bookCheck = '${_base}book_check.svg';

  // Profile & Settings
  static const String settings = '${_base}settings.svg';
  static const String editAvatar = '${_base}edit_avatar.svg';
  static const String personalInfo = '${_base}personal_info.svg';
  static const String lockSky = '${_base}lock_sky.svg';
  static const String helpCircle = '${_base}help_circle.svg';
  static const String aboutInfo = '${_base}about_info.svg';
  static const String logoutRed = '${_base}logout_red.svg';
  static const String moonStars = '${_base}moon_stars.svg';
  static const String globeLanguage = '${_base}globe_language.svg';
}

/// Renders an official Figma SVG icon with optional tint color and RTL direction mirroring.
/// Automatically protects multi-color, gradient, and white-cutout SVGs from flat `srcIn` tinting.
class MostawaIcon extends StatelessWidget {
  const MostawaIcon(
    this.assetPath, {
    super.key,
    this.size = 24,
    this.color,
    this.matchTextDirection = false,
    this.forceTint = false,
  });

  final String assetPath;
  final double size;
  final Color? color;
  final bool matchTextDirection;
  final bool forceTint;

  /// SVGs containing multiple distinct colors, gradients, or white inner strokes
  /// that would be destroyed by flat `BlendMode.srcIn` tinting.
  static const Set<String> _multiColorAssets = {
    MostawaIcons.absentCircle,
    MostawaIcons.presentCircle,
    MostawaIcons.checkFilledGreen,
    MostawaIcons.warningFilledRed,
    MostawaIcons.infoFilled,
    MostawaIcons.clockFilledRed,
    MostawaIcons.calendarQuiz,
    MostawaIcons.calendarGradient,
    MostawaIcons.clipboardGradient,
    MostawaIcons.quizBubble,
    MostawaIcons.trendUp,
    MostawaIcons.lightbulb,
    MostawaIcons.editAvatar,
  };

  /// Navy duotone SVGs (`opacity="0.2"` fill + `#202E97` stroke) that should
  /// keep their original duotone rendering in Light Mode unless explicitly tinted
  /// with a semantic accent color.
  static const Set<String> _duotoneNavyAssets = {
    MostawaIcons.document,
    MostawaIcons.brainAi,
    MostawaIcons.calendarNavy,
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Color? effectiveTint = color;

    if (!forceTint) {
      if (_multiColorAssets.contains(assetPath)) {
        // Never flatten multi-color, gradient, or white-cutout SVGs with srcIn.
        effectiveTint = null;
      } else if (_duotoneNavyAssets.contains(assetPath)) {
        if (!isDark &&
            (color == null ||
                color == AppColors.primaryNavy ||
                color == const Color(0xFF1E3A8A))) {
          // Preserve original Figma duotone (#202E97 stroke + 0.2 opacity fill) in Light Mode.
          effectiveTint = null;
        } else if (isDark &&
            (color == null ||
                color == AppColors.primaryNavy ||
                color == const Color(0xFF1E3A8A))) {
          // Ensure crisp light duotone contrast in Dark Mode (srcIn preserves 0.2 fill alpha).
          effectiveTint = AppColors.darkHeading;
        }
      }
    }

    return SvgPicture.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      matchTextDirection: matchTextDirection,
      colorFilter: effectiveTint != null
          ? ColorFilter.mode(effectiveTint, BlendMode.srcIn)
          : null,
    );
  }
}
