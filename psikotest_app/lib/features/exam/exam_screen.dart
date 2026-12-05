import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/app_bottom_sheet.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/responsive_center.dart';
import '../../navigation/app_routes.dart';
import 'exam_controller.dart';
import 'widgets/exam_header.dart';
import 'widgets/exam_summary.dart';
import 'widgets/question_navigator_sheet.dart';
import 'widgets/question_view.dart';

class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  ExamController? _controller;
  bool _loadStarted = false;
  bool _loadFailed = false;
  bool _isSubmitting = false;
  bool _timeWarningShown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadStarted) {
      _loadStarted = true;
      _loadQuestions();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    final state = AppScope.read(context);
    final exam = state.activeExam!;
    setState(() => _loadFailed = false);
    try {
      final questions = await state.examRepository.getQuestions(exam.id);
      if (!mounted) return;
      final controller = ExamController(exam: exam, questions: questions)
        ..onTimeUp = _handleTimeUp
        ..start();
      controller.remaining.addListener(_checkTimeWarning);
      setState(() => _controller = controller);
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  // ---------------------------------------------------------------------------
  // Waktu
  // ---------------------------------------------------------------------------

  void _checkTimeWarning() {
    final controller = _controller;
    if (controller == null || _timeWarningShown) return;
    final remaining = controller.remaining.value;
    if (remaining > ExamHeader.warningThreshold || remaining == Duration.zero) {
      return;
    }
    _timeWarningShown = true;
    final settings = AppScope.read(context).settings;
    if (settings.vibration) HapticFeedback.vibrate();
    if (settings.timeWarning) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.warningDark,
          content: Text('Waktu tersisa 5 menit. Periksa kembali jawaban Anda.'),
        ),
      );
    }
  }

  Future<void> _handleTimeUp() async {
    if (_isSubmitting || !mounted) return;
    // Tutup dialog/bottom sheet yang mungkin sedang terbuka.
    Navigator.of(
      context,
    ).popUntil((route) => route.settings.name == AppRoutes.exam);
    await showAppConfirmDialog(
      context,
      title: 'Waktu Habis',
      message:
          'Waktu ujian telah berakhir. Jawaban Anda disimpan secara '
          'otomatis.',
      confirmLabel: 'Lihat Hasil',
      cancelLabel: null,
      icon: LucideIcons.alarmClock,
      iconColor: AppColors.warningDark,
      iconBackground: AppColors.warningSoft,
      barrierDismissible: false,
    );
    if (mounted) await _submit();
  }

  // ---------------------------------------------------------------------------
  // Navigasi & penyelesaian
  // ---------------------------------------------------------------------------

  Future<void> _openNavigator() async {
    final controller = _controller!;
    final action = await showAppBottomSheet<NavigatorAction>(
      context,
      builder: (_) => QuestionNavigatorSheet(controller: controller),
    );
    switch (action) {
      case GoToQuestion(:final index):
        controller.goTo(index);
      case FinishExam():
        await _confirmFinish();
      case null:
        break;
    }
  }

  Future<void> _confirmFinish() async {
    final controller = _controller;
    if (controller == null || controller.isFinished || _isSubmitting) return;

    final unanswered = controller.unansweredCount;
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Selesaikan Ujian?',
      message: unanswered > 0
          ? 'Masih ada $unanswered soal yang belum dijawab. Jawaban tidak '
                'dapat diubah setelah ujian diselesaikan.'
          : 'Semua soal sudah dijawab. Jawaban tidak dapat diubah setelah '
                'ujian diselesaikan.',
      confirmLabel: 'Ya, Selesaikan',
      cancelLabel: 'Periksa Lagi',
      icon: LucideIcons.flag,
      content: ExamSummary(
        answered: controller.answeredCount,
        doubtful: controller.doubtfulCount,
        unanswered: unanswered,
      ),
    );
    if (confirmed == true && mounted && !controller.isFinished) {
      controller.finish();
      await _submit();
    }
  }

  Future<void> _submit() async {
    final controller = _controller;
    if (controller == null || _isSubmitting) return;
    _isSubmitting = true;
    controller.finish();

    final appState = AppScope.read(context);
    showAppLoadingDialog(context, message: 'Menyimpan jawaban...');
    final result = await appState.submitExam(
      answers: controller.answers,
      duration: controller.elapsed,
    );
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.examResult,
      ModalRoute.withName(AppRoutes.home),
      arguments: result,
    );
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return PopScope(
      // Selama ujian berlangsung tombol kembali memunculkan konfirmasi selesai.
      canPop: controller == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmFinish();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: controller == null ? _buildLoading() : _buildExam(controller),
      ),
    );
  }

  Widget _buildLoading() {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Center(
          child: _loadFailed
              ? Container(
                  margin: const EdgeInsets.all(AppSpacing.xxl),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: EmptyState(
                    icon: LucideIcons.wifiOff,
                    title: 'Gagal memuat soal',
                    message: 'Periksa koneksi Anda lalu coba lagi.',
                    action: AppButton(
                      label: 'Coba Lagi',
                      expand: false,
                      onPressed: _loadQuestions,
                    ),
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox.square(
                      dimension: 40,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Menyiapkan soal ujian...',
                      style: Theme.of(
                        context,
                      ).textTheme.titleSmall?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildExam(ExamController controller) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final question = controller.current;
        return Scaffold(
          backgroundColor: AppColors.primary,
          body: Column(
            children: [
              ExamHeader(
                controller: controller,
                onOpenNavigator: _openNavigator,
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.xl + 4),
                  ),
                  child: ColoredBox(
                    color: AppColors.background,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      // Isi area penuh agar soal selalu mulai dari atas
                      // (default AnimatedSwitcher memusatkan konten).
                      layoutBuilder: (current, previous) => Stack(
                        fit: StackFit.expand,
                        children: [...previous, ?current],
                      ),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0.03, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: QuestionView(
                        key: ValueKey(question.id),
                        question: question,
                        number: controller.currentIndex + 1,
                        selectedIndex: controller.selectedOptionOf(question),
                        isDoubtful: controller.isDoubtful(question),
                        onSelect: controller.selectOption,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: _ExamBottomBar(
            controller: controller,
            onFinish: _confirmFinish,
          ),
        );
      },
    );
  }
}

class _ExamBottomBar extends StatelessWidget {
  const _ExamBottomBar({required this.controller, required this.onFinish});

  final ExamController controller;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final doubtful = controller.isDoubtful(controller.current);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: ResponsiveCenter(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Sembunyikan ikon pada layar sempit agar label tetap utuh.
                final showIcons = constraints.maxWidth >= 340;
                return Row(
                  children: [
                    AppSquareIconButton(
                      icon: LucideIcons.chevronLeft,
                      tooltip: 'Soal Sebelumnya',
                      onPressed: controller.isFirst
                          ? null
                          : controller.previous,
                    ),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Expanded(
                      child: AppButton(
                        label: 'Ragu-ragu',
                        variant: AppButtonVariant.soft,
                        horizontalPadding: AppSpacing.sm + 2,
                        icon: showIcons
                            ? (doubtful
                                  ? LucideIcons.bookmarkCheck
                                  : LucideIcons.bookmark)
                            : null,
                        backgroundColor: doubtful
                            ? AppColors.warningSoft
                            : AppColors.lavenderSoft,
                        foregroundColor: doubtful
                            ? AppColors.warningDark
                            : AppColors.textPrimary,
                        borderColor: doubtful
                            ? AppColors.warning
                            : AppColors.border,
                        onPressed: controller.toggleDoubtful,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Expanded(
                      child: controller.isLast
                          ? AppButton(
                              label: 'Selesai',
                              horizontalPadding: AppSpacing.sm + 2,
                              trailingIcon: showIcons ? LucideIcons.flag : null,
                              onPressed: onFinish,
                            )
                          : AppButton(
                              label: 'Selanjutnya',
                              horizontalPadding: AppSpacing.sm + 2,
                              trailingIcon: showIcons
                                  ? LucideIcons.arrowRight
                                  : null,
                              onPressed: controller.next,
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
