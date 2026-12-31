import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/data/service_catalog.dart';
import '../core/enums.dart';
import '../models/gov_service.dart';
import '../models/service_scenario.dart';
import '../providers/docura_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/readiness_utils.dart';
import '../widgets/privacy_banner.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

class ServiceDetailScreen extends StatefulWidget {
  const ServiceDetailScreen({
    super.key,
    required this.service,
    required this.controller,
    required this.onStartChecklist,
    required this.onOpenNextSteps,
  });

  final GovService service;
  final DocuraController controller;
  final void Function(GovService service, ServiceScenario scenario)
      onStartChecklist;
  final void Function(GovService service, ServiceScenario scenario)
      onOpenNextSteps;

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  late String _selectedScenarioId;
  ScenarioType? _scenarioTypeFilter;

  @override
  void initState() {
    super.initState();
    _selectedScenarioId = widget.service.scenarios.first.id;
  }

  List<ServiceScenario> get _visibleScenarios {
    if (_scenarioTypeFilter == null) return widget.service.scenarios;
    return widget.service.scenarios
        .where((s) => s.scenarioType == _scenarioTypeFilter)
        .toList();
  }

  ServiceScenario get _selectedScenario {
    final visible = _visibleScenarios;
    for (final s in visible) {
      if (s.id == _selectedScenarioId) return s;
    }
    return visible.isNotEmpty ? visible.first : widget.service.scenarios.first;
  }

  Color _typeColor(ScenarioType type) => switch (type) {
        ScenarioType.newApplication => AppColors.primary,
        ScenarioType.correction => AppColors.saffron,
        ScenarioType.renewal => AppColors.info,
        ScenarioType.replacement => AppColors.catCivic,
      };

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final category = ServiceCatalog.categoryById(service.categoryId);
    final accent = category?.accentColor ?? Theme.of(context).colorScheme.primary;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final visibleScenarios = _visibleScenarios;
    final scenarioTypes = service.availableScenarioTypes.toList();
    final scenario = _selectedScenario;
    final existing = widget.controller.getChecklist(service.id, scenario.id);
    final isBookmarked = widget.controller.isBookmarked(service.id);
    final readiness = ReadinessUtils.calculate(
      scenario: scenario,
      checkedDocIds: existing?.checkedDocIds ?? const {},
      walletStatus: widget.controller.walletStatusMap,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(service.shortTitle),
        actions: [
          IconButton(
            onPressed: () async {
              await widget.controller.toggleBookmark(service.id);
              if (mounted) setState(() {});
            },
            tooltip: isBookmarked ? 'Remove bookmark' : 'Save service',
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_outline_rounded,
            ),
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
              // Overview Card (Description, Eligibility, Modes, Metadata)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              category?.icon ?? Icons.description_outlined,
                              color: accent,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  service.title,
                                  style: textTheme.headlineSmall,
                                ),
                                Text(
                                  service.issuingAuthority,
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(service.description, style: textTheme.bodyLarge),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: service.availableModes
                            .map(
                              (mode) => StatusBadge(
                                label: mode.label,
                                color: accent,
                                icon: mode == ApplicationMode.online
                                    ? Icons.language_rounded
                                    : mode == ApplicationMode.offline
                                        ? Icons.apartment_rounded
                                        : Icons.swap_horiz_rounded,
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.how_to_reg_outlined,
                              size: 18,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Eligibility',
                                    style: textTheme.labelMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    service.eligibility,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _MetaPill(
                            icon: Icons.schedule_rounded,
                            label: 'Time (Verify)',
                            value: service.processingTime,
                          ),
                          _MetaPill(
                            icon: Icons.currency_rupee_rounded,
                            label: 'Fee (Verify)',
                            value: service.feeRange,
                          ),
                          _MetaPill(
                            icon: Icons.verified_outlined,
                            label: 'Validity',
                            value: service.validity,
                          ),
                          _MetaPill(
                            icon: Icons.support_agent_rounded,
                            label: 'Helpline',
                            value: service.helpline,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // Official Portal Link Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.info.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.public_rounded,
                          color: AppColors.info,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Official Portal Link',
                              style: textTheme.labelSmall,
                            ),
                            Text(
                              service.portalName,
                              style: textTheme.titleSmall?.copyWith(
                                color: AppColors.info,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: service.officialPortalUrl),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Copied portal link: ${service.officialPortalUrl}',
                                ),
                              ),
                            );
                          }
                        },
                        tooltip: 'Copy official portal link',
                        icon: const Icon(Icons.copy_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              PrivacyBanner(
                icon: Icons.fact_check_outlined,
                color: AppColors.warning,
                title: 'Verification Required',
                message: service.verificationNote,
              ),
              const SizedBox(height: 22),
              const SectionHeader(
                title: 'Select Application Scenario',
                subtitle: 'Choose new application, correction, renewal, or replacement',
              ),
              if (scenarioTypes.length > 1) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: const Text('All Types'),
                          selected: _scenarioTypeFilter == null,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) =>
                              setState(() => _scenarioTypeFilter = null),
                        ),
                      ),
                      ...scenarioTypes.map(
                        (type) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(type.label),
                            selected: _scenarioTypeFilter == type,
                            visualDensity: VisualDensity.compact,
                            onSelected: (_) => setState(() {
                              _scenarioTypeFilter =
                                  _scenarioTypeFilter == type ? null : type;
                              final nextList = _visibleScenarios;
                              if (nextList.isNotEmpty) {
                                _selectedScenarioId = nextList.first.id;
                              }
                            }),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              ...visibleScenarios.map((sc) {
                final isSelected = sc.id == scenario.id;
                final saved = widget.controller.getChecklist(service.id, sc.id);
                final scReadiness = ReadinessUtils.calculate(
                  scenario: sc,
                  checkedDocIds: saved?.checkedDocIds ?? const {},
                  walletStatus: widget.controller.walletStatusMap,
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    color: isSelected
                        ? colors.primary.withValues(alpha: 0.08)
                        : null,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => setState(() => _selectedScenarioId = sc.id),
                      child: Container(
                        decoration: BoxDecoration(
                          border: isSelected
                              ? Border.all(color: colors.primary, width: 1.6)
                              : null,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusCard),
                        ),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  isSelected
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_off_rounded,
                                  color: isSelected
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    sc.title,
                                    style: textTheme.titleMedium,
                                  ),
                                ),
                                StatusBadge(
                                  label: sc.mode.label,
                                  color: accent,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.only(left: 30),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(sc.summary, style: textTheme.bodyMedium),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      StatusBadge(
                                        label: sc.scenarioType.label,
                                        color: _typeColor(sc.scenarioType),
                                      ),
                                      StatusBadge(
                                        label: '${sc.mandatoryCount} mandatory',
                                        color: AppColors.danger,
                                      ),
                                      if (sc.conditionalCount > 0)
                                        StatusBadge(
                                          label:
                                              '${sc.conditionalCount} conditional',
                                          color: AppColors.warning,
                                        ),
                                      if (sc.optionalOnlyCount > 0)
                                        StatusBadge(
                                          label:
                                              '${sc.optionalOnlyCount} optional',
                                          color: AppColors.info,
                                        ),
                                      if (scReadiness.walletMatchedCount > 0)
                                        StatusBadge(
                                          label:
                                              '${scReadiness.walletMatchedCount} in wallet',
                                          color: AppColors.verified,
                                          icon: Icons
                                              .account_balance_wallet_outlined,
                                        ),
                                      if (saved != null)
                                        StatusBadge(
                                          label:
                                              '${scReadiness.mandatoryPercent}% mandatory done',
                                          color: AppColors.saffron,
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
                  ),
                );
              }),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selected: ${scenario.title}',
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Fee (indicative — verify): ${scenario.feeNote}',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Timeline (indicative — verify): ${scenario.timelineNote}',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () =>
                            widget.onOpenNextSteps(service, scenario),
                        icon: const Icon(Icons.alt_route_rounded, size: 18),
                        label: Text(
                          'Preview ${scenario.nextSteps.length} next steps & common mistakes',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (readiness.walletMatchedCount > 0 && existing == null) ...[
                const SizedBox(height: 14),
                PrivacyBanner(
                  icon: Icons.account_balance_wallet_outlined,
                  color: AppColors.verified,
                  title: 'Wallet Match Found',
                  message:
                      '${readiness.walletMatchedCount} document(s) in this scenario are already marked "Have It" in your Wallet and will be pre-checked when you start.',
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).dividerTheme.color ??
                    colors.outlineVariant,
              ),
            ),
          ),
          child: FilledButton.icon(
            onPressed: () => widget.onStartChecklist(service, scenario),
            icon: Icon(
              existing != null
                  ? Icons.play_arrow_rounded
                  : Icons.checklist_rounded,
            ),
            label: Text(
              existing != null
                  ? 'Continue Checklist (${existing.status == ChecklistStatus.submitted ? 'Submitted' : '${readiness.overallPercent}%'})'
                  : 'Open Document Checklist (${scenario.requirements.length})',
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 130),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colors.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: textTheme.labelSmall),
                Text(
                  value,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
