import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:psikotest/core/widgets/app_button.dart';
import 'package:psikotest/data/dummy/dummy_data.dart';
import 'package:psikotest/features/exam/widgets/option_tile.dart';

import 'test_helpers.dart';

/// Menjalankan seluruh alur utama aplikasi. Error layout (mis. overflow)
/// otomatis menggagalkan test, sehingga test ini sekaligus memeriksa
/// responsivitas pada beberapa ukuran layar dan skala teks.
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

Future<void> _runFullFlow(WidgetTester tester) async {
  final state = buildTestState();
  addTearDown(state.dispose);

  // --- Splash -> Login -------------------------------------------------------
  await pumpToLogin(tester, state);

  // Validasi form kosong
  await tapAndSettle(tester, buttonWithLabel('Masuk'));
  expect(find.text('Email atau No. Peserta wajib diisi'), findsOneWidget);
  expect(find.text('Password wajib diisi'), findsOneWidget);

  // Kredensial salah
  await tester.enterText(find.byType(TextFormField).at(0), DummyData.demoEmail);
  await tester.enterText(find.byType(TextFormField).at(1), 'salah123');
  await tapAndSettle(tester, buttonWithLabel('Masuk'));
  expect(find.textContaining('password salah'), findsOneWidget);

  // Bantuan -> gunakan akun demo -> masuk
  await tapAndSettle(tester, find.text('Hubungi Administrator'));
  await tapAndSettle(tester, buttonWithLabel('Gunakan Akun Demo'));
  await tapAndSettle(tester, buttonWithLabel('Masuk'));

  // --- Dashboard -------------------------------------------------------------
  expect(find.text('Halo, Andi 👋'), findsOneWidget);
  expect(find.text('120 Soal'), findsOneWidget);

  await tapAndSettle(tester, find.byTooltip('Notifikasi'));
  expect(find.text('Jadwal Ujian Psikotes'), findsOneWidget);
  await tester.tapAt(const Offset(10, 10)); // tutup bottom sheet
  await tester.pumpAndSettle();

  await tapAndSettle(tester, find.text('Lihat Detail'));
  expect(find.text('Detail Ujian'), findsOneWidget);
  await tapAndSettle(tester, buttonWithLabel('Mengerti'));

  // --- Petunjuk ujian --------------------------------------------------------
  await tapAndSettle(tester, buttonWithLabel('Mulai Ujian'));
  expect(find.text('Sebelum Memulai'), findsOneWidget);
  final startButton = tester.widget<AppButton>(buttonWithLabel('Mulai Ujian'));
  expect(startButton.onPressed, isNull, reason: 'nonaktif sebelum dicentang');
  await tapAndSettle(tester, find.byType(Checkbox));
  await tapAndSettle(tester, buttonWithLabel('Mulai Ujian'));

  // --- Halaman ujian ---------------------------------------------------------
  expect(find.text('Soal 1.'), findsOneWidget);
  expect(find.textContaining('01:30:00'), findsOneWidget);
  await tapAndSettle(tester, find.byType(ShapeOptionTile).at(2));
  expect(find.text('Jawaban tersimpan'), findsOneWidget);

  await tapAndSettle(tester, buttonWithLabel('Selanjutnya'));
  expect(find.text('Soal 2.'), findsOneWidget);
  await tapAndSettle(tester, find.byType(TextOptionTile).first);
  await tapAndSettle(tester, buttonWithLabel('Ragu-ragu'));
  expect(find.text('Ragu-ragu 1'), findsOneWidget);

  await tapAndSettle(tester, find.byTooltip('Soal Sebelumnya'));
  expect(find.text('Soal 1.'), findsOneWidget);

  // Daftar soal -> lompat ke soal 5
  await tapAndSettle(tester, find.byTooltip('Daftar Soal'));
  expect(find.text('Daftar Soal'), findsOneWidget);
  await tapAndSettle(tester, find.bySemanticsLabel('Soal 5, belum dijawab'));
  expect(find.text('Soal 5.'), findsOneWidget);

  // Selesaikan ujian lewat daftar soal
  await tapAndSettle(tester, find.byTooltip('Daftar Soal'));
  await tapAndSettle(tester, buttonWithLabel('Selesaikan Ujian'));
  expect(find.text('Selesaikan Ujian?'), findsOneWidget);
  await tapAndSettle(tester, buttonWithLabel('Periksa Lagi'));
  expect(find.text('Soal 5.'), findsOneWidget);
  await tapAndSettle(tester, find.byTooltip('Daftar Soal'));
  await tapAndSettle(tester, buttonWithLabel('Selesaikan Ujian'));
  await tapAndSettle(tester, buttonWithLabel('Ya, Selesaikan'));

  // --- Hasil -----------------------------------------------------------------
  expect(find.text('Ujian Selesai!'), findsOneWidget);
  await tapAndSettle(tester, buttonWithLabel('Lihat Detail Hasil'));
  expect(find.text('Hasil per Kategori'), findsOneWidget);
  await tapAndSettle(tester, find.byTooltip('Kembali'));
  await tapAndSettle(tester, buttonWithLabel('Kembali ke Beranda'));

  // Ujian tidak dapat diulang
  expect(find.text('Halo, Andi 👋'), findsOneWidget);
  expect(buttonWithLabel('Mulai Ujian'), findsNothing);
  expect(buttonWithLabel('Lihat Hasil'), findsOneWidget);

  // --- Riwayat ---------------------------------------------------------------
  await tapAndSettle(tester, find.text('Riwayat'));
  expect(find.text('Riwayat Ujian'), findsOneWidget);
  await tapAndSettle(
    tester,
    find.bySemanticsLabel(RegExp('Filter Belum Selesai')),
  );
  expect(find.text('Tes Kecermatan'), findsOneWidget);
  expect(find.text('Tes Potensi Akademik'), findsNothing);
  await tapAndSettle(tester, buttonWithLabel('Detail').first);
  expect(find.text('Progres Pengerjaan'), findsOneWidget);
  await tapAndSettle(tester, find.byTooltip('Kembali'));
  await tapAndSettle(tester, find.bySemanticsLabel(RegExp('Filter Selesai')));
  expect(find.text('Ujian Psikotes'), findsOneWidget);

  // --- Profil & pengaturan ---------------------------------------------------
  await tapAndSettle(tester, find.text('Profil'));
  expect(find.text(DummyData.demoParticipantNumber), findsOneWidget);
  await tapAndSettle(tester, find.text('Pengaturan Aplikasi'));
  expect(find.text('Peringatan Waktu'), findsOneWidget);
  await tapAndSettle(tester, find.byType(Switch).first);
  expect(state.settings.examNotifications, isFalse);
  await tapAndSettle(tester, find.byTooltip('Kembali'));

  await tapAndSettle(tester, buttonWithLabel('Keluar'));
  expect(find.text('Keluar dari Akun?'), findsOneWidget);
  await tapAndSettle(tester, buttonWithLabel('Keluar').last);
  expect(find.text('Selamat Datang'), findsOneWidget);
  expect(state.participant, isNull);
}
