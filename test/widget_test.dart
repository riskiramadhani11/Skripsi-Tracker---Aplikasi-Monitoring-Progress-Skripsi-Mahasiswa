import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skripsi_tracker/main.dart';

void main() {
  testWidgets('navigates from splash to dashboard', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);
  });
}
