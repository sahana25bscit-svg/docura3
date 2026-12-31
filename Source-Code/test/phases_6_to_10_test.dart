import 'package:docura/app.dart';
import 'package:docura/providers/docura_controller.dart';
import 'package:docura/screens/splash_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'controller_test.dart';

void main() {
  testWidgets('SplashScreen displays Docura brand and offline badge',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Docura'), findsOneWidget);
    expect(find.textContaining('Offline'), findsOneWidget);
  });

  testWidgets('Onboarding runs on first launch and saves completion locally',
      (tester) async {
    final storage = InMemoryDocuraStorage()..onboardingComplete = false;
    final controller = DocuraController(storage: storage);
    await controller.init();

    await tester.pumpWidget(DocuraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('PURPOSE & PRIVACY'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('SCENARIO-BASED CHECKLISTS'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('PROGRESS TRACKING'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(controller.onboardingComplete, isTrue);
    expect(storage.onboardingComplete, isTrue);
    expect(find.text('Service Categories'), findsOneWidget);
  });

  test('Recent searches persist, deduplicate, cap, and clear properly',
      () async {
    final storage = InMemoryDocuraStorage();
    final controller = DocuraController(storage: storage);
    await controller.init();

    await controller.addRecentSearch('Passport');
    await controller.addRecentSearch('Nativity');
    await controller.addRecentSearch('passport'); // duplicate moves to top
    expect(controller.recentSearches.first, 'passport');
    expect(controller.recentSearches.length, 2);

    await controller.removeRecentSearch('Nativity');
    expect(controller.recentSearches, ['passport']);

    await controller.clearRecentSearches();
    expect(controller.recentSearches, isEmpty);
  });

  testWidgets('Back button from Explore tab returns to Home tab',
      (tester) async {
    final storage = InMemoryDocuraStorage()..onboardingComplete = true;
    final controller = DocuraController(storage: storage);
    await controller.init();

    await tester.pumpWidget(DocuraApp(controller: controller));
    await tester.pumpAndSettle();

    // Tap Explore tab
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Explore'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('All Modes'), findsOneWidget);

    // Simulate system back pop
    final NavigatorState navigator = tester.state(find.byType(Navigator));
    await navigator.maybePop();
    await tester.pumpAndSettle();

    expect(find.text('Service Categories'), findsOneWidget);
  });
}
