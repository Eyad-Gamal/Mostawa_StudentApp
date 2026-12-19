import 'dart:io';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_app_bar.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/primary_gradient_button.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../domain/entities/assignment.dart';
import '../providers/assignments_provider.dart';
import '../widgets/assignment_ui_widgets.dart';

/// Screens 12–15: Assignment Details supporting all 4 submission states
/// (To Do with file upload, Under Review, Submitted/Graded, and Overdue).
class AssignmentDetailsScreen extends ConsumerStatefulWidget {
  const AssignmentDetailsScreen({super.key, required this.assignmentId});

  final String assignmentId;

  @override
  ConsumerState<AssignmentDetailsScreen> createState() =>
      _AssignmentDetailsScreenState();
}

class _AssignmentDetailsScreenState
    extends ConsumerState<AssignmentDetailsScreen> {
  static const int _maxUploadBytes = 10 * 1024 * 1024; // 10 MB backend limit
  static const List<String> _allowedExtensions = [
    'pdf',
    'doc',
    'docx',
    'xlsx',
    'xls',
    'png',
    'jpg',
    'jpeg',
    'zip',
  ];

  String? _selectedFilePath;
  String? _selectedFileName;
  String? _selectedFileSize;
  bool _isSubmitting = false;
  bool _isDownloadingAttachment = false;
  bool _isDownloadingSubmission = false;

  String _formatByteSize(int bytes) {
    final kb = (bytes / 1024).clamp(1, 999999);
    return kb >= 1024
        ? '${(kb / 1024).toStringAsFixed(1)} MB'
        : '${kb.round()} KB';
  }

  Future<void> _pickFile() async {
    final tooLargeMsg = context.tr('fileTooLargeError');
    final pickerErrorMsg = context.tr('filePickerError');
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: _allowedExtensions,
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.size > _maxUploadBytes) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(tooLargeMsg)),
            );
          }
          return;
        }
        final path = file.path?.trim();
        if (path == null || path.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(pickerErrorMsg)),
            );
          }
          return;
        }
        setState(() {
          _selectedFilePath = path;
          _selectedFileName = file.name;
          _selectedFileSize = _formatByteSize(file.size);
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(pickerErrorMsg)),
        );
      }
    }
  }

  Future<void> _saveDownloadedBytes(String fileName, List<int> bytes) async {
    try {
      final safeName = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      final file = File(
        '${Directory.systemTemp.path}${Platform.pathSeparator}$safeName',
      );
      await file.writeAsBytes(bytes, flush: true);
    } catch (_) {
      // Ignore local temp write errors; authenticated download already succeeded.
    }
  }

  Future<void> _downloadAttachment(Assignment assignment) async {
    if (_isDownloadingAttachment) return;
    final isAr = context.l10n.isArabic;
    final fileName = assignment.attachment?.name ?? (isAr ? 'مرفق' : 'Attachment');
    final downloadErrorMsg = context.tr('fileDownloadError');
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isDownloadingAttachment = true);
    try {
      final bytes = await ref
          .read(assignmentsRepositoryProvider)
          .downloadAttachment(assignment.id);
      if (bytes.isEmpty) {
        if (mounted) {
          messenger.showSnackBar(SnackBar(content: Text(downloadErrorMsg)));
        }
        return;
      }
      await _saveDownloadedBytes(fileName, bytes);
      final sizeLabel = _formatByteSize(bytes.length);
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              context.tr(
                'fileDownloadedSuccess',
                {'file': '$fileName ($sizeLabel)'},
              ),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceFirst(RegExp(r'^ApiException\([^)]*\):\s*'), ''),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDownloadingAttachment = false);
    }
  }

  Future<void> _downloadSubmission(Assignment assignment) async {
    if (_isDownloadingSubmission) return;
    final isAr = context.l10n.isArabic;
    final fileName = assignment.submittedFileName?.trim().isNotEmpty == true
        ? assignment.submittedFileName!.trim()
        : (isAr ? 'ملف_التسليم' : 'submission');
    final downloadErrorMsg = context.tr('fileDownloadError');
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isDownloadingSubmission = true);
    try {
      final bytes = await ref
          .read(assignmentsRepositoryProvider)
          .downloadSubmission(assignment.id);
      if (bytes.isEmpty) {
        if (mounted) {
          messenger.showSnackBar(SnackBar(content: Text(downloadErrorMsg)));
        }
        return;
      }
      await _saveDownloadedBytes(fileName, bytes);
      final sizeLabel = _formatByteSize(bytes.length);
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              context.tr(
                'fileDownloadedSuccess',
                {'file': '$fileName ($sizeLabel)'},
              ),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceFirst(RegExp(r'^ApiException\([^)]*\):\s*'), ''),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDownloadingSubmission = false);
    }
  }

  Future<void> _replaceSubmittedFile(Assignment assignment) async {
    await _pickFile();
    if (_selectedFilePath == null || _selectedFileName == null || !mounted) {
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      await ref.read(assignmentsRepositoryProvider).replaceSubmission(
            assignmentId: assignment.id,
            filePath: _selectedFilePath!,
            fileName: _selectedFileName!,
            fileSizeLabel: _selectedFileSize ?? '',
          );
      ref.invalidate(assignmentDetailProvider(widget.assignmentId));
      ref.invalidate(allAssignmentsProvider);
      ref.invalidate(assignmentsListProvider);
      if (mounted) {
        setState(() {
          _selectedFilePath = null;
          _selectedFileName = null;
          _selectedFileSize = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('assignmentSubmittedToast'))),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceFirst(RegExp(r'^ApiException\([^)]*\):\s*'), ''),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _submitFile(Assignment assignment) async {
    if (_selectedFilePath == null || _selectedFileName == null) return;
    setState(() => _isSubmitting = true);
    try {
      await ref.read(assignmentsRepositoryProvider).submitAssignment(
            assignmentId: assignment.id,
            filePath: _selectedFilePath!,
            fileName: _selectedFileName!,
            fileSizeLabel: _selectedFileSize ?? '',
          );
      ref.invalidate(assignmentDetailProvider(widget.assignmentId));
      ref.invalidate(allAssignmentsProvider);
      ref.invalidate(assignmentsListProvider);
      if (mounted) {
        setState(() {
          _selectedFilePath = null;
          _selectedFileName = null;
          _selectedFileSize = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('assignmentSubmittedToast'))),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final detailAsync =
        ref.watch(assignmentDetailProvider(widget.assignmentId));

    return Scaffold(
      appBar: MostawaAppBar(
        title: context.tr('assignmentDetails'),
      ),
      body: detailAsync.when(
        loading: () => const MostawaLoadingList(itemCount: 3),
        error: (err, _) => MostawaErrorView(
          message: err.toString(),
          onRetry: () =>
              ref.invalidate(assignmentDetailProvider(widget.assignmentId)),
        ),
        data: (assignment) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
            children: [
              // Subject Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AssignmentSubjectTile(
                    subject: assignment.subject,
                    size: 74,
                    iconSize: 34,
                    borderRadius: 16,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          assignment.subject.trim().isEmpty
                              ? assignment.title
                              : (assignment.subject == 'Math'
                                  ? 'Mathematics'
                                  : assignment.subject),
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                              ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          assignment.subtitle,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: ext.headingColor.withAlpha(220),
                                  ),
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            const MostawaIcon(
                              MostawaIcons.calendarQuiz,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Assigned: ${assignment.assignedRange}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      fontSize: 12.5,
                                      color: ext.headingColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        if (assignment.isDueToday) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? ext.dangerBg
                                  : const Color(0xFFFFEFEA),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              context.tr('dueToday'),
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? ext.dangerFg
                                    : const Color(0xFFE86144),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Attached Files
              if (assignment.attachment != null) ...[
                Row(
                  children: [
                    Transform.rotate(
                      angle: -math.pi / 4,
                      child: Icon(
                        Icons.link_rounded,
                        color: ext.headingColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      context.tr('attachedFiles'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Material(
                  color: isDark ? ext.softSurface : const Color(0xFFF4F7FE),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _downloadAttachment(assignment),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const PdfDocumentIcon(size: 30),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  assignment.attachment!.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: ext.headingColor,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  assignment.attachment!.sizeLabel,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                        color: ext.headingColor.withAlpha(200),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          _isDownloadingAttachment
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: ext.infoFg,
                                  ),
                                )
                              : MostawaIcon(
                                  MostawaIcons.download,
                                  color: ext.infoFg,
                                  size: 22,
                                ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Assignment Instructions
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? ext.softSurface : const Color(0xFFF4F7FE),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: isDark
                              ? ext.tintSurface
                              : const Color(0xFFE7EFFF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: MostawaIcon(
                            MostawaIcons.infoOutline,
                            color: ext.headingColor,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('assignmentInstructions'),
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: ext.headingColor,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            assignment.instructions,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: ext.headingColor.withAlpha(215),
                                  height: 1.4,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submission Section Header + 4 State UIs
              _buildSubmissionHeader(context, assignment),
              const SizedBox(height: 14),
              switch (assignment.status) {
                AssignmentStatus.toDo => _buildToDoState(context, assignment),
                AssignmentStatus.underReview =>
                  _buildUnderReviewState(context, assignment),
                AssignmentStatus.submitted =>
                  _buildSubmittedState(context, assignment),
                AssignmentStatus.overdue =>
                  _buildOverdueState(context, assignment),
              },
            ],
          );
        },
      ),
    );
  }

  Widget _buildSubmissionHeader(BuildContext context, Assignment assignment) {
    final ext = context.mostawaTheme;
    final String subtitle = switch (assignment.status) {
      AssignmentStatus.toDo => context.tr('uploadBeforeDeadline'),
      AssignmentStatus.underReview =>
        context.tr('submittedOn', {'date': assignment.submittedAtLabel ?? ''}),
      AssignmentStatus.submitted =>
        context.tr('submittedOn', {'date': assignment.submittedAtLabel ?? ''}),
      AssignmentStatus.overdue => context.tr('noFileSubmitted'),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('yourSubmission'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: ext.headingColor.withAlpha(200),
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        AssignmentStatusBadge(
          status: assignment.status,
          useOutlineSubmittedIcon: true,
        ),
      ],
    );
  }

  /// State 14: To Do — Dashed upload zone + file picker + selected file preview + Submit CTA.
  Widget _buildToDoState(BuildContext context, Assignment assignment) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: ext.cardSurface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: _pickFile,
            borderRadius: BorderRadius.circular(16),
            child: CustomPaint(
              painter: _DashedBorderPainter(color: ext.infoFg),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
                child: Column(
                  children: [
                    MostawaIcon(
                      MostawaIcons.cloudUpload,
                      size: 36,
                      color: ext.headingColor,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.tr('uploadYourFile'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: ext.headingColor,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr('tapToChooseFile'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: ext.headingColor.withAlpha(210),
                            height: 1.4,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_selectedFileName != null) ...[
          const SizedBox(height: 16),
          MostawaCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    const PdfDocumentIcon(size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedFileName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: ext.headingColor,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _selectedFileSize ?? '',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      color: ext.headingColor.withAlpha(200),
                                    ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => setState(() {
                        _selectedFilePath = null;
                        _selectedFileName = null;
                        _selectedFileSize = null;
                      }),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: MostawaIcon(
                          MostawaIcons.closeX,
                          size: 17,
                          color: ext.infoFg,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SoftActionButton(
                  label: context.tr('replaceFile'),
                  leadingSvg: MostawaIcons.replaceSwap,
                  height: 44,
                  borderRadius: 12,
                  backgroundColor:
                      isDark ? ext.tintSurface : const Color(0xFFE6EEFF),
                  foregroundColor: ext.headingColor,
                  onPressed: _pickFile,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PrimaryGradientButton(
            label: context.tr('submitAssignment'),
            isLoading: _isSubmitting,
            onPressed: () => _submitFile(assignment),
          ),
        ],
      ],
    );
  }

  /// State 12: Under Review — Amber review card + uploaded file + estimated review time.
  Widget _buildUnderReviewState(BuildContext context, Assignment assignment) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final amberBg = isDark ? ext.warningBg : const Color(0xFFFEF3CC);
    final amberFg = isDark ? ext.warningFg : const Color(0xFFAD7700);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MostawaCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: amberBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: MostawaIcon(
                    MostawaIcons.hourglassAmber,
                    color: amberFg,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark ? ext.warningBg : const Color(0xFFFEF4D2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  context.tr('reviewInProgress'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: amberFg,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.tr('workBeingReviewed'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                context.tr(
                    'workBeingReviewedDesc', {'teacher': assignment.teacherName}),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: ext.headingColor.withAlpha(205),
                      height: 1.45,
                    ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  MostawaIcon(
                    MostawaIcons.fileDocSky,
                    color: ext.infoFg,
                    size: 26,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (assignment.submittedFileName?.trim().isNotEmpty ==
                                  true)
                              ? assignment.submittedFileName!.trim()
                              : (context.l10n.isArabic
                                  ? 'ملف التسليم'
                                  : 'Submitted file'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: ext.headingColor,
                                  ),
                        ),
                        if (assignment.submittedFileSize != null &&
                            assignment.submittedFileSize!.trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            assignment.submittedFileSize!.trim(),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: ext.headingColor.withAlpha(190),
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: _isDownloadingSubmission
                        ? null
                        : () => _downloadSubmission(assignment),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: _isDownloadingSubmission
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: ext.infoFg,
                              ),
                            )
                          : MostawaIcon(
                              MostawaIcons.download,
                              color: ext.infoFg,
                              size: 22,
                            ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: ext.cardBorder.withAlpha(isDark ? 90 : 120),
                ),
              ),
              Row(
                children: [
                  MostawaIcon(
                    MostawaIcons.clockSky,
                    color: ext.infoFg,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('estimatedReviewTime'),
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: ext.headingColor.withAlpha(190),
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr('withinReviewDays'),
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: ext.headingColor,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SoftActionButton(
          label: context.tr('replaceFile'),
          leadingSvg: MostawaIcons.replaceSwap,
          height: 44,
          borderRadius: 12,
          backgroundColor:
              isDark ? ext.tintSurface : const Color(0xFFE6EEFF),
          foregroundColor: ext.headingColor,
          onPressed:
              _isSubmitting ? null : () => _replaceSubmittedFile(assignment),
        ),
        const SizedBox(height: 10),
        SoftActionButton(
          label: context.tr('withdrawSubmission'),
          leadingIcon: Icons.undo_rounded,
          height: 44,
          borderRadius: 12,
          backgroundColor: ext.dangerBg,
          foregroundColor: ext.dangerFg,
          onPressed: _isSubmitting
              ? null
              : () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final toastMsg = context.tr('submissionWithdrawnToast');
                  setState(() => _isSubmitting = true);
                  try {
                    await ref
                        .read(assignmentsRepositoryProvider)
                        .withdrawSubmission(assignment.id);
                    ref.invalidate(
                        assignmentDetailProvider(widget.assignmentId));
                    ref.invalidate(allAssignmentsProvider);
                    ref.invalidate(assignmentsListProvider);
                    if (mounted) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(toastMsg)),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            e.toString().replaceFirst(
                                RegExp(r'^ApiException\([^)]*\):\s*'), ''),
                          ),
                        ),
                      );
                    }
                  } finally {
                    if (mounted) setState(() => _isSubmitting = false);
                  }
                },
        ),
      ],
    );
  }

  /// State 13: Submitted / Graded — Your Result card + stats + Teacher Feedback card.
  Widget _buildSubmittedState(BuildContext context, Assignment assignment) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final result = assignment.gradeResult;
    if (result == null) {
      return _buildUnderReviewState(context, assignment);
    }

    final successFg = isDark ? ext.successFg : const Color(0xFF18B86E);
    final successBg = isDark ? ext.successBg : const Color(0xFFE6FAF0);
    final dividerColor = ext.cardBorder.withAlpha(isDark ? 90 : 120);

    return Column(
      children: [
        MostawaCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: isDark ? ext.warningBg : null,
                      gradient: isDark
                          ? null
                          : const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFFFF3C4), Color(0xFFFFE58F)],
                            ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: MostawaIcon(
                        MostawaIcons.medalGold,
                        color:
                            isDark ? ext.warningFg : const Color(0xFFE5A500),
                        size: 32,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('yourResult'),
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: ext.headingColor,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${result.score}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineLarge
                                  ?.copyWith(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: ext.headingColor,
                                    height: 1.1,
                                  ),
                            ),
                            Text(
                              '/${result.maxScore}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: ext.headingColor,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          result.remark,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: successFg,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: successBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      result.gradeLetter,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: successFg,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              MostawaProgressBar(value: result.ratio, height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: dividerColor,
                ),
              ),
              Row(
                children: [
                  _ResultStat(
                    value: '${result.totalQuestions}',
                    label: context.tr('questions'),
                    valueColor: ext.infoFg,
                    labelColor: ext.headingColor,
                  ),
                  Container(width: 1, height: 34, color: dividerColor),
                  _ResultStat(
                    value: '${result.correctQuestions}',
                    label: context.tr('correct'),
                    valueColor: ext.infoFg,
                    labelColor: ext.headingColor,
                  ),
                  Container(width: 1, height: 34, color: dividerColor),
                  _ResultStat(
                    value: '${result.needsReviewQuestions}',
                    label: context.tr('needsReview'),
                    valueColor: ext.infoFg,
                    labelColor: ext.headingColor,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? ext.softSurface : const Color(0xFFF4F7FE),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: isDark ? ext.infoBg : const Color(0xFFE4EEFF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: MostawaIcon(
                    MostawaIcons.feedbackChat,
                    color: ext.infoFg,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('teacherFeedback'),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: ext.headingColor,
                          ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      result.teacherFeedback,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: ext.headingColor.withAlpha(215),
                            height: 1.45,
                          ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '— ${result.teacherName}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                            color: ext.headingColor.withAlpha(200),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// State 15: Overdue — Red closed banner + deadline timestamp.
  Widget _buildOverdueState(BuildContext context, Assignment assignment) {
    final ext = context.mostawaTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dangerFg = isDark ? ext.dangerFg : const Color(0xFFF34D48);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
      decoration: BoxDecoration(
        color: isDark ? ext.dangerBg : const Color(0xFFFFF0F2),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0D0F172A),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: MostawaIcon(
              MostawaIcons.warningTriangleRed,
              color: dangerFg,
              size: 36,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            context.tr('submissionClosed'),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: dangerFg,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            context.tr('deadlinePassed'),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            context.tr('deadlinePassedDesc'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: ext.headingColor.withAlpha(215),
                  height: 1.45,
                ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              MostawaIcon(
                MostawaIcons.clockRed,
                color: dangerFg,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('deadline'),
                      style: TextStyle(
                        fontSize: 11,
                        color: ext.headingColor.withAlpha(200),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      assignment.deadlineFullLabel,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: ext.headingColor,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  const _ResultStat({
    required this.value,
    required this.label,
    required this.valueColor,
    required this.labelColor,
  });

  final String value;
  final String label;
  final Color valueColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(16),
    );
    final path = Path()..addRRect(rrect);
    const dashWidth = 5.5;
    const dashGap = 5.0;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dashWidth, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
