import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import '../models/checklist_progress.dart';
import '../models/gov_service.dart';
import '../models/service_scenario.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../utils/readiness_utils.dart';
import 'progress_ring.dart';
import 'status_badge.dart';

class ChecklistSummaryCard extends StatelessWidget {
  const ChecklistSummaryCard({
    super.key,
    required this.service,
    required this.scenario,
    required this.progress,
    required this.summary,
    required this.onTap,
    this.onEdit,
    this.onDelete,
    this.displayStatus,
  });

  final GovService service;
  final ServiceScenario scenario;
  final ChecklistProgress progress;
  final ReadinessSummary summary;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final ChecklistStatus? displayStatus;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final effectiveStatus = displayStatus ??
        ReadinessUtils.deriveStatus(progress: progress, scenario: scenario);

    final statusColor = switch (effectiveStatus) {
      ChecklistStatus.submitted => AppColors.info,
      ChecklistStatus.ready => AppColors.verified,
      ChecklistStatus.inProgress => AppColors.saffron,
    };

    final title = (progress.customTitle?.trim().isNotEmpty ?? false)
        ? progress.customTitle!.trim()
        : service.title;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ProgressRing(
                progress: summary.overallRatio,
                size: 56,
                strokeWidth: 6,
                activeColor: statusColor,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${service.shortTitle} • ${scenario.title}',
                      style: textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: summary.mandatoryRatio,
                        minHeight: 5,
                        backgroundColor: statusColor.withValues(alpha: 0.14),
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusBadge(
                          label: effectiveStatus == ChecklistStatus.ready
                              ? 'Ready'
                              : effectiveStatus.label,
                          color: statusColor,
                        ),
                        Text(
                          '${summary.mandatoryChecked}/${summary.mandatoryTotal} mandatory',
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '• ${AppFormatters.relativeTime(progress.updatedAt)}',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (onEdit != null || onDelete != null)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onEdit != null)
                      IconButton(
                        onPressed: onEdit,
                        tooltip: 'Rename saved checklist',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.edit_outlined,
                          color: colors.onSurfaceVariant,
                          size: 19,
                        ),
                      ),
                    if (onDelete != null)
                      IconButton(
                        onPressed: onDelete,
                        tooltip: 'Remove saved checklist',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: colors.onSurfaceVariant,
                          size: 19,
                        ),
                      ),
                  ],
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
