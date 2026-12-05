import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/help_contact_sheet.dart';
import '../../core/widgets/responsive_center.dart';
import '../../data/models/participant.dart';
import '../../navigation/app_routes.dart';
import 'widgets/settings_tiles.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Keluar dari Akun?',
      message: 'Anda perlu masuk kembali untuk mengikuti ujian.',
      confirmLabel: 'Keluar',
      icon: LucideIcons.logOut,
      iconColor: AppColors.danger,
      iconBackground: AppColors.dangerSoft,
      destructive: true,
    );
    if (confirmed != true || !context.mounted) return;

    final navigator = Navigator.of(context);
    showAppLoadingDialog(context, message: 'Keluar...');
    await AppScope.read(context).logout();
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: AppStrings.appName,
      applicationVersion: 'Versi ${AppStrings.appVersion}',
      applicationIcon: const AppLogo(size: 48),
      applicationLegalese: '© 2026 ${AppStrings.appName}',
      children: [
        const SizedBox(height: AppSpacing.lg),
        const Text(
          'Aplikasi ujian psikotes online yang mudah, cepat dan terpercaya. '
          'Versi ini merupakan prototipe dengan data contoh.',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final participant = AppScope.of(context).participant;
    if (participant == null) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const AppTopBar(title: 'Profil', showBack: false),
      body: SingleChildScrollView(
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
              _ProfileHeader(participant: participant),
              const SizedBox(height: AppSpacing.xxl),
              Text('Informasi Akun', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                showShadow: false,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xs,
                ),
                child: Column(
                  children: [
                    InfoTileRow(
                      icon: LucideIcons.userRound,
                      label: 'Nama Lengkap',
                      value: participant.name,
                    ),
                    InfoTileRow(
                      icon: LucideIcons.idCard,
                      label: 'No. Peserta',
                      value: participant.participantNumber,
                    ),
                    InfoTileRow(
                      icon: LucideIcons.mail,
                      label: 'Email',
                      value: participant.email,
                    ),
                    InfoTileRow(
                      icon: LucideIcons.phone,
                      label: 'No. Telepon',
                      value: participant.phone,
                    ),
                    InfoTileRow(
                      icon: LucideIcons.building2,
                      label: 'Instansi',
                      value: participant.institution,
                    ),
                    InfoTileRow(
                      icon: LucideIcons.cake,
                      label: 'Tanggal Lahir',
                      value: DateFormatter.fullDate(participant.birthDate),
                      showDivider: false,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text('Lainnya', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                showShadow: false,
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    MenuTile(
                      icon: LucideIcons.settings,
                      title: 'Pengaturan Aplikasi',
                      subtitle: 'Notifikasi dan preferensi ujian',
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRoutes.settings),
                    ),
                    MenuTile(
                      icon: LucideIcons.headset,
                      title: 'Bantuan',
                      subtitle: 'Hubungi administrator',
                      onTap: () => showHelpContactSheet<void>(context),
                    ),
                    MenuTile(
                      icon: LucideIcons.info,
                      title: 'Tentang Aplikasi',
                      subtitle: 'Versi ${AppStrings.appVersion}',
                      onTap: () => _showAbout(context),
                      showDivider: false,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppButton(
                label: 'Keluar',
                icon: LucideIcons.logOut,
                variant: AppButtonVariant.danger,
                onPressed: () => _logout(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.participant});

  final Participant participant;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final white80 = Colors.white.withValues(alpha: 0.85);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.glow(),
      ),
      child: Row(
        children: [
          UserAvatar(initials: participant.initials, size: 68),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  participant.name,
                  style: textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'No. Peserta: ${participant.participantNumber}',
                  style: textTheme.bodySmall?.copyWith(color: white80),
                ),
                Text(
                  participant.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(color: white80),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
