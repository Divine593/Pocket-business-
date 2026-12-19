import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pocket_business_os/main.dart';

void main() {
  testWidgets('shows the Pocket Business dashboard and navigation', (tester) async {
    SharedPreferences.setMockInitialValues({'business_name': 'Test Store'});
    await tester.pumpWidget(const PocketBusinessApp());
    await tester.pumpAndSettle();
    expect(find.text('POCKET BUSINESS'), findsOneWidget);
    expect(find.text('Business overview'), findsOneWidget);
    expect(find.text('Test Store'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
