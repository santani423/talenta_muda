import 'package:flutter/material.dart';

import '../data/models/exam_result.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/exam/exam_screen.dart';
import '../features/exam/instructions_screen.dart';
import '../features/profile/settings_screen.dart';
import '../features/result/result_detail_screen.dart';
import '../features/result/result_screen.dart';
import '../features/splash/splash_screen.dart';
import 'app_routes.dart';
import 'main_shell.dart';

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return switch (settings.name) {
      AppRoutes.splash => _fade(settings, const SplashScreen()),
      AppRoutes.login => _fade(settings, const LoginScreen()),
      // Mengembalikan email peserta (String) setelah registrasi berhasil.
      AppRoutes.register => _slide<String>(settings, const RegisterScreen()),
      AppRoutes.home => _fade(settings, const MainShell()),
      AppRoutes.examInstructions => _slide(
        settings,
        const InstructionsScreen(),
      ),
      AppRoutes.exam => _slide(settings, const ExamScreen()),
      AppRoutes.examResult => _fade(
        settings,
        ResultScreen(result: settings.arguments! as ExamResult),
      ),
      AppRoutes.resultDetail => _slide(
        settings,
        ResultDetailScreen(result: settings.arguments! as ExamResult),
      ),
      AppRoutes.settings => _slide(settings, const SettingsScreen()),
      _ => _fade(settings, const LoginScreen()),
    };
  }

  /// Transisi geser halus dari kanan dengan fade.
  static Route<T> _slide<T>(RouteSettings settings, Widget page) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0.08, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  /// Transisi fade untuk perpindahan antar alur utama.
  static Route<T> _fade<T>(RouteSettings settings, Widget page) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 400),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    );
  }
}
