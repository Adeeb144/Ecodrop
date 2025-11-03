// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:ecodrop/main.dart';

void main() {
  testWidgets('EcoDrop app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const EcoDropApp());

    // Verify that the app starts with the login screen or splash screen
    expect(find.text('EcoDrop'), findsOneWidget);

    // You can add more specific tests here based on your app's behavior
  });
}