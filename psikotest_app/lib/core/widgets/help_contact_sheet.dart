import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/dummy/dummy_data.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import 'app_bottom_sheet.dart';
import 'app_button.dart';
import 'app_card.dart';

/// Bottom sheet bantuan berisi kontak administrator.
/// [extra] dapat diisi konten tambahan (mis. akun demo di halaman login).
Future<T?> showHelpContactSheet<T>(BuildContext context, {Widget? extra}) {
  return showAppBottomSheet<T>(
    context,
    builder: (context) => AppSheetScaffold(
      title: 'Bantuan',
      subtitle: 'Hubungi administrator penyelenggara ujian',
      footer: AppButton(
        label: 'Tutup',
        variant: AppButtonVariant.soft,
        onPressed: () => Navigator.of(context).pop(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Akun peserta dibuat oleh administrator. Hubungi administrator '
            'jika Anda belum memiliki akun, lupa password, atau mengalami '
            'kendala saat ujian.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _ContactRow(
            icon: LucideIcons.mail,
            label: 'Email',
            value: DummyData.adminEmail,
          ),
          const _ContactRow(
            icon: LucideIcons.phone,
            label: 'Telepon',
            value: DummyData.adminPhone,
          ),
          const _ContactRow(
            icon: LucideIcons.clock3,
            label: 'Jam Layanan',
            value: DummyData.adminHours,
          ),
          if (extra != null) ...[const SizedBox(height: AppSpacing.sm), extra],
        ],
      ),
    ),
  );
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          IconBubble(icon: icon, size: 40),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: textTheme.bodySmall),
                Text(value, style: textTheme.titleSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
