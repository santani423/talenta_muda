import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

enum AppButtonVariant { primary, outline, soft, danger }

/// Tombol standar aplikasi dengan dukungan ikon dan status loading.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = true,
    this.height = 52,
    this.horizontalPadding = AppSpacing.lg,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool expand;
  final double height;
  final double horizontalPadding;

  /// Override warna untuk varian khusus (mis. tombol "Ragu-ragu" aktif).
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final size = Size(expand ? double.infinity : 64, height);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );
    final callback = isLoading ? null : onPressed;
    final padding = EdgeInsets.symmetric(horizontal: horizontalPadding);

    final Widget button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: callback,
        style: FilledButton.styleFrom(
          minimumSize: size,
          padding: padding,
          shape: shape,
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          // Saat loading tombol tetap berwarna utama, bukan abu-abu.
          disabledBackgroundColor: isLoading
              ? AppColors.primary.withValues(alpha: 0.85)
              : AppColors.lavenderMuted,
        ),
        child: _content(Colors.white),
      ),
      AppButtonVariant.outline => OutlinedButton(
        onPressed: callback,
        style: OutlinedButton.styleFrom(
          minimumSize: size,
          padding: padding,
          shape: shape,
          foregroundColor: foregroundColor,
          backgroundColor: backgroundColor,
          side: BorderSide(
            color: onPressed == null
                ? AppColors.border
                : borderColor ?? AppColors.primary,
            width: 1.4,
          ),
        ),
        child: _content(foregroundColor ?? AppColors.primary),
      ),
      AppButtonVariant.soft => FilledButton(
        onPressed: callback,
        style: FilledButton.styleFrom(
          minimumSize: size,
          padding: padding,
          shape: shape.copyWith(
            side: borderColor == null
                ? BorderSide.none
                : BorderSide(color: borderColor!, width: 1.4),
          ),
          backgroundColor: backgroundColor ?? AppColors.secondary,
          foregroundColor: foregroundColor ?? AppColors.primary,
          disabledBackgroundColor: AppColors.divider,
          disabledForegroundColor: AppColors.textHint,
        ),
        child: _content(foregroundColor ?? AppColors.primary),
      ),
      AppButtonVariant.danger => OutlinedButton(
        onPressed: callback,
        style: OutlinedButton.styleFrom(
          minimumSize: size,
          padding: padding,
          shape: shape,
          foregroundColor: AppColors.danger,
          backgroundColor: AppColors.dangerSoft,
          side: BorderSide.none,
        ),
        child: _content(AppColors.danger),
      ),
    };

    return button;
  }

  Widget _content(Color spinnerColor) {
    if (isLoading) {
      return SizedBox.square(
        dimension: 22,
        child: CircularProgressIndicator(
          semanticsLabel: '$label, memuat',
          strokeWidth: 2.4,
          color: variant == AppButtonVariant.primary
              ? Colors.white
              : spinnerColor,
          backgroundColor: Colors.transparent,
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 19),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
        if (trailingIcon != null) ...[
          const SizedBox(width: AppSpacing.sm),
          Icon(trailingIcon, size: 19),
        ],
      ],
    );
  }
}

/// Tombol ikon persegi dengan border, dipakai pada navigasi soal.
class AppSquareIconButton extends StatelessWidget {
  const AppSquareIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 52,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: enabled,
        child: Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: BorderSide(
              color: enabled ? AppColors.border : AppColors.divider,
              width: 1.4,
            ),
          ),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: SizedBox.square(
              dimension: size,
              child: Icon(
                icon,
                size: 22,
                color: enabled ? AppColors.textPrimary : AppColors.textHint,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
