import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../data/models/question.dart';

/// Menggambar satu bentuk geometri dari [ShapeSpec].
class ShapeView extends StatelessWidget {
  const ShapeView({super.key, required this.spec, this.size = 48});

  final ShapeSpec spec;
  final double size;

  static String describe(ShapeSpec spec) {
    final name = switch (spec.kind) {
      ShapeKind.square => 'persegi',
      ShapeKind.circle => 'lingkaran',
      ShapeKind.triangle => 'segitiga',
      ShapeKind.star => 'bintang',
      ShapeKind.diamond => 'belah ketupat',
      ShapeKind.pentagon => 'segi lima',
      ShapeKind.hexagon => 'segi enam',
      ShapeKind.arrow => 'panah',
    };
    if (spec.kind == ShapeKind.arrow) {
      return '$name arah ${spec.rotation.round()} derajat';
    }
    return name;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: describe(spec),
      child: CustomPaint(size: Size.square(size), painter: ShapePainter(spec)),
    );
  }
}

class ShapePainter extends CustomPainter {
  ShapePainter(this.spec);

  final ShapeSpec spec;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2 * 0.9;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(spec.rotation * math.pi / 180);

    final path = _pathFor(spec.kind, r);
    final paint = Paint()
      ..color = spec.color
      ..isAntiAlias = true
      ..strokeJoin = StrokeJoin.round;
    if (spec.filled) {
      paint.style = PaintingStyle.fill;
    } else {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.16;
    }
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  static Path _pathFor(ShapeKind kind, double r) {
    switch (kind) {
      case ShapeKind.square:
        return Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: r * 1.6,
              height: r * 1.6,
            ),
            Radius.circular(r * 0.14),
          ),
        );
      case ShapeKind.circle:
        return Path()
          ..addOval(Rect.fromCircle(center: Offset.zero, radius: r * 0.88));
      case ShapeKind.triangle:
        // Digeser sedikit ke bawah agar tampak seimbang secara visual.
        return _polygon(3, r * 1.02, offset: Offset(0, r * 0.12));
      case ShapeKind.pentagon:
        return _polygon(5, r * 0.95);
      case ShapeKind.hexagon:
        return _polygon(6, r * 0.92);
      case ShapeKind.diamond:
        return Path()
          ..moveTo(0, -r)
          ..lineTo(r * 0.72, 0)
          ..lineTo(0, r)
          ..lineTo(-r * 0.72, 0)
          ..close();
      case ShapeKind.star:
        final path = Path();
        for (var i = 0; i < 10; i++) {
          final radius = i.isEven ? r : r * 0.45;
          final angle = -math.pi / 2 + i * math.pi / 5;
          final point = Offset(
            math.cos(angle) * radius,
            math.sin(angle) * radius,
          );
          i == 0
              ? path.moveTo(point.dx, point.dy)
              : path.lineTo(point.dx, point.dy);
        }
        return path..close();
      case ShapeKind.arrow:
        // Panah menghadap ke atas (rotasi 0°).
        final shaft = r * 0.2;
        return Path()
          ..moveTo(0, -r)
          ..lineTo(r * 0.72, -r * 0.12)
          ..lineTo(shaft, -r * 0.12)
          ..lineTo(shaft, r * 0.92)
          ..lineTo(-shaft, r * 0.92)
          ..lineTo(-shaft, -r * 0.12)
          ..lineTo(-r * 0.72, -r * 0.12)
          ..close();
    }
  }

  static Path _polygon(
    int sides,
    double radius, {
    Offset offset = Offset.zero,
  }) {
    final path = Path();
    for (var i = 0; i < sides; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / sides;
      final point = Offset(
        math.cos(angle) * radius + offset.dx,
        math.sin(angle) * radius + offset.dy,
      );
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant ShapePainter oldDelegate) =>
      oldDelegate.spec != spec;
}
