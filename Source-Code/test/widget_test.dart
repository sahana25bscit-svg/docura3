import 'package:docura/app.dart';
import 'package:docura/core/enums.dart';
import 'package:docura/providers/docura_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'controller_test.dart';

Future<DocuraController> _makeController() async {
  final controller = DocuraController(storage: InMemoryDocuraStorage());
  await controller.init();
  return controller;
}

Finder _navTab(String label) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );

void main() {
  testWidgets('Docura shell renders 4 bottom navigation tabs', (tester) async {
    final controller = await _makeController();
    await tester.pumpWidget(DocuraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Docura'), findsOneWidget);
    expect(_navTab('Home'), findsOneWidget);
    expect(_navTab('Services'), findsOneWidget);
    expect(_navTab('Checklists'), findsOneWidget);
    expect(_navTab('Guide'), findsOneWidget);
  });

  testWidgets('user can browse services, pick scenario, and open checklist',
      (tester) async {
    final controller = await _makeController();
    await tester.pumpWidget(DocuraApp(controller: controller));
    await tester.pumpAndSettle();

    // Switch to Services tab
    await tester.tap(_navTab('Services'));
    await tester.pumpAndSettle();
    expect(find.text('Aadhaar Card'), findsOneWidget);

    // Open Service Detail
    await tester.tap(find.text('Aadhaar Card'));
    await tester.pumpAndSettle();
    expect(find.text('Select Application Scenario'), findsOneWidget);

    // Open Checklist
    await tester.tap(find.textContaining('Open Document Checklist'));
    await tester.pumpAndSettle();
    expect(find.text('Proof of Identity (PoI)'), findsOneWidget);
    expect(controller.checklists.length, 1);
  });

  testWidgets('Guide tab opens Settings and toggles Dark theme', (tester) async {
    final controller = await _makeController();
    await tester.pumpWidget(DocuraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(_navTab('Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Guide & Help'), findsOneWidget);
    expect(find.text('Preparation Guides'), findsOneWidget);

    await tester.tap(find.byTooltip('Open settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings & Accessibility'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(controller.settings.themePreference, AppThemePreference.dark);
  });
}
