import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../exam_controller.dart';

/// Aksi yang dipilih dari bottom sheet daftar soal.
sealed class NavigatorAction {
  const NavigatorAction();
}

class GoToQuestion extends NavigatorAction {
  const GoToQuestion(this.index);

  final int index;
}

class FinishExam extends NavigatorAction {
  const FinishExam();
}

/// Bottom sheet berisi grid nomor soal dengan warna status.
class QuestionNavigatorSheet extends StatelessWidget {
  const QuestionNavigatorSheet({super.key, required this.controller});

  final ExamController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xxl,
              AppSpacing.md,
              AppSpacing.xxl,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daftar Soal', style: textTheme.titleLarge),
                Text(
                  'Ketuk nomor untuk berpindah soal',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _Legend(
                      color: AppColors.primary,
                      label: 'Terjawab (${controller.answeredCount})',
                    ),
                    _Legend(
                      color: AppColors.warning,
                      label: 'Ragu-ragu (${controller.doubtfulCount})',
                    ),
                    _Legend(
                      color: AppColors.surface,
                      borderColor: AppColors.border,
                      label: 'Belum (${controller.unansweredCount})',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Flexible(
            child: GridView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxl,
                AppSpacing.xs,
                AppSpacing.xxl,
                AppSpacing.md,
              ),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 58,
                mainAxisSpacing: AppSpacing.sm + 2,
                crossAxisSpacing: AppSpacing.sm + 2,
              ),
              itemCount: controller.total,
              itemBuilder: (context, index) => _NumberCell(
                number: index + 1,
                status: controller.statusAt(index),
                isCurrent: index == controller.currentIndex,
                onTap: () => Navigator.of(context).pop(GoToQuestion(index)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xxl,
              AppSpacing.sm,
              AppSpacing.xxl,
              AppSpacing.lg,
            ),
            child: AppButton(
              label: 'Selesaikan Ujian',
              icon: LucideIcons.flag,
              onPressed: () => Navigator.of(context).pop(const FinishExam()),
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label, this.borderColor});

  final Color color;
  final Color? borderColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: borderColor == null
                ? null
                : Border.all(color: borderColor!, width: 1.4),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _NumberCell extends StatelessWidget {
  const _NumberCell({
    required this.number,
    required this.status,
    required this.isCurrent,
    required this.onTap,
  });

  final int number;
  final QuestionStatus status;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Color border) = switch (status) {
      QuestionStatus.answered => (
        AppColors.primary,
        Colors.white,
        AppColors.primary,
      ),
      QuestionStatus.doubtful => (
        AppColors.warning,
        Colors.white,
        AppColors.warning,
      ),
      QuestionStatus.unanswered => (
        AppColors.surface,
        AppColors.textPrimary,
        AppColors.border,
      ),
    };
    final statusLabel = switch (status) {
      QuestionStatus.answered => 'sudah dijawab',
      QuestionStatus.doubtful => 'ragu-ragu',
      QuestionStatus.unanswered => 'belum dijawab',
    };

    return Semantics(
      button: true,
      selected: isCurrent,
      label: 'Soal $number, $statusLabel',
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          side: BorderSide(
            color: isCurrent ? AppColors.textPrimary : border,
            width: isCurrent ? 2.2 : 1.2,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Center(
            child: Text(
              '$number',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontSize: 14, color: fg),
            ),
          ),
        ),
      ),
    );
  }
}
