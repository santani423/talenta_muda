import 'question.dart';

/// Ringkasan jumlah soal per subtes.
class SubtestInfo {
  const SubtestInfo({required this.category, required this.questionCount});

  final QuestionCategory category;
  final int questionCount;
}

/// Informasi ujian yang dijadwalkan untuk peserta.
class ExamInfo {
  const ExamInfo({
    required this.id,
    required this.title,
    required this.description,
    required this.scheduledAt,
    required this.durationMinutes,
    required this.totalQuestions,
    required this.location,
    required this.subtests,
  });

  final String id;
  final String title;
  final String description;
  final DateTime scheduledAt;
  final int durationMinutes;
  final int totalQuestions;
  final String location;
  final List<SubtestInfo> subtests;

  Duration get duration => Duration(minutes: durationMinutes);
}
