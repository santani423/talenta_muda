import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/illustrations.dart';
import '../../../data/models/exam_info.dart';
import '../../../data/models/exam_result.dart';
import '../../../navigation/app_routes.dart';

/// Kartu ujian utama di beranda.
class ExamCard extends StatelessWidget {
  const ExamCard({super.key, required this.exam, this.result});

  final ExamInfo exam;

  /// Terisi bila ujian sudah selesai dikerjakan.
  final ExamResult? result;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final completed = result != null;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Row(
        children: [
          Container(
            width: 92,
            height: 112,
            decoration: BoxDecoration(
              color: AppColors.lavenderSoft,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            alignment: Alignment.center,
            child: const ClipboardIllustration(size: 84, showBackground: false),
          ),
          const SizedBox(width: AppSpacing.md + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        exam.title,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (completed) ...[
                      const SizedBox(width: AppSpacing.xs),
                      const StatusBadge(
                        label: 'Selesai',
                        color: AppColors.success,
                        backgroundColor: AppColors.successSoft,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  completed
                      ? 'Anda telah menyelesaikan ujian ini. Terima kasih!'
                      : exam.description,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                if (completed)
                  AppButton(
                    label: 'Lihat Hasil',
                    variant: AppButtonVariant.outline,
                    trailingIcon: LucideIcons.arrowRight,
                    height: 44,
                    onPressed: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.resultDetail, arguments: result),
                  )
                else
                  AppButton(
                    label: 'Mulai Ujian',
                    trailingIcon: LucideIcons.arrowRight,
                    height: 44,
                    onPressed: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.examInstructions),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
