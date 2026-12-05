import 'package:flutter_test/flutter_test.dart';
import 'package:psikotest/data/dummy/dummy_data.dart';
import 'package:psikotest/data/dummy/dummy_questions.dart';
import 'package:psikotest/features/exam/exam_controller.dart';

void main() {
  late DateTime now;

  ExamController buildController() => ExamController(
    exam: DummyData.activeExam,
    questions: DummyQuestionBank.questions,
    now: () => now,
  );

  setUp(() => now = DateTime(2026, 12, 23, 9));

  test('memilih jawaban dan menandai ragu-ragu', () {
    final c = buildController();
    addTearDown(c.dispose);

    expect(c.statusAt(0), QuestionStatus.unanswered);
    c.selectOption(2);
    expect(c.selectedOptionOf(c.current), 2);
    expect(c.answeredCount, 1);
    expect(c.statusAt(0), QuestionStatus.answered);

    c.toggleDoubtful();
    expect(c.statusAt(0), QuestionStatus.doubtful);
    expect(c.doubtfulCount, 1);

    c.toggleDoubtful();
    expect(c.statusAt(0), QuestionStatus.answered);
    expect(c.unansweredCount, c.total - 1);
  });

  test('pilihan di luar rentang diabaikan', () {
    final c = buildController();
    addTearDown(c.dispose);
    c.selectOption(9);
    expect(c.answeredCount, 0);
  });

  test('navigasi antarsoal dibatasi di awal dan akhir', () {
    final c = buildController();
    addTearDown(c.dispose);

    expect(c.isFirst, isTrue);
    c.previous();
    expect(c.currentIndex, 0);

    c.next();
    expect(c.currentIndex, 1);

    c.goTo(c.total - 1);
    expect(c.isLast, isTrue);
    c.next();
    expect(c.currentIndex, c.total - 1);

    c.goTo(-5);
    expect(c.currentIndex, c.total - 1);
  });

  test('timer menghitung mundur, memanggil onTimeUp dan mengunci jawaban', () {
    final c = buildController();
    addTearDown(c.dispose);
    var timeUpCalls = 0;
    c.onTimeUp = () => timeUpCalls++;

    c.start();
    expect(c.remaining.value, const Duration(minutes: 90));

    now = now.add(const Duration(minutes: 30));
    c.tick();
    expect(c.remaining.value, const Duration(minutes: 60));
    expect(c.elapsed, const Duration(minutes: 30));

    now = now.add(const Duration(minutes: 61));
    c.tick();
    expect(c.remaining.value, Duration.zero);
    expect(c.isFinished, isTrue);
    expect(timeUpCalls, 1);
    expect(c.elapsed, const Duration(minutes: 90));

    c.selectOption(1);
    expect(c.answeredCount, 0, reason: 'jawaban terkunci setelah selesai');
  });

  test('durasi pengerjaan berhenti dihitung saat ujian diselesaikan', () {
    final c = buildController();
    addTearDown(c.dispose);
    c.start();
    now = now.add(const Duration(minutes: 12, seconds: 5));
    c.finish();
    now = now.add(const Duration(minutes: 10));
    expect(c.elapsed, const Duration(minutes: 12, seconds: 5));
  });
}
