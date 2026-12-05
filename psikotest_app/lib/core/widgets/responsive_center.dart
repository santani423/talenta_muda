import 'package:flutter/widgets.dart';

import '../constants/app_sizes.dart';

/// Membatasi lebar konten agar nyaman di layar lebar.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    // heightFactor: 1 → tinggi mengikuti konten, sehingga aman dipakai di
    // slot seperti bottomNavigationBar yang memberi batas tinggi longgar.
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
