import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/primary_gradient_button.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../auth/domain/entities/student_user.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../widgets/logout_confirm_dialog.dart';

/// Screen 41: Profile Screen — Settings gear, Avatar with real image upload,
/// Personal Information card, menu actions, and soft-red Log Out button.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  static const int _maxAvatarBytes = 2 * 1024 * 1024; // 2 MB
  bool _isUploadingAvatar = false;

  // Default avatar palette matching Figma reference Screen 41 when no photo is set.
  static const _defaultAvatarPalette = _AvatarPalette(
    bg: Color(0xFFBCD4FE),
    face: Color(0xFF69A7FF),
    neckShadow: Color(0xFF2269E5),
    navy: Color(0xFF0A2E73),
  );

  Future<void> _onEditAvatarTap(StudentUser user) async {
    if (_isUploadingAvatar) return;
    final hasAvatar = user.avatarUrl != null && user.avatarUrl!.isNotEmpty;
    if (!hasAvatar) {
      await _pickAndUploadAvatar(user.id);
      return;
    }

    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(isArabic ? 'رفع صورة شخصية' : 'Upload Photo'),
                subtitle: Text(
                  isArabic
                      ? 'JPG, PNG, WEBP — الحد الأقصى 2 ميجابايت'
                      : 'JPG, PNG, WEBP — max 2 MB',
                ),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _pickAndUploadAvatar(user.id);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.delete_outline_rounded,
                  color: context.mostawaTheme.dangerFg,
                ),
                title: Text(
                  isArabic ? 'إزالة الصورة الشخصية' : 'Remove Photo',
                  style: TextStyle(color: context.mostawaTheme.dangerFg),
                ),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _deleteAvatar(user.id);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickAndUploadAvatar(String userId) async {
    if (_isUploadingAvatar) return;
    FilePickerResult? picked;
    try {
      picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('filePickerError'))),
        );
      }
      return;
    }

    final file = picked?.files.firstOrNull;
    if (file == null || file.path == null) return;

    if (file.size > _maxAvatarBytes) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('avatarFileTooLargeError'))),
        );
      }
      return;
    }

    setState(() => _isUploadingAvatar = true);
    try {
      await ref.read(profileRepositoryProvider).uploadAvatar(
            filePath: file.path!,
            fileName: file.name,
          );
      ref.invalidate(studentProfileProvider);
      ref.invalidate(profileAvatarBytesProvider(userId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('avatarUpdatedToast'))),
        );
      }
    } catch (e) {
      if (mounted) {
        final msg = e is ApiException
            ? e.message
            : context.tr('avatarUploadError');
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } finally {
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  Future<void> _deleteAvatar(String userId) async {
    if (_isUploadingAvatar) return;
    setState(() => _isUploadingAvatar = true);
    try {
      await ref.read(profileRepositoryProvider).deleteAvatar();
      ref.invalidate(studentProfileProvider);
      ref.invalidate(profileAvatarBytesProvider(userId));
      if (mounted) {
        final isArabic = Localizations.localeOf(context).languageCode == 'ar';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic ? 'تمت إزالة الصورة الشخصية' : 'Profile photo removed.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final msg = e is ApiException ? e.message : e.toString();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } finally {
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  Future<void> _confirmLogout() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => LogoutConfirmDialog(
        onCancel: () => Navigator.of(dialogContext).pop(),
        onConfirmLogout: () async {
          Navigator.of(dialogContext).pop();
          await ref.read(authProvider.notifier).logout();
          if (mounted) {
            context.go(AppRoutes.login);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final profileAsync = ref.watch(studentProfileProvider);

    return Scaffold(
      body: SafeArea(
        child: profileAsync.when(
          loading: () => const MostawaLoadingList(itemCount: 4),
          error: (err, _) => MostawaErrorView(
            message: err.toString(),
            onRetry: () => ref.invalidate(studentProfileProvider),
          ),
          data: (user) {
            const palette = _defaultAvatarPalette;
            final hasRemoteAvatar =
                user.avatarUrl != null && user.avatarUrl!.isNotEmpty;
            final avatarBytes = hasRemoteAvatar
                ? ref.watch(profileAvatarBytesProvider(user.id)).valueOrNull
                : null;

            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(studentProfileProvider);
                if (hasRemoteAvatar) {
                  ref.invalidate(profileAvatarBytesProvider(user.id));
                }
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                children: [
                // Header + Settings Gear Icon
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr('profile'),
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                      tooltip: context.tr('settings'),
                      icon: MostawaIcon(
                        MostawaIcons.settings,
                        color: ext.headingColor,
                        size: 24,
                      ),
                      onPressed: () => context.push(AppRoutes.settings),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Circular Vector Avatar with Edit Button
                Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 116,
                          height: 116,
                          child: _isUploadingAvatar
                              ? Container(
                                  color: palette.bg,
                                  alignment: Alignment.center,
                                  child: const CircularProgressIndicator(),
                                )
                              : (avatarBytes != null
                                  ? Image.memory(
                                      avatarBytes,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const CustomPaint(
                                        painter: _ProfileAvatarPainter(
                                          palette: palette,
                                        ),
                                      ),
                                    )
                                  : const CustomPaint(
                                      painter: _ProfileAvatarPainter(
                                        palette: palette,
                                      ),
                                    )),
                        ),
                      ),
                      PositionedDirectional(
                        bottom: -2,
                        end: -4,
                        child: InkWell(
                          onTap: () => _onEditAvatarTap(user),
                          borderRadius: BorderRadius.circular(20),
                          child: const MostawaIcon(
                            MostawaIcons.editAvatar,
                            size: 38,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user.fullName,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('studentId', {'id': user.studentCode}),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12.5,
                        color: ext.mutedColor,
                      ),
                ),
                const SizedBox(height: 14),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: ext.softSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: isDark
                          ? Border.all(color: ext.cardBorder)
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        MostawaIcon(
                          MostawaIcons.bookCheck,
                          size: 19,
                          color: ext.infoFg,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          user.gradeAndClass,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // Personal Information Card
                MostawaCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: ext.tintSurface,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Center(
                              child: MostawaIcon(
                                MostawaIcons.personalInfo,
                                color: ext.infoFg,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              context.tr('personalInformation'),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          MostawaIcon(
                            MostawaIcons.chevronRight,
                            color: ext.infoFg,
                            size: 15,
                            matchTextDirection: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _ProfileInfoRow(
                        label: isArabic ? 'البريد الإلكتروني' : 'Email',
                        value: user.email,
                      ),
                      const SizedBox(height: 14),
                      _ProfileInfoRow(
                        label: context.tr('phone'),
                        value: user.phone,
                      ),
                      const SizedBox(height: 14),
                      _ProfileInfoRow(
                        label: context.tr('dateOfBirth'),
                        value: user.dateOfBirth,
                      ),
                      const SizedBox(height: 14),
                      _ProfileInfoRow(
                        label: context.tr('gradeAndClass'),
                        value: user.gradeAndClass,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Menu List
                _ProfileMenuTile(
                  svgIcon: MostawaIcons.lockSky,
                  label: context.tr('changePassword'),
                  onTap: () => context.push(AppRoutes.changePassword),
                ),
                const SizedBox(height: 10),
                _ProfileMenuTile(
                  svgIcon: MostawaIcons.bellOutline,
                  label: context.tr('notificationSettings'),
                  onTap: () => context.push(AppRoutes.settings),
                ),
                const SizedBox(height: 10),
                _ProfileMenuTile(
                  svgIcon: MostawaIcons.helpCircle,
                  label: context.tr('helpAndSupport'),
                  onTap: () => context.push(AppRoutes.helpSupport),
                ),
                const SizedBox(height: 10),
                _ProfileMenuTile(
                  svgIcon: MostawaIcons.aboutInfo,
                  label: context.tr('aboutMostawa'),
                  onTap: () => context.push(AppRoutes.aboutMostawa),
                ),
                const SizedBox(height: 18),

                // Soft-Red Log Out Button
                SoftActionButton(
                  label: context.tr('logOut'),
                  leadingSvg: MostawaIcons.logoutRed,
                  backgroundColor: ext.dangerBg,
                  foregroundColor: ext.dangerFg,
                  height: 50,
                  borderRadius: 14,
                  onPressed: _confirmLogout,
                ),
              ],
            ),
            );
          },
        ),
      ),
    );
  }
}

class _AvatarPalette {
  const _AvatarPalette({
    required this.bg,
    required this.face,
    required this.neckShadow,
    required this.navy,
  });

  final Color bg;
  final Color face;
  final Color neckShadow;
  final Color navy;
}

class _ProfileAvatarPainter extends CustomPainter {
  const _ProfileAvatarPainter({required this.palette});

  final _AvatarPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Circular background fill
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = palette.bg,
    );

    // Shoulders / torso
    final torsoPath = Path()
      ..moveTo(w * 0.06, h * 0.96)
      ..quadraticBezierTo(w * 0.14, h * 0.72, w * 0.36, h * 0.67)
      ..lineTo(w * 0.64, h * 0.67)
      ..quadraticBezierTo(w * 0.86, h * 0.72, w * 0.94, h * 0.96)
      ..lineTo(w * 0.94, h * 1.05)
      ..lineTo(w * 0.06, h * 1.05)
      ..close();
    canvas.drawPath(torsoPath, Paint()..color = palette.navy);

    // Neck base
    final neckRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.65),
        width: w * 0.24,
        height: h * 0.18,
      ),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(neckRect, Paint()..color = palette.face);

    // Subtle neck shadow under chin
    final shadowPath = Path()
      ..moveTo(w * 0.40, h * 0.58)
      ..quadraticBezierTo(w * 0.50, h * 0.66, w * 0.60, h * 0.58)
      ..lineTo(w * 0.60, h * 0.65)
      ..quadraticBezierTo(w * 0.50, h * 0.69, w * 0.40, h * 0.65)
      ..close();
    canvas.drawPath(shadowPath, Paint()..color = palette.neckShadow);

    // Ears
    final earPaint = Paint()..color = palette.face;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.325, h * 0.42),
        width: w * 0.065,
        height: h * 0.10,
      ),
      earPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.675, h * 0.42),
        width: w * 0.065,
        height: h * 0.10,
      ),
      earPaint,
    );

    // Hair / crown back
    final hairPath = Path()
      ..moveTo(w * 0.32, h * 0.39)
      ..quadraticBezierTo(w * 0.30, h * 0.20, w * 0.50, h * 0.16)
      ..quadraticBezierTo(w * 0.70, h * 0.20, w * 0.68, h * 0.39)
      ..lineTo(w * 0.65, h * 0.42)
      ..lineTo(w * 0.35, h * 0.42)
      ..close();
    canvas.drawPath(hairPath, Paint()..color = palette.navy);

    // Face oval
    final facePath = Path()
      ..moveTo(w * 0.35, h * 0.34)
      ..quadraticBezierTo(w * 0.50, h * 0.29, w * 0.65, h * 0.34)
      ..quadraticBezierTo(w * 0.67, h * 0.50, w * 0.59, h * 0.58)
      ..quadraticBezierTo(w * 0.50, h * 0.64, w * 0.41, h * 0.58)
      ..quadraticBezierTo(w * 0.33, h * 0.50, w * 0.35, h * 0.34)
      ..close();
    canvas.drawPath(facePath, Paint()..color = palette.face);

    // Hair fringe contour on top of forehead
    final fringePath = Path()
      ..moveTo(w * 0.33, h * 0.37)
      ..quadraticBezierTo(w * 0.33, h * 0.18, w * 0.50, h * 0.16)
      ..quadraticBezierTo(w * 0.67, h * 0.18, w * 0.67, h * 0.37)
      ..quadraticBezierTo(w * 0.63, h * 0.28, w * 0.50, h * 0.28)
      ..quadraticBezierTo(w * 0.37, h * 0.28, w * 0.33, h * 0.37)
      ..close();
    canvas.drawPath(fringePath, Paint()..color = palette.navy);
  }

  @override
  bool shouldRepaint(covariant _ProfileAvatarPainter oldDelegate) =>
      oldDelegate.palette != palette;
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 106,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  color: ext.mutedColor,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontSize: 13.5,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.svgIcon,
    required this.label,
    required this.onTap,
  });

  final String svgIcon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    return MostawaCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: ext.tintSurface,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Center(
              child: MostawaIcon(svgIcon, color: ext.infoFg, size: 19),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          MostawaIcon(
            MostawaIcons.chevronRight,
            color: ext.infoFg,
            size: 15,
            matchTextDirection: true,
          ),
        ],
      ),
    );
  }
}
