import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/state/app_state.dart';
import '../core/widgets/app_bottom_nav.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/profile/profile_screen.dart';
import 'app_routes.dart';

/// Kerangka utama setelah login: Beranda dan Profil.
///
/// Tidak ada menu riwayat/hasil: peserta tidak boleh melihat hasil ujian.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _items = [
    AppNavItem(icon: LucideIcons.house, label: 'Beranda'),
    AppNavItem(icon: LucideIcons.userRound, label: 'Profil'),
  ];

  bool _redirecting = false;

  void _select(int index) => setState(() => _index = index);

  /// Sesi berakhir (token ditolak server): kembali ke halaman login.
  void _redirectToLogin() {
    if (_redirecting) return;
    _redirecting = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (AppScope.read(context).participant != null) {
        _redirecting = false;
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesi Anda telah berakhir. Silakan masuk kembali.'),
        ),
      );
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (AppScope.of(context).participant == null) _redirectToLogin();
    return PopScope(
      // Tombol kembali di tab selain Beranda akan kembali ke Beranda dulu.
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: const [DashboardScreen(), ProfileScreen()],
        ),
        bottomNavigationBar: AppBottomNav(
          items: _items,
          currentIndex: _index,
          onSelected: _select,
        ),
      ),
    );
  }
}
