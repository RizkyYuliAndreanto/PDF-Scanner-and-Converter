// Test untuk R-Scanner & Converter App

import 'package:flutter_test/flutter_test.dart';

import 'package:r_scanner/main.dart';

void main() {
  testWidgets('Home screen menampilkan menu utama', (
    WidgetTester tester,
  ) async {
    // Build aplikasi dan trigger frame
    await tester.pumpWidget(const MyApp());

    // Verifikasi bahwa judul aplikasi muncul
    expect(find.text('R-Scanner & Converter'), findsOneWidget);

    // Verifikasi bahwa ketiga menu muncul
    expect(find.text('Image to PDF'), findsOneWidget);
    expect(find.text('Smart Scanner'), findsOneWidget);
    expect(find.text('DOCX to PDF'), findsOneWidget);

    // Verifikasi bahwa label "Pilih Layanan" muncul
    expect(find.text('Pilih Layanan'), findsOneWidget);
  });

  testWidgets('Navigasi ke Image Gallery berfungsi', (
    WidgetTester tester,
  ) async {
    // Build aplikasi
    await tester.pumpWidget(const MyApp());

    // Tap pada menu "Image to PDF"
    await tester.tap(find.text('Image to PDF'));
    await tester.pumpAndSettle();

    // Verifikasi bahwa screen Image Gallery muncul
    expect(find.text('Pilih Gambar'), findsOneWidget);
  });
}
