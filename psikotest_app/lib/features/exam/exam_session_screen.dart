import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/network/api_client.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/html_text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/responsive_center.dart';
import '../../core/widgets/trophy_illustration.dart';
import '../../data/models/exam.dart';
import '../../data/repositories/exam_repository.dart';
import '../../navigation/app_routes.dart';
import 'widgets/question_view.dart';

/// Pintu masuk ujian: menampilkan part yang sedang menjadi giliran peserta
/// (instruksi lalu contoh soal, seperti halaman instruksi website), atau
/// halaman penutup bila semua part sudah selesai.
///
/// Part mana yang tampil sepenuhnya ditentukan server; aplikasi tidak bisa
/// memilih part lain.
class ExamSessionScreen extends StatefulWidget {
  const ExamSessionScreen({super.key, required this.examCode});

  final String examCode;

  /// Jeda sebelum part dimulai setelah contoh soal terakhir (sama dengan
  /// hitung mundur di website).
  static const Duration startCountdown = Duration(seconds: 5);

  @override
  State<ExamSessionScreen> createState() => _ExamSessionScreenState();
}

class _ExamSessionScreenState extends State<ExamSessionScreen> {
  ExamSession? _session;
  String? _error;
  bool _loading = true;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final session = await state.examRepository.getSession(widget.examCode);
      if (!mounted) return;
      state.updateExam(session.overview);
      final active = session.activePart;
      if (active != null && active.started) {
        // Waktu part sudah berjalan: langsung lanjutkan pengerjaan.
        _openPart(active.part.code);
        return;
      }
      setState(() {
        _session = session;
        _loading = false;
      });
    } on ExamConflictException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isUnauthorized) {
        await _expire(state);
        return;
      }
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _expire(AppState state) async {
    await state.expireSession();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sesi Anda telah berakhir. Silakan masuk kembali.'),
      ),
    );
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  void _openPart(String partCode) {
    Navigator.of(context).pushReplacementNamed(
      AppRoutes.examPart,
      arguments: PartRouteArgs(examCode: widget.examCode, partCode: partCode),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    final title =
        session?.overview.title ??
        AppScope.of(
          context,
        ).exams.where((e) => e.code == widget.examCode).firstOrNull?.title ??
        'Ujian';

    if (_loading || (session == null && _error == null)) {
      return Scaffold(
        appBar: AppTopBar(title: title),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (session == null) {
      return Scaffold(
        appBar: AppTopBar(title: title),
        body: Center(
          child: EmptyState(
            icon: LucideIcons.wifiOff,
            title: 'Gagal memuat ujian',
            message: _error ?? 'Terjadi kesalahan.',
            action: AppButton(
              label: 'Coba Lagi',
              expand: false,
              icon: LucideIcons.rotateCw,
              onPressed: _load,
            ),
          ),
        ),
      );
    }
    final active = session.activePart;
    if (active == null) return _FinishedView(overview: session.overview);
    return _PartIntro(
      key: ValueKey(active.part.code),
      overview: session.overview,
      active: active,
      onStart: () => _openPart(active.part.code),
    );
  }
}

// -----------------------------------------------------------------------------
// Semua part selesai
// -----------------------------------------------------------------------------

class _FinishedView extends StatelessWidget {
  const _FinishedView({required this.overview});

  final ExamOverview overview;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppTopBar(title: overview.title),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: ResponsiveCenter(
              child: Column(
                children: [
                  const TrophyIllustration(size: 180),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Selamat!',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Anda telah menyelesaikan tes ini. Terima kasih!',
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Semua ${overview.totalParts} bagian sudah dikerjakan '
                    'dan jawaban Anda telah tersimpan.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  AppButton(
                    label: 'Kembali ke Beranda',
                    icon: LucideIcons.house,
                    onPressed: () => Navigator.of(
                      context,
                    ).popUntil(ModalRoute.withName(AppRoutes.home)),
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

// -----------------------------------------------------------------------------
// Instruksi & contoh soal part aktif
// -----------------------------------------------------------------------------

class _PartIntro extends StatefulWidget {
  const _PartIntro({
    super.key,
    required this.overview,
    required this.active,
    required this.onStart,
  });

  final ExamOverview overview;
  final ActivePart active;
  final VoidCallback onStart;

  @override
  State<_PartIntro> createState() => _PartIntroState();
}

enum _ExampleResult { none, correct, wrong }

class _PartIntroState extends State<_PartIntro> {
  /// Langkah: 0..instruksi-1 = instruksi, berikutnya contoh soal.
  int _step = 0;
  final Map<int, ExamAnswer?> _exampleAnswers = {};
  _ExampleResult _result = _ExampleResult.none;
  int? _countdown;
  Timer? _timer;

  List<PartInstruction> get _instructions => widget.active.instructions;
  List<ExampleQuestion> get _examples => widget.active.examples;
  int get _stepCount => _instructions.length + _examples.length;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _next() {
    if (_step < _stepCount - 1) {
      setState(() {
        _step++;
        _result = _ExampleResult.none;
      });
    }
  }

  void _previous() {
    if (_step > 0) {
      setState(() {
        _step--;
        _result = _ExampleResult.none;
      });
    }
  }

  void _startCountdown() {
    if (_countdown != null) return;
    setState(() => _countdown = ExamSessionScreen.startCountdown.inSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      final left = (_countdown ?? 0) - 1;
      if (left <= 0) {
        timer.cancel();
        widget.onStart();
        return;
      }
      setState(() => _countdown = left);
    });
  }

  void _check(ExampleQuestion example) {
    final correct = example.check(_exampleAnswers[example.question.id]);
    setState(
      () => _result = correct ? _ExampleResult.correct : _ExampleResult.wrong,
    );
    if (correct && _step == _stepCount - 1) _startCountdown();
  }

  bool _toggleExample(ExampleQuestion example, String code) {
    final question = example.question;
    final current = selectedCodesOf(_exampleAnswers[question.id]);
    final List<String> next;
    if (question.maxSelections <= 1) {
      next = [code];
    } else if (current.contains(code)) {
      next = [...current]..remove(code);
    } else if (current.length >= question.maxSelections) {
      return false;
    } else {
      next = [...current, code];
    }
    setState(() {
      _exampleAnswers[question.id] = ChoiceAnswer(
        next,
        multiple: question.maxSelections > 1,
      );
      if (_result == _ExampleResult.wrong) _result = _ExampleResult.none;
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final overview = widget.overview;
    final partNumber = overview.activePartNumber;
    final isInstruction = _step < _instructions.length;
    // Part tanpa instruksi & contoh soal langsung menampilkan tombol mulai.
    final example = isInstruction || _stepCount == 0
        ? null
        : _examples[_step - _instructions.length];

    return Scaffold(
      appBar: AppTopBar(title: overview.title),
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
                      _PartBadgeRow(
                        part: widget.active.part,
                        partNumber: partNumber,
                        totalParts: overview.totalParts,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (_stepCount == 0)
                        const _InstructionCard(
                          title: 'Siap Mengerjakan',
                          body:
                              'Tekan tombol "Mulai Ujian" untuk mulai '
                              'mengerjakan bagian ini.',
                        )
                      else if (isInstruction)
                        _InstructionCard(
                          title: _instructions[_step].title,
                          body: htmlToPlainText(_instructions[_step].body),
                          step: _step + 1,
                          totalSteps: _instructions.length,
                        )
                      else
                        _buildExample(example!),
                      if (_isLastStep && _examples.isEmpty) ...[
                        const SizedBox(height: AppSpacing.lg),
                        const _TimeNote(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            _buildBottomBar(isInstruction, example),
          ],
        ),
      ),
    );
  }

  bool get _isLastStep => _stepCount == 0 || _step == _stepCount - 1;

  Widget _buildExample(ExampleQuestion example) {
    final index = _step - _instructions.length;
    final answer = _exampleAnswers[example.question.id];
    final locked = _result == _ExampleResult.correct;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuestionView(
          question: example.question,
          number: index + 1,
          answer: answer,
          header: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              'Contoh Soal ${index + 1} dari ${_examples.length}',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: AppColors.primary),
            ),
          ),
          onToggle: locked ? null : (code) => _toggleExample(example, code),
          onText: locked
              ? null
              : (text) => setState(() {
                  _exampleAnswers[example.question.id] = TextAnswer(text);
                  if (_result == _ExampleResult.wrong) {
                    _result = _ExampleResult.none;
                  }
                }),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (_result == _ExampleResult.correct)
          const _ResultBanner(correct: true, message: 'Jawaban Anda benar.'),
        if (_result == _ExampleResult.wrong)
          _ResultBanner(
            correct: false,
            message:
                'Jawaban Anda salah. Jawaban yang benar adalah '
                '${example.keyLabel}.',
          ),
        if (_countdown != null) ...[
          const SizedBox(height: AppSpacing.lg),
          _CountdownCard(seconds: _countdown!),
        ],
        if (_step == _stepCount - 1) ...[
          const SizedBox(height: AppSpacing.lg),
          const _TimeNote(),
        ],
      ],
    );
  }

  Widget _buildBottomBar(bool isInstruction, ExampleQuestion? example) {
    final Widget primary;
    if (_stepCount == 0 || (isInstruction && _isLastStep)) {
      primary = AppButton(
        label: 'Mulai Ujian',
        trailingIcon: LucideIcons.play,
        onPressed: widget.onStart,
      );
    } else if (isInstruction) {
      final toExamples = _step == _instructions.length - 1;
      primary = AppButton(
        label: toExamples ? 'Contoh Soal' : 'Lanjut',
        trailingIcon: LucideIcons.arrowRight,
        onPressed: _next,
      );
    } else if (_result != _ExampleResult.correct) {
      final answered = example!.question.isAnswered(
        _exampleAnswers[example.question.id],
      );
      primary = AppButton(
        label: 'Periksa Jawaban',
        icon: LucideIcons.check,
        onPressed: answered ? () => _check(example) : null,
      );
    } else if (!_isLastStep) {
      primary = AppButton(
        label: 'Contoh Berikutnya',
        trailingIcon: LucideIcons.arrowRight,
        onPressed: _next,
      );
    } else {
      primary = AppButton(
        label: 'Bagian dimulai dalam ${_countdown ?? 0} detik',
        onPressed: null,
      );
    }

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          AppSpacing.lg,
        ),
        child: ResponsiveCenter(
          child: Row(
            children: [
              if (_step > 0 && _countdown == null) ...[
                AppSquareIconButton(
                  icon: LucideIcons.chevronLeft,
                  tooltip: 'Sebelumnya',
                  onPressed: _previous,
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(child: primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartBadgeRow extends StatelessWidget {
  const _PartBadgeRow({
    required this.part,
    required this.partNumber,
    required this.totalParts,
  });

  final ExamPart part;
  final int? partNumber;
  final int totalParts;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      color: AppColors.lavenderSoft,
      borderColor: AppColors.secondary,
      child: Row(
        children: [
          const IconBubble(icon: LucideIcons.bookOpen, size: 44),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(part.name, style: textTheme.titleMedium),
                if (partNumber != null)
                  Text(
                    'Bagian $partNumber dari $totalParts',
                    style: textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InstructionCard extends StatelessWidget {
  const _InstructionCard({
    required this.title,
    required this.body,
    this.step,
    this.totalSteps,
  });

  final String title;
  final String body;
  final int? step;
  final int? totalSteps;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (step != null && totalSteps != null)
            Text(
              'Instruksi $step dari $totalSteps',
              style: textTheme.labelLarge?.copyWith(color: AppColors.primary),
            ),
          if (title.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(_capitalize(title.trim()), style: textTheme.titleLarge),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(body, style: textTheme.bodyLarge?.copyWith(height: 1.5)),
        ],
      ),
    );
  }

  static String _capitalize(String value) =>
      value[0].toUpperCase() + value.substring(1);
}

class _TimeNote extends StatelessWidget {
  const _TimeNote();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(LucideIcons.info, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            'Waktu pengerjaan mulai berjalan saat bagian ini dimulai dan '
            'tidak berhenti walaupun aplikasi ditutup. Bagian yang sudah '
            'diselesaikan tidak dapat dikerjakan ulang.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _ResultBanner extends StatelessWidget {
  const _ResultBanner({required this.correct, required this.message});

  final bool correct;
  final String message;

  @override
  Widget build(BuildContext context) {
    final color = correct ? AppColors.success : AppColors.danger;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: correct ? AppColors.successSoft : AppColors.dangerSoft,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Icon(
              correct ? LucideIcons.circleCheck : LucideIcons.circleAlert,
              color: color,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountdownCard extends StatelessWidget {
  const _CountdownCard({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: AppCard(
        color: AppColors.secondary,
        borderColor: AppColors.lavenderMuted,
        child: Row(
          children: [
            const IconBubble(icon: LucideIcons.hourglass, size: 40),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'Contoh soal selesai. Bagian ini akan dimulai dalam '
                '$seconds detik...',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
