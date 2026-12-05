import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Skala jarak (spacing) yang dipakai di seluruh aplikasi.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Padding horizontal standar halaman.
  static const double page = 20;

  /// Lebar maksimum konten agar tetap nyaman dibaca di layar lebar/tablet.
  static const double maxContentWidth = 560;
}

/// Skala radius sudut (16–24 px sesuai panduan desain).
abstract final class AppRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double pill = 999;
}

abstract final class AppShadows {
  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x146338D7), blurRadius: 24, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> subtle = [
    BoxShadow(color: Color(0x0D17152F), blurRadius: 12, offset: Offset(0, 4)),
  ];

  static List<BoxShadow> glow([Color color = AppColors.primary]) => [
    BoxShadow(
      color: color.withValues(alpha: 0.28),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];
}
