import '../../data/models/exam_result.dart';

enum HistoryFilter {
  all('Semua'),
  completed('Selesai'),
  incomplete('Belum Selesai');

  const HistoryFilter(this.label);

  final String label;

  bool matches(ExamResult result) => switch (this) {
    HistoryFilter.all => true,
    HistoryFilter.completed => result.status == ExamStatus.completed,
    HistoryFilter.incomplete => result.status == ExamStatus.incomplete,
  };
}
