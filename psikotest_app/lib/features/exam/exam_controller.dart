import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/models/exam_info.dart';
import '../../data/models/question.dart';

enum QuestionStatus { unanswered, answered, doubtful }

/// Mengelola state pengerjaan ujian: soal aktif, jawaban, tanda ragu-ragu
/// dan hitung mundur waktu. Jawaban disimpan lokal di memori.
class ExamController extends ChangeNotifier {
  ExamController({
    required this.exam,
    required this.questions,
    DateTime Function()? now,
  }) : assert(questions.isNotEmpty),
       _now = now ?? DateTime.now,
       _remaining = ValueNotifier(exam.duration);

  final ExamInfo exam;
  final List<Question> questions;
  final DateTime Function() _now;

  final Map<int, int> _answers = {};
  final Set<int> _doubtful = {};
  final ValueNotifier<Duration> _remaining;

  int _currentIndex = 0;
  Timer? _timer;
  DateTime? _startedAt;
  DateTime? _endsAt;
  DateTime? _finishedAt;
  bool _isFinished = false;

  /// Dipanggil sekali ketika waktu habis.
  VoidCallback? onTimeUp;

  // ---------------------------------------------------------------------------
  // Getter
  // ---------------------------------------------------------------------------

  int get total => questions.length;
  int get currentIndex => _currentIndex;
  Question get current => questions[_currentIndex];
  bool get isFirst => _currentIndex == 0;
  bool get isLast => _currentIndex == total - 1;
  bool get isFinished => _isFinished;

  /// Sisa waktu; dipisah agar hanya widget timer yang rebuild tiap detik.
  ValueListenable<Duration> get remaining => _remaining;

  Duration get elapsed {
    final start = _startedAt;
    if (start == null) return Duration.zero;
    final value = (_finishedAt ?? _now()).difference(start);
    return value > exam.duration ? exam.duration : value;
  }

  Map<int, int> get answers => Map.unmodifiable(_answers);

  int? selectedOptionOf(Question question) => _answers[question.id];
  bool isDoubtful(Question question) => _doubtful.contains(question.id);

  QuestionStatus statusAt(int index) {
    final id = questions[index].id;
    if (_doubtful.contains(id)) return QuestionStatus.doubtful;
    if (_answers.containsKey(id)) return QuestionStatus.answered;
    return QuestionStatus.unanswered;
  }

  int get answeredCount => _answers.length;
  int get doubtfulCount => _doubtful.length;
  int get unansweredCount => total - _answers.length;

  // ---------------------------------------------------------------------------
  // Timer
  // ---------------------------------------------------------------------------

  void start() {
    if (_timer != null || _isFinished) return;
    _startedAt = _now();
    _endsAt = _startedAt!.add(exam.duration);
    _remaining.value = exam.duration;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  /// Memperbarui sisa waktu berdasarkan jam sistem agar tidak bergeser
  /// meskipun timer sempat tertunda.
  @visibleForTesting
  void tick() {
    final endsAt = _endsAt;
    if (endsAt == null || _isFinished) return;
    final left = endsAt.difference(_now());
    if (left <= Duration.zero) {
      _remaining.value = Duration.zero;
      finish();
      onTimeUp?.call();
    } else {
      // Dibulatkan ke atas agar tampilan tidak langsung turun 1 detik.
      _remaining.value = Duration(seconds: (left.inMilliseconds / 1000).ceil());
    }
  }

  /// Menghentikan timer dan mengunci jawaban.
  void finish() {
    if (_isFinished) return;
    _timer?.cancel();
    _timer = null;
    _finishedAt = _now();
    _isFinished = true;
  }

  // ---------------------------------------------------------------------------
  // Interaksi
  // ---------------------------------------------------------------------------

  void selectOption(int optionIndex) {
    if (_isFinished) return;
    if (optionIndex < 0 || optionIndex >= current.options.length) return;
    _answers[current.id] = optionIndex;
    notifyListeners();
  }

  void toggleDoubtful() {
    if (_isFinished) return;
    final id = current.id;
    if (!_doubtful.remove(id)) _doubtful.add(id);
    notifyListeners();
  }

  void next() => goTo(_currentIndex + 1);

  void previous() => goTo(_currentIndex - 1);

  void goTo(int index) {
    if (index < 0 || index >= total || index == _currentIndex) return;
    _currentIndex = index;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _remaining.dispose();
    super.dispose();
  }
}
