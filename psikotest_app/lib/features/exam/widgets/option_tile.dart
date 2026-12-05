import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/question.dart';
import 'shape_view.dart';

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

/// Lingkaran huruf pilihan (A–E).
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
      child: Text(
        letter,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: size * 0.42,
          color: selected ? Colors.white : AppColors.primary,
        ),
      ),
    );
  }
}

/// Pilihan jawaban berupa teks.
class TextOptionTile extends StatelessWidget {
  const TextOptionTile({
    super.key,
    required this.letter,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String letter;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: 'Pilihan $letter',
      child: AnimatedContainer(
        duration: _animationDuration,
        decoration: _decoration(selected),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md + 2,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  LetterBadge(letter: letter, selected: selected),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      text,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 14.5,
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

/// Pilihan jawaban berupa bentuk geometri.
class ShapeOptionTile extends StatelessWidget {
  const ShapeOptionTile({
    super.key,
    required this.letter,
    required this.shape,
    required this.selected,
    required this.onTap,
  });

  final String letter;
  final ShapeSpec shape;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: 'Pilihan $letter',
      child: AnimatedContainer(
        duration: _animationDuration,
        decoration: _decoration(selected),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                children: [
                  Positioned(
                    left: AppSpacing.sm,
                    top: AppSpacing.sm,
                    child: LetterBadge(
                      letter: letter,
                      selected: selected,
                      size: 26,
                    ),
                  ),
                  Center(
                    child: FractionallySizedBox(
                      widthFactor: 0.5,
                      heightFactor: 0.5,
                      child: LayoutBuilder(
                        builder: (context, constraints) => ShapeView(
                          spec: shape,
                          size: constraints.biggest.shortestSide,
                        ),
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
