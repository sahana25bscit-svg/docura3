import '../core/enums.dart';
import '../models/checklist_progress.dart';
import '../models/document_item.dart';
import '../models/service_scenario.dart';

class ReadinessSummary {
  const ReadinessSummary({
    required this.totalCount,
    required this.checkedCount,
    required this.mandatoryTotal,
    required this.mandatoryChecked,
    required this.walletMatchedCount,
  });

  final int totalCount;
  final int checkedCount;
  final int mandatoryTotal;
  final int mandatoryChecked;
  final int walletMatchedCount;

  double get overallRatio => totalCount == 0 ? 0 : checkedCount / totalCount;

  double get mandatoryRatio =>
      mandatoryTotal == 0 ? 1.0 : mandatoryChecked / mandatoryTotal;

  int get overallPercent => (overallRatio * 100).round();

  int get mandatoryPercent => (mandatoryRatio * 100).round();

  int get missingMandatory => mandatoryTotal - mandatoryChecked;

  int get missingTotal => totalCount - checkedCount;

  bool get isReadyToApply => missingMandatory == 0 && totalCount > 0;
}

abstract final class ReadinessUtils {
  static ReadinessSummary calculate({
    required ServiceScenario scenario,
    required Set<String> checkedDocIds,
    Map<String, WalletDocStatus> walletStatus = const {},
  }) {
    var checked = 0;
    var mandatoryTotal = 0;
    var mandatoryChecked = 0;
    var walletMatched = 0;

    for (final doc in scenario.requirements) {
      final isChecked = checkedDocIds.contains(doc.id);
      if (isChecked) checked++;

      if (doc.isMandatory) {
        mandatoryTotal++;
        if (isChecked) mandatoryChecked++;
      }

      if (doc.masterDocId != null &&
          walletStatus[doc.masterDocId] == WalletDocStatus.have) {
        walletMatched++;
      }
    }

    return ReadinessSummary(
      totalCount: scenario.requirements.length,
      checkedCount: checked,
      mandatoryTotal: mandatoryTotal,
      mandatoryChecked: mandatoryChecked,
      walletMatchedCount: walletMatched,
    );
  }

  static List<DocumentItem> filterDocuments({
    required List<DocumentItem> items,
    required Set<String> checkedDocIds,
    required ChecklistFilter filter,
  }) {
    return switch (filter) {
      ChecklistFilter.all => items,
      ChecklistFilter.mandatory => items.where((d) => d.isMandatory).toList(),
      ChecklistFilter.conditional =>
        items.where((d) => d.isConditional).toList(),
      ChecklistFilter.optional => items.where((d) => d.isOptional).toList(),
      ChecklistFilter.missing =>
        items.where((d) => !checkedDocIds.contains(d.id)).toList(),
      ChecklistFilter.ready =>
        items.where((d) => checkedDocIds.contains(d.id)).toList(),
    };
  }

  static bool matchesSavedFilter({
    required SavedChecklistFilter filter,
    required ReadinessSummary summary,
    required ChecklistStatus status,
  }) {
    return switch (filter) {
      SavedChecklistFilter.all => true,
      SavedChecklistFilter.inProgress =>
        !summary.isReadyToApply && status != ChecklistStatus.submitted,
      SavedChecklistFilter.ready =>
        summary.isReadyToApply || status == ChecklistStatus.submitted,
    };
  }

  static ChecklistStatus deriveStatus({
    required ChecklistProgress progress,
    required ServiceScenario scenario,
  }) {
    if (progress.status == ChecklistStatus.submitted) {
      return ChecklistStatus.submitted;
    }
    final summary = calculate(
      scenario: scenario,
      checkedDocIds: progress.checkedDocIds,
    );
    return summary.isReadyToApply
        ? ChecklistStatus.ready
        : ChecklistStatus.inProgress;
  }
}
