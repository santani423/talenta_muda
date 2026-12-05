import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/category_style.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_progress_bar.dart';
import '../../../data/models/exam_result.dart';

Color gradeColor(ScoreGrade grade) => switch (grade) {
  ScoreGrade.excellent => AppColors.success,
  ScoreGrade.good => AppColors.primary,
  ScoreGrade.fair => AppColors.warningDark,
  ScoreGrade.low => AppColors.danger,
};

Color gradeBackground(ScoreGrade grade) => switch (grade) {
  ScoreGrade.excellent => AppColors.successSoft,
  ScoreGrade.good => AppColors.secondary,
  ScoreGrade.fair => AppColors.warningSoft,
  ScoreGrade.low => AppColors.dangerSoft,
};

/// Kartu skor akhir dengan animasi hitung naik.
class ScoreCard extends StatelessWidget {
  const ScoreCard({super.key, required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final grade = ScoreGrade.fromScore(score);
    return Semantics(
      label: 'Skor akhir $score dari 100, ${grade.label}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.lavenderSoft,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.secondary),
        ),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                LucideIcons.brain,
                size: 34,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Skor Akhir', style: textTheme.bodyMedium),
                  TweenAnimationBuilder<int>(
                    tween: IntTween(begin: 0, end: score),
                    duration: const Duration(milliseconds: 1100),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '$value',
                              style: textTheme.headlineMedium?.copyWith(
                                fontSize: 38,
                                color: AppColors.primary,
                                height: 1.15,
                              ),
                            ),
                            TextSpan(
                              text: ' / 100',
                              style: textTheme.titleLarge?.copyWith(
                                color: AppColors.primaryLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  StatusBadge(
                    label: grade.label,
                    color: gradeColor(grade),
                    backgroundColor: gradeBackground(grade),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Baris statistik: benar, salah, tidak dijawab.
class ResultStatsRow extends StatelessWidget {
  const ResultStatsRow({super.key, required this.result});

  final ExamResult result;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StatTile(
              icon: LucideIcons.circleCheck,
              color: AppColors.success,
              background: AppColors.successSoft,
              value: '${result.correctCount ?? 0}',
              label: 'Benar',
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: _StatTile(
              icon: LucideIcons.circleX,
              color: AppColors.danger,
              background: AppColors.dangerSoft,
              value: '${result.wrongCount ?? 0}',
              label: 'Salah',
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: _StatTile(
              icon: LucideIcons.circleMinus,
              color: AppColors.textSecondary,
              background: AppColors.divider,
              value: '${result.unansweredCount}',
              label: 'Tidak Dijawab',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.background,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      showShadow: false,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      child: Column(
        children: [
          IconBubble(
            icon: icon,
            size: 34,
            color: color,
            backgroundColor: background,
            circle: true,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: textTheme.titleLarge?.copyWith(height: 1.2)),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

/// Baris informasi dengan ikon (mis. durasi pengerjaan).
class InfoLine extends StatelessWidget {
  const InfoLine({
    super.key,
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
    return Row(
      children: [
        IconBubble(icon: icon, size: 38),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(label, style: textTheme.bodyMedium)),
        const SizedBox(width: AppSpacing.sm),
        Text(value, style: textTheme.titleSmall),
      ],
    );
  }
}

/// Skor per kategori dengan progress bar.
class CategoryScoreTile extends StatelessWidget {
  const CategoryScoreTile({super.key, required this.score});

  final CategoryScore score;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final percent = (score.ratio * 100).round();
    final color = gradeColor(ScoreGrade.fromScore(percent));
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        children: [
          IconBubble(icon: score.category.icon, size: 40),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        score.category.label,
                        style: textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      '${score.correct}/${score.total} benar',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: AppProgressBar(
                        value: score.ratio,
                        height: 8,
                        color: color,
                        semanticsLabel: score.category.label,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: 40,
                      child: Text(
                        '$percent%',
                        textAlign: TextAlign.right,
                        style: textTheme.labelMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Grid ringkasan jawaban per nomor soal.
class AnswerOutcomeGrid extends StatelessWidget {
  const AnswerOutcomeGrid({super.key, required this.outcomes});

  final List<AnswerOutcome> outcomes;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.xs,
          children: const [
            _Legend(color: AppColors.success, label: 'Benar'),
            _Legend(color: AppColors.danger, label: 'Salah'),
            _Legend(color: AppColors.border, label: 'Tidak dijawab'),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 44,
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
          ),
          itemCount: outcomes.length,
          itemBuilder: (context, index) {
            final outcome = outcomes[index];
            final (Color bg, Color fg, String label) = switch (outcome) {
              AnswerOutcome.correct => (
                AppColors.success,
                Colors.white,
                'benar',
              ),
              AnswerOutcome.wrong => (AppColors.danger, Colors.white, 'salah'),
              AnswerOutcome.unanswered => (
                AppColors.divider,
                AppColors.textSecondary,
                'tidak dijawab',
              ),
            };
            return Semantics(
              label: 'Soal ${index + 1}, $label',
              excludeSemantics: true,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${index + 1}',
                  style: textTheme.labelMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
