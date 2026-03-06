import 'package:calc_app/presentation/screens/navigation_hub_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('hub screen renders calculator button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NavigationHubScreen()));

    expect(find.text('КАЛЬКУЛЯТОР'), findsOneWidget);
    expect(find.text('УМНЫЙ КАЛЬКУЛЯТОР'), findsNothing);
  });
}
