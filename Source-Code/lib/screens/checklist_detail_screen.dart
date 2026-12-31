import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import '../models/checklist_progress.dart';
import '../models/document_item.dart';
import '../models/gov_service.dart';
import '../models/service_scenario.dart';
import '../providers/docura_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/privacy_guard.dart';
import '../utils/readiness_utils.dart';
import '../widgets/document_detail_sheet.dart';
import '../widgets/document_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_ring.dart';
import '../widgets/responsive_container.dart';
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

  Future<void> _editPreparationNote(ChecklistProgress progress) async {
    final textController =
        TextEditingController(text: progress.preparationNote);
    String? warning = PrivacyGuard.warningFor(textController.text);

    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('My Preparation Note'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Save reminders like appointment dates, photocopies needed, or which folder holds your papers. '
                  'Never enter Aadhaar, PAN, Passport numbers, OTPs, or passwords.',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: textController,
                  maxLines: 4,
                  onChanged: (value) {
                    setDialogState(() {
                      warning = PrivacyGuard.warningFor(value);
                    });
                  },
                  decoration: const InputDecoration(
                    hintText:
                        'e.g., Visit Taluk e-Sevai on Tuesday morning with 2 A4 copies',
                  ),
                ),
                if (warning != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.shield_outlined,
                          size: 16,
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            warning!,
                            style: Theme.of(ctx).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            if (progress.preparationNote.isNotEmpty)
              TextButton(
                onPressed: () => Navigator.pop(ctx, ''),
                child: const Text('Clear'),
              ),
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
      ),
    );
    textController.dispose();

    if (saved != null) {
      await widget.controller.saveChecklistNote(
        service: widget.service,
        scenario: widget.scenario,
        note: saved,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              saved.trim().isEmpty
                  ? 'Preparation note cleared.'
                  : 'Preparation note saved offline.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _renameChecklist(ChecklistProgress progress) async {
    final textController =
        TextEditingController(text: progress.customTitle ?? '');
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename checklist'),
        content: TextField(
          controller: textController,
          decoration: InputDecoration(
            hintText: widget.service.title,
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
        serviceId: widget.service.id,
        scenarioId: widget.scenario.id,
        customTitle: saved,
      );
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

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete saved checklist?'),
        content: const Text(
          'Remove this checklist and all saved notes from this device?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.deleteChecklist(
        widget.service.id,
        widget.scenario.id,
      );
      if (mounted) {
        Navigator.of(context).pop();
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
    final effectiveStatus = ReadinessUtils.deriveStatus(
      progress: progress,
      scenario: scenario,
    );
    final filtered = ReadinessUtils.filterDocuments(
      items: scenario.requirements,
      checkedDocIds: progress.checkedDocIds,
      filter: _filter,
    );

    final statusColor = switch (effectiveStatus) {
      ChecklistStatus.submitted => AppColors.info,
      ChecklistStatus.ready => AppColors.verified,
      ChecklistStatus.inProgress => AppColors.saffron,
    };

    final displayTitle = (progress.customTitle?.trim().isNotEmpty ?? false)
        ? progress.customTitle!.trim()
        : service.shortTitle;

    return Scaffold(
      appBar: AppBar(
        title: Text(displayTitle),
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
              if (value == 'rename') {
                await _renameChecklist(progress);
              } else if (value == 'sync') {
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
              } else if (value == 'delete') {
                await _confirmDelete();
              }
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: 'rename',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 10),
                    Text('Rename checklist'),
                  ],
                ),
              ),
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
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: AppColors.danger,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Delete checklist',
                      style: TextStyle(color: AppColors.danger),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          top: 6,
          bottom: AppSpacing.bottomBarClearance,
        ),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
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
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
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
                                      label: effectiveStatus ==
                                              ChecklistStatus.ready
                                          ? 'Ready'
                                          : effectiveStatus.label,
                                      color: statusColor,
                                      filled: summary.isReadyToApply ||
                                          progress.status ==
                                              ChecklistStatus.submitted,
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
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Mandatory Readiness',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          Text(
                            '${summary.mandatoryPercent}%',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: statusColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: LinearProgressIndicator(
                          value: summary.mandatoryRatio,
                          minHeight: 7,
                          backgroundColor: statusColor.withValues(alpha: 0.14),
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _editPreparationNote(progress),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            progress.preparationNote.isNotEmpty
                                ? Icons.sticky_note_2_rounded
                                : Icons.note_add_outlined,
                            color: Theme.of(context).colorScheme.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'My Preparation Note (Offline)',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                progress.preparationNote.isNotEmpty
                                    ? progress.preparationNote
                                    : 'Tap to add appointment reminders or folder notes. Never enter ID numbers or OTPs.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: ChecklistFilter.values.map((filter) {
                    final count = ReadinessUtils.filterDocuments(
                      items: scenario.requirements,
                      checkedDocIds: progress.checkedDocIds,
                      filter: filter,
                    ).length;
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
                              : widget.controller
                                  .walletStatusOf(doc.masterDocId),
                          onToggleChecked: () =>
                              widget.controller.toggleDocumentChecked(
                            service: service,
                            scenario: scenario,
                            docId: doc.id,
                          ),
                          onSaveNote: (note) =>
                              widget.controller.saveDocumentNote(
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
        ),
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
