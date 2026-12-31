import 'package:material_ui/material_ui.dart';

import '../../models/document_item.dart';
import '../../models/gov_service.dart';
import '../../models/service_category.dart';
import '../../models/service_scenario.dart';
import '../../models/wallet_document.dart';
import '../../theme/app_colors.dart';
import 'identity_services.dart';
import 'master_documents.dart';
import 'welfare_services.dart';

class SearchHit {
  const SearchHit({
    required this.service,
    this.scenario,
    this.matchedDocument,
    required this.matchReason,
  });

  final GovService service;
  final ServiceScenario? scenario;
  final DocumentItem? matchedDocument;
  final String matchReason;
}

abstract final class ServiceCatalog {
  static const List<ServiceCategory> categories = [
    ServiceCategory(
      id: 'identity_tax',
      title: 'Identity & Tax',
      subtitle: 'Aadhaar, PAN Card',
      icon: Icons.badge_outlined,
      accentColor: AppColors.catIdentity,
    ),
    ServiceCategory(
      id: 'travel_mobility',
      title: 'Travel & Mobility',
      subtitle: 'Passport, Driving Licence',
      icon: Icons.flight_takeoff_outlined,
      accentColor: AppColors.catTravel,
    ),
    ServiceCategory(
      id: 'civic_voting',
      title: 'Civic & Voting',
      subtitle: 'Voter ID, Birth, Marriage',
      icon: Icons.how_to_vote_outlined,
      accentColor: AppColors.catCivic,
    ),
    ServiceCategory(
      id: 'certificates',
      title: 'Certificates',
      subtitle: 'Community, Income, Nativity, Legal Heir',
      icon: Icons.workspace_premium_outlined,
      accentColor: AppColors.catCertificates,
    ),
    ServiceCategory(
      id: 'welfare_health',
      title: 'Welfare & Health',
      subtitle: 'Ration Card, Ayushman',
      icon: Icons.health_and_safety_outlined,
      accentColor: AppColors.catWelfare,
    ),
  ];

  static final List<GovService> services = List.unmodifiable([
    ...kIdentityAndTravelServices,
    ...kCivicAndWelfareServices,
  ]);

  static const List<MasterDocument> masterDocuments = kMasterDocuments;

  static List<GovService> get popularServices =>
      services.where((s) => s.isPopular).toList();

  static ServiceCategory? categoryById(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  static GovService? serviceById(String id) {
    for (final s in services) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// Resolves a saved checklist's composite identifiers consistently,
  /// preventing broken routes and service-not-found errors.
  static ({GovService service, ServiceScenario scenario})? resolveTarget(
    String serviceId,
    String scenarioId,
  ) {
    final service = serviceById(serviceId.trim());
    if (service == null) return null;
    final scenario = service.scenarioById(scenarioId.trim());
    if (scenario == null) return null;
    return (service: service, scenario: scenario);
  }

  static MasterDocument? masterDocById(String id) {
    for (final d in masterDocuments) {
      if (d.id == id) return d;
    }
    return null;
  }

  static List<GovService> servicesByCategory(String? categoryId) {
    if (categoryId == null || categoryId == 'all') return services;
    return services.where((s) => s.categoryId == categoryId).toList();
  }

  static int get totalScenarios =>
      services.fold(0, (sum, s) => sum + s.scenarios.length);

  static int get totalDocuments => services.fold(
        0,
        (sum, s) =>
            sum +
            s.scenarios.fold(0, (inner, sc) => inner + sc.requirements.length),
      );

  static List<SearchHit> search(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return const [];

    final hits = <SearchHit>[];
    final seenServiceIds = <String>{};

    for (final service in services) {
      final matchesService = service.title.toLowerCase().contains(query) ||
          service.issuingAuthority.toLowerCase().contains(query) ||
          service.description.toLowerCase().contains(query) ||
          service.tags.any((t) => t.toLowerCase().contains(query));

      if (matchesService) {
        hits.add(SearchHit(
          service: service,
          matchReason: service.issuingAuthority,
        ));
        seenServiceIds.add(service.id);
        continue;
      }

      for (final scenario in service.scenarios) {
        if (scenario.title.toLowerCase().contains(query) ||
            scenario.summary.toLowerCase().contains(query)) {
          hits.add(SearchHit(
            service: service,
            scenario: scenario,
            matchReason: 'Scenario: ${scenario.title}',
          ));
          seenServiceIds.add(service.id);
          break;
        }

        final matchedDoc = scenario.requirements.where((doc) {
          return doc.title.toLowerCase().contains(query) ||
              doc.subtitle.toLowerCase().contains(query) ||
              doc.acceptedAlternatives
                  .any((alt) => alt.toLowerCase().contains(query));
        }).firstOrNull;

        if (matchedDoc != null && !seenServiceIds.contains(service.id)) {
          hits.add(SearchHit(
            service: service,
            scenario: scenario,
            matchedDocument: matchedDoc,
            matchReason: 'Requires: ${matchedDoc.title}',
          ));
          seenServiceIds.add(service.id);
          break;
        }
      }
    }

    return hits;
  }
}
