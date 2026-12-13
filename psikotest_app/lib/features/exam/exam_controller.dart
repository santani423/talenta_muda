import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../core/network/api_client.dart';
import '../../data/models/exam.dart';
import '../../data/repositories/exam_repository.dart';
import '../../data/storage/session_storage.dart';

/// Jam monoton aplikasi: tidak terpengaruh perubahan jam/tanggal perangkat.
final Stopwatch _appClock = Stopwatch()..start();

Duration _monotonicNow() => _appClock.elapsed;

/// Mengelola pengerjaan satu part: jawaban, autosave, dan sisa waktu.
///
/// Aturan ujian tetap milik server:
/// - sisa waktu selalu diambil dari server (`sisa_detik`) lalu dihitung mundur
///   dengan jam monoton, jadi mengubah jam perangkat tidak berpengaruh;
/// - jawaban dikirim berkala; yang belum terkirim disimpan di perangkat dan
///   dikirim ulang saat koneksi kembali;
/// - saat waktu habis, input dikunci dan [onTimeUp] dipanggil agar part
///   diselesaikan, sama seperti form website yang terkirim otomatis.
class PartController extends ChangeNotifier {
  PartController({
    required this.examCode,
    required PartSheet sheet,
    required this.repository,
    required this.storage,
    Map<String, Object?> pendingAnswers = const {},
    this.saveDebounce = const Duration(milliseconds: 800),
    this.retryDelay = const Duration(seconds: 5),
    Duration Function()? clock,
  }) : overview = sheet.overview,
       part = sheet.part,
       questions = sheet.questions,
       perPage = math.max(1, sheet.perPage),
       _clock = clock ?? defaultClock,
       _remainingAtSync = sheet.time.remaining,
       revealThreshold = sheet.time.revealThreshold,
       remaining = ValueNotifier(_ceilSeconds(sheet.time.remaining)) {
    _syncedAt = _clock();
    for (final q in questions) {
      _answers[q.id] = q.savedAnswer;
    }
    // Jawaban yang belum sempat terkirim sebelumnya (aplikasi ditutup/offline).
    for (final entry in pendingAnswers.entries) {
      final id = int.tryParse(entry.key);
      final question = id == null ? null : _byId(id);
      if (question == null) continue;
      _answers[question.id] = question.answerFromJson(entry.value);
      _pending[question.id] = entry.value;
    }
  }

  /// Sumber waktu monoton default. Hanya diganti saat pengujian.
  @visibleForTesting
  static Duration Function() defaultClock = _monotonicNow;

  final String examCode;
  final ExamRepository repository;
  final SessionStorage storage;
  final ExamPart part;
  final List<ExamQuestion> questions;

  /// Jumlah soal per halaman (kuesioner 10, lainnya 1).
  final int perPage;
  final Duration saveDebounce;
  final Duration retryDelay;
  final Duration Function() _clock;

  /// Status ujian terbaru dari server.
  ExamOverview overview;

  /// Sisa waktu (dibulatkan ke atas per detik).
  final ValueNotifier<Duration> remaining;

  /// Hitung mundur baru ditampilkan bila sisa waktu <= nilai ini (website:
  /// 10 detik terakhir).
  Duration revealThreshold;

  /// Dipanggil sekali ketika waktu part habis.
  VoidCallback? onTimeUp;

  /// Server menolak karena part sudah ditutup/bukan gilirannya.
  ValueChanged<ExamConflictException>? onConflict;

  /// Token tidak berlaku lagi (401).
  ValueChanged<ApiException>? onUnauthorized;

  final Map<int, ExamAnswer?> _answers = {};
  final Map<int, Object?> _pending = {};

  Duration _remainingAtSync;
  late Duration _syncedAt;
  Timer? _ticker;
  Timer? _saveTimer;
  Timer? _retryTimer;
  Future<void>? _inflight;

  int _page = 0;
  bool _locked = false;
  bool _timeUp = false;
  bool _finished = false;
  bool _offline = false;
  String? _saveError;
  bool _disposed = false;

  String get storageKey => '$examCode/${part.code}';

  // ---------------------------------------------------------------------------
  // Halaman & soal
  // ---------------------------------------------------------------------------

  int get page => _page;
  int get pageCount => math.max(1, (questions.length / perPage).ceil());
  bool get isFirstPage => _page == 0;
  bool get isLastPage => _page >= pageCount - 1;

  /// Nomor soal pertama di halaman aktif (indeks 0).
  int get pageStart => _page * perPage;

  List<ExamQuestion> get pageQuestions => questions.sublist(
    math.min(pageStart, questions.length),
    math.min(pageStart + perPage, questions.length),
  );

  void goToPage(int page) {
    final target = page.clamp(0, pageCount - 1);
    if (target == _page) return;
    _page = target;
    notifyListeners();
  }

  void goToQuestion(int index) => goToPage(index ~/ perPage);
  void next() => goToPage(_page + 1);
  void previous() => goToPage(_page - 1);

  // ---------------------------------------------------------------------------
  // Jawaban
  // ---------------------------------------------------------------------------

  ExamAnswer? answerOf(ExamQuestion question) => _answers[question.id];

  bool isAnswered(ExamQuestion question) =>
      question.isAnswered(_answers[question.id]);

  int get answeredCount => questions.where(isAnswered).length;
  int get unansweredCount => questions.length - answeredCount;

  /// Input dikunci setelah waktu habis atau part diselesaikan.
  bool get isLocked => _locked;
  bool get isTimeUp => _timeUp;
  bool get isFinished => _finished;

  bool get isSaving => _inflight != null;
  bool get hasPendingAnswers => _pending.isNotEmpty;
  bool get isOffline => _offline;
  String? get saveError => _saveError;

  /// Memilih/membatalkan pilihan. Mengembalikan false bila ditolak karena
  /// melebihi batas pilihan (part visual: maksimal dua).
  bool toggleChoice(ExamQuestion question, String code) {
    if (_locked) return true;
    final current = switch (_answers[question.id]) {
      ChoiceAnswer(:final codes) => codes,
      _ => const <String>[],
    };
    final List<String> next;
    if (question.maxSelections <= 1) {
      // Seperti radio button di website: pilihan diganti, tidak dikosongkan.
      if (current.length == 1 && current.first == code) return true;
      next = [code];
    } else if (current.contains(code)) {
      next = [...current]..remove(code);
    } else if (current.length >= question.maxSelections) {
      return false;
    } else {
      next = [...current, code];
    }
    _setAnswer(
      question,
      ChoiceAnswer(next, multiple: question.maxSelections > 1),
    );
    return true;
  }

  void setText(ExamQuestion question, String text) {
    if (_locked) return;
    final current = _answers[question.id];
    if (current is TextAnswer && current.text == text) return;
    _setAnswer(question, TextAnswer(text));
  }

  void _setAnswer(ExamQuestion question, ExamAnswer answer) {
    _answers[question.id] = answer;
    _pending[question.id] = answer.toJson();
    _saveError = null;
    _persistPending();
    notifyListeners();
    _scheduleSave(saveDebounce);
  }

  // ---------------------------------------------------------------------------
  // Autosave
  // ---------------------------------------------------------------------------

  void _scheduleSave(Duration delay) {
    if (_finished || _disposed) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(delay, () => unawaited(flush()));
  }

  void _persistPending() {
    unawaited(
      storage.writePendingAnswers(storageKey, {
        for (final e in _pending.entries) '${e.key}': e.value,
      }),
    );
  }

  /// Mengirim jawaban yang belum tersimpan ke server.
  Future<void> flush() {
    _saveTimer?.cancel();
    if (_inflight != null) return _inflight!;
    if (_pending.isEmpty || _finished || _disposed) return Future.value();
    final future = _sendPending().whenComplete(() {
      _inflight = null;
      if (_disposed) return;
      notifyListeners();
      // Ada perubahan baru selama pengiriman berlangsung.
      if (_pending.isNotEmpty && _saveError == null && !_locked) {
        _scheduleSave(saveDebounce);
      }
    });
    _inflight = future;
    notifyListeners();
    return future;
  }

  Future<void> _sendPending() async {
    final batch = Map<int, Object?>.of(_pending);
    try {
      final time = await repository.saveAnswers(examCode, part.code, batch);
      for (final entry in batch.entries) {
        if (_pending.containsKey(entry.key) &&
            _sameJson(_pending[entry.key], entry.value)) {
          _pending.remove(entry.key);
        }
      }
      _offline = false;
      _saveError = null;
      _retryTimer?.cancel();
      _persistPending();
      if (!_timeUp) syncTime(time);
    } on ExamConflictException catch (e) {
      _lock();
      onConflict?.call(e);
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        onUnauthorized?.call(e);
        return;
      }
      _saveError = e.message;
      final retryable =
          e.isNetworkError || e.statusCode == 429 || (e.statusCode ?? 0) >= 500;
      _offline = e.isNetworkError;
      if (retryable) _scheduleRetry();
    }
  }

  void _scheduleRetry() {
    if (_finished || _disposed) return;
    _retryTimer?.cancel();
    _retryTimer = Timer(retryDelay, () {
      _saveError = null;
      unawaited(flush());
    });
  }

  static bool _sameJson(Object? a, Object? b) {
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (var i = 0; i < a.length; i++) {
        if (a[i] != b[i]) return false;
      }
      return true;
    }
    return a == b;
  }

  // ---------------------------------------------------------------------------
  // Waktu
  // ---------------------------------------------------------------------------

  /// Mulai menghitung mundur.
  void start() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
    _tick();
    if (_pending.isNotEmpty) _scheduleSave(Duration.zero);
  }

  /// Menyamakan sisa waktu dengan server.
  void syncTime(ServerTime time) {
    _remainingAtSync = time.remaining;
    revealThreshold = time.revealThreshold;
    _syncedAt = _clock();
    _tick();
  }

  void _tick() {
    if (_disposed || _timeUp || _finished) return;
    final left = _remainingAtSync - (_clock() - _syncedAt);
    final value = left.isNegative ? Duration.zero : _ceilSeconds(left);
    if (remaining.value != value) remaining.value = value;
    if (left <= Duration.zero) {
      _timeUp = true;
      _ticker?.cancel();
      _lock();
      onTimeUp?.call();
    }
  }

  static Duration _ceilSeconds(Duration d) =>
      Duration(seconds: (d.inMilliseconds / 1000).ceil());

  void _lock() {
    if (_locked) return;
    _locked = true;
    _saveTimer?.cancel();
    if (!_disposed) notifyListeners();
  }

  /// Menyamakan ulang waktu & status dengan server (mis. setelah aplikasi
  /// kembali dari latar belakang, saat jam monoton bisa ikut berhenti).
  Future<void> resync() async {
    if (_locked || _disposed) return;
    try {
      final sheet = await repository.startPart(examCode, part.code);
      if (_disposed) return;
      overview = sheet.overview;
      _offline = false;
      syncTime(sheet.time);
      notifyListeners();
      await flush();
    } on ExamConflictException catch (e) {
      _lock();
      onConflict?.call(e);
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        onUnauthorized?.call(e);
      } else if (!_disposed) {
        _offline = e.isNetworkError;
        notifyListeners();
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Selesai
  // ---------------------------------------------------------------------------

  /// Menyelesaikan part: semua jawaban dikirim bersama permintaan selesai.
  /// Melempar [ApiException] bila gagal; jawaban tetap tersimpan di perangkat.
  Future<PartFinishResult> finish() async {
    final wasLocked = _locked;
    _locked = true;
    _saveTimer?.cancel();
    _retryTimer?.cancel();
    notifyListeners();
    try {
      await _inflight;
    } on Object {
      // Kegagalan autosave tidak menghalangi pengiriman akhir.
    }
    final payload = <int, Object?>{
      for (final q in questions) q.id: ?_answers[q.id]?.toJson(),
      ..._pending,
    };
    try {
      final result = await repository.finishPart(examCode, part.code, payload);
      _finished = true;
      _ticker?.cancel();
      _pending.clear();
      await storage.writePendingAnswers(storageKey, const {});
      if (!_disposed) notifyListeners();
      return result;
    } on ExamConflictException {
      _finished = true;
      _ticker?.cancel();
      rethrow;
    } catch (_) {
      // Bila waktu belum habis peserta boleh melanjutkan pengerjaan; jawaban
      // tertunda tetap dicoba kirim berkala.
      _locked = wasLocked || _timeUp;
      if (_pending.isNotEmpty) _scheduleRetry();
      if (!_disposed) notifyListeners();
      rethrow;
    }
  }

  ExamQuestion? _byId(int id) {
    for (final q in questions) {
      if (q.id == id) return q;
    }
    return null;
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    _saveTimer?.cancel();
    _retryTimer?.cancel();
    remaining.dispose();
    super.dispose();
  }
}
