import 'package:material_ui/material_ui.dart';

import '../core/data/service_catalog.dart';
import '../models/gov_service.dart';
import 'status_badge.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.service,
    required this.onTap,
    this.isBookmarked = false,
    this.onToggleBookmark,
    this.compact = false,
  });

  final GovService service;
  final VoidCallback onTap;
  final bool isBookmarked;
  final VoidCallback? onToggleBookmark;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final category = ServiceCatalog.categoryById(service.categoryId);
    final accent = category?.accentColor ?? Theme.of(context).colorScheme.primary;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(compact ? 14 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: compact ? 40 : 44,
                    height: compact ? 40 : 44,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      category?.icon ?? Icons.description_outlined,
                      color: accent,
                      size: compact ? 20 : 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.title,
                          style: compact
                              ? textTheme.titleSmall
                              : textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          service.issuingAuthority,
                          style: textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (onToggleBookmark != null)
                    IconButton(
                      onPressed: onToggleBookmark,
                      tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark service',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_outline_rounded,
                        color: isBookmarked
                            ? accent
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              if (!compact) ...[
                const SizedBox(height: 10),
                Text(
                  service.description,
                  style: textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatusBadge(
                    label:
                        '${service.scenarios.length} ${service.scenarios.length == 1 ? 'scenario' : 'scenarios'}',
                    color: accent,
                  ),
                  StatusBadge(
                    label: service.processingTime,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    icon: Icons.schedule_rounded,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
