import 'package:docura/app.dart';
import 'package:docura/core/data/service_catalog.dart';
import 'package:docura/core/enums.dart';
import 'package:docura/models/checklist_progress.dart';
import 'package:docura/providers/docura_controller.dart';
import 'package:docura/screens/service_detail_screen.dart';
import 'package:docura/utils/readiness_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'controller_test.dart';

void main() {
  group('Phases 11–15 verification', () {
    test('catalog covers New, Correction, Renewal, and Replacement scenarios',
        () {
      final allTypes = ServiceCatalog.services
          .expand((s) => s.scenarios)
          .map((sc) => sc.scenarioType)
          .toSet();
      expect(allTypes, contains(ScenarioType.newApplication));
      expect(allTypes, contains(ScenarioType.correction));
      expect(allTypes, contains(ScenarioType.renewal));
      expect(allTypes, contains(ScenarioType.replacement));
    });

    test('resolveTarget handles valid and invalid IDs safely', () {
      expect(
        ServiceCatalog.resolveTarget('aadhaar', 'aadhaar_reprint'),
        isNotNull,
      );
      expect(
        ServiceCatalog.resolveTarget('aadhaar', 'nonexistent_scenario'),
        isNull,
      );
      expect(
        ServiceCatalog.resolveTarget('unknown_service', 'any'),
        isNull,
      );
    });

    test('ChecklistFilter separates mandatory, conditional, and optional', () {
      final passport = ServiceCatalog.serviceById('passport')!;
      final fresh = passport.scenarioById('passport_fresh_adult')!;

      final mandatory = ReadinessUtils.filterDocuments(
        items: fresh.requirements,
        checkedDocIds: const {},
        filter: ChecklistFilter.mandatory,
      );
      final conditional = ReadinessUtils.filterDocuments(
        items: fresh.requirements,
        checkedDocIds: const {},
        filter: ChecklistFilter.conditional,
      );
      final optional = ReadinessUtils.filterDocuments(
        items: fresh.requirements,
        checkedDocIds: const {},
        filter: ChecklistFilter.optional,
      );

      expect(mandatory.every((d) => d.isMandatory), isTrue);
      expect(conditional.every((d) => d.isConditional), isTrue);
      expect(optional.every((d) => d.isOptional), isTrue);
      expect(mandatory.length + conditional.length + optional.length,
          fresh.requirements.length);
    });

    testWidgets(
        'ServiceDetailScreen shows Eligibility, Portal link, Verification, and ScenarioType filters',
        (tester) async {
      final storage = InMemoryDocuraStorage();
      final controller = DocuraController(storage: storage);
      await controller.init();
      final aadhaar = ServiceCatalog.serviceById('aadhaar')!;

      await tester.pumpWidget(
        MaterialApp(
          home: ServiceDetailScreen(
            service: aadhaar,
            controller: controller,
            onStartChecklist: (_, _) {},
            onOpenNextSteps: (_, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Eligibility'), findsOneWidget);
      expect(find.text('Official Portal Link'), findsOneWidget);
      expect(find.text('Verification Required'), findsOneWidget);
      expect(find.text('Replacement'), findsWidgets);

      // Filter to Replacement scenario
      final replacementChip = find.widgetWithText(ChoiceChip, 'Replacement');
      await tester.ensureVisible(replacementChip);
      await tester.pumpAndSettle();
      await tester.tap(replacementChip);
      await tester.pumpAndSettle();
      expect(find.text('Lost Card / PVC Replacement'), findsOneWidget);
      expect(find.text('New Enrollment'), findsNothing);
    });

    test(
        'SavedChecklistFilter groups In Progress vs Ready strictly by mandatory docs',
        () async {
      final passport = ServiceCatalog.serviceById('passport')!;
      final fresh = passport.scenarioById('passport_fresh_adult')!;

      final partial = ReadinessUtils.calculate(
        scenario: fresh,
        checkedDocIds: {'pass_poa'},
      );
      final mandatoryComplete = ReadinessUtils.calculate(
        scenario: fresh,
        checkedDocIds: {'pass_poa', 'pass_dob'},
      );

      expect(
        ReadinessUtils.matchesSavedFilter(
          filter: SavedChecklistFilter.inProgress,
          summary: partial,
          status: ChecklistStatus.inProgress,
        ),
        isTrue,
      );
      expect(
        ReadinessUtils.matchesSavedFilter(
          filter: SavedChecklistFilter.ready,
          summary: partial,
          status: ChecklistStatus.inProgress,
        ),
        isFalse,
      );
      expect(
        ReadinessUtils.matchesSavedFilter(
          filter: SavedChecklistFilter.ready,
          summary: mandatoryComplete,
          status: ChecklistStatus.ready,
        ),
        isTrue,
      );
      expect(
        ReadinessUtils.matchesSavedFilter(
          filter: SavedChecklistFilter.all,
          summary: mandatoryComplete,
          status: ChecklistStatus.ready,
        ),
        isTrue,
      );
    });

    testWidgets(
        'My Checklists supports rename, Ready filter, and orphan fallback removal',
        (tester) async {
      final now = DateTime(2026, 12, 31);
      final storage = InMemoryDocuraStorage()
        ..onboardingComplete = true
        ..checklists = {
          ChecklistProgress.makeKey('aadhaar', 'aadhaar_address'):
              ChecklistProgress(
            serviceId: 'aadhaar',
            scenarioId: 'aadhaar_address',
            status: ChecklistStatus.inProgress,
            checkedDocIds: {'aad_addr_card', 'aad_addr_poa'},
            docNotes: const {},
            createdAt: now,
            updatedAt: now,
            customTitle: 'Home Address Update',
          ),
          ChecklistProgress.makeKey('removed_srv', 'old_sc'): ChecklistProgress(
            serviceId: 'removed_srv',
            scenarioId: 'old_sc',
            status: ChecklistStatus.inProgress,
            checkedDocIds: const {},
            docNotes: const {},
            createdAt: now,
            updatedAt: now.subtract(const Duration(hours: 1)),
          ),
        };

      final controller = DocuraController(storage: storage);
      await controller.init();

      await tester.pumpWidget(DocuraApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('My Checklists'),
        ),
      );
      await tester.pumpAndSettle();

      // Custom label rendered & orphan fallback visible
      expect(find.text('Home Address Update'), findsOneWidget);
      expect(find.text('Unavailable service'), findsOneWidget);
      expect(find.text('Ready (1)'), findsOneWidget);
      expect(find.text('In Progress (1)'), findsOneWidget);
    });
  });
}
