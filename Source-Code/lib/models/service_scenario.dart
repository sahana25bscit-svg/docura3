import '../core/enums.dart';
import 'document_item.dart';
import 'next_step.dart';

class ServiceScenario {
  const ServiceScenario({
    required this.id,
    required this.title,
    required this.summary,
    required this.mode,
    required this.feeNote,
    required this.timelineNote,
    required this.requirements,
    required this.nextSteps,
    required this.commonMistakes,
    this.scenarioType = ScenarioType.newApplication,
  });

  final String id;
  final String title;
  final String summary;
  final ApplicationMode mode;
  final ScenarioType scenarioType;
  final String feeNote;
  final String timelineNote;
  final List<DocumentItem> requirements;
  final List<NextStep> nextSteps;
  final List<String> commonMistakes;

  int get mandatoryCount => requirements.where((d) => d.isMandatory).length;
  int get conditionalCount => requirements.where((d) => d.isConditional).length;
  int get optionalOnlyCount => requirements.where((d) => d.isOptional).length;
  int get optionalCount => requirements.where((d) => !d.isMandatory).length;
}
