import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/category_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/models/exam_info.dart';

/// Detail lengkap ujian: jadwal, durasi, lokasi dan daftar subtes.
class ExamDetailSheet extends StatelessWidget {
  const ExamDetailSheet({super.key, required this.exam});

  final ExamInfo exam;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppSheetScaffold(
      title: 'Detail Ujian',
      subtitle: exam.title,
      footer: AppButton(
        label: 'Mengerti',
        onPressed: () => Navigator.of(context).pop(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            exam.description,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _DetailRow(
            icon: LucideIcons.calendarDays,
            label: 'Jadwal',
            value:
                '${DateFormatter.dayAndDate(exam.scheduledAt)}\n'
                'Pukul ${DateFormatter.time(exam.scheduledAt)}',
          ),
          _DetailRow(
            icon: LucideIcons.clock3,
            label: 'Durasi',
            value: '${exam.durationMinutes} menit',
          ),
          _DetailRow(
            icon: LucideIcons.fileText,
            label: 'Jumlah Soal',
            value: '${exam.totalQuestions} soal pilihan ganda',
          ),
          _DetailRow(
            icon: LucideIcons.mapPin,
            label: 'Lokasi',
            value: exam.location,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Subtes', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final subtest in exam.subtests)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                showShadow: false,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm + 2,
                ),
                child: Row(
                  children: [
                    IconBubble(icon: subtest.category.icon, size: 36),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        subtest.category.label,
                        style: textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      '${subtest.questionCount} soal',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBubble(icon: icon, size: 40),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: textTheme.bodySmall),
                Text(value, style: textTheme.titleSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
