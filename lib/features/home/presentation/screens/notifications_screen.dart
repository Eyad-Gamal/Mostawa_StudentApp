import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_app_bar.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_icon.dart';
import '../../../../core/widgets/primary_gradient_button.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../domain/entities/notification_item.dart';
import '../providers/home_provider.dart';

/// Screen 29: Notifications list with typed icons, read/unread styling, and Mark all as read CTA.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: MostawaAppBar(title: context.tr('notifications')),
      body: notificationsAsync.when(
        loading: () => const MostawaLoadingList(itemCount: 5),
        error: (err, _) => MostawaErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(notificationsProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return MostawaEmptyView(
              icon: Icons.notifications_off_outlined,
              title: context.tr('noNotifications'),
              subtitle: context.tr('noNotificationsDesc'),
            );
          }

          final hasUnread = items.any((n) => !n.isRead);

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Dismissible(
                      key: ValueKey('notif_${item.id}'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: AlignmentDirectional.centerEnd,
                        padding: const EdgeInsetsDirectional.only(end: 20),
                        decoration: BoxDecoration(
                          color: context.mostawaTheme.dangerBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: context.mostawaTheme.dangerFg,
                          size: 24,
                        ),
                      ),
                      onDismissed: (_) {
                        ref
                            .read(notificationsProvider.notifier)
                            .deleteNotification(item.id);
                      },
                      child: _NotificationCard(
                        item: item,
                        onTap: () async {
                          await ref
                              .read(notificationsProvider.notifier)
                              .markAsRead(item.id);
                          if (!context.mounted) return;
                          switch (item.type) {
                            case NotificationType.newAssignment:
                              if (item.targetId != null) {
                                context.push(AppRoutes.assignmentDetailsPath(
                                    item.targetId!));
                              } else {
                                context.push(AppRoutes.assignments);
                              }
                            case NotificationType.quizResult:
                              if (item.targetId != null) {
                                context.push(
                                    AppRoutes.quizResultPath(item.targetId!));
                              } else {
                                context.push(AppRoutes.quizzes);
                              }
                            case NotificationType.learningGapAlert:
                              context.push(AppRoutes.learningGaps);
                            case NotificationType.attendanceReminder:
                              context.go(AppRoutes.attendance);
                            case NotificationType.scheduleUpdate:
                              context.go(AppRoutes.schedule);
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                  child: PrimaryGradientButton(
                    label: context.tr('markAllAsRead'),
                    leadingIcon: Icons.check_circle_rounded,
                    height: 50,
                    borderRadius: 14,
                    onPressed: hasUnread
                        ? () => ref
                            .read(notificationsProvider.notifier)
                            .markAllAsRead()
                        : null,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.item, required this.onTap});

  final NotificationItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    final (Widget iconWidget, Color bg) = switch (item.type) {
      NotificationType.newAssignment => (
          MostawaIcon(
            MostawaIcons.clipboardCheck,
            color: ext.infoFg,
            size: 24,
          ),
          ext.infoBg,
        ),
      NotificationType.attendanceReminder => (
          MostawaIcon(
            MostawaIcons.bellOutline,
            color: ext.infoFg,
            size: 24,
          ),
          ext.infoBg,
        ),
      NotificationType.quizResult => (
          Icon(
            Icons.emoji_events_rounded,
            color: ext.warningFg,
            size: 24,
          ),
          ext.warningBg,
        ),
      NotificationType.learningGapAlert => (
          const MostawaIcon(
            MostawaIcons.warningFilledRed,
            size: 24,
          ),
          ext.dangerBg,
        ),
      NotificationType.scheduleUpdate => (
          MostawaIcon(
            MostawaIcons.calendarQuiz,
            color: ext.purpleFg,
            size: 24,
            forceTint: true,
          ),
          ext.purpleBg,
        ),
    };

    return MostawaCard(
      onTap: onTap,
      backgroundColor: ext.cardSurface,
      borderColor: item.isRead ? ext.cardBorder : ext.infoFg.withAlpha(105),
      borderRadius: 16,
      padding: const EdgeInsets.all(14),
      child: Opacity(
        opacity: item.isRead ? 0.78 : 1.0,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(child: iconWidget),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.timeAgo,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: ext.infoFg,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.body,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 12.5,
                          color: ext.headingColor.withAlpha(190),
                          height: 1.35,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
