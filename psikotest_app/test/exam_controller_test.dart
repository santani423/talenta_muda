import 'package:flutter_test/flutter_test.dart';
import 'package:psikotest/data/models/exam.dart';
import 'package:psikotest/data/repositories/exam_repository.dart';
import 'package:psikotest/data/storage/session_storage.dart';
import 'package:psikotest/features/exam/exam_controller.dart';

import 'test_helpers.dart';

/// Unit test [PartController]. Memakai testWidgets hanya untuk timer palsu.
void main() {
  late FakeExamRepository repo;
  late MemorySessionStorage storage;
  late Duration now;
  final controllers = <PartController>[];

  /// testWidgets yang membuang controller di akhir body, sebelum pemeriksaan
  /// timer tertunda milik flutter_test.
  void testController(String name, WidgetTesterCallback body) {
    testWidgets(name, (tester) async {
      try {
        await body(tester);
      } finally {
        for (final c in controllers) {
          c.dispose();
        }
        controllers.clear();
      }
    });
  }

  Future<PartController> start(
    String partCode, {
    Duration remaining = const Duration(minutes: 5),
    Map<String, Object?> pending = const {},
  }) async {
    repo.part(partCode).remaining = remaining;
    final sheet = await repo.startPart(FakeExamRepository.examCode, partCode);
    final controller = PartController(
      examCode: FakeExamRepository.examCode,
      sheet: sheet,
      repository: repo,
      storage: storage,
      pendingAnswers: pending,
      clock: () => now,
    );
    controllers.add(controller);
    return controller;
  }

  setUp(() {
    repo = FakeExamRepository();
    storage = MemorySessionStorage();
    now = Duration.zero;
  });

  testController('sisa waktu berasal dari server dan dihitung dengan jam '
      'monoton, bukan jam perangkat', (tester) async {
    final c = await start('part1_1', remaining: const Duration(seconds: 100));
    c.start();
    expect(c.remaining.value, const Duration(seconds: 100));

    now += const Duration(seconds: 30);
    await tester.pump(const Duration(milliseconds: 300));
    expect(c.remaining.value, const Duration(seconds: 70));

    // Mengubah tanggal/jam perangkat tidak memengaruhi apa pun karena tidak
    // ada DateTime.now() di perhitungan; server dapat mengoreksi kapan saja.
    c.syncTime(
      const ServerTime(
        remaining: Duration(seconds: 50),
        revealThreshold: Duration(seconds: 10),
      ),
    );
    expect(c.remaining.value, const Duration(seconds: 50));
  });

  testController('waktu habis: input dikunci dan onTimeUp dipanggil sekali', (
    tester,
  ) async {
    final c = await start('part1_1', remaining: const Duration(seconds: 3));
    var calls = 0;
    c.onTimeUp = () => calls++;
    c.start();

    now += const Duration(seconds: 3);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 2));
    expect(calls, 1);
    expect(c.isTimeUp, isTrue);
    expect(c.isLocked, isTrue);

    c.toggleChoice(c.questions.first, 'a');
    expect(c.answerOf(c.questions.first), isNull);
  });

  testController('waktu yang sudah habis saat dibuka langsung diselesaikan', (
    tester,
  ) async {
    final c = await start('part1_1', remaining: Duration.zero);
    var calls = 0;
    c.onTimeUp = () => calls++;
    c.start();
    expect(calls, 1);
  });

  testController('part visual: maksimal dua pilihan', (tester) async {
    repo.part('part1_1').completed = true;
    final c = await start('part1_2');
    final q = c.questions.single;
    expect(c.toggleChoice(q, 'A'), isTrue);
    expect(c.isAnswered(q), isFalse, reason: 'belum dua pilihan');
    expect(c.toggleChoice(q, 'C'), isTrue);
    expect(c.isAnswered(q), isTrue);
    expect(c.toggleChoice(q, 'E'), isFalse);
    expect((c.answerOf(q)! as ChoiceAnswer).codes, ['A', 'C']);
    // Membatalkan satu pilihan lalu memilih yang lain.
    expect(c.toggleChoice(q, 'A'), isTrue);
    expect(c.toggleChoice(q, 'E'), isTrue);
    expect((c.answerOf(q)! as ChoiceAnswer).codes, ['C', 'E']);
  });

  testController('autosave mengirim jawaban setelah jeda singkat', (tester) async {
    final c = await start('part1_1');
    c.start();
    c.toggleChoice(c.questions[0], 'c');
    c.toggleChoice(c.questions[1], 'a');
    expect(repo.saveCalls, 0);
    await tester.pump(c.saveDebounce);
    await tester.pump();
    expect(repo.saveCalls, 1, reason: 'dikirim dalam satu batch');
    expect(repo.savedBatches.single, {101: 'c', 102: 'a'});
    expect(c.hasPendingAnswers, isFalse);
  });

  testController('offline: jawaban disimpan di perangkat dan dicoba ulang', (
    tester,
  ) async {
    final c = await start('part1_1');
    c.start();
    repo.offline = true;
    c.toggleChoice(c.questions[0], 'b');
    await tester.pump(c.saveDebounce);
    await tester.pump();
    expect(c.isOffline, isTrue);
    expect(storage.pending['${FakeExamRepository.examCode}/part1_1'], {
      '101': 'b',
    });

    repo.offline = false;
    await tester.pump(c.retryDelay);
    await tester.pump();
    expect(c.isOffline, isFalse);
    expect(repo.part('part1_1').saved[101], 'b');
    expect(storage.pending, isEmpty);
  });

  testController('jawaban tertunda dari sesi sebelumnya dipulihkan & dikirim', (
    tester,
  ) async {
    final c = await start('part1_1', pending: {'102': 'e', '999': 'x'});
    expect((c.answerOf(c.questions[1])! as ChoiceAnswer).codes, ['e']);
    c.start();
    await tester.pump(Duration.zero);
    await tester.pump();
    expect(repo.part('part1_1').saved, {102: 'e'});
  });

  testController('server menutup part (409): controller terkunci', (tester) async {
    final c = await start('part1_1');
    ExamConflictException? conflict;
    c.onConflict = (e) => conflict = e;
    c.start();
    // Part ditutup server (mis. waktu habis lebih dari toleransi).
    repo.part('part1_1').completed = true;
    c.toggleChoice(c.questions[0], 'a');
    await tester.pump(c.saveDebounce);
    await tester.pump();
    expect(conflict?.code, 'part_selesai');
    expect(conflict?.session?.overview.activePartCode, 'part1_2');
    expect(c.isLocked, isTrue);
  });

  testController('selesai: semua jawaban dikirim dan antrean dibersihkan', (
    tester,
  ) async {
    repo.part('part1_1').saved[101] = 'd';
    final c = await start('part1_1');
    c.start();
    c.toggleChoice(c.questions[1], 'b');
    final result = await c.finish();
    expect(repo.part('part1_1').completed, isTrue);
    expect(repo.part('part1_1').saved, {101: 'd', 102: 'b'});
    expect(result.session.activePart?.part.code, 'part1_2');
    expect(storage.pending, isEmpty);
    expect(c.isFinished, isTrue);
  });

  testController('kuesioner dibagi 10 pernyataan per halaman', (tester) async {
    for (final code in ['part1_1', 'part1_2', 'part3']) {
      repo.part(code).completed = true;
    }
    final c = await start('part5_1');
    expect(c.perPage, 10);
    expect(c.pageCount, 2);
    expect(c.pageQuestions.length, 10);
    c.goToQuestion(11);
    expect(c.page, 1);
    expect(c.pageQuestions.length, 2);
    expect(c.isLastPage, isTrue);
  });
}
