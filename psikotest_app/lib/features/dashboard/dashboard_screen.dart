import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/responsive_center.dart';
import '../../data/models/exam.dart';
import '../../navigation/app_routes.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/exam_card.dart';
import 'widgets/tips_card.dart';

/// Beranda: daftar ujian peserta beserta status setiap part dari server.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const double _headerHeight = 150;
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_requested) {
      _requested = true;
      final state = AppScope.read(context);
      if (!state.examsLoaded) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) state.refreshExams();
        });
      }
    }
  }

  Future<void> _openExam(ExamOverview exam) async {
    final state = AppScope.read(context);
    await Navigator.of(
      context,
    ).pushNamed(AppRoutes.examSession, arguments: exam.code);
    if (mounted) await state.refreshExams();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final participant = state.participant;
    if (participant == null) return const SizedBox.shrink();

    final topInset = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: ColoredBox(
        color: AppColors.background,
        child: RefreshIndicator(
          onRefresh: state.refreshExams,
          edgeOffset: topInset,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Stack(
              children: [
                Container(
                  height: topInset + _headerHeight,
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                  ),
                ),
                const Positioned(
                  top: -60,
                  right: -40,
                  child: _DecorCircle(size: 200),
                ),
                Positioned(
                  top: topInset + 40,
                  left: -50,
                  child: const _DecorCircle(size: 120),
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
                        DashboardHeader(participant: participant),
                        const SizedBox(height: AppSpacing.xxl + 4),
                        ..._buildExams(state),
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
      ),
    );
  }

  List<Widget> _buildExams(AppState state) {
    final exams = state.exams;
    if (exams.isEmpty) {
      if (state.examsError != null) {
        return [
          AppCard(
            child: EmptyState(
              icon: LucideIcons.wifiOff,
              title: 'Gagal memuat ujian',
              message: state.examsError!,
              action: AppButton(
                label: 'Coba Lagi',
                expand: false,
                icon: LucideIcons.rotateCw,
                onPressed: state.refreshExams,
              ),
            ),
          ),
        ];
      }
      if (!state.examsLoaded || state.examsLoading) {
        return const [
          AppCard(
            child: SizedBox(
              height: 160,
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
        ];
      }
      return const [
        AppCard(
          child: EmptyState(
            icon: LucideIcons.clipboardList,
            title: 'Belum ada ujian',
            message:
                'Belum ada ujian untuk kelas Anda. Tarik layar ke bawah '
                'untuk memeriksa lagi atau hubungi penyelenggara.',
          ),
        ),
      ];
    }
    return [
      if (state.examsError != null)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: _InlineError(
            message: state.examsError!,
            onRetry: state.refreshExams,
          ),
        ),
      for (final exam in exams) ...[
        ExamCard(exam: exam, onOpen: () => _openExam(exam)),
        const SizedBox(height: AppSpacing.lg),
      ],
    ];
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          const Icon(
            LucideIcons.wifiOff,
            size: 18,
            color: AppColors.warningDark,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.warningDark),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Muat Ulang')),
        ],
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
