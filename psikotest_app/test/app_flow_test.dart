import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:psikotest/features/exam/exam_screen.dart';
import 'package:psikotest/features/exam/exam_session_screen.dart';

import 'test_helpers.dart';

/// Menjalankan seluruh alur peserta: login, semua jenis part (PG, visual,
/// essay, kuesioner) secara berurutan, sampai halaman penutup tanpa nilai.
/// Error layout (mis. overflow) otomatis menggagalkan test, sehingga test ini
/// sekaligus memeriksa responsivitas pada beberapa ukuran layar.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  const configurations = <(String, Size, double)>[
    ('layar kecil 320x568', Size(320, 568), 1.0),
    ('layar standar 411x731', Size(411, 731), 1.0),
    ('teks besar 1.3x pada 360x640', Size(360, 640), 1.3),
    ('tablet 800x1280', Size(800, 1280), 1.0),
  ];

  for (final (name, size, textScale) in configurations) {
    testWidgets('alur lengkap berjalan tanpa error — $name', (tester) async {
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await _runFullFlow(tester);
    });
  }
}

/// Menunggu hitung mundur 5 detik setelah contoh soal terakhir.
Future<void> _waitStartCountdown(WidgetTester tester) async {
  expect(find.textContaining('akan dimulai dalam 5 detik'), findsOneWidget);
  for (var i = 0; i < ExamSessionScreen.startCountdown.inSeconds; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  await tester.pumpAndSettle();
  expect(find.byType(ExamScreen), findsOneWidget);
}

Future<void> _finishPart(WidgetTester tester) async {
  await tapAndSettle(tester, buttonWithLabel('Selesaikan Bagian'));
  expect(find.text('Selesaikan Bagian Ini?'), findsOneWidget);
  await tapAndSettle(tester, buttonWithLabel('Ya, Selesaikan'));
}

Future<void> _runFullFlow(WidgetTester tester) async {
  final exams = FakeExamRepository();
  final state = buildTestState(examRepository: exams);
  addTearDown(state.dispose);

  // --- Login -----------------------------------------------------------------
  await pumpToLogin(tester, state);
  await tapAndSettle(tester, buttonWithLabel('Masuk'));
  expect(find.text('Email wajib diisi'), findsOneWidget);
  expect(find.text('Password wajib diisi'), findsOneWidget);

  await tester.enterText(find.byType(TextFormField).at(0), demoEmail);
  await tester.enterText(find.byType(TextFormField).at(1), 'salah123');
  await tapAndSettle(tester, buttonWithLabel('Masuk'));
  expect(find.text('Password salah.'), findsOneWidget);

  await loginAsDemo(tester);

  // --- Beranda: data dari server, tanpa menu hasil --------------------------
  expect(find.text(FakeExamRepository.examTitle), findsOneWidget);
  expect(find.text('Belum dimulai'), findsOneWidget);
  expect(find.text('0 dari 4 bagian selesai'), findsOneWidget);
  expect(find.text('Bagian berikutnya: Part 1.1'), findsOneWidget);
  expectNoResultTexts();

  // --- Part 1.1 (PG): instruksi -> contoh soal -> soal ----------------------
  await tapAndSettle(tester, buttonWithLabel('Mulai Ujian'));
  expect(find.text('Bagian 1 dari 4'), findsOneWidget);
  expect(find.text('Instruksi 1 dari 2'), findsOneWidget);
  expect(find.text('Talenta Muda\nRangkaian test'), findsOneWidget);
  // Durasi part tidak ditampilkan (website juga tidak menampilkannya).
  expect(find.textContaining('menit'), findsNothing);
  // Waktu belum berjalan selama membaca instruksi.
  expect(exams.part('part1_1').remaining, isNull);

  await tapAndSettle(tester, buttonWithLabel('Lanjut'));
  expect(find.text('Instruksi 2 dari 2'), findsOneWidget);
  await tapAndSettle(tester, buttonWithLabel('Contoh Soal'));
  expect(find.text('Contoh Soal 1 dari 1'), findsOneWidget);

  // Contoh harus dijawab benar seperti di website.
  await tapAndSettle(tester, optionLetter('A'));
  await tapAndSettle(tester, buttonWithLabel('Periksa Jawaban'));
  expect(
    find.text('Jawaban Anda salah. Jawaban yang benar adalah B.'),
    findsOneWidget,
  );
  await tapAndSettle(tester, optionLetter('B'));
  await tapAndSettle(tester, buttonWithLabel('Periksa Jawaban'));
  expect(find.text('Jawaban Anda benar.'), findsOneWidget);
  await _waitStartCountdown(tester);

  expect(exams.part('part1_1').remaining, isNotNull);
  expect(find.text('Part 1.1'), findsOneWidget);
  expect(find.text('1 / 2'), findsOneWidget);
  // Hitung mundur tersembunyi selama waktu masih banyak.
  expect(find.textContaining('dtk'), findsNothing);

  await tapAndSettle(tester, optionLetter('C'));
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
  expect(exams.part('part1_1').saved[101], 'c');
  expect(find.text('Jawaban tersimpan'), findsOneWidget);

  await tapAndSettle(tester, buttonWithLabel('Selanjutnya'));
  expect(find.text('2 / 2'), findsOneWidget);
  await tapAndSettle(tester, optionLetter('D'));
  await _finishPart(tester);
  expect(exams.part('part1_1').completed, isTrue);
  expect(exams.part('part1_1').saved[102], 'd');

  // --- Part 1.2 (visual): pilih tepat dua ----------------------------------
  expect(find.text('Bagian 2 dari 4'), findsOneWidget);
  await tapAndSettle(tester, buttonWithLabel('Contoh Soal'));
  await tapAndSettle(tester, optionLetter('A'));
  await tapAndSettle(tester, optionLetter('B'));
  await tapAndSettle(tester, optionLetter('C'));
  expect(
    find.text('Anda hanya dapat memilih maksimal dua jawaban.'),
    findsOneWidget,
  );
  await tapAndSettle(tester, optionLetter('B'));
  await tapAndSettle(tester, optionLetter('C'));
  await tapAndSettle(tester, buttonWithLabel('Periksa Jawaban'));
  expect(find.text('Jawaban Anda benar.'), findsOneWidget);
  await _waitStartCountdown(tester);

  await tapAndSettle(tester, optionLetter('A'));
  await tapAndSettle(tester, optionLetter('E'));
  await _finishPart(tester);
  expect(exams.part('part1_2').saved[201], ['A', 'E']);

  // --- Part 3 (essay angka): tanpa contoh, langsung mulai ------------------
  expect(find.text('Bagian 3 dari 4'), findsOneWidget);
  await tapAndSettle(tester, buttonWithLabel('Mulai Ujian'));
  expect(find.byType(ExamScreen), findsOneWidget);
  await tester.enterText(find.byType(TextField), '1a0');
  await tester.pumpAndSettle();
  // Hanya angka yang dapat diketik untuk soal bertipe angka.
  expect(find.text('10'), findsOneWidget);
  await _finishPart(tester);
  expect(exams.part('part3').saved[301], '10');

  // --- Part 5.1 (kuesioner): 10 pernyataan per halaman ---------------------
  expect(find.text('Bagian 4 dari 4'), findsOneWidget);
  await tapAndSettle(tester, buttonWithLabel('Mulai Ujian'));
  expect(find.text('Halaman 1 / 2'), findsOneWidget);
  expect(find.text('Pernyataan nomor 1'), findsOneWidget);
  expect(find.text('Pernyataan nomor 11'), findsNothing);
  await tapAndSettle(tester, find.text('SS').first);
  await tapAndSettle(tester, buttonWithLabel('Selanjutnya'));
  expect(find.text('Halaman 2 / 2'), findsOneWidget);
  expect(find.text('Pernyataan nomor 11'), findsOneWidget);
  await tapAndSettle(tester, buttonWithLabel('Selesaikan Bagian'));
  expect(find.textContaining('Masih ada 11 soal'), findsOneWidget);
  await tapAndSettle(tester, buttonWithLabel('Ya, Selesaikan'));
  expect(exams.part('part5_1').saved[501], '5');

  // --- Penutup: tanpa nilai/hasil ------------------------------------------
  expect(
    find.text('Anda telah menyelesaikan tes ini. Terima kasih!'),
    findsOneWidget,
  );
  expectNoResultTexts();
  await tapAndSettle(tester, buttonWithLabel('Kembali ke Beranda'));
  expect(find.text('Halo, Andi 👋'), findsOneWidget);
  expect(find.text('4 dari 4 bagian selesai'), findsOneWidget);
  expect(buttonWithLabel('Mulai Ujian'), findsNothing);
  expect(buttonWithLabel('Lanjutkan Ujian'), findsNothing);
  expectNoResultTexts();

  // --- Profil -> Pengaturan -> Keluar --------------------------------------
  await tapAndSettle(tester, find.text('Profil'));
  expect(find.text('PSK-001'), findsOneWidget);
  expect(find.text('Laki-laki'), findsOneWidget);
  expectNoResultTexts();
  await tapAndSettle(tester, find.text('Pengaturan Aplikasi'));
  expect(find.text('Getar'), findsOneWidget);
  await tapAndSettle(tester, find.byTooltip('Kembali'));
  await tapAndSettle(tester, buttonWithLabel('Keluar'));
  await tapAndSettle(tester, buttonWithLabel('Keluar').last);
  expect(find.text('Selamat Datang'), findsOneWidget);
  expect(tester.takeException(), isNull);
}
