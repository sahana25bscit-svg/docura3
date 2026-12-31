import 'service_scenario.dart';

class GovService {
  const GovService({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.issuingAuthority,
    required this.categoryId,
    required this.description,
    required this.processingTime,
    required this.feeRange,
    required this.validity,
    required this.portalName,
    required this.helpline,
    required this.scenarios,
    this.tags = const [],
    this.isPopular = false,
  });

  final String id;
  final String title;
  final String shortTitle;
  final String issuingAuthority;
  final String categoryId;
  final String description;
  final String processingTime;
  final String feeRange;
  final String validity;
  final String portalName;
  final String helpline;
  final List<ServiceScenario> scenarios;
  final List<String> tags;
  final bool isPopular;

  ServiceScenario? scenarioById(String scenarioId) {
    for (final s in scenarios) {
      if (s.id == scenarioId) return s;
    }
    return null;
  }
}
