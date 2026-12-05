import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/widgets/app_bottom_nav.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/history/history_screen.dart';
import '../features/profile/profile_screen.dart';

/// Kerangka utama setelah login: Beranda, Riwayat, Profil.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _items = [
    AppNavItem(icon: LucideIcons.house, label: 'Beranda'),
    AppNavItem(icon: LucideIcons.history, label: 'Riwayat'),
    AppNavItem(icon: LucideIcons.userRound, label: 'Profil'),
  ];

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Tombol kembali di tab selain Beranda akan kembali ke Beranda dulu.
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: const [DashboardScreen(), HistoryScreen(), ProfileScreen()],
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
