import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_bottom_sheet.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/responsive_center.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/exam_card.dart';
import 'widgets/exam_detail_sheet.dart';
import 'widgets/info_tile.dart';
import 'widgets/notification_sheet.dart';
import 'widgets/tips_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const double _headerHeight = 168;

  void _openNotifications(BuildContext context) {
    final state = AppScope.read(context);
    // Simpan status "baru" sebelum ditandai terbaca agar tetap terlihat.
    final items = state.notifications;
    state.markNotificationsRead();
    showAppBottomSheet<void>(
      context,
      builder: (_) => NotificationSheet(notifications: items),
    );
  }

  void _openExamDetail(BuildContext context) {
    final exam = AppScope.read(context).activeExam!;
    showAppBottomSheet<void>(
      context,
      builder: (_) => ExamDetailSheet(exam: exam),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final participant = state.participant;
    final exam = state.activeExam;
    if (participant == null || exam == null) return const SizedBox.shrink();

    final topInset = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: ColoredBox(
        color: AppColors.background,
        child: SingleChildScrollView(
          child: Stack(
            children: [
              Container(
                height: topInset + _headerHeight,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                ),
              ),
              Positioned(top: -60, right: -40, child: _DecorCircle(size: 200)),
              Positioned(
                top: topInset + 40,
                left: -50,
                child: _DecorCircle(size: 120),
              ),
              Positioned(
                top: topInset + _headerHeight - 32,
                left: 0,
                right: 0,
                child: Container(
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppRadius.xl + 4),
                    ),
                  ),
                ),
              ),
              ResponsiveCenter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    topInset + AppSpacing.lg,
                    AppSpacing.page,
                    AppSpacing.xxl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DashboardHeader(
                        participant: participant,
                        showNotificationBadge:
                            state.settings.examNotifications &&
                            state.unreadNotificationCount > 0,
                        onNotificationTap: () => _openNotifications(context),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      ExamCard(exam: exam, result: state.activeExamResult),
                      const SizedBox(height: AppSpacing.xxl),
                      SectionHeader(
                        title: 'Informasi',
                        actionLabel: 'Lihat Detail',
                        onAction: () => _openExamDetail(context),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: InfoTile(
                                icon: LucideIcons.calendarDays,
                                label: 'Tanggal',
                                value: DateFormatter.shortDate(
                                  exam.scheduledAt,
                                ),
                                caption: DateFormatter.time(exam.scheduledAt),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: InfoTile(
                                icon: LucideIcons.clock3,
                                label: 'Durasi',
                                value: '${exam.durationMinutes} Menit',
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: InfoTile(
                                icon: LucideIcons.fileText,
                                label: 'Jumlah Soal',
                                value: '${exam.totalQuestions} Soal',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      const TipsCard(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DecorCircle extends StatelessWidget {
  const _DecorCircle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.06),
        ),
      ),
    );
  }
}
