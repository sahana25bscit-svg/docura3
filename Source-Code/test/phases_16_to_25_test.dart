import 'package:docura/app.dart';
import 'package:docura/core/data/guidance_data.dart';
import 'package:docura/core/data/service_catalog.dart';
import 'package:docura/core/enums.dart';
import 'package:docura/models/checklist_progress.dart';
import 'package:docura/providers/docura_controller.dart';
import 'package:docura/screens/glossary_screen.dart';
import 'package:docura/screens/privacy_transparency_screen.dart';
import 'package:docura/services/storage_service.dart';
import 'package:docura/utils/export_formatter.dart';
import 'package:docura/utils/privacy_guard.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controller_test.dart';

class FailingStorage implements DocuraStorage {
  @override
  Future<void> clearAll() async => throw Exception('disk error');

  @override
  Future<Set<String>> loadBookmarks() async => throw Exception('disk error');

  @override
  Future<Map<String, ChecklistProgress>> loadChecklists() async =>
      throw Exception('disk error');

  @override
  Future<bool> loadOnboardingComplete() async => throw Exception('disk error');

  @override
  Future<List<String>> loadRecentSearches() async =>
      throw Exception('disk error');

  @override
  Future<dynamic> noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);

  @override
  Future<void> saveBookmarks(Set<String> serviceIds) async =>
      throw Exception('disk error');

  @override
  Future<void> saveChecklists(Map<String, ChecklistProgress> data) async =>
      throw Exception('disk error');

  @override
  Future<void> saveOnboardingComplete(bool completed) async =>
      throw Exception('disk error');

  @override
  Future<void> saveRecentSearches(List<String> queries) async =>
      throw Exception('disk error');
}

void main() {
  group('Phase 16 — Personal preparation notes & PrivacyGuard', () {
    test('PrivacyGuard warns on Aadhaar/PAN/credential patterns and allows safe notes', () {
      expect(PrivacyGuard.warningFor('1234 5678 9012'), isNotNull);
      expect(PrivacyGuard.warningFor('ABCDE1234F'), isNotNull);
      expect(PrivacyGuard.warningFor('My portal password is secret'), isNotNull);
      expect(
        PrivacyGuard.warningFor('Bring 2 A4 copies to Taluk office Tuesday'),
        isNull,
      );
    });

    test('preparationNote serializes in JSON and appears in exported summary', () {
      final pan = ServiceCatalog.serviceById('pan_card')!;
      final adult = pan.scenarioById('pan_new_adult')!;
      final now = DateTime(2026, 12, 31);
      final original = ChecklistProgress(
        serviceId: pan.id,
        scenarioId: adult.id,
        status: ChecklistStatus.inProgress,
        checkedDocIds: const {'pan_poi'},
        docNotes: const {},
        createdAt: now,
        updatedAt: now,
        preparationNote: 'Visit CSC at 10 AM with white-background photo',
      );

      final restored = ChecklistProgress.fromJson(original.toJson());
      expect(
        restored.preparationNote,
        'Visit CSC at 10 AM with white-background photo',
      );

      final summary = ExportFormatter.buildChecklistText(
        service: pan,
        scenario: adult,
        progress: restored,
      );
      expect(summary, contains('PERSONAL PREPARATION NOTE'));
      expect(summary, contains('Visit CSC at 10 AM'));
    });
  });

  group('Phase 17 — Offline persistence across app restarts', () {
    test('checklists, notes, wallet, bookmarks, recents & onboarding survive restart', () async {
      SharedPreferences.setMockInitialValues({});
      final storageA = SharedPrefsStorageService();
      final controllerA = DocuraController(storage: storageA);
      await controllerA.init();

      await controllerA.completeOnboarding();
      await controllerA.addRecentSearch('Nativity');
      await controllerA.toggleBookmark('passport');
      await controllerA.setWalletStatus('aadhaar', WalletDocStatus.have);

      final aadhaar = ServiceCatalog.serviceById('aadhaar')!;
      final addr = aadhaar.scenarioById('aadhaar_address')!;
      await controllerA.startOrGetChecklist(service: aadhaar, scenario: addr);
      await controllerA.saveChecklistNote(
        service: aadhaar,
        scenario: addr,
        note: 'EB bill under 3 months ready',
      );
      await controllerA.saveDocumentNote(
        service: aadhaar,
        scenario: addr,
        docId: 'aad_addr_poa',
        note: 'PDF scanned in colour',
      );

      // Simulate cold restart with a brand-new controller & storage instance
      final storageB = SharedPrefsStorageService();
      final controllerB = DocuraController(storage: storageB);
      await controllerB.init();

      expect(controllerB.onboardingComplete, isTrue);
      expect(controllerB.recentSearches, ['Nativity']);
      expect(controllerB.isBookmarked('passport'), isTrue);
      expect(controllerB.walletStatusOf('aadhaar'), WalletDocStatus.have);
      final saved = controllerB.getChecklist('aadhaar', 'aadhaar_address')!;
      expect(saved.preparationNote, 'EB bill under 3 months ready');
      expect(saved.docNotes['aad_addr_poa'], 'PDF scanned in colour');
    });
  });

  group('Phase 18–20 — Glossary, Verified Sources & Privacy', () {
    testWidgets('GlossaryScreen lists and filters terms offline', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: GlossaryScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Document Glossary'), findsOneWidget);
      expect(find.text('PoI (Proof of Identity)'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Non-ECR');
      await tester.pumpAndSettle();
      expect(find.text('Non-ECR (ECNR)'), findsOneWidget);
      expect(find.text('PoI (Proof of Identity)'), findsNothing);
    });

    test('verifiedSources all reference official https URLs and verification dates', () {
      expect(GuidanceData.verifiedSources.length, greaterThanOrEqualTo(8));
      for (final src in GuidanceData.verifiedSources) {
        expect(src.portalUrl.startsWith('https://'), isTrue);
        expect(src.verifiedDate, '31 Dec 2026');
        expect(src.authority.trim(), isNotEmpty);
        expect(src.notes.trim(), isNotEmpty);
      }
    });

    testWidgets('PrivacyTransparencyScreen shows independent disclaimer & sources', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: PrivacyTransparencyScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Independent Application Disclaimer'), findsOneWidget);
      expect(find.text('0 sensitive runtime permissions'), findsOneWidget);
      expect(find.text('Verified Authoritative Sources'), findsOneWidget);
      expect(find.text('TN Revenue Certificates (e-Sevai)'), findsOneWidget);
    });
  });

  group('Phase 21 & 23 — Large text accessibility & error resilience', () {
    testWidgets('Docura Home renders cleanly at 1.3x Extra Large text scale', (tester) async {
      final storage = InMemoryDocuraStorage()..onboardingComplete = true;
      final controller = DocuraController(storage: storage);
      await controller.init();
      await controller.updateSettings(
        controller.settings.copyWith(textScale: 1.3),
      );

      await tester.pumpWidget(DocuraApp(controller: controller));
      await tester.pumpAndSettle();
      expect(find.text('Service Categories'), findsOneWidget);
    });

    test('controller initializes gracefully even if storage throws', () async {
      final controller = DocuraController(storage: FailingStorage());
      await controller.init();
      expect(controller.isLoaded, isTrue);
      await controller.completeOnboarding();
      expect(controller.onboardingComplete, isTrue);
    });
  });
}
