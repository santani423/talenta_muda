import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_progress_bar.dart';
import '../../../core/widgets/illustrations.dart';
import '../../../data/models/exam.dart';

/// Kartu satu ujian di beranda: status, progres part, dan tombol lanjut.
///
/// Tidak ada tombol hasil/nilai: hasil hanya dapat dilihat admin atau guru
/// melalui website.
class ExamCard extends StatelessWidget {
  const ExamCard({super.key, required this.exam, required this.onOpen});

  final ExamOverview exam;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final active = exam.activePart;
    final (Color badgeColor, Color badgeBg) = switch (exam.status) {
      ExamStatus.completed => (AppColors.success, AppColors.successSoft),
      ExamStatus.inProgress => (AppColors.primary, AppColors.secondary),
      ExamStatus.notStarted => (AppColors.warningDark, AppColors.warningSoft),
    };

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.lavenderSoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                alignment: Alignment.center,
                child: const ClipboardIllustration(
                  size: 58,
                  showBackground: false,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exam.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    StatusBadge(
                      label: exam.status.label,
                      color: badgeColor,
                      backgroundColor: badgeBg,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${exam.completedParts} dari ${exam.totalParts} bagian '
                  'selesai',
                  style: textTheme.labelMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppProgressBar(
            value: exam.totalParts == 0
                ? 0
                : exam.completedParts / exam.totalParts,
            semanticsLabel: 'Progres bagian ujian',
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [for (final part in exam.parts) _PartChip(part: part)],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (exam.isCompleted)
            Row(
              children: [
                const Icon(
                  LucideIcons.circleCheckBig,
                  color: AppColors.success,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Anda telah menyelesaikan tes ini. Terima kasih!',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            )
          else ...[
            if (active != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Text(
                  active.status == PartStatus.inProgress
                      ? 'Sedang dikerjakan: ${active.name}'
                      : 'Bagian berikutnya: ${active.name}',
                  style: textTheme.bodySmall,
                ),
              ),
            AppButton(
              label: exam.status == ExamStatus.notStarted
                  ? 'Mulai Ujian'
                  : 'Lanjutkan Ujian',
              trailingIcon: LucideIcons.arrowRight,
              height: 46,
              onPressed: onOpen,
            ),
          ],
        ],
      ),
    );
  }
}

class _PartChip extends StatelessWidget {
  const _PartChip({required this.part});

  final ExamPart part;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color fg, Color bg) = switch (part.status) {
      PartStatus.completed => (
        LucideIcons.check,
        AppColors.success,
        AppColors.successSoft,
      ),
      PartStatus.inProgress => (
        LucideIcons.loaderCircle,
        Colors.white,
        AppColors.primary,
      ),
      PartStatus.available => (
        LucideIcons.play,
        AppColors.primary,
        AppColors.secondary,
      ),
      PartStatus.locked => (
        LucideIcons.lock,
        AppColors.textHint,
        AppColors.divider,
      ),
    };
    return Semantics(
      label: '${part.name}, ${part.status.label}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs + 1,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
            Text(
              part.name,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
