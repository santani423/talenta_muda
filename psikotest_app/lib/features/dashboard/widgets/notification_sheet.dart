import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/models/app_notification.dart';

class NotificationSheet extends StatelessWidget {
  const NotificationSheet({super.key, required this.notifications});

  final List<AppNotification> notifications;

  @override
  Widget build(BuildContext context) {
    return AppSheetScaffold(
      title: 'Notifikasi',
      subtitle: notifications.isEmpty
          ? null
          : '${notifications.length} pemberitahuan',
      child: notifications.isEmpty
          ? const EmptyState(
              icon: LucideIcons.bellOff,
              title: 'Belum ada notifikasi',
              message: 'Pemberitahuan terkait ujian akan muncul di sini.',
            )
          : Column(
              children: [
                for (final n in notifications) _NotificationTile(item: n),
              ],
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item});

  final AppNotification item;

  IconData get _icon => switch (item.type) {
    NotificationType.schedule => LucideIcons.calendarClock,
    NotificationType.result => LucideIcons.chartColumn,
    NotificationType.tips => LucideIcons.lightbulb,
  };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        showShadow: false,
        color: item.isRead ? AppColors.surface : AppColors.lavenderSoft,
        borderColor: item.isRead ? AppColors.border : AppColors.secondary,
        padding: const EdgeInsets.all(AppSpacing.md + 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBubble(
              icon: _icon,
              size: 40,
              backgroundColor: item.isRead
                  ? AppColors.lavenderSoft
                  : AppColors.surface,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(item.title, style: textTheme.titleSmall),
                      ),
                      if (!item.isRead)
                        const StatusBadge(
                          label: 'Baru',
                          color: Colors.white,
                          backgroundColor: AppColors.primary,
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(item.message, style: textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    DateFormatter.shortDateTime(item.createdAt),
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.textHint,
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
