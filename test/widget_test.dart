import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_business_os/main.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('shows the Pocket Business dashboard and navigation', (tester) async {
    await tester.pumpWidget(const PocketBusinessApp());
    await tester.pumpAndSettle();
    expect(find.text('POCKET BUSINESS'), findsOneWidget);
    expect(find.text('Business overview'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
