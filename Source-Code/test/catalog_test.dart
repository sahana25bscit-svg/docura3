import 'package:docura/core/data/guidance_data.dart';
import 'package:docura/core/data/service_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Offline catalog integrity', () {
    test('contains 14 Indian government services including all required services', () {
      expect(ServiceCatalog.services.length, 14);
      final ids = ServiceCatalog.services.map((s) => s.id).toSet();
      expect(ids.length, ServiceCatalog.services.length);

      for (final requiredId in const [
        'aadhaar',
        'pan_card',
        'passport',
        'voter_id',
        'driving_licence',
        'birth_cert',
        'caste_cert',
        'income_cert',
        'nativity_cert',
        'legal_heir_cert',
      ]) {
        expect(ids.contains(requiredId), isTrue, reason: 'Missing $requiredId');
      }

      for (final service in ServiceCatalog.services) {
        expect(ServiceCatalog.categoryById(service.categoryId), isNotNull);
        expect(service.scenarios, isNotEmpty);
        expect(service.helpline.trim(), isNotEmpty);
        expect(service.portalName.trim(), isNotEmpty);
      }
    });

    test('every scenario has documents, unique doc IDs, and next steps', () {
      final masterIds = ServiceCatalog.masterDocuments.map((d) => d.id).toSet();

      for (final service in ServiceCatalog.services) {
        final scenarioIds = <String>{};
        for (final scenario in service.scenarios) {
          expect(scenarioIds.add(scenario.id), isTrue,
              reason: 'Duplicate scenario id ${scenario.id}');
          expect(scenario.requirements, isNotEmpty);
          expect(scenario.nextSteps, isNotEmpty);

          final docIds = <String>{};
          for (final doc in scenario.requirements) {
            expect(docIds.add(doc.id), isTrue,
                reason: 'Duplicate doc id ${doc.id}');
            expect(doc.formats, isNotEmpty);
            if (doc.masterDocId != null) {
              expect(
                masterIds.contains(doc.masterDocId),
                isTrue,
                reason: 'Unknown masterDocId ${doc.masterDocId}',
              );
            }
          }
        }
      }
    });

    test('offline search finds services, scenarios, and document alternatives', () {
      expect(ServiceCatalog.search('passport'), isNotEmpty);
      expect(ServiceCatalog.search('birth certificate'), isNotEmpty);
      expect(ServiceCatalog.search('community certificate'), isNotEmpty);
      expect(ServiceCatalog.search('nativity'), isNotEmpty);
      expect(ServiceCatalog.search('legal heir'), isNotEmpty);
      expect(ServiceCatalog.search('nonexistent_xyz_123'), isEmpty);
      expect(GuidanceData.searchFaqs('offline'), isNotEmpty);
    });

    test('guidance hub has articles, helplines, and FAQs', () {
      expect(GuidanceData.articles.length, greaterThanOrEqualTo(5));
      expect(GuidanceData.helplines.length, greaterThanOrEqualTo(6));
      expect(GuidanceData.faqs.length, greaterThanOrEqualTo(5));
    });
  });
}
