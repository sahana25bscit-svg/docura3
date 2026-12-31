import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/gov_service.dart';
import '../models/service_scenario.dart';
import '../providers/docura_controller.dart';
import '../theme/app_colors.dart';
import '../utils/readiness_utils.dart';
import '../widgets/privacy_banner.dart';
import '../widgets/section_header.dart';
import '../widgets/step_timeline.dart';

class NextStepsScreen extends StatelessWidget {
  const NextStepsScreen({
    super.key,
    required this.service,
    required this.scenario,
    required this.controller,
  });

  final GovService service;
  final ServiceScenario scenario;
  final DocuraController controller;

  @override
  Widget build(BuildContext context) {
    final progress = controller.getChecklist(service.id, scenario.id);
    final summary = ReadinessUtils.calculate(
      scenario: scenario,
      checkedDocIds: progress?.checkedDocIds ?? const {},
      walletStatus: controller.walletStatusMap,
    );
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Next Steps Guide')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(service.title, style: textTheme.headlineSmall),
                  const SizedBox(height: 2),
                  Text(scenario.title, style: textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  PrivacyBanner(
                    icon: summary.isReadyToApply
                        ? Icons.check_circle_outline_rounded
                        : Icons.pending_actions_rounded,
                    color: summary.isReadyToApply
                        ? AppColors.verified
                        : AppColors.warning,
                    title: summary.isReadyToApply
                        ? 'You are ready to apply!'
                        : '${summary.missingMandatory} mandatory item(s) still pending',
                    message: summary.isReadyToApply
                        ? 'All mandatory documents are checked off. Review the steps below before submitting.'
                        : 'Finish checking mandatory documents before booking an appointment or paying portal fees.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'Step-by-Step Process',
            subtitle: 'Follow these steps in order',
          ),
          const SizedBox(height: 12),
          StepTimeline(steps: scenario.nextSteps),
          if (scenario.commonMistakes.isNotEmpty) ...[
            const SizedBox(height: 22),
            const SectionHeader(
              title: 'Common Rejection Mistakes',
              subtitle: 'Double-check these before submitting',
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: scenario.commonMistakes
                      .map(
                        (mistake) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                color: AppColors.warning,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(mistake, style: textTheme.bodyLarge),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],
          const SizedBox(height: 22),
          const SectionHeader(title: 'Official Portal & Helpline'),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _CopyRow(
                    icon: Icons.public_rounded,
                    label: 'Official Portal',
                    value: service.portalName,
                    colors: colors,
                  ),
                  const Divider(height: 18),
                  _CopyRow(
                    icon: Icons.call_outlined,
                    label: 'Helpline',
                    value: service.helpline,
                    colors: colors,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.colors,
  });

  final IconData icon;
  final String label;
  final String value;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: colors.primary, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelSmall),
              Text(
                value,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: value));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Copied $label: $value')),
              );
            }
          },
          tooltip: 'Copy $label',
          icon: const Icon(Icons.copy_rounded, size: 18),
        ),
      ],
    );
  }
}
