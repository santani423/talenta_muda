import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:psikotest/core/widgets/app_text_field.dart';
import 'package:psikotest/data/dummy/dummy_data.dart';
import 'package:psikotest/data/repositories/registration_repository.dart';
import 'package:psikotest/features/auth/register_screen.dart';

import 'test_helpers.dart';

Finder _field(String label) => find.descendant(
  of: find.widgetWithText(AppTextField, label),
  matching: find.byType(TextFormField),
);

String _fieldText(WidgetTester tester, String label) =>
    tester.widget<TextFormField>(_field(label)).controller!.text;

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('peserta dapat mendaftar lalu kembali ke login', (tester) async {
    final state = buildTestState();
    addTearDown(state.dispose);
    await pumpToLogin(tester, state);

    await tapAndSettle(tester, buttonWithLabel('Daftar Akun Baru'));
    expect(find.byType(RegisterScreen), findsOneWidget);

    // Form kosong: semua field wajib menampilkan pesan.
    await tapAndSettle(tester, buttonWithLabel('Daftar'));
    expect(find.text('Nama wajib diisi'), findsOneWidget);
    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Tempat lahir wajib diisi'), findsOneWidget);
    expect(find.text('Tanggal lahir wajib diisi'), findsOneWidget);
    expect(find.text('Kelas wajib dipilih'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);

    await tester.enterText(_field('Nama Lengkap'), 'Budi Santoso');
    await tester.enterText(_field('Email'), DummyData.demoEmail);
    await tester.enterText(_field('Tempat Lahir'), 'Bandung');

    // Tanggal lahir lewat date picker.
    await tapAndSettle(tester, _field('Tanggal Lahir'));
    final ok = MaterialLocalizations.of(
      tester.element(find.byType(DatePickerDialog)),
    ).okButtonLabel;
    await tapAndSettle(tester, find.text(ok));
    expect(_fieldText(tester, 'Tanggal Lahir'), isNotEmpty);

    // Jenis kelamin dan kelas.
    await tapAndSettle(tester, find.text('Perempuan'));
    await tapAndSettle(tester, find.byType(DropdownButtonFormField<String>));
    await tapAndSettle(tester, find.text('Batch 2').last);

    await tester.enterText(_field('Password'), 'rahasia123');

    // Email yang sudah terdaftar ditolak.
    await tapAndSettle(tester, buttonWithLabel('Daftar'));
    expect(find.textContaining('Email sudah terdaftar'), findsOneWidget);

    await tester.enterText(_field('Email'), 'budi@example.com');
    // Tunggu field email selesai menggulir ke kursor sebelum mengetuk tombol.
    await tester.pumpAndSettle();
    await tapAndSettle(tester, buttonWithLabel('Daftar'));
    expect(find.text('Registrasi Berhasil'), findsOneWidget);

    expect(find.textContaining('Akun Anda sudah aktif'), findsOneWidget);

    await tapAndSettle(tester, buttonWithLabel('Ke Halaman Masuk'));
    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(_fieldText(tester, 'Email atau No. Peserta'), 'budi@example.com');
    expect(tester.takeException(), isNull);
  });

  testWidgets('pesan verifikasi email muncul bila server memintanya', (
    tester,
  ) async {
    final state = buildTestState(
      registrationRepository: DummyRegistrationRepository(
        latency: Duration.zero,
        verificationRequired: true,
      ),
    );
    addTearDown(state.dispose);
    await pumpToLogin(tester, state);
    await tapAndSettle(tester, buttonWithLabel('Daftar Akun Baru'));

    await tester.enterText(_field('Nama Lengkap'), 'Citra Lestari');
    await tester.enterText(_field('Email'), 'citra@example.com');
    await tester.enterText(_field('Tempat Lahir'), 'Surabaya');
    await tapAndSettle(tester, _field('Tanggal Lahir'));
    final ok = MaterialLocalizations.of(
      tester.element(find.byType(DatePickerDialog)),
    ).okButtonLabel;
    await tapAndSettle(tester, find.text(ok));
    await tapAndSettle(tester, find.byType(DropdownButtonFormField<String>));
    await tapAndSettle(tester, find.text('Batch 1').last);
    await tester.enterText(_field('Password'), 'rahasia123');
    await tester.pumpAndSettle();

    await tapAndSettle(tester, buttonWithLabel('Daftar'));
    expect(find.text('Registrasi Berhasil'), findsOneWidget);
    expect(
      find.textContaining('link verifikasi ke citra@example.com'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('form daftar tidak overflow di layar kecil', (tester) async {
    tester.view.physicalSize = const Size(640, 1136); // 320x568 dp
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final state = buildTestState();
    addTearDown(state.dispose);
    await pumpToLogin(tester, state);
    await tapAndSettle(tester, buttonWithLabel('Daftar Akun Baru'));

    await tapAndSettle(tester, buttonWithLabel('Daftar'));
    expect(find.text('Nama wajib diisi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
