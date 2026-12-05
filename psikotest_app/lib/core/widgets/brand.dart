import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../constants/app_strings.dart';

/// Logo PsikoTest: ikon otak dengan lencana centang.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    final badge = size * 0.42;
    return Semantics(
      label: 'Logo ${AppStrings.appName}',
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              child: Icon(
                LucideIcons.brain,
                size: size * 0.9,
                color: AppColors.primary,
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: badge,
                height: badge,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: size * 0.045),
                  boxShadow: AppShadows.glow(),
                ),
                child: Icon(
                  LucideIcons.check,
                  color: Colors.white,
                  size: badge * 0.55,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tulisan "PsikoTest" dua warna.
class AppWordmark extends StatelessWidget {
  const AppWordmark({super.key, this.fontSize = 36});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.headlineMedium?.copyWith(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      height: 1.15,
    );
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: AppStrings.appNamePrefix,
            style: base?.copyWith(color: AppColors.textPrimary),
          ),
          TextSpan(
            text: AppStrings.appNameSuffix,
            style: base?.copyWith(color: AppColors.primary),
          ),
        ],
      ),
      semanticsLabel: AppStrings.appName,
    );
  }
}

/// Avatar inisial peserta.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.size = 52,
    this.borderColor = Colors.white,
  });

  final String initials;
  final double size;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB59BFF), Color(0xFF7A55EA)],
        ),
        border: Border.all(color: borderColor, width: size * 0.05),
        boxShadow: AppShadows.subtle,
      ),
      child: Text(
        initials,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Colors.white,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w600,
          height: 1,
        ),
      ),
    );
  }
}
