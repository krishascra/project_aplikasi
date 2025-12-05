import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_aplikasi/main.dart';

void main() {
  testWidgets('App loads and shows home screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that our app starts with the home screen.
    expect(find.text('Selamat Datang di'), findsOneWidget);
    expect(find.text('Toko Elektronik'), findsAtLeastNWidgets(1));
  });
}