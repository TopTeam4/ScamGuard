// End-to-end UI test: onboarding -> home -> scan a message -> result.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scamguard/core/storage/app_state.dart';
import 'package:scamguard/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('scan a scam message end to end', (tester) async {
    SharedPreferences.setMockInitialValues({'lang': 'en'});
    late AppState state;
    await tester.runAsync(() async {
      state = await AppState.load();
    });
    await tester.pumpWidget(ScamGuardApp(state: state));
    await tester.pumpAndSettle();

    // Onboarding
    expect(find.text('Detect scams instantly'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    // Home
    expect(find.text('Stay safe from scams'), findsOneWidget);
    await tester.tap(find.text('Check a message'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField),
        'URGENT: your account has been suspended. Verify your identity now at http://secure-bank-verify.xyz/login');
    await tester.tap(find.text('Analyze now'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Analysis result'), findsOneWidget);
    expect(find.text('Dangerous'), findsWidgets);
    expect(state.history, hasLength(1));
  });
}
