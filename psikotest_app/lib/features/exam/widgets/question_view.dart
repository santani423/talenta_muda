import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/category_style.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/responsive_center.dart';
import '../../../data/models/question.dart';
import 'option_tile.dart';
import 'shape_view.dart';

/// Konten satu soal: kategori, pertanyaan, gambar (opsional), pilihan.
class QuestionView extends StatelessWidget {
  const QuestionView({
    super.key,
    required this.question,
    required this.number,
    required this.selectedIndex,
    required this.isDoubtful,
    required this.onSelect,
  });

  final Question question;
  final int number;
  final int? selectedIndex;
  final bool isDoubtful;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.xl,
        AppSpacing.page,
        AppSpacing.xxl,
      ),
      child: ResponsiveCenter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                StatusBadge(
                  label: question.category.label,
                  icon: question.category.icon,
                  color: AppColors.primary,
                  backgroundColor: AppColors.secondary,
                ),
                if (isDoubtful)
                  const StatusBadge(
                    label: 'Ragu-ragu',
                    icon: LucideIcons.bookmark,
                    color: AppColors.warningDark,
                    backgroundColor: AppColors.warningSoft,
                  ),
                if (selectedIndex != null)
                  const StatusBadge(
                    label: 'Jawaban tersimpan',
                    icon: LucideIcons.check,
                    color: AppColors.success,
                    backgroundColor: AppColors.successSoft,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Soal $number.', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              question.prompt,
              style: textTheme.bodyLarge?.copyWith(
                fontSize: 15.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (question.figure != null) ...[
              const SizedBox(height: AppSpacing.lg),
              _FigureSequence(figure: question.figure!),
            ],
            const SizedBox(height: AppSpacing.xl),
            if (question.hasVisualOptions)
              _ShapeOptionsGrid(
                options: question.options,
                selectedIndex: selectedIndex,
                onSelect: onSelect,
              )
            else
              for (var i = 0; i < question.options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: TextOptionTile(
                    letter: Question.optionLetters[i],
                    text: question.options[i].text!,
                    selected: selectedIndex == i,
                    onTap: () => onSelect(i),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _FigureSequence extends StatelessWidget {
  const _FigureSequence({required this.figure});

  final List<ShapeSpec?> figure;

  static const _padding = AppSpacing.md;
  static const _spacing = AppSpacing.sm;
  static const _maxCell = 46.0;
  static const _minCell = 34.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Perkecil kotak agar seluruh pola muat dalam satu baris; baru
        // dibungkus ke baris berikutnya jika layar benar-benar sempit.
        final available = constraints.maxWidth - _padding * 2;
        final count = figure.length;
        final cell = ((available - _spacing * (count - 1)) / count).clamp(
          _minCell,
          _maxCell,
        );
        return Container(
          padding: const EdgeInsets.all(_padding),
          decoration: BoxDecoration(
            color: AppColors.lavenderSoft,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: _spacing,
            runSpacing: _spacing,
            children: [
              for (final shape in figure)
                Container(
                  width: cell,
                  height: cell,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(
                      color: shape == null
                          ? AppColors.primary
                          : AppColors.border,
                      width: shape == null ? 1.6 : 1,
                    ),
                  ),
                  child: shape == null
                      ? Text(
                          '?',
                          semanticsLabel: 'Bagian yang dicari',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                        )
                      : ShapeView(spec: shape, size: cell * 0.6),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ShapeOptionsGrid extends StatelessWidget {
  const _ShapeOptionsGrid({
    required this.options,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<QuestionOption> options;
  final int? selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = AppSpacing.md;
        // 3 kolom untuk 5 pilihan (3 + 2), 2 kolom pada layar sangat sempit.
        final columns = constraints.maxWidth < 260 ? 2 : 3;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (var i = 0; i < options.length; i++)
              SizedBox(
                width: itemWidth,
                child: ShapeOptionTile(
                  letter: Question.optionLetters[i],
                  shape: options[i].shape!,
                  selected: selectedIndex == i,
                  onTap: () => onSelect(i),
                ),
              ),
          ],
        );
      },
    );
  }
}
