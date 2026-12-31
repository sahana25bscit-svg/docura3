import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/checklist_progress.dart';
import '../models/gov_service.dart';
import '../models/service_scenario.dart';
import '../utils/export_formatter.dart';

class ExportSheet extends StatelessWidget {
  const ExportSheet({
    super.key,
    required this.service,
    required this.scenario,
    required this.progress,
  });

  final GovService service;
  final ServiceScenario scenario;
  final ChecklistProgress progress;

  static Future<void> show({
    required BuildContext context,
    required GovService service,
    required ServiceScenario scenario,
    required ChecklistProgress progress,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ExportSheet(
        service: service,
        scenario: scenario,
        progress: progress,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = ExportFormatter.buildChecklistText(
      service: service,
      scenario: scenario,
      progress: progress,
    );
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Checklist Summary', style: textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            'Copy this plain-text checklist to print, save, or send to a family member.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          Container(
            constraints: const BoxConstraints(maxHeight: 280),
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).dividerTheme.color ??
                    colors.outlineVariant,
              ),
            ),
            child: SingleChildScrollView(
              child: SelectableText(
                text,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: text));
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Checklist summary copied to clipboard.'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Copy Summary Text'),
            ),
          ),
        ],
      ),
    );
  }
}
