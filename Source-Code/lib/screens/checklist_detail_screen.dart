import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import '../models/checklist_progress.dart';
import '../models/document_item.dart';
import '../models/gov_service.dart';
import '../models/service_scenario.dart';
import '../providers/docura_controller.dart';
import '../theme/app_colors.dart';
import '../utils/readiness_utils.dart';
import '../widgets/document_detail_sheet.dart';
import '../widgets/document_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_ring.dart';
import '../widgets/status_badge.dart';

class ChecklistDetailScreen extends StatefulWidget {
  const ChecklistDetailScreen({
    super.key,
    required this.service,
    required this.scenario,
    required this.controller,
    required this.onOpenNextSteps,
    this.onShowExport,
    this.onShowDocumentDetail,
  });

  final GovService service;
  final ServiceScenario scenario;
  final DocuraController controller;
  final VoidCallback onOpenNextSteps;
  final void Function(ChecklistProgress progress)? onShowExport;
  final void Function(DocumentItem doc, ChecklistProgress progress)?
      onShowDocumentDetail;

  @override
  State<ChecklistDetailScreen> createState() => _ChecklistDetailScreenState();
}

class _ChecklistDetailScreenState extends State<ChecklistDetailScreen> {
  ChecklistFilter _filter = ChecklistFilter.all;
  bool _initializing = true;

  @override
  void initState() {
    super.initState();
    final existing = widget.controller.getChecklist(
      widget.service.id,
      widget.scenario.id,
    );
    if (existing != null) {
      _initializing = false;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ensureStarted();
      });
    }
  }

  Future<void> _ensureStarted() async {
    await widget.controller.startOrGetChecklist(
      service: widget.service,
      scenario: widget.scenario,
    );
    if (mounted) {
      setState(() => _initializing = false);
    }
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset checklist progress?'),
        content: const Text(
          'This will clear all checkmarks and personal notes for this scenario.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.resetChecklist(
        service: widget.service,
        scenario: widget.scenario,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Checklist reset.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final scenario = widget.scenario;
    final progress = widget.controller.getChecklist(service.id, scenario.id);

    if (_initializing || progress == null) {
      return Scaffold(
        appBar: AppBar(title: Text(service.shortTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final summary = ReadinessUtils.calculate(
      scenario: scenario,
      checkedDocIds: progress.checkedDocIds,
      walletStatus: widget.controller.walletStatusMap,
    );
    final filtered = ReadinessUtils.filterDocuments(
      items: scenario.requirements,
      checkedDocIds: progress.checkedDocIds,
      filter: _filter,
    );

    final statusColor = switch (progress.status) {
      ChecklistStatus.submitted => AppColors.info,
      ChecklistStatus.ready => AppColors.verified,
      ChecklistStatus.inProgress => AppColors.saffron,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(service.shortTitle),
        actions: [
          if (widget.onShowExport != null)
            IconButton(
              onPressed: () => widget.onShowExport!(progress),
              tooltip: 'Share or copy checklist summary',
              icon: const Icon(Icons.share_outlined),
            ),
          PopupMenuButton<String>(
            tooltip: 'More actions',
            onSelected: (value) async {
              if (value == 'sync') {
                final added = await widget.controller.syncChecklistWithWallet(
                  service: service,
                  scenario: scenario,
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      added == 0
                          ? 'All wallet matches are already checked.'
                          : 'Synced $added document(s) from My Wallet.',
                    ),
                  ),
                );
              } else if (value == 'submitted') {
                final next = progress.status == ChecklistStatus.submitted
                    ? ChecklistStatus.inProgress
                    : ChecklistStatus.submitted;
                await widget.controller.setChecklistStatus(
                  service: service,
                  scenario: scenario,
                  status: next,
                );
              } else if (value == 'reset') {
                await _confirmReset();
              }
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: 'sync',
                child: Row(
                  children: [
                    Icon(Icons.sync_rounded, size: 18),
                    SizedBox(width: 10),
                    Text('Sync from Wallet'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'submitted',
                child: Row(
                  children: [
                    Icon(
                      progress.status == ChecklistStatus.submitted
                          ? Icons.undo_rounded
                          : Icons.task_alt_rounded,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      progress.status == ChecklistStatus.submitted
                          ? 'Reopen checklist'
                          : 'Mark as submitted',
                    ),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'reset',
                child: Row(
                  children: [
                    Icon(Icons.restart_alt_rounded, size: 18),
                    SizedBox(width: 10),
                    Text('Reset progress'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 108),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  ProgressRing(
                    progress: summary.overallRatio,
                    size: 72,
                    strokeWidth: 7,
                    activeColor: statusColor,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scenario.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          summary.isReadyToApply
                              ? 'All mandatory documents are ready!'
                              : '${summary.missingMandatory} mandatory ${summary.missingMandatory == 1 ? 'document' : 'documents'} remaining',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            StatusBadge(
                              label: progress.status.label,
                              color: statusColor,
                              filled: summary.isReadyToApply ||
                                  progress.status == ChecklistStatus.submitted,
                            ),
                            StatusBadge(
                              label:
                                  '${summary.mandatoryChecked}/${summary.mandatoryTotal} mandatory',
                              color: AppColors.danger,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: ChecklistFilter.values.map((filter) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter.label),
                    selected: _filter == filter,
                    onSelected: (_) => setState(() => _filter = filter),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            EmptyState(
              icon: Icons.check_circle_outline_rounded,
              title: 'Nothing in this filter',
              message: _filter == ChecklistFilter.missing
                  ? 'Great job! Every document in this scenario is checked off.'
                  : 'Switch back to All to see every document.',
              actionLabel: 'Show all',
              onAction: () => setState(() => _filter = ChecklistFilter.all),
            )
          else
            ...filtered.map(
              (doc) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DocumentTile(
                  document: doc,
                  isChecked: progress.checkedDocIds.contains(doc.id),
                  walletStatus: doc.masterDocId == null
                      ? null
                      : widget.controller.walletStatusOf(doc.masterDocId),
                  note: progress.docNotes[doc.id],
                  simpleMode: widget.controller.settings.simpleMode,
                  onToggle: () => widget.controller.toggleDocumentChecked(
                    service: service,
                    scenario: scenario,
                    docId: doc.id,
                  ),
                  onTapDetails: () {
                    if (widget.onShowDocumentDetail != null) {
                      widget.onShowDocumentDetail!(doc, progress);
                      return;
                    }
                    DocumentDetailSheet.show(
                      context: context,
                      document: doc,
                      isChecked: progress.checkedDocIds.contains(doc.id),
                      initialNote: progress.docNotes[doc.id] ?? '',
                      walletStatus: doc.masterDocId == null
                          ? null
                          : widget.controller.walletStatusOf(doc.masterDocId),
                      onToggleChecked: () =>
                          widget.controller.toggleDocumentChecked(
                        service: service,
                        scenario: scenario,
                        docId: doc.id,
                      ),
                      onSaveNote: (note) => widget.controller.saveDocumentNote(
                        service: service,
                        scenario: scenario,
                        docId: doc.id,
                        note: note,
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).dividerTheme.color ??
                    Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: widget.onOpenNextSteps,
                  icon: const Icon(Icons.alt_route_rounded),
                  label: Text(
                    summary.isReadyToApply
                        ? 'Ready — View Next Steps'
                        : 'View Next Steps (${scenario.nextSteps.length})',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
