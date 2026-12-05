import 'question.dart';

enum ExamStatus {
  completed('Selesai'),
  incomplete('Belum Selesai');

  const ExamStatus(this.label);

  final String label;
}

enum AnswerOutcome { correct, wrong, unanswered }

/// Predikat skor untuk ditampilkan pada hasil ujian.
enum ScoreGrade {
  excellent('Sangat Baik'),
  good('Baik'),
  fair('Cukup'),
  low('Perlu Ditingkatkan');

  const ScoreGrade(this.label);

  final String label;

  static ScoreGrade fromScore(int score) {
    if (score >= 85) return ScoreGrade.excellent;
    if (score >= 70) return ScoreGrade.good;
    if (score >= 55) return ScoreGrade.fair;
    return ScoreGrade.low;
  }
}

class CategoryScore {
  const CategoryScore({
    required this.category,
    required this.correct,
    required this.total,
  });

  final QuestionCategory category;
  final int correct;
  final int total;

  double get ratio => total == 0 ? 0 : correct / total;
}

/// Hasil (atau riwayat) satu ujian.
///
/// Untuk ujian yang belum selesai, [score] dan [correctCount] bernilai null.
class ExamResult {
  const ExamResult({
    required this.id,
    required this.examId,
    required this.examTitle,
    required this.takenAt,
    required this.status,
    required this.totalQuestions,
    required this.answeredCount,
    required this.duration,
    this.score,
    this.correctCount,
    this.categoryScores = const [],
    this.outcomes,
  });

  final String id;
  final String examId;
  final String examTitle;
  final DateTime takenAt;
  final ExamStatus status;
  final int totalQuestions;
  final int answeredCount;
  final Duration duration;
  final int? score;
  final int? correctCount;
  final List<CategoryScore> categoryScores;

  /// Ringkasan per nomor soal (hanya tersedia untuk ujian yang baru selesai).
  final List<AnswerOutcome>? outcomes;

  bool get isCompleted => status == ExamStatus.completed;

  int get unansweredCount => totalQuestions - answeredCount;

  int? get wrongCount =>
      correctCount == null ? null : answeredCount - correctCount!;

  ScoreGrade? get grade => score == null ? null : ScoreGrade.fromScore(score!);
}
