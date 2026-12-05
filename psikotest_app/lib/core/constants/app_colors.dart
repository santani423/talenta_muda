import 'package:flutter/material.dart';

/// Palet warna PsikoTest. Semua warna di aplikasi harus berasal dari sini
/// agar tampilan tetap konsisten.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF6338D7);
  static const Color primaryDark = Color(0xFF4F27BF);
  static const Color primaryLight = Color(0xFF8B68EE);
  static const Color secondary = Color(0xFFEEE9FF);
  static const Color lavenderSoft = Color(0xFFF7F4FF);
  static const Color lavenderMuted = Color(0xFFD9CEFB);

  // Netral
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF17152F);
  static const Color textSecondary = Color(0xFF77758A);
  static const Color textHint = Color(0xFFA6A4B5);
  static const Color border = Color(0xFFE7E4F0);
  static const Color divider = Color(0xFFF0EEF5);

  // Status
  static const Color success = Color(0xFF1F9D63);
  static const Color successSoft = Color(0xFFE6F6EE);
  static const Color warning = Color(0xFFF08A24);
  static const Color warningDark = Color(0xFFC2650B);
  static const Color warningSoft = Color(0xFFFFF1E2);
  static const Color danger = Color(0xFFE5484D);
  static const Color dangerSoft = Color(0xFFFDECEC);
  static const Color gold = Color(0xFFF5B50F);

  // Warna bentuk geometri pada soal figural
  static const Color shapeBlue = Color(0xFF2F6FDE);
  static const Color shapePurple = primary;
  static const Color shapeOrange = warning;
  static const Color shapeGreen = Color(0xFF22A06B);
  static const Color shapePink = Color(0xFFE5487D);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7246E6), Color(0xFF5A2FCF)],
  );
}
