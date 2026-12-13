import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/illustrations.dart';
import '../../navigation/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const Duration displayDuration = Duration(milliseconds: 2600);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  late final Animation<double> _logo = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.6, curve: Curves.easeOutBack),
  );
  late final Animation<double> _content = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.35, 1, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    // Hitung durasi tampil sejak frame pertama benar-benar muncul di layar.
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  /// Memulihkan sesi login tersimpan agar ujian yang sedang berjalan dapat
  /// langsung dilanjutkan setelah aplikasi dibuka kembali.
  Future<void> _start() async {
    if (!mounted) return;
    final state = AppScope.read(context);
    final results = await Future.wait([
      state.restoreSession(),
      Future<void>.delayed(SplashScreen.displayDuration),
    ]);
    if (!mounted) return;
    final loggedIn = results.first as bool;
    Navigator.of(
      context,
    ).pushReplacementNamed(loggedIn ? AppRoutes.home : AppRoutes.login);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Stack(
          children: [
            const Positioned.fill(child: SoftWaveBackground()),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          const Spacer(flex: 3),
                          ScaleTransition(
                            scale: _logo,
                            child: FadeTransition(
                              opacity: _controller,
                              child: const AppLogo(size: 104),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          FadeTransition(
                            opacity: _content,
                            child: Column(
                              children: [
                                const AppWordmark(fontSize: 40),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  AppStrings.tagline,
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: AppColors.textPrimary.withValues(
                                      alpha: 0.8,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(flex: 2),
                          FadeTransition(
                            opacity: _content,
                            child: HeadIllustration(
                              size: (width * 0.72).clamp(200.0, 300.0),
                            ),
                          ),
                          const Spacer(flex: 2),
                          const SizedBox.square(
                            dimension: 30,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              strokeCap: StrokeCap.round,
                              semanticsLabel: 'Memuat aplikasi',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxxl),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
