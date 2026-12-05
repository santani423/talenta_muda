import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

/// Ringkasan status jawaban pada dialog konfirmasi selesai.
class ExamSummary extends StatelessWidget {
  const ExamSummary({
    super.key,
    required this.answered,
    required this.doubtful,
    required this.unanswered,
  });

  final int answered;
  final int doubtful;
  final int unanswered;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.lavenderSoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          _Row(color: AppColors.primary, label: 'Terjawab', value: answered),
          _Row(color: AppColors.warning, label: 'Ragu-ragu', value: doubtful),
          _Row(
            color: AppColors.textHint,
            label: 'Belum dijawab',
            value: unanswered,
            highlight: unanswered > 0,
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.color,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final Color color;
  final String label;
  final int value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(label, style: textTheme.bodyMedium)),
          Text(
            '$value soal',
            style: textTheme.titleSmall?.copyWith(
              color: highlight ? AppColors.danger : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
