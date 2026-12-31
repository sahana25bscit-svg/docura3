import '../core/enums.dart';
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
    this.eligibility = 'Indian citizens who meet the issuing authority requirements.',
    this.verificationNote =
        'Confirm exact fees, portal URLs, and state-specific rules on the official portal before submitting.',
    this.tags = const [],
    this.isPopular = false,
  });

  final String id;
  final String title;
  final String shortTitle;
  final String issuingAuthority;
  final String categoryId;
  final String description;
  final String eligibility;
  final String verificationNote;
  final String processingTime;
  final String feeRange;
  final String validity;
  final String portalName;
  final String helpline;
  final List<ServiceScenario> scenarios;
  final List<String> tags;
  final bool isPopular;

  Set<ApplicationMode> get availableModes =>
      scenarios.map((s) => s.mode).toSet();

  Set<ScenarioType> get availableScenarioTypes =>
      scenarios.map((s) => s.scenarioType).toSet();

  String get officialPortalUrl =>
      portalName.startsWith('http')
          ? portalName
          : 'https://${portalName.split(' ').first}';

  ServiceScenario? scenarioById(String scenarioId) {
    for (final s in scenarios) {
      if (s.id == scenarioId) return s;
    }
    return null;
  }
}
