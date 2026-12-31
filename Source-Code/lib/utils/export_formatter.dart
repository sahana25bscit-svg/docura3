import '../models/checklist_progress.dart';
import '../models/gov_service.dart';
import '../models/service_scenario.dart';
import 'readiness_utils.dart';

abstract final class ExportFormatter {
  static String buildChecklistText({
    required GovService service,
    required ServiceScenario scenario,
    required ChecklistProgress progress,
  }) {
    final summary = ReadinessUtils.calculate(
      scenario: scenario,
      checkedDocIds: progress.checkedDocIds,
    );

    final buffer = StringBuffer()
      ..writeln('DOCURA — DOCUMENT CHECKLIST')
      ..writeln('Service: ${service.title}')
      ..writeln('Scenario: ${scenario.title}')
      ..writeln('Authority: ${service.issuingAuthority}')
      ..writeln('Mode: ${scenario.mode.label}')
      ..writeln('Estimated Fee: ${scenario.feeNote}')
      ..writeln('Timeline: ${scenario.timelineNote}')
      ..writeln(
        'Readiness: ${summary.checkedCount}/${summary.totalCount} documents '
        '(${summary.overallPercent}%) | Mandatory: '
        '${summary.mandatoryChecked}/${summary.mandatoryTotal}',
      )
      ..writeln('----------------------------------------')
      ..writeln('DOCUMENTS');

    for (final doc in scenario.requirements) {
      final done = progress.checkedDocIds.contains(doc.id);
      final marker = done ? '[x]' : '[ ]';
      final formats = doc.formats.map((f) => f.label).join(', ');
      buffer.writeln(
        '$marker ${doc.title} (${doc.requirementLevel.label} | $formats)',
      );
      final note = progress.docNotes[doc.id]?.trim() ?? '';
      if (note.isNotEmpty) {
        buffer.writeln('    Note: $note');
      }
    }

    final prepNote = progress.preparationNote.trim();
    if (prepNote.isNotEmpty) {
      buffer
        ..writeln('----------------------------------------')
        ..writeln('PERSONAL PREPARATION NOTE')
        ..writeln(prepNote);
    }

    buffer
      ..writeln('----------------------------------------')
      ..writeln('NEXT STEPS');

    for (final step in scenario.nextSteps) {
      buffer.writeln(
        '${step.stepNumber}. ${step.title} (${step.locationOrPortal}, ${step.estimatedTime})',
      );
    }

    buffer
      ..writeln()
      ..writeln('Generated offline with Docura. Verify final rules on ${service.portalName}.');

    return buffer.toString();
  }
}
