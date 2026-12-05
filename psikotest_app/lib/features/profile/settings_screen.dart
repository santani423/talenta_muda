import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/responsive_center.dart';
import 'widgets/settings_tiles.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final settings = state.settings;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const AppTopBar(title: 'Pengaturan'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.xs,
            AppSpacing.page,
            AppSpacing.xxl,
          ),
          child: ResponsiveCenter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Notifikasi', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  showShadow: false,
                  padding: EdgeInsets.zero,
                  child: SwitchTile(
                    icon: LucideIcons.bellRing,
                    title: 'Notifikasi Ujian',
                    subtitle: 'Tanda pemberitahuan jadwal dan hasil ujian',
                    value: settings.examNotifications,
                    onChanged: (v) => state.updateSettings(
                      settings.copyWith(examNotifications: v),
                    ),
                    showDivider: false,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Text('Saat Ujian', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  showShadow: false,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      SwitchTile(
                        icon: LucideIcons.alarmClock,
                        title: 'Peringatan Waktu',
                        subtitle:
                            'Tampilkan peringatan saat sisa waktu '
                            '5 menit',
                        value: settings.timeWarning,
                        onChanged: (v) => state.updateSettings(
                          settings.copyWith(timeWarning: v),
                        ),
                      ),
                      SwitchTile(
                        icon: LucideIcons.vibrate,
                        title: 'Getar',
                        subtitle: 'Getar saat waktu ujian hampir habis',
                        value: settings.vibration,
                        onChanged: (v) => state.updateSettings(
                          settings.copyWith(vibration: v),
                        ),
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Text('Aplikasi', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.md),
                const AppCard(
                  showShadow: false,
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  child: Column(
                    children: [
                      InfoTileRow(
                        icon: LucideIcons.languages,
                        label: 'Bahasa',
                        value: 'Bahasa Indonesia',
                      ),
                      InfoTileRow(
                        icon: LucideIcons.smartphone,
                        label: 'Versi Aplikasi',
                        value: AppStrings.appVersion,
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
