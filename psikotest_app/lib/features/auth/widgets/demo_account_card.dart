import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/dummy/dummy_data.dart';

/// Informasi akun demo untuk mencoba prototipe tanpa server.
class DemoAccountCard extends StatelessWidget {
  const DemoAccountCard({super.key, required this.onUse});

  static const String email = DummyData.demoEmail;
  static const String password = DummyData.demoPassword;

  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final valueStyle = textTheme.titleSmall?.copyWith(fontSize: 13);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.lavenderSoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.secondary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                LucideIcons.sparkles,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text('Akun Demo', style: textTheme.titleSmall),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Gunakan akun berikut untuk mencoba aplikasi:',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Email: $email', style: valueStyle),
          Text(
            'No. Peserta: ${DummyData.demoParticipantNumber}',
            style: valueStyle,
          ),
          Text('Password: $password', style: valueStyle),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Gunakan Akun Demo',
            icon: LucideIcons.logIn,
            height: 46,
            onPressed: onUse,
          ),
        ],
      ),
    );
  }
}
