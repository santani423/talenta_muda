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

class FinishPart extends NavigatorAction {
  const FinishPart();
}

/// Bottom sheet berisi grid nomor soal: terjawab atau belum.
class QuestionNavigatorSheet extends StatelessWidget {
  const QuestionNavigatorSheet({super.key, required this.controller});

  final PartController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final start = controller.pageStart;
    final end = start + controller.pageQuestions.length;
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
              itemCount: controller.questions.length,
              itemBuilder: (context, index) => _NumberCell(
                number: index + 1,
                answered: controller.isAnswered(controller.questions[index]),
                isCurrent: index >= start && index < end,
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
              label: 'Selesaikan Bagian Ini',
              icon: LucideIcons.flag,
              onPressed: controller.isLocked
                  ? null
                  : () => Navigator.of(context).pop(const FinishPart()),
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
    required this.answered,
    required this.isCurrent,
    required this.onTap,
  });

  final int number;
  final bool answered;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = answered ? AppColors.primary : AppColors.surface;
    final fg = answered ? Colors.white : AppColors.textPrimary;
    final border = answered ? AppColors.primary : AppColors.border;

    return Semantics(
      button: true,
      selected: isCurrent,
      label: 'Soal $number, ${answered ? 'sudah dijawab' : 'belum dijawab'}',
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
