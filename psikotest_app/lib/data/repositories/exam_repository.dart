import '../dummy/dummy_data.dart';
import '../dummy/dummy_questions.dart';
import '../models/exam_info.dart';
import '../models/exam_result.dart';
import '../models/question.dart';

/// Kontrak data ujian. Implementasi Laravel API cukup mengikuti interface ini.
abstract interface class ExamRepository {
  Future<ExamInfo> getActiveExam();

  Future<List<Question>> getQuestions(String examId);

  /// Hasil ujian yang sudah dikerjakan, atau `null` jika belum.
  Future<ExamResult?> getResultForExam(String examId);

  Future<ExamResult> submitExam({
    required ExamInfo exam,
    required Map<int, int> answers,
    required Duration duration,
  });

  Future<List<ExamResult>> getHistory();
}

/// Implementasi lokal: data dari [DummyData] dan penilaian dilakukan di
/// perangkat. Data hanya tersimpan di memori selama aplikasi berjalan.
class DummyExamRepository implements ExamRepository {
  DummyExamRepository({this.latency = const Duration(milliseconds: 700)})
    : _history = [...DummyData.history];

  final Duration latency;
  final List<ExamResult> _history;
  final Map<String, ExamResult> _results = {};

  Future<void> _delay() => Future<void>.delayed(latency);

  @override
  Future<ExamInfo> getActiveExam() async {
    await _delay();
    return DummyData.activeExam;
  }

  @override
  Future<List<Question>> getQuestions(String examId) async {
    await _delay();
    return DummyQuestionBank.questions;
  }

  @override
  Future<ExamResult?> getResultForExam(String examId) async => _results[examId];

  @override
  Future<ExamResult> submitExam({
    required ExamInfo exam,
    required Map<int, int> answers,
    required Duration duration,
  }) async {
    await _delay();
    final questions = DummyQuestionBank.questions;
    final key = DummyQuestionBank.answerKey;

    final outcomes = <AnswerOutcome>[];
    final correctByCategory = <QuestionCategory, int>{};
    final totalByCategory = <QuestionCategory, int>{};
    var correct = 0;

    for (final question in questions) {
      final answer = answers[question.id];
      final category = question.category;
      totalByCategory[category] = (totalByCategory[category] ?? 0) + 1;
      if (answer == null) {
        outcomes.add(AnswerOutcome.unanswered);
      } else if (answer == key[question.id]) {
        correct++;
        correctByCategory[category] = (correctByCategory[category] ?? 0) + 1;
        outcomes.add(AnswerOutcome.correct);
      } else {
        outcomes.add(AnswerOutcome.wrong);
      }
    }

    final result = ExamResult(
      id: 'r-${DateTime.now().millisecondsSinceEpoch}',
      examId: exam.id,
      examTitle: exam.title,
      takenAt: DateTime.now(),
      status: ExamStatus.completed,
      totalQuestions: questions.length,
      answeredCount: answers.length,
      correctCount: correct,
      score: (correct / questions.length * 100).round(),
      duration: duration,
      categoryScores: [
        for (final category in QuestionCategory.values)
          if (totalByCategory.containsKey(category))
            CategoryScore(
              category: category,
              correct: correctByCategory[category] ?? 0,
              total: totalByCategory[category]!,
            ),
      ],
      outcomes: List.unmodifiable(outcomes),
    );

    _results[exam.id] = result;
    _history.insert(0, result);
    return result;
  }

  @override
  Future<List<ExamResult>> getHistory() async {
    await _delay();
    return List.unmodifiable(_history);
  }
}
