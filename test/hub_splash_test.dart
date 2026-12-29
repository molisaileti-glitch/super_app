import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hub/hub_splash_screen.dart';

void main() {
  testWidgets('shows the logo then opens the next screen', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HubSplashScreen(next: Scaffold(body: Text('Login screen'))),
      ),
    );

    expect(find.byKey(const ValueKey('hub-logo')), findsOneWidget);
    expect(find.text('Login screen'), findsNothing);

    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    expect(find.text('Login screen'), findsOneWidget);
    expect(find.byKey(const ValueKey('hub-logo')), findsNothing);
  });
}
