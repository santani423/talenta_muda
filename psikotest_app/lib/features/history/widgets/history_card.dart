import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/models/exam_result.dart';

class HistoryCard extends StatelessWidget {
  const HistoryCard({super.key, required this.result, required this.onDetail});

  final ExamResult result;
  final VoidCallback onDetail;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final completed = result.isCompleted;

    return AppCard(
      onTap: onDetail,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBubble(
                icon: completed ? LucideIcons.fileCheck : LucideIcons.fileClock,
                size: 44,
                color: completed ? AppColors.primary : AppColors.warningDark,
                backgroundColor: completed
                    ? AppColors.secondary
                    : AppColors.warningSoft,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(result.examTitle, style: textTheme.titleSmall),
                    const SizedBox(height: 2),
                    // Tanggal dan jam dibungkus sebagai satu kesatuan agar
                    // tidak terpotong pada layar sempit.
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: 2,
                      children: [
                        _MetaText(
                          icon: LucideIcons.calendarDays,
                          text: DateFormatter.shortDate(result.takenAt),
                        ),
                        _MetaText(
                          icon: LucideIcons.clock3,
                          text: DateFormatter.time(result.takenAt),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusBadge(
                label: result.status.label,
                color: completed ? AppColors.success : AppColors.warningDark,
                backgroundColor: completed
                    ? AppColors.successSoft
                    : AppColors.warningSoft,
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      completed ? 'Skor' : 'Progres',
                      style: textTheme.labelSmall,
                    ),
                    Text.rich(
                      completed
                          ? TextSpan(
                              children: [
                                TextSpan(
                                  text: '${result.score}',
                                  style: textTheme.titleLarge?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(
                                  text: ' / 100',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            )
                          : TextSpan(
                              text:
                                  '${result.answeredCount} dari '
                                  '${result.totalQuestions} soal',
                              style: textTheme.titleSmall?.copyWith(
                                color: AppColors.warningDark,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
              AppButton(
                label: 'Detail',
                variant: AppButtonVariant.outline,
                trailingIcon: LucideIcons.chevronRight,
                expand: false,
                height: 40,
                horizontalPadding: AppSpacing.md,
                onPressed: onDetail,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
