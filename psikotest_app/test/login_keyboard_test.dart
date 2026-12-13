import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'test_helpers.dart';

/// Memastikan halaman login tetap dapat digunakan saat keyboard terbuka pada
/// layar kecil: tidak overflow dan tombol Masuk bisa dijangkau dengan gulir.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('login tetap dapat digulir saat keyboard terbuka', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 1136); // 320x568 dp
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final state = buildTestState();
    addTearDown(state.dispose);
    await pumpToLogin(tester, state);

    // Simulasikan keyboard setinggi ~280dp.
    await tester.showKeyboard(find.byType(TextFormField).first);
    tester.view.viewInsets = const FakeViewPadding(bottom: 560);
    await tester.pumpAndSettle();

    final scrollSize = tester.getSize(find.byType(SingleChildScrollView));
    expect(
      scrollSize.height,
      lessThanOrEqualTo(568 - 280),
      reason: 'area login menyusut di atas keyboard',
    );

    await tester.enterText(find.byType(TextFormField).at(0), demoEmail);
    await tester.enterText(find.byType(TextFormField).at(1), demoPassword);

    // Tombol berada di bawah keyboard; harus bisa dijangkau dengan menggulir.
    await tapAndSettle(tester, buttonWithLabel('Masuk'));
    expect(find.text('Halo, Andi 👋'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
