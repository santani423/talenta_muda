import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/network/api_client.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/app_bottom_sheet.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/responsive_center.dart';
import '../../data/models/exam.dart';
import '../../data/repositories/exam_repository.dart';
import '../../navigation/app_routes.dart';
import 'exam_controller.dart';
import 'widgets/exam_header.dart';
import 'widgets/question_navigator_sheet.dart';
import 'widgets/question_view.dart';

/// Halaman pengerjaan part aktif.
///
/// Membuka halaman ini memanggil `POST .../mulai`: server memulai waktu part
/// (sekali saja) dan mengirim soal tanpa kunci jawaban. Setelah part selesai
/// (ditekan peserta atau waktu habis) peserta dibawa ke part berikutnya.
class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key, required this.args});

  final PartRouteArgs args;

  /// Jeda sebelum mencoba lagi mengirim jawaban akhir saat koneksi putus.
  static const Duration finishRetryDelay = Duration(seconds: 5);

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> with WidgetsBindingObserver {
  PartController? _controller;
  bool _loadStarted = false;
  String? _loadError;

  /// Pesan overlay saat jawaban akhir sedang dikirim.
  String? _submitTitle;
  String? _submitMessage;
  bool _submitting = false;
  bool _countdownAlerted = false;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadStarted) {
      _loadStarted = true;
      _load();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || controller.isFinished) return;
    switch (state) {
      case AppLifecycleState.resumed:
        // Jam perangkat bisa berhenti saat aplikasi di latar belakang;
        // samakan lagi sisa waktu dengan server.
        unawaited(controller.resync());
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        unawaited(controller.flush());
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    final args = widget.args;
    setState(() => _loadError = null);
    try {
      final sheet = await state.examRepository.startPart(
        args.examCode,
        args.partCode,
      );
      final pending = await state.storage.readPendingAnswers(
        '${args.examCode}/${args.partCode}',
      );
      if (!mounted) return;
      state.updateExam(sheet.overview);
      final controller = PartController(
        examCode: args.examCode,
        sheet: sheet,
        repository: state.examRepository,
        storage: state.storage,
        pendingAnswers: pending,
      );
      controller
        ..onTimeUp = _handleTimeUp
        ..onConflict = _handleConflict
        ..onUnauthorized = (_) => _expire();
      controller.remaining.addListener(_onRemainingChanged);
      setState(() => _controller = controller);
      controller.start();
    } on ExamConflictException catch (e) {
      if (mounted) _backToSession(message: e.message, session: e.session);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isUnauthorized) {
        await _expire();
        return;
      }
      setState(() => _loadError = e.message);
    }
  }

  // ---------------------------------------------------------------------------
  // Waktu
  // ---------------------------------------------------------------------------

  void _onRemainingChanged() {
    final controller = _controller;
    if (controller == null || _countdownAlerted) return;
    final remaining = controller.remaining.value;
    if (remaining > controller.revealThreshold || remaining == Duration.zero) {
      return;
    }
    _countdownAlerted = true;
    if (AppScope.read(context).settings.vibration) HapticFeedback.vibrate();
  }

  void _handleTimeUp() {
    if (!mounted || _submitting) return;
    // Tutup dialog/bottom sheet yang mungkin terbuka.
    Navigator.of(context).popUntil((route) => route is! PopupRoute);
    FocusScope.of(context).unfocus();
    unawaited(_submit(timeUp: true));
  }

  // ---------------------------------------------------------------------------
  // Selesai
  // ---------------------------------------------------------------------------

  Future<void> _confirmFinish() async {
    final controller = _controller;
    if (controller == null || controller.isLocked || _submitting) return;
    final unanswered = controller.unansweredCount;
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Selesaikan Bagian Ini?',
      message: unanswered > 0
          ? 'Masih ada $unanswered soal yang belum dijawab. Setelah '
                'diselesaikan, bagian ini tidak dapat dikerjakan ulang.'
          : 'Semua soal sudah dijawab. Setelah diselesaikan, bagian ini '
                'tidak dapat dikerjakan ulang.',
      confirmLabel: 'Ya, Selesaikan',
      cancelLabel: 'Periksa Lagi',
      icon: LucideIcons.flag,
      content: _FinishSummary(
        answered: controller.answeredCount,
        unanswered: unanswered,
      ),
    );
    if (confirmed == true && mounted && !controller.isLocked) {
      await _submit(timeUp: false);
    }
  }

  Future<void> _submit({required bool timeUp}) async {
    final controller = _controller;
    if (controller == null || _submitting) return;
    _submitting = true;
    setState(() {
      _submitTitle = timeUp ? 'Waktu Habis' : 'Menyelesaikan Bagian';
      _submitMessage = timeUp
          ? 'Waktu untuk bagian ini telah berakhir. Jawaban Anda sedang '
                'dikirim...'
          : 'Mengirim jawaban Anda...';
    });

    while (mounted) {
      try {
        final result = await controller.finish();
        if (!mounted) return;
        _backToSession(
          session: result.session,
          message: result.wasClosed
              ? 'Waktu bagian ini sudah habis sebelumnya. Jawaban yang '
                    'sudah tersimpan tetap tercatat.'
              : null,
        );
        return;
      } on ExamConflictException catch (e) {
        if (mounted) _backToSession(message: e.message, session: e.session);
        return;
      } on ApiException catch (e) {
        if (!mounted) return;
        if (e.isUnauthorized) {
          await _expire();
          return;
        }
        if (!timeUp) {
          // Waktu masih ada: peserta dapat mencoba lagi sendiri.
          _submitting = false;
          setState(() => _submitTitle = _submitMessage = null);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(e.message)));
          return;
        }
        // Waktu habis: terus coba kirim sampai berhasil, jawaban tetap
        // tersimpan di perangkat selama menunggu.
        setState(
          () => _submitMessage =
              '${e.message}\nJawaban tersimpan di perangkat dan akan dikirim '
              'otomatis saat koneksi kembali.',
        );
        await Future<void>.delayed(ExamScreen.finishRetryDelay);
      }
    }
  }

  void _handleConflict(ExamConflictException e) {
    if (!mounted || _leaving) return;
    final controller = _controller;
    if (controller != null) {
      // Part sudah ditutup server: jawaban yang tertunda tidak lagi diterima.
      unawaited(
        AppScope.read(
          context,
        ).storage.writePendingAnswers(controller.storageKey, const {}),
      );
    }
    _backToSession(message: e.message, session: e.session);
  }

  void _backToSession({String? message, ExamSession? session}) {
    if (_leaving) return;
    _leaving = true;
    final state = AppScope.read(context);
    if (session != null) state.updateExam(session.overview);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    navigator.popUntil((route) => route is! PopupRoute);
    navigator.pushReplacementNamed(
      AppRoutes.examSession,
      arguments: widget.args.examCode,
    );
    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _expire() async {
    if (_leaving) return;
    _leaving = true;
    final state = AppScope.read(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await state.expireSession();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Sesi Anda telah berakhir. Silakan masuk kembali.'),
      ),
    );
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  // ---------------------------------------------------------------------------
  // Navigasi
  // ---------------------------------------------------------------------------

  Future<void> _openNavigator() async {
    final controller = _controller!;
    final action = await showAppBottomSheet<NavigatorAction>(
      context,
      builder: (_) => QuestionNavigatorSheet(controller: controller),
    );
    switch (action) {
      case GoToQuestion(:final index):
        controller.goToQuestion(index);
      case FinishPart():
        await _confirmFinish();
      case null:
        break;
    }
  }

  Future<void> _confirmExit() async {
    final controller = _controller;
    if (controller == null || _submitting) return;
    final leave = await showAppConfirmDialog(
      context,
      title: 'Keluar dari Ujian?',
      message:
          'Waktu bagian ini tetap berjalan walaupun Anda keluar. Jawaban '
          'yang sudah dipilih tetap tersimpan dan Anda dapat melanjutkan '
          'dari Beranda selama waktu masih tersedia.',
      confirmLabel: 'Keluar',
      cancelLabel: 'Lanjutkan Ujian',
      icon: LucideIcons.logOut,
      iconColor: AppColors.warningDark,
      iconBackground: AppColors.warningSoft,
    );
    if (leave != true || !mounted) return;
    unawaited(controller.flush());
    _leaving = true;
    unawaited(AppScope.read(context).refreshExams());
    Navigator.of(context).pop();
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return PopScope(
      // Saat memuat/gagal memuat peserta boleh langsung kembali.
      canPop: controller == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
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
          child: _loadError != null
              ? Container(
                  margin: const EdgeInsets.all(AppSpacing.xxl),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: EmptyState(
                    icon: LucideIcons.wifiOff,
                    title: 'Gagal memuat soal',
                    message: _loadError!,
                    action: Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.sm,
                      alignment: WrapAlignment.center,
                      children: [
                        AppButton(
                          label: 'Kembali',
                          expand: false,
                          variant: AppButtonVariant.outline,
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        AppButton(
                          label: 'Coba Lagi',
                          expand: false,
                          icon: LucideIcons.rotateCw,
                          onPressed: _load,
                        ),
                      ],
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
                      'Menyiapkan soal...',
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

  Widget _buildExam(PartController controller) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Stack(
          children: [
            Scaffold(
              backgroundColor: AppColors.primary,
              body: Column(
                children: [
                  ExamHeader(
                    controller: controller,
                    onOpenNavigator: _openNavigator,
                    onExit: _confirmExit,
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
                          layoutBuilder: (current, previous) => Stack(
                            fit: StackFit.expand,
                            children: [...previous, ?current],
                          ),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(opacity: animation, child: child),
                          child: KeyedSubtree(
                            key: ValueKey(controller.page),
                            child: _PageContent(controller: controller),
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
            ),
            if (_submitTitle != null)
              _SubmitOverlay(
                title: _submitTitle!,
                message: _submitMessage ?? '',
                timeUp: controller.isTimeUp,
              ),
          ],
        );
      },
    );
  }
}

class _PageContent extends StatelessWidget {
  const _PageContent({required this.controller});

  final PartController controller;

  @override
  Widget build(BuildContext context) {
    final locked = controller.isLocked;
    final questions = controller.pageQuestions;
    final start = controller.pageStart;
    const padding = EdgeInsets.fromLTRB(
      AppSpacing.page,
      AppSpacing.xl,
      AppSpacing.page,
      AppSpacing.xxl,
    );

    if (controller.questions.isEmpty) {
      return const Center(
        child: EmptyState(
          icon: LucideIcons.fileText,
          title: 'Belum ada soal',
          message:
              'Soal untuk bagian ini belum tersedia. Hubungi pengawas, atau '
              'selesaikan bagian ini untuk melanjutkan.',
        ),
      );
    }

    if (controller.perPage > 1) {
      return ListView.separated(
        padding: padding,
        itemCount: questions.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, i) {
          if (i == 0) {
            return ResponsiveCenter(
              child: ScaleLegend(options: questions.first.options),
            );
          }
          final question = questions[i - 1];
          return ResponsiveCenter(
            child: QuestionnaireItem(
              question: question,
              number: start + i,
              answer: controller.answerOf(question),
              onSelect: locked
                  ? null
                  : (code) => controller.toggleChoice(question, code),
            ),
          );
        },
      );
    }

    final question = questions.first;
    return SingleChildScrollView(
      padding: padding,
      child: ResponsiveCenter(
        child: QuestionView(
          question: question,
          number: start + 1,
          answer: controller.answerOf(question),
          onToggle: locked
              ? null
              : (code) => controller.toggleChoice(question, code),
          onText: locked ? null : (text) => controller.setText(question, text),
        ),
      ),
    );
  }
}

class _ExamBottomBar extends StatelessWidget {
  const _ExamBottomBar({required this.controller, required this.onFinish});

  final PartController controller;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final locked = controller.isLocked;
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
            child: Row(
              children: [
                AppSquareIconButton(
                  icon: LucideIcons.chevronLeft,
                  tooltip: 'Sebelumnya',
                  onPressed: controller.isFirstPage
                      ? null
                      : controller.previous,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: controller.isLastPage
                      ? AppButton(
                          label: 'Selesaikan Bagian',
                          trailingIcon: LucideIcons.flag,
                          onPressed: locked ? null : onFinish,
                        )
                      : AppButton(
                          label: 'Selanjutnya',
                          trailingIcon: LucideIcons.arrowRight,
                          onPressed: controller.next,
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

class _FinishSummary extends StatelessWidget {
  const _FinishSummary({required this.answered, required this.unanswered});

  final int answered;
  final int unanswered;

  @override
  Widget build(BuildContext context) {
    Widget cell(String label, int value, Color color) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: color),
            ),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
    return Row(
      children: [
        cell('Terjawab', answered, AppColors.primary),
        const SizedBox(width: AppSpacing.md),
        cell('Belum dijawab', unanswered, AppColors.warningDark),
      ],
    );
  }
}

/// Lapisan penutup saat jawaban akhir dikirim (termasuk saat waktu habis).
class _SubmitOverlay extends StatelessWidget {
  const _SubmitOverlay({
    required this.title,
    required this.message,
    required this.timeUp,
  });

  final String title;
  final String message;
  final bool timeUp;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Positioned.fill(
      child: Material(
        color: Colors.black54,
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(AppSpacing.xxl),
            padding: const EdgeInsets.all(AppSpacing.xxl),
            constraints: const BoxConstraints(maxWidth: 400),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Semantics(
              liveRegion: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: timeUp
                          ? AppColors.warningSoft
                          : AppColors.secondary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      timeUp ? LucideIcons.alarmClock : LucideIcons.send,
                      size: 30,
                      color: timeUp ? AppColors.warningDark : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(title, style: textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const SizedBox.square(
                    dimension: 32,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
