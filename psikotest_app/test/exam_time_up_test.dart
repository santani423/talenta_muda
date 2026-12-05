import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:psikotest/data/models/exam_info.dart';
import 'package:psikotest/data/repositories/exam_repository.dart';

import 'test_helpers.dart';

/// Repository dengan durasi ujian 0 menit agar waktu langsung habis.
class _ExpiredExamRepository extends DummyExamRepository {
  _ExpiredExamRepository() : super(latency: Duration.zero);

  @override
  Future<ExamInfo> getActiveExam() async {
    final exam = await super.getActiveExam();
    return ExamInfo(
      id: exam.id,
      title: exam.title,
      description: exam.description,
      scheduledAt: exam.scheduledAt,
      durationMinutes: 0,
      totalQuestions: exam.totalQuestions,
      location: exam.location,
      subtests: exam.subtests,
    );
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('saat waktu habis jawaban disimpan otomatis dan hasil tampil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(822, 1462);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final state = buildTestState(examRepository: _ExpiredExamRepository());
    addTearDown(state.dispose);

    await pumpToLogin(tester, state);
    await loginWithDemoAccount(tester);
    await startExamFromDashboard(tester);

    // Biarkan timer berdetak: durasi 0 menit berarti waktu langsung habis.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Waktu Habis'), findsOneWidget);
    expect(buttonWithLabel('Batal'), findsNothing, reason: 'tidak bisa batal');

    await tapAndSettle(tester, buttonWithLabel('Lihat Hasil'));
    expect(find.text('Ujian Selesai!'), findsOneWidget);
    expect(state.activeExamResult, isNotNull);
    expect(state.activeExamResult!.answeredCount, 0);
  });
}
