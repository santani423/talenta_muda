import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/app_progress_bar.dart';
import '../../../core/widgets/responsive_center.dart';
import '../exam_controller.dart';

/// Header ungu halaman ujian: nama part, posisi, status penyimpanan.
///
/// Sisa waktu sengaja tidak ditampilkan, sama seperti website yang hanya
/// memunculkan hitung mundur pada detik-detik terakhir.
class ExamHeader extends StatelessWidget {
  const ExamHeader({
    super.key,
    required this.controller,
    required this.onOpenNavigator,
    required this.onExit,
  });

  final PartController controller;
  final VoidCallback onOpenNavigator;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final white70 = Colors.white.withValues(alpha: 0.8);
    final partNumber = controller.overview.parts.indexWhere(
      (p) => p.code == controller.part.code,
    );
    final totalParts = controller.overview.totalParts;
    final perPage = controller.perPage;
    final position = perPage > 1
        ? 'Halaman ${controller.page + 1} / ${controller.pageCount}'
        : '${controller.page + 1} / ${controller.questions.length}';

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        child: ResponsiveCenter(
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Keluar',
                    onPressed: onExit,
                    color: Colors.white,
                    icon: const Icon(LucideIcons.x, size: 22),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.part.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (partNumber >= 0)
                          Text(
                            'Bagian ${partNumber + 1} dari $totalParts',
                            style: textTheme.labelSmall?.copyWith(
                              color: white70,
                            ),
                          ),
                      ],
                    ),
                  ),
                  _CountdownPill(controller: controller),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    position,
                    style: textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  IconButton(
                    tooltip: 'Daftar Soal',
                    onPressed: onOpenNavigator,
                    style: IconButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.14),
                    ),
                    icon: const Icon(LucideIcons.layoutGrid, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: AppProgressBar(
                  value: controller.questions.isEmpty
                      ? 0
                      : controller.answeredCount / controller.questions.length,
                  color: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  semanticsLabel: 'Soal terjawab',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  children: [
                    Icon(LucideIcons.circleCheck, size: 14, color: white70),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Terjawab ${controller.answeredCount} dari '
                        '${controller.questions.length}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(color: white70),
                      ),
                    ),
                    _SaveStatus(controller: controller),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Status penyimpanan jawaban ke server.
class _SaveStatus extends StatelessWidget {
  const _SaveStatus({required this.controller});

  final PartController controller;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, String label) = controller.isOffline
        ? (LucideIcons.cloudOff, 'Offline, jawaban disimpan di perangkat')
        : controller.isSaving
        ? (LucideIcons.cloudUpload, 'Menyimpan...')
        : controller.saveError != null
        ? (LucideIcons.circleAlert, 'Gagal menyimpan, mencoba lagi')
        : controller.hasPendingAnswers
        ? (LucideIcons.cloudUpload, 'Menunggu disimpan')
        : (LucideIcons.cloudCheck, 'Jawaban tersimpan');
    final color = controller.isOffline || controller.saveError != null
        ? const Color(0xFFFFD8B0)
        : Colors.white.withValues(alpha: 0.8);
    return Semantics(
      liveRegion: true,
      label: label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 200),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hitung mundur yang hanya muncul pada detik-detik terakhir.
class _CountdownPill extends StatelessWidget {
  const _CountdownPill({required this.controller});

  final PartController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Duration>(
      valueListenable: controller.remaining,
      builder: (context, remaining, _) {
        final visible =
            !controller.isFinished && remaining <= controller.revealThreshold;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: !visible
              ? const SizedBox.shrink()
              : Semantics(
                  key: const ValueKey('hitung-mundur'),
                  liveRegion: true,
                  label: 'Sisa waktu ${remaining.inSeconds} detik',
                  excludeSemantics: true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          LucideIcons.timer,
                          size: 16,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${remaining.inSeconds} dtk',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
