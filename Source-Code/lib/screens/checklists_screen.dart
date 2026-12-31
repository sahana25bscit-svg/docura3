import 'package:material_ui/material_ui.dart';

import '../core/data/service_catalog.dart';
import '../core/enums.dart';
import '../providers/docura_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/checklist_summary_card.dart';
import '../widgets/empty_state.dart';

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
  ChecklistStatus? _statusFilter;

  Future<void> _confirmDelete(String serviceId, String scenarioId, String title) async {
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

  @override
  Widget build(BuildContext context) {
    final all = widget.controller.sortedChecklists;
    final filtered = _statusFilter == null
        ? all
        : all.where((c) => c.status == _statusFilter).toList();
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('My Checklists', style: textTheme.headlineMedium),
                const SizedBox(height: 2),
                Text(
                  'Track progress offline across all your applications',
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
                padding: const EdgeInsets.symmetric(horizontal: 18),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('All (${all.length})'),
                      selected: _statusFilter == null,
                      onSelected: (_) => setState(() => _statusFilter = null),
                    ),
                  ),
                  ...ChecklistStatus.values.map((status) {
                    final count = all.where((c) => c.status == status).length;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('${status.label} ($count)'),
                        selected: _statusFilter == status,
                        onSelected: (_) =>
                            setState(() => _statusFilter = status),
                      ),
                    );
                  }),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.checklist_rtl_rounded,
                    title: all.isEmpty
                        ? 'No saved checklists yet'
                        : 'No checklists in this filter',
                    message: all.isEmpty
                        ? 'Explore Indian government services and select a scenario to start tracking your documents.'
                        : 'Switch back to All to see your other saved checklists.',
                    actionLabel:
                        all.isEmpty ? 'Explore services' : 'Show all',
                    onAction: all.isEmpty
                        ? widget.onExploreServices
                        : () => setState(() => _statusFilter = null),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final progress = filtered[index];
                      final service =
                          ServiceCatalog.serviceById(progress.serviceId);
                      final scenario =
                          service?.scenarioById(progress.scenarioId);
                      if (service == null || scenario == null) {
                        return const SizedBox.shrink();
                      }
                      return ChecklistSummaryCard(
                        service: service,
                        scenario: scenario,
                        progress: progress,
                        summary: widget.controller.summaryFor(progress),
                        onTap: () =>
                            widget.onOpenChecklist(service.id, scenario.id),
                        onDelete: () => _confirmDelete(
                          service.id,
                          scenario.id,
                          '${service.shortTitle} — ${scenario.title}',
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
