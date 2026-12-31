import 'package:material_ui/material_ui.dart';

import '../core/data/service_catalog.dart';
import '../core/enums.dart';
import '../models/checklist_progress.dart';
import '../providers/docura_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/readiness_utils.dart';
import '../widgets/checklist_summary_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_container.dart';

class ChecklistsScreen extends StatefulWidget {
  const ChecklistsScreen({
    super.key,
    required this.controller,
    required this.onExploreServices,
    required this.onOpenChecklist,
    required this.onOpenWallet,
  });

  final DocuraController controller;
  final VoidCallback onExploreServices;
  final void Function(String serviceId, String scenarioId) onOpenChecklist;
  final VoidCallback onOpenWallet;

  @override
  State<ChecklistsScreen> createState() => _ChecklistsScreenState();
}

class _ChecklistsScreenState extends State<ChecklistsScreen> {
  SavedChecklistFilter _filter = SavedChecklistFilter.all;

  Future<void> _renameChecklist(
    ChecklistProgress progress,
    String defaultTitle,
  ) async {
    final textController =
        TextEditingController(text: progress.customTitle ?? '');
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename saved checklist'),
        content: TextField(
          controller: textController,
          decoration: InputDecoration(
            hintText: defaultTitle,
            labelText: 'Custom label (leave blank for default)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, textController.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    textController.dispose();
    if (saved != null) {
      await widget.controller.renameChecklist(
        serviceId: progress.serviceId,
        scenarioId: progress.scenarioId,
        customTitle: saved,
      );
    }
  }

  Future<void> _confirmDelete(
    String serviceId,
    String scenarioId,
    String title,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove checklist?'),
        content: Text(
          'Delete saved progress and notes for "$title"? This only affects this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.controller.deleteChecklist(serviceId, scenarioId);
    }
  }

  int _countFor(SavedChecklistFilter filter, List<ChecklistProgress> all) {
    return all.where((progress) {
      final summary = widget.controller.summaryFor(progress);
      final status = widget.controller.effectiveStatusFor(progress);
      return ReadinessUtils.matchesSavedFilter(
        filter: filter,
        summary: summary,
        status: status,
      );
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.controller.sortedChecklists;
    final filtered = all.where((progress) {
      final summary = widget.controller.summaryFor(progress);
      final status = widget.controller.effectiveStatusFor(progress);
      return ReadinessUtils.matchesSavedFilter(
        filter: _filter,
        summary: summary,
        status: status,
      );
    }).toList();
    final textTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.sizeOf(context).width;

    return SafeArea(
      child: Column(
        children: [
          ResponsiveContainer(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.horizontalPadding(screenWidth).left,
              14,
              AppSpacing.horizontalPadding(screenWidth).right,
              10,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('My Checklists', style: textTheme.headlineMedium),
                const SizedBox(height: 2),
                Text(
                  'Track progress offline — Ready is calculated from mandatory documents',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Card(
                  clipBehavior: Clip.antiAlias,
                  color: AppColors.verified.withValues(
                    alpha: Theme.of(context).brightness == Brightness.dark
                        ? 0.16
                        : 0.08,
                  ),
                  child: InkWell(
                    onTap: widget.onOpenWallet,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.verified.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_outlined,
                              color: AppColors.verified,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'My Document Wallet',
                                  style: textTheme.titleSmall,
                                ),
                                Text(
                                  '${widget.controller.walletHaveCount} of ${ServiceCatalog.masterDocuments.length} master proofs marked ready',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (all.isNotEmpty)
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: AppSpacing.horizontalPadding(screenWidth),
                children: SavedChecklistFilter.values.map((filter) {
                  final count = _countFor(filter, all);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('${filter.label} ($count)'),
                      selected: _filter == filter,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.checklist_rtl_rounded,
                    title: all.isEmpty
                        ? 'No saved checklists yet'
                        : 'No ${_filter.label.toLowerCase()} checklists',
                    message: all.isEmpty
                        ? 'Explore Indian government services and select a scenario to start tracking your documents.'
                        : _filter == SavedChecklistFilter.ready
                            ? 'Check off all mandatory documents in any checklist to mark it Ready.'
                            : 'Switch back to All to view your other saved checklists.',
                    actionLabel: all.isEmpty ? 'Explore services' : 'Show all',
                    onAction: all.isEmpty
                        ? widget.onExploreServices
                        : () => setState(
                              () => _filter = SavedChecklistFilter.all,
                            ),
                  )
                : ResponsiveContainer(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.horizontalPadding(screenWidth).left,
                      6,
                      AppSpacing.horizontalPadding(screenWidth).right,
                      24,
                    ),
                    child: ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final progress = filtered[index];
                        final resolved = ServiceCatalog.resolveTarget(
                          progress.serviceId,
                          progress.scenarioId,
                        );
                        if (resolved == null) {
                          return Card(
                            child: ListTile(
                              leading: const Icon(
                                Icons.warning_amber_rounded,
                                color: AppColors.warning,
                              ),
                              title: Text(
                                progress.customTitle ?? 'Unavailable service',
                              ),
                              subtitle: const Text(
                                'This saved entry references an old service or scenario ID.',
                              ),
                              trailing: TextButton(
                                onPressed: () => _confirmDelete(
                                  progress.serviceId,
                                  progress.scenarioId,
                                  progress.customTitle ?? 'Unavailable service',
                                ),
                                child: const Text('Remove'),
                              ),
                            ),
                          );
                        }
                        final service = resolved.service;
                        final scenario = resolved.scenario;
                        return ChecklistSummaryCard(
                          service: service,
                          scenario: scenario,
                          progress: progress,
                          summary: widget.controller.summaryFor(progress),
                          displayStatus:
                              widget.controller.effectiveStatusFor(progress),
                          onTap: () => widget.onOpenChecklist(
                            service.id,
                            scenario.id,
                          ),
                          onEdit: () =>
                              _renameChecklist(progress, service.title),
                          onDelete: () => _confirmDelete(
                            service.id,
                            scenario.id,
                            progress.customTitle ??
                                '${service.shortTitle} — ${scenario.title}',
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
