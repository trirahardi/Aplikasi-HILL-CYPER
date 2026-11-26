import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hill_cipher_app/main.dart';

void main() {
  testWidgets('HillCipherApp encrypts HELP to HIAT and opens step-by-step', (
    WidgetTester tester,
  ) async {
    // Use a realistic portrait phone viewport
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HillCipherApp());

    // Header & default 2x2 mode visible
    expect(find.text('Hill Cipher'), findsOneWidget);
    expect(find.text('2×2'), findsOneWidget);
    expect(find.text('3×3'), findsOneWidget);

    // Enter plaintext HELP in the multiline TextField (the last TextField)
    final inputField = find.byType(TextField).last;
    await tester.enterText(inputField, 'HELP');
    await tester.pumpAndSettle();

    // Tap Enkripsi Teks button
    final encryptBtn = find.text('Enkripsi Teks');
    await tester.ensureVisible(encryptBtn);
    await tester.tap(encryptBtn);
    await tester.pumpAndSettle();

    // Verify ciphertext HIAT appears
    expect(find.text('HIAT'), findsOneWidget);

    // Open Step-by-Step sheet
    final stepBtn = find.text('Lihat Langkah Perhitungan');
    await tester.ensureVisible(stepBtn);
    await tester.tap(stepBtn);
    await tester.pumpAndSettle();

    expect(find.text('Langkah Enkripsi'), findsOneWidget);
    expect(find.text('Pra-pemrosesan Teks'), findsOneWidget);
  });
}
