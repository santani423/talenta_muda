import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_progress_bar.dart';
import '../../../core/widgets/responsive_center.dart';
import '../exam_controller.dart';

/// Header ungu halaman ujian: timer, posisi soal, progress bar.
class ExamHeader extends StatelessWidget {
  const ExamHeader({
    super.key,
    required this.controller,
    required this.onOpenNavigator,
  });

  final ExamController controller;
  final VoidCallback onOpenNavigator;

  static const Duration warningThreshold = Duration(minutes: 5);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final white70 = Colors.white.withValues(alpha: 0.78);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        child: ResponsiveCenter(
          child: Column(
            children: [
              Row(
                children: [
                  ValueListenableBuilder<Duration>(
                    valueListenable: controller.remaining,
                    builder: (context, remaining, _) =>
                        _TimerPill(remaining: remaining),
                  ),
                  const Spacer(),
                  Text(
                    '${controller.currentIndex + 1} / ${controller.total}',
                    semanticsLabel:
                        'Soal ${controller.currentIndex + 1} dari ${controller.total}',
                    style: textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  IconButton(
                    tooltip: 'Daftar Soal',
                    onPressed: onOpenNavigator,
                    style: IconButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.14),
                    ),
                    icon: const Icon(LucideIcons.layoutGrid, size: 21),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: AppProgressBar(
                  value: (controller.currentIndex + 1) / controller.total,
                  color: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  semanticsLabel: 'Progres soal',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: Row(
                  children: [
                    Icon(LucideIcons.circleCheck, size: 14, color: white70),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Terjawab ${controller.answeredCount} dari ${controller.total}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(color: white70),
                      ),
                    ),
                    if (controller.doubtfulCount > 0) ...[
                      Icon(LucideIcons.bookmark, size: 14, color: white70),
                      const SizedBox(width: 4),
                      Text(
                        'Ragu-ragu ${controller.doubtfulCount}',
                        style: textTheme.labelSmall?.copyWith(color: white70),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimerPill extends StatelessWidget {
  const _TimerPill({required this.remaining});

  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final warning = remaining <= ExamHeader.warningThreshold;
    return Semantics(
      label: 'Sisa waktu ${DurationFormatter.readable(remaining)}',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs + 1,
        ),
        decoration: BoxDecoration(
          color: warning
              ? AppColors.warning
              : Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.clock3, size: 18, color: Colors.white),
            const SizedBox(width: AppSpacing.xs),
            Text(
              DurationFormatter.clock(remaining),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
