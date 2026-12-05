import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/responsive_center.dart';
import '../../data/models/exam_result.dart';
import '../../navigation/app_routes.dart';
import 'widgets/result_widgets.dart';
import 'widgets/trophy_illustration.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.result});

  final ExamResult result;

  void _backToHome(BuildContext context) =>
      Navigator.of(context).popUntil(ModalRoute.withName(AppRoutes.home));

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    AppSpacing.lg,
                    AppSpacing.page,
                    AppSpacing.lg,
                  ),
                  child: ResponsiveCenter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: TrophyIllustration(
                            size: (width * 0.4).clamp(130.0, 190.0),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Ujian Selesai!',
                          textAlign: TextAlign.center,
                          style: textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Terima kasih telah mengikuti Psikotes. '
                          'Berikut adalah hasil Anda:',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        ScoreCard(score: result.score ?? 0),
                        const SizedBox(height: AppSpacing.md),
                        ResultStatsRow(result: result),
                        const SizedBox(height: AppSpacing.lg),
                        InfoLine(
                          icon: LucideIcons.clock3,
                          label: 'Durasi pengerjaan',
                          value: DurationFormatter.readable(result.duration),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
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
                      AppButton(
                        label: 'Lihat Detail Hasil',
                        icon: LucideIcons.chartColumn,
                        variant: AppButtonVariant.outline,
                        onPressed: () => Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.resultDetail, arguments: result),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppButton(
                        label: 'Kembali ke Beranda',
                        icon: LucideIcons.house,
                        onPressed: () => _backToHome(context),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
