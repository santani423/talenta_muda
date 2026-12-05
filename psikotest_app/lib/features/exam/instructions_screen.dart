import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/illustrations.dart';
import '../../core/widgets/responsive_center.dart';
import '../../navigation/app_routes.dart';

class InstructionsScreen extends StatefulWidget {
  const InstructionsScreen({super.key});

  @override
  State<InstructionsScreen> createState() => _InstructionsScreenState();
}

class _InstructionsScreenState extends State<InstructionsScreen> {
  bool _agreed = false;

  void _toggleAgreement() => setState(() => _agreed = !_agreed);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final exam = AppScope.of(context).activeExam!;
    final instructions = [
      'Pastikan Anda berada di tempat yang tenang.',
      'Kerjakan semua soal dengan jujur.',
      'Waktu ujian adalah ${exam.durationMinutes} menit.',
      'Ujian tidak dapat diulang setelah dimulai.',
      'Pastikan perangkat memiliki daya baterai cukup.',
    ];

    return Scaffold(
      appBar: const AppTopBar(title: 'Petunjuk Ujian'),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  AppSpacing.xxl,
                ),
                child: ResponsiveCenter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Ilustrasi diperkecil pada layar pendek agar petunjuk
                      // langsung terlihat tanpa banyak menggulir.
                      Center(
                        child: ClipboardIllustration(
                          size: MediaQuery.sizeOf(context).height < 700
                              ? 112
                              : 150,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Sebelum Memulai',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Bacalah petunjuk berikut dengan saksama.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Row(
                        children: [
                          Expanded(
                            child: _SummaryChip(
                              icon: LucideIcons.fileText,
                              label: 'Jumlah Soal',
                              value: '${exam.totalQuestions} Soal',
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: _SummaryChip(
                              icon: LucideIcons.clock3,
                              label: 'Durasi',
                              value: '${exam.durationMinutes} Menit',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      for (var i = 0; i < instructions.length; i++)
                        _InstructionItem(number: i + 1, text: instructions[i]),
                    ],
                  ),
                ),
              ),
            ),
            _BottomPanel(
              agreed: _agreed,
              onToggle: _toggleAgreement,
              onStart: () =>
                  Navigator.of(context).pushReplacementNamed(AppRoutes.exam),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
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
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lavenderSoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.secondary),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: textTheme.labelSmall),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InstructionItem extends StatelessWidget {
  const _InstructionItem({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            margin: const EdgeInsets.only(top: 1),
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.agreed,
    required this.onToggle,
    required this.onStart,
  });

  final bool agreed;
  final VoidCallback onToggle;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.sm,
          AppSpacing.page,
          AppSpacing.lg,
        ),
        child: ResponsiveCenter(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MergeSemantics(
                child: InkWell(
                  onTap: onToggle,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        Checkbox(value: agreed, onChanged: (_) => onToggle()),
                        Expanded(
                          child: Text(
                            'Saya telah membaca dan memahami petunjuk',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Mulai Ujian',
                trailingIcon: LucideIcons.arrowRight,
                onPressed: agreed ? onStart : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
