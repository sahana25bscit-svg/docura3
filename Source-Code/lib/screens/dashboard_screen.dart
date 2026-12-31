import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/data/service_catalog.dart';
import '../models/gov_service.dart';
import '../providers/docura_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/checklist_summary_card.dart';
import '../widgets/privacy_banner.dart';
import '../widgets/section_header.dart';
import '../widgets/service_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onExploreServices,
    required this.onOpenChecklists,
    required this.onOpenSearch,
    required this.onOpenWallet,
    required this.onOpenSettings,
    required this.onOpenService,
    required this.onOpenChecklist,
  });

  final DocuraController controller;
  final VoidCallback onExploreServices;
  final VoidCallback onOpenChecklists;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenWallet;
  final VoidCallback onOpenSettings;
  final void Function(GovService service) onOpenService;
  final void Function(String serviceId, String scenarioId) onOpenChecklist;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final recent = controller.sortedChecklists.take(3).toList();
    final popular = ServiceCatalog.popularServices;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.fact_check_outlined,
                            color: colors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppConstants.appName,
                          style: textTheme.headlineMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppConstants.appTagline,
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onOpenSettings,
                tooltip: 'Accessibility and settings',
                icon: const Icon(Icons.tune_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: onOpenSearch,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Theme.of(context).dividerTheme.color ?? colors.outlineVariant,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: colors.onSurfaceVariant),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Search Passport, PAN, Aadhaar, birth proof...',
                      style: textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.verified.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'OFFLINE',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.verified,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          _HeroReadinessCard(
            activeCount: controller.checklists.length,
            readyDocsCount: controller.totalReadyDocuments,
            walletCount: controller.walletHaveCount,
            onExploreServices: onExploreServices,
            onOpenWallet: onOpenWallet,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _QuickStatCard(
                  icon: Icons.folder_copy_outlined,
                  label: 'Services',
                  value: '${ServiceCatalog.services.length}',
                  subtitle: '${ServiceCatalog.totalScenarios} scenarios',
                  color: AppColors.catIdentity,
                  onTap: onExploreServices,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickStatCard(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'My Wallet',
                  value:
                      '${controller.walletHaveCount}/${ServiceCatalog.masterDocuments.length}',
                  subtitle: 'master docs ready',
                  color: AppColors.verified,
                  onTap: onOpenWallet,
                ),
              ),
            ],
          ),
          if (recent.isNotEmpty) ...[
            const SizedBox(height: 24),
            SectionHeader(
              title: 'Continue Your Checklists',
              subtitle: 'Saved locally on this device',
              actionLabel: 'View all',
              onAction: onOpenChecklists,
            ),
            const SizedBox(height: 10),
            ...recent.map((progress) {
              final service = ServiceCatalog.serviceById(progress.serviceId);
              final scenario = service?.scenarioById(progress.scenarioId);
              if (service == null || scenario == null) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ChecklistSummaryCard(
                  service: service,
                  scenario: scenario,
                  progress: progress,
                  summary: controller.summaryFor(progress),
                  onTap: () => onOpenChecklist(service.id, scenario.id),
                ),
              );
            }),
          ],
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Popular Government Services',
            subtitle: 'Tap any service to pick your scenario',
            actionLabel: 'See all',
            onAction: onExploreServices,
          ),
          const SizedBox(height: 10),
          ...popular.map(
            (service) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ServiceCard(
                service: service,
                compact: true,
                isBookmarked: controller.isBookmarked(service.id),
                onToggleBookmark: () => controller.toggleBookmark(service.id),
                onTap: () => onOpenService(service),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const PrivacyBanner(
            title: 'Offline & Private by Design',
            message: AppConstants.privacyNote,
          ),
        ],
      ),
    );
  }
}

class _HeroReadinessCard extends StatelessWidget {
  const _HeroReadinessCard({
    required this.activeCount,
    required this.readyDocsCount,
    required this.walletCount,
    required this.onExploreServices,
    required this.onOpenWallet,
  });

  final int activeCount;
  final int readyDocsCount;
  final int walletCount;
  final VoidCallback onExploreServices;
  final VoidCallback onOpenWallet;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF0E7483)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.offline_pin_outlined, color: Colors.white70, size: 16),
              SizedBox(width: 6),
              Text(
                'READY BEFORE YOU VISIT',
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
                  letterSpacing: 0.7,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Know every required document before you apply.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            activeCount == 0
                ? 'Choose a service to create your first offline document checklist.'
                : '$activeCount active ${activeCount == 1 ? 'checklist' : 'checklists'} • $readyDocsCount documents checked • $walletCount wallet proofs ready.',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13.5,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: onExploreServices,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                ),
                icon: const Icon(Icons.explore_outlined, size: 18),
                label: const Text('Explore services'),
              ),
              OutlinedButton.icon(
                onPressed: onOpenWallet,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                ),
                icon: const Icon(Icons.account_balance_wallet_outlined, size: 18),
                label: const Text('My wallet'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickStatCard extends StatelessWidget {
  const _QuickStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 20),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      style: textTheme.labelMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(value, style: textTheme.headlineMedium),
              Text(subtitle, style: textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
