import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_progress_bar.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/responsive_center.dart';
import '../../data/models/exam_result.dart';
import 'widgets/result_widgets.dart';

/// Detail hasil ujian. Dipakai dari halaman hasil maupun riwayat.
class ResultDetailScreen extends StatelessWidget {
  const ResultDetailScreen({super.key, required this.result});

  final ExamResult result;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final outcomes = result.outcomes;

    return Scaffold(
      appBar: const AppTopBar(title: 'Detail Hasil'),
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
                _ExamHeaderCard(result: result),
                const SizedBox(height: AppSpacing.lg),
                if (result.isCompleted) ...[
                  ScoreCard(score: result.score ?? 0),
                  const SizedBox(height: AppSpacing.md),
                  ResultStatsRow(result: result),
                  const SizedBox(height: AppSpacing.lg),
                  InfoLine(
                    icon: LucideIcons.clock3,
                    label: 'Durasi pengerjaan',
                    value: DurationFormatter.readable(result.duration),
                  ),
                  if (result.categoryScores.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xxl),
                    Text('Hasil per Kategori', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.md),
                    for (final score in result.categoryScores)
                      CategoryScoreTile(score: score),
                  ],
                  if (outcomes != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text('Ringkasan Jawaban', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Status jawaban untuk setiap nomor soal.',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AnswerOutcomeGrid(outcomes: outcomes),
                  ],
                ] else
                  _IncompleteInfo(result: result),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExamHeaderCard extends StatelessWidget {
  const _ExamHeaderCard({required this.result});

  final ExamResult result;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final completed = result.isCompleted;
    return AppCard(
      showShadow: false,
      child: Row(
        children: [
          const IconBubble(icon: LucideIcons.clipboardList, size: 48),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result.examTitle, style: textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  DateFormatter.shortDateTime(result.takenAt),
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                StatusBadge(
                  label: result.status.label,
                  icon: completed
                      ? LucideIcons.circleCheck
                      : LucideIcons.clock3,
                  color: completed ? AppColors.success : AppColors.warningDark,
                  backgroundColor: completed
                      ? AppColors.successSoft
                      : AppColors.warningSoft,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IncompleteInfo extends StatelessWidget {
  const _IncompleteInfo({required this.result});

  final ExamResult result;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          showShadow: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Progres Pengerjaan', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: AppProgressBar(
                      value: result.answeredCount / result.totalQuestions,
                      height: 8,
                      color: AppColors.warning,
                      backgroundColor: AppColors.warningSoft,
                      semanticsLabel: 'Progres pengerjaan',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    '${result.answeredCount}/${result.totalQuestions} soal',
                    style: textTheme.labelMedium,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              InfoLine(
                icon: LucideIcons.clock3,
                label: 'Waktu berjalan',
                value: DurationFormatter.readable(result.duration),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.warningSoft,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                LucideIcons.info,
                size: 20,
                color: AppColors.warningDark,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Ujian ini belum diselesaikan sehingga skor belum tersedia. '
                  'Hubungi administrator untuk informasi lebih lanjut.',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.warningDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
