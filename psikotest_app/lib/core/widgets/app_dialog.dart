import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import 'app_button.dart';

/// Dialog konfirmasi standar. Mengembalikan `true` bila tombol konfirmasi
/// ditekan. Jika [cancelLabel] null, hanya satu tombol yang ditampilkan.
Future<bool?> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel = 'Batal',
  IconData? icon,
  Color iconColor = AppColors.primary,
  Color iconBackground = AppColors.secondary,
  Widget? content,
  bool destructive = false,
  bool barrierDismissible = true,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) {
      final textTheme = Theme.of(context).textTheme;
      return PopScope(
        canPop: barrierDismissible,
        child: Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.xxl,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: iconBackground,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 30, color: iconColor),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  Text(
                    title,
                    style: textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    message,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (content != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    content,
                  ],
                  const SizedBox(height: AppSpacing.xxl),
                  _DialogActions(
                    confirmLabel: confirmLabel,
                    cancelLabel: cancelLabel,
                    destructive: destructive,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Tombol aksi dialog. Ditampilkan berdampingan bila label muat; pada layar
/// sempit atau teks besar tombol disusun vertikal agar label tidak terpotong.
class _DialogActions extends StatelessWidget {
  const _DialogActions({
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
  });

  static const _buttonHeight = 48.0;
  static const _gap = AppSpacing.md;

  final String confirmLabel;
  final String? cancelLabel;
  final bool destructive;

  bool _fitsSideBySide(BuildContext context, double maxWidth) {
    final style = Theme.of(context).textTheme.labelLarge;
    final textScaler = MediaQuery.textScalerOf(context);
    double widthOf(String label) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      // Padding horizontal tombol (kiri + kanan) dan border.
      return width + AppSpacing.lg * 2 + 4;
    }

    final half = (maxWidth - _gap) / 2;
    return widthOf(confirmLabel) <= half && widthOf(cancelLabel!) <= half;
  }

  @override
  Widget build(BuildContext context) {
    final confirm = AppButton(
      label: confirmLabel,
      height: _buttonHeight,
      backgroundColor: destructive ? AppColors.danger : null,
      onPressed: () => Navigator.of(context).pop(true),
    );
    final cancelLabel = this.cancelLabel;
    if (cancelLabel == null) return confirm;

    final cancel = AppButton(
      label: cancelLabel,
      variant: AppButtonVariant.outline,
      height: _buttonHeight,
      onPressed: () => Navigator.of(context).pop(false),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (_fitsSideBySide(context, constraints.maxWidth)) {
          return Row(
            children: [
              Expanded(child: cancel),
              const SizedBox(width: _gap),
              Expanded(child: confirm),
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            confirm,
            const SizedBox(height: _gap - 2),
            cancel,
          ],
        );
      },
    );
  }
}

/// Menampilkan dialog loading yang tidak dapat ditutup pengguna.
/// Tutup dengan `Navigator.of(context).pop()`.
void showAppLoadingDialog(BuildContext context, {required String message}) {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => PopScope(
      canPop: false,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.xxl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox.square(
                dimension: 36,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
