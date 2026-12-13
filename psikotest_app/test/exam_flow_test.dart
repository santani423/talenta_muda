import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:psikotest/data/storage/session_storage.dart';
import 'package:psikotest/features/exam/exam_controller.dart';
import 'package:psikotest/features/exam/exam_screen.dart';
import 'package:psikotest/features/exam/widgets/option_tile.dart';
import 'package:psikotest/navigation/app_routes.dart';

import 'test_helpers.dart';

/// Skenario pengujian dari brief audit (nomor skenario di nama test).
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Finder option(String label) => find.widgetWithText(OptionTile, label);

  bool isSelected(WidgetTester tester, String label) =>
      tester.widget<OptionTile>(option(label)).selected;

  /// Aplikasi dibuka ulang dengan token tersimpan: langsung ke beranda.
  Future<void> openLoggedIn(
    WidgetTester tester,
    FakeExamRepository exams, {
    MemorySessionStorage? storage,
  }) async {
    final state = buildTestState(
      authRepository: FakeAuthRepository(restored: demoParticipant),
      examRepository: exams,
      storage: storage,
    );
    addTearDown(state.dispose);
    await pumpApp(tester, state);
    expect(find.text('Halo, Andi 👋'), findsOneWidget);
  }

  testWidgets('1. peserta baru mulai dari Part 1.1', (tester) async {
    final exams = FakeExamRepository();
    await openLoggedIn(tester, exams);
    expect(find.text('Bagian berikutnya: Part 1.1'), findsOneWidget);
    await tapAndSettle(tester, buttonWithLabel('Mulai Ujian'));
    expect(find.text('Part 1.1'), findsOneWidget);
    expect(find.text('Bagian 1 dari 4'), findsOneWidget);
  });

  testWidgets('2. setelah Part 1.1 selesai, giliran berikutnya Part 1.2', (
    tester,
  ) async {
    final exams = FakeExamRepository();
    exams.part('part1_1').completed = true;
    await openLoggedIn(tester, exams);
    expect(find.text('1 dari 4 bagian selesai'), findsOneWidget);
    expect(find.text('Bagian berikutnya: Part 1.2'), findsOneWidget);
    await tapAndSettle(tester, buttonWithLabel('Lanjutkan Ujian'));
    expect(find.text('Bagian 2 dari 4'), findsOneWidget);
  });

  testWidgets('3. part yang belum gilirannya ditolak dan dialihkan', (
    tester,
  ) async {
    final exams = FakeExamRepository();
    await openLoggedIn(tester, exams);

    // Paksa membuka Part 3 (mis. lewat deep link) sebelum Part 1.1 selesai.
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed(
          AppRoutes.examPart,
          arguments: const PartRouteArgs(
            examCode: FakeExamRepository.examCode,
            partCode: 'part3',
          ),
        );
    await tester.pumpAndSettle();

    expect(exams.part('part3').remaining, isNull, reason: 'waktu tidak jalan');
    expect(find.textContaining('Selesaikan bagian sebelumnya'), findsOneWidget);
    expect(find.text('Bagian 1 dari 4'), findsOneWidget);
    expect(find.byType(ExamScreen), findsNothing);
  });

  testWidgets('4 & 5. part yang sedang berjalan dilanjutkan setelah aplikasi '
      'dibuka ulang, jawaban & waktu dari server', (tester) async {
    final exams = FakeExamRepository();
    exams.part('part1_1').completed = true;
    final visual = exams.part('part1_2')
      ..remaining = const Duration(minutes: 4)
      ..saved[201] = ['B', 'D'];
    await openLoggedIn(tester, exams);
    expect(find.text('Sedang dikerjakan: Part 1.2'), findsOneWidget);

    await tapAndSettle(tester, buttonWithLabel('Lanjutkan Ujian'));
    // Instruksi & contoh soal dilewati karena waktu part sudah berjalan.
    expect(find.byType(ExamScreen), findsOneWidget);
    expect(find.text('Part 1.2'), findsOneWidget);
    expect(isSelected(tester, 'B'), isTrue);
    expect(isSelected(tester, 'D'), isTrue);
    expect(isSelected(tester, 'A'), isFalse);
    // Waktu tidak diulang dari awal.
    expect(visual.remaining, const Duration(minutes: 4));
  });

  testWidgets('4. jawaban yang belum terkirim saat aplikasi ditutup dikirim '
      'ulang ketika dibuka', (tester) async {
    final exams = FakeExamRepository();
    exams.part('part1_1').remaining = const Duration(minutes: 5);
    final storage = MemorySessionStorage()
      ..pending['${FakeExamRepository.examCode}/part1_1'] = {'101': 'e'};
    await openLoggedIn(tester, exams, storage: storage);

    await tapAndSettle(tester, buttonWithLabel('Lanjutkan Ujian'));
    expect(isSelected(tester, 'E'), isTrue);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(exams.part('part1_1').saved[101], 'e');
    expect(storage.pending, isEmpty);
  });

  testWidgets('6. koneksi terputus: jawaban disimpan di perangkat lalu '
      'dikirim otomatis', (tester) async {
    final exams = FakeExamRepository();
    final part = exams.part('part1_1')..remaining = const Duration(minutes: 5);
    final storage = MemorySessionStorage();
    await openLoggedIn(tester, exams, storage: storage);
    await tapAndSettle(tester, buttonWithLabel('Lanjutkan Ujian'));

    exams.offline = true;
    await tapAndSettle(tester, optionLetter('C'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Offline, jawaban disimpan di perangkat'), findsOneWidget);
    expect(part.saved, isEmpty);
    expect(storage.pending['${FakeExamRepository.examCode}/part1_1'], {
      '101': 'c',
    });

    exams.offline = false;
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(part.saved[101], 'c');
    expect(find.text('Jawaban tersimpan'), findsOneWidget);
    expect(storage.pending, isEmpty);
  });

  testWidgets('6. gagal mengirim saat menyelesaikan part: peserta tetap di '
      'halaman soal', (tester) async {
    final exams = FakeExamRepository();
    exams.part('part1_1').remaining = const Duration(minutes: 5);
    await openLoggedIn(tester, exams);
    await tapAndSettle(tester, buttonWithLabel('Lanjutkan Ujian'));
    await tapAndSettle(tester, optionLetter('A'));

    exams.offline = true;
    await tapAndSettle(tester, buttonWithLabel('Selanjutnya'));
    await tapAndSettle(tester, buttonWithLabel('Selesaikan Bagian'));
    await tapAndSettle(tester, buttonWithLabel('Ya, Selesaikan'));
    expect(find.textContaining('Tidak dapat terhubung'), findsWidgets);
    expect(find.byType(ExamScreen), findsOneWidget);
    expect(exams.part('part1_1').completed, isFalse);

    exams.offline = false;
    await tapAndSettle(tester, buttonWithLabel('Selesaikan Bagian'));
    await tapAndSettle(tester, buttonWithLabel('Ya, Selesaikan'));
    expect(exams.part('part1_1').completed, isTrue);
    expect(exams.part('part1_1').saved[101], 'a');
  });

  group('waktu', () {
    late Duration Function() originalClock;
    setUp(() => originalClock = PartController.defaultClock);
    tearDown(() => PartController.defaultClock = originalClock);

    testWidgets('7 & 9. hitung mundur dari server muncul 10 detik terakhir '
        'dan part selesai otomatis saat waktu habis', (tester) async {
      // Jam monoton mengikuti waktu palsu test (bukan jam perangkat).
      PartController.defaultClock = () => Duration(
        microseconds: tester.binding.clock.now().microsecondsSinceEpoch,
      );
      final exams = FakeExamRepository();
      final part = exams.part('part1_1')
        ..remaining = const Duration(seconds: 40);
      await openLoggedIn(tester, exams);
      await tapAndSettle(tester, buttonWithLabel('Lanjutkan Ujian'));
      await tapAndSettle(tester, optionLetter('B'));

      // Lebih dari 10 detik tersisa: tidak ada informasi waktu di layar.
      await tester.pump(const Duration(seconds: 20));
      expect(find.textContaining('dtk'), findsNothing);

      // Maju per detik sampai hitung mundur muncul: tepat di <= 10 detik.
      var seconds = 0;
      while (find.textContaining('dtk').evaluate().isEmpty && seconds < 20) {
        await tester.pump(const Duration(seconds: 1));
        seconds++;
      }
      final shown = tester.widget<Text>(find.textContaining('dtk')).data!;
      final value = int.parse(shown.split(' ').first);
      expect(value, inInclusiveRange(9, 10));
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('${value - 3} dtk'), findsOneWidget);
      expect(part.completed, isFalse);

      await tester.pump(Duration(seconds: value - 3));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(exams.finishCalls, 1);
      expect(part.completed, isTrue);
      expect(part.saved[101], 'b');
      // Langsung dibawa ke part berikutnya.
      expect(find.text('Bagian 2 dari 4'), findsOneWidget);
      expect(find.byType(ExamScreen), findsNothing);
    });

    testWidgets('7. sisa waktu diselaraskan ulang dengan server saat aplikasi '
        'kembali dari latar belakang', (tester) async {
      PartController.defaultClock = () => Duration(
        microseconds: tester.binding.clock.now().microsecondsSinceEpoch,
      );
      final exams = FakeExamRepository();
      final part = exams.part('part1_1')
        ..remaining = const Duration(minutes: 5);
      await openLoggedIn(tester, exams);
      await tapAndSettle(tester, buttonWithLabel('Lanjutkan Ujian'));
      final startCalls = exams.startCalls;

      // Selama di latar belakang server mencatat waktu tinggal 8 detik.
      part.remaining = const Duration(seconds: 8);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();
      expect(exams.startCalls, startCalls + 1);
      expect(find.text('8 dtk'), findsOneWidget);
    });
  });

  testWidgets('keluar di tengah part: waktu tetap berjalan, bisa dilanjutkan', (
    tester,
  ) async {
    final exams = FakeExamRepository();
    exams.part('part1_1').remaining = const Duration(minutes: 5);
    await openLoggedIn(tester, exams);
    await tapAndSettle(tester, buttonWithLabel('Lanjutkan Ujian'));
    await tapAndSettle(tester, find.byTooltip('Keluar'));
    expect(find.text('Keluar dari Ujian?'), findsOneWidget);
    expect(find.textContaining('tetap berjalan'), findsOneWidget);
    await tapAndSettle(tester, buttonWithLabel('Keluar'));
    expect(find.text('Halo, Andi 👋'), findsOneWidget);
    expect(buttonWithLabel('Lanjutkan Ujian'), findsOneWidget);
  });

  testWidgets('8. tidak ada halaman/menu hasil ujian di aplikasi', (
    tester,
  ) async {
    final exams = FakeExamRepository();
    for (final p in exams.parts) {
      p.completed = true;
    }
    await openLoggedIn(tester, exams);
    expect(find.text('Selesai'), findsOneWidget);
    expect(buttonWithLabel('Mulai Ujian'), findsNothing);
    expectNoResultTexts();

    // Membuka ujian yang sudah selesai hanya menampilkan ucapan terima kasih.
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed(
          AppRoutes.examSession,
          arguments: FakeExamRepository.examCode,
        );
    await tester.pumpAndSettle();
    expect(
      find.text('Anda telah menyelesaikan tes ini. Terima kasih!'),
      findsOneWidget,
    );
    expectNoResultTexts();
  });

  testWidgets('sesi kedaluwarsa (401) mengembalikan peserta ke login', (
    tester,
  ) async {
    final exams = FakeExamRepository()..unauthorized = true;
    final state = buildTestState(
      authRepository: FakeAuthRepository(restored: demoParticipant),
      examRepository: exams,
    );
    addTearDown(state.dispose);
    await pumpApp(tester, state);
    await tester.pumpAndSettle();
    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(find.textContaining('Sesi Anda telah berakhir'), findsOneWidget);
  });

  testWidgets('beranda menampilkan pesan & tombol coba lagi saat offline', (
    tester,
  ) async {
    final exams = FakeExamRepository()..offline = true;
    await openLoggedIn(tester, exams);
    expect(find.text('Gagal memuat ujian'), findsOneWidget);
    exams.offline = false;
    await tapAndSettle(tester, buttonWithLabel('Coba Lagi'));
    expect(find.text('Bagian berikutnya: Part 1.1'), findsOneWidget);
  });
}
