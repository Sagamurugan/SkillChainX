import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skill_chain_x/main.dart';
import 'package:skill_chain_x/features/auth/presentation/providers/auth_provider.dart';

void main() {
  testWidgets('App landing smoke test', (WidgetTester tester) async {
    // Set up initial mock preferences
    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        ],
        child: const SkillChainXApp(),
      ),
    );

    // Let the GoRouter transition settle
    await tester.pumpAndSettle();

    // Verify that the login view elements are rendered
    expect(find.text('SKILLCHAIN X'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}
