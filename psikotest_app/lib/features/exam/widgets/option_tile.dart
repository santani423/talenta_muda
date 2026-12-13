import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/html_text.dart';
import '../../../data/models/exam.dart';
import 'exam_image.dart';

const _animationDuration = Duration(milliseconds: 180);

BoxDecoration _decoration(bool selected) => BoxDecoration(
  color: selected ? AppColors.lavenderSoft : AppColors.surface,
  borderRadius: BorderRadius.circular(AppRadius.md),
  border: Border.all(
    color: selected ? AppColors.primary : AppColors.border,
    width: selected ? 1.8 : 1.2,
  ),
  boxShadow: selected ? AppShadows.soft : null,
);

/// Lingkaran huruf pilihan (A–F).
class LetterBadge extends StatelessWidget {
  const LetterBadge({
    super.key,
    required this.letter,
    required this.selected,
    this.size = 34,
  });

  final String letter;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: _animationDuration,
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : AppColors.lavenderSoft,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.secondary,
        ),
      ),
      child: selected && letter.isEmpty
          ? Icon(LucideIcons.check, size: size * 0.5, color: Colors.white)
          : Text(
              letter,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: size * 0.42,
                color: selected ? Colors.white : AppColors.primary,
              ),
            ),
    );
  }
}

/// Pilihan jawaban berupa gambar (part PG & visual) atau teks.
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
    this.multiple = false,
  });

  final ExamOption option;
  final bool selected;
  final VoidCallback? onTap;

  /// Boleh memilih lebih dari satu (part visual) — tampil sebagai kotak cek.
  final bool multiple;

  @override
  Widget build(BuildContext context) {
    final content = option.content;
    final isImage = content != null && content.isImage;
    return Semantics(
      inMutuallyExclusiveGroup: !multiple,
      checked: selected,
      button: true,
      label: 'Pilihan ${option.label}',
      child: AnimatedContainer(
        duration: _animationDuration,
        decoration: _decoration(selected),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm + 2),
              child: isImage
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            LetterBadge(
                              letter: option.label,
                              selected: selected,
                              size: 28,
                            ),
                            const Spacer(),
                            if (multiple)
                              Icon(
                                selected
                                    ? LucideIcons.squareCheck
                                    : LucideIcons.square,
                                size: 20,
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.textHint,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        AspectRatio(
                          aspectRatio: 1.3,
                          child: ExamImage(
                            url: content.value,
                            semanticLabel: 'Gambar pilihan ${option.label}',
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        LetterBadge(letter: option.label, selected: selected),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            htmlToPlainText(content?.value ?? option.label),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: selected
                                      ? AppColors.primaryDark
                                      : AppColors.textPrimary,
                                ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Grid pilihan: 2–3 kolom tergantung lebar layar.
class OptionGrid extends StatelessWidget {
  const OptionGrid({
    super.key,
    required this.question,
    required this.selectedCodes,
    required this.onToggle,
  });

  final ExamQuestion question;
  final List<String> selectedCodes;
  final ValueChanged<String>? onToggle;

  @override
  Widget build(BuildContext context) {
    final imageOptions = question.options.any(
      (o) => o.content?.isImage ?? false,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = AppSpacing.md;
        final columns = !imageOptions
            ? 1
            : constraints.maxWidth >= 520
            ? 3
            : 2;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final option in question.options)
              SizedBox(
                width: itemWidth,
                child: OptionTile(
                  option: option,
                  multiple: question.maxSelections > 1,
                  selected: selectedCodes.contains(option.code),
                  onTap: onToggle == null ? null : () => onToggle!(option.code),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Pilihan skala kuesioner (STS/TS/N/S/SS, B/S, ...).
class ScaleOptions extends StatelessWidget {
  const ScaleOptions({
    super.key,
    required this.options,
    required this.selectedCode,
    required this.onSelect,
  });

  final List<ExamOption> options;
  final String? selectedCode;
  final ValueChanged<String>? onSelect;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final option in options)
          Semantics(
            inMutuallyExclusiveGroup: true,
            checked: option.code == selectedCode,
            button: true,
            label: option.description?.isNotEmpty == true
                ? option.description
                : option.label,
            excludeSemantics: true,
            child: Tooltip(
              message: option.description ?? option.label,
              child: AnimatedContainer(
                duration: _animationDuration,
                decoration: BoxDecoration(
                  color: option.code == selectedCode
                      ? AppColors.primary
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(
                    color: option.code == selectedCode
                        ? AppColors.primary
                        : AppColors.border,
                    width: 1.3,
                  ),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: onSelect == null
                        ? null
                        : () => onSelect!(option.code),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 52,
                        minHeight: 44,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            option.label,
                            style: textTheme.labelLarge?.copyWith(
                              color: option.code == selectedCode
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
