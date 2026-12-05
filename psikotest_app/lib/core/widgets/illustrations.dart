import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../constants/app_colors.dart';

/// Ilustrasi kepala dengan otak dan ikon-ikon psikotes (halaman splash).
class HeadIllustration extends StatelessWidget {
  const HeadIllustration({super.key, this.size = 260});

  final double size;

  @override
  Widget build(BuildContext context) {
    final s = size;
    Widget bubble(IconData icon, double left, double top, double diameter) {
      return Positioned(
        left: s * left,
        top: s * top,
        child: Container(
          width: s * diameter,
          height: s * diameter,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(
                color: Color(0x146338D7),
                blurRadius: 18,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Icon(
            icon,
            size: s * diameter * 0.5,
            color: AppColors.primaryLight,
          ),
        ),
      );
    }

    return ExcludeSemantics(
      child: SizedBox(
        width: s,
        height: s * 0.86,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: s * 0.2,
              top: s * 0.02,
              child: Container(
                width: s * 0.62,
                height: s * 0.62,
                decoration: const BoxDecoration(
                  color: AppColors.lavenderSoft,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              left: s * 0.27,
              top: s * 0.04,
              child: CustomPaint(
                size: Size(s * 0.5, s * 0.8),
                painter: _HeadPainter(),
              ),
            ),
            Positioned(
              left: s * 0.41,
              top: s * 0.14,
              child: Icon(
                LucideIcons.brain,
                size: s * 0.24,
                color: AppColors.primary,
              ),
            ),
            bubble(LucideIcons.puzzle, 0.0, 0.1, 0.17),
            bubble(LucideIcons.clipboardList, 0.83, 0.06, 0.17),
            bubble(LucideIcons.chartColumn, 0.04, 0.5, 0.15),
            bubble(LucideIcons.circleQuestionMark, 0.82, 0.48, 0.16),
          ],
        ),
      ),
    );
  }
}

/// Siluet kepala menghadap kiri, digambar pada kotak berukuran [size].
class _HeadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Koordinat dalam skala 0–100 lalu diskalakan ke ukuran kanvas.
    final sx = size.width / 100;
    final sy = size.height / 100;
    final path = Path();
    void move(double x, double y) => path.moveTo(x * sx, y * sy);
    void line(double x, double y) => path.lineTo(x * sx, y * sy);
    void curve(
      double x1,
      double y1,
      double x2,
      double y2,
      double x,
      double y,
    ) => path.cubicTo(x1 * sx, y1 * sy, x2 * sx, y2 * sy, x * sx, y * sy);

    move(64, 100); // belakang leher
    line(64, 80);
    curve(76, 74, 92, 62, 92, 40); // belakang kepala
    curve(92, 16, 74, 2, 50, 2); // ubun-ubun
    curve(28, 2, 14, 16, 14, 33); // dahi
    curve(14, 38, 10, 41, 6, 46); // hidung
    curve(4, 48.5, 6, 50, 10, 50.5);
    line(11, 55); // bibir
    curve(9, 56.5, 10, 58, 12, 58.5);
    curve(10, 60, 11, 62, 13, 62.5);
    curve(12, 67, 14, 70, 20, 70); // dagu
    curve(26, 70, 30, 70, 32, 74); // rahang
    line(34, 100); // depan leher
    path.close();

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFE4DAFF), Color(0xFFC9B8F8), Color(0x00C9B8F8)],
        stops: [0, 0.78, 1],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Ilustrasi papan klip dengan jam (kartu ujian & halaman petunjuk).
class ClipboardIllustration extends StatelessWidget {
  const ClipboardIllustration({
    super.key,
    this.size = 140,
    this.showBackground = true,
  });

  final double size;
  final bool showBackground;

  @override
  Widget build(BuildContext context) {
    final s = size;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: s,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (showBackground)
              Container(
                width: s,
                height: s,
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
              ),
            Positioned(
              left: s * 0.18,
              top: s * 0.14,
              child: Container(
                width: s * 0.5,
                height: s * 0.64,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(s * 0.08),
                  border: Border.all(
                    color: AppColors.primary,
                    width: s * 0.035,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F6338D7),
                      blurRadius: 12,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                padding: EdgeInsets.fromLTRB(
                  s * 0.06,
                  s * 0.12,
                  s * 0.05,
                  s * 0.04,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Row(
                        children: [
                          Icon(
                            LucideIcons.check,
                            size: s * 0.09,
                            color: AppColors.success,
                          ),
                          SizedBox(width: s * 0.03),
                          Expanded(
                            child: Container(
                              height: s * 0.035,
                              decoration: BoxDecoration(
                                color: AppColors.lavenderMuted,
                                borderRadius: BorderRadius.circular(s),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            // Penjepit papan klip
            Positioned(
              left: s * 0.32,
              top: s * 0.08,
              child: Container(
                width: s * 0.22,
                height: s * 0.11,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(s * 0.04),
                ),
              ),
            ),
            // Jam
            Positioned(
              right: s * 0.1,
              bottom: s * 0.14,
              child: Container(
                width: s * 0.34,
                height: s * 0.34,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: s * 0.03),
                ),
                child: Icon(
                  LucideIcons.clock3,
                  size: s * 0.24,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Latar gelombang lavender lembut (splash & login).
class SoftWaveBackground extends StatelessWidget {
  const SoftWaveBackground({
    super.key,
    this.showTop = true,
    this.showBottom = true,
  });

  final bool showTop;
  final bool showBottom;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _WavePainter(showTop: showTop, showBottom: showBottom),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter({required this.showTop, required this.showBottom});

  final bool showTop;
  final bool showBottom;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (showTop) {
      final top = Path()
        ..moveTo(0, 0)
        ..lineTo(w, 0)
        ..lineTo(w, h * 0.16)
        ..cubicTo(w * 0.72, h * 0.24, w * 0.45, h * 0.08, 0, h * 0.18)
        ..close();
      canvas.drawPath(top, Paint()..color = AppColors.lavenderSoft);
    }

    if (showBottom) {
      final back = Path()
        ..moveTo(0, h * 0.88)
        ..cubicTo(w * 0.3, h * 0.82, w * 0.62, h * 0.95, w, h * 0.86)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(back, Paint()..color = AppColors.lavenderSoft);

      final front = Path()
        ..moveTo(0, h * 0.94)
        ..cubicTo(w * 0.35, h * 0.89, w * 0.7, h * 0.99, w, h * 0.92)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(
        front,
        Paint()..color = AppColors.secondary.withValues(alpha: 0.9),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) =>
      oldDelegate.showTop != showTop || oldDelegate.showBottom != showBottom;
}
