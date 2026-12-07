import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:psikotest/app.dart';
import 'package:psikotest/core/state/app_state.dart';
import 'package:psikotest/core/widgets/app_button.dart';
import 'package:psikotest/data/dummy/dummy_data.dart';
import 'package:psikotest/data/repositories/auth_repository.dart';
import 'package:psikotest/data/repositories/exam_repository.dart';
import 'package:psikotest/data/repositories/notification_repository.dart';
import 'package:psikotest/data/repositories/registration_repository.dart';
import 'package:psikotest/features/splash/splash_screen.dart';

/// AppState dengan repository dummy tanpa jeda agar test cepat.
AppState buildTestState({
  ExamRepository? examRepository,
  RegistrationRepository? registrationRepository,
}) => AppState(
  authRepository: const DummyAuthRepository(latency: Duration.zero),
  examRepository: examRepository ?? DummyExamRepository(latency: Duration.zero),
  notificationRepository: const DummyNotificationRepository(),
  registrationRepository:
      registrationRepository ??
      DummyRegistrationRepository(latency: Duration.zero),
);

Finder buttonWithLabel(String label) => find.widgetWithText(AppButton, label);

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Menjalankan aplikasi dan melewati splash hingga halaman login.
Future<void> pumpToLogin(WidgetTester tester, AppState state) async {
  await tester.pumpWidget(PsikoTestApp(state: state));
  expect(find.byType(SplashScreen), findsOneWidget);
  await tester.pump();
  await tester.pump(SplashScreen.displayDuration);
  await tester.pumpAndSettle();
  expect(find.text('Selamat Datang'), findsOneWidget);
}

/// Login dengan akun demo dari halaman login.
Future<void> loginWithDemoAccount(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), DummyData.demoEmail);
  await tester.enterText(
    find.byType(TextFormField).at(1),
    DummyData.demoPassword,
  );
  await tapAndSettle(tester, buttonWithLabel('Masuk'));
  expect(find.text('Halo, Andi 👋'), findsOneWidget);
}

/// Dari beranda: buka petunjuk, centang persetujuan, mulai ujian.
Future<void> startExamFromDashboard(WidgetTester tester) async {
  await tapAndSettle(tester, buttonWithLabel('Mulai Ujian'));
  await tapAndSettle(tester, find.byType(Checkbox));
  await tapAndSettle(tester, buttonWithLabel('Mulai Ujian'));
  expect(find.text('Soal 1.'), findsOneWidget);
}
