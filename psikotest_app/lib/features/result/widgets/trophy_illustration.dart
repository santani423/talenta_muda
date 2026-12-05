import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Piala dengan konfeti dan animasi muncul.
class TrophyIllustration extends StatelessWidget {
  const TrophyIllustration({super.key, this.size = 200});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size * 1.4,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) => Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: t,
                  child: CustomPaint(painter: _ConfettiPainter(progress: t)),
                ),
              ),
              Transform.scale(
                scale: Curves.elasticOut.transform(t.clamp(0, 1)) * 0.9 + 0.1,
                child: Container(
                  width: size * 0.72,
                  height: size * 0.72,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [Color(0xFFFFF6DA), Color(0x00FFF6DA)],
                    ),
                  ),
                  child: ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (bounds) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFD54A), Color(0xFFF2A007)],
                    ).createShader(bounds),
                    child: Icon(Icons.emoji_events_rounded, size: size * 0.62),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress});

  final double progress;

  static const _colors = [
    AppColors.primary,
    AppColors.shapeBlue,
    AppColors.warning,
    AppColors.shapeGreen,
    AppColors.shapePink,
    AppColors.gold,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(7);
    final center = size.center(Offset.zero);
    final minRadius = size.height * 0.36;
    final maxRadius = size.width * 0.5;

    for (var i = 0; i < 26; i++) {
      final angle = random.nextDouble() * math.pi * 2;
      final distance =
          minRadius + random.nextDouble() * (maxRadius - minRadius);
      // Konfeti "meledak" keluar dari tengah saat animasi berjalan.
      final offset =
          center +
          Offset(math.cos(angle), math.sin(angle) * 0.8) *
              distance *
              (0.6 + 0.4 * progress);
      final paint = Paint()..color = _colors[i % _colors.length];

      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      canvas.rotate(random.nextDouble() * math.pi);
      switch (i % 3) {
        case 0:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(-5, -2.5, 10, 5),
              const Radius.circular(2),
            ),
            paint,
          );
        case 1:
          canvas.drawCircle(Offset.zero, 3.2, paint);
        default:
          final path = Path()
            ..moveTo(-5, 0)
            ..quadraticBezierTo(-2.5, -5, 0, 0)
            ..quadraticBezierTo(2.5, 5, 5, 0);
          canvas.drawPath(
            path,
            paint
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.4
              ..strokeCap = StrokeCap.round,
          );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
