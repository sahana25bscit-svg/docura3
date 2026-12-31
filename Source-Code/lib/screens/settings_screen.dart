import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/enums.dart';
import '../providers/docura_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import '../widgets/privacy_banner.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final DocuraController controller;

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all saved data?'),
        content: const Text(
          'This removes all saved checklists, notes, Wallet statuses, bookmarks, and preferences on this device. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear data'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.clearAllData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All local Docura data cleared.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Accessibility')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 8, bottom: 28),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          const SectionHeader(
            title: 'Appearance',
            subtitle: 'Choose a comfortable theme',
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Theme mode', style: textTheme.titleSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: AppThemePreference.values.map((pref) {
                      return ChoiceChip(
                        label: Text(pref.label),
                        selected: settings.themePreference == pref,
                        onSelected: (_) => controller.updateSettings(
                          settings.copyWith(themePreference: pref),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(
            title: 'Accessibility',
            subtitle: 'Designed for easy reading by every citizen',
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Text size', style: textTheme.titleSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _ScaleChip(
                        label: 'Normal',
                        scale: AppConstants.scaleNormal,
                        current: settings.textScale,
                        onTap: () => controller.updateSettings(
                          settings.copyWith(textScale: AppConstants.scaleNormal),
                        ),
                      ),
                      _ScaleChip(
                        label: 'Large',
                        scale: AppConstants.scaleLarge,
                        current: settings.textScale,
                        onTap: () => controller.updateSettings(
                          settings.copyWith(textScale: AppConstants.scaleLarge),
                        ),
                      ),
                      _ScaleChip(
                        label: 'Extra Large',
                        scale: AppConstants.scaleExtraLarge,
                        current: settings.textScale,
                        onTap: () => controller.updateSettings(
                          settings.copyWith(
                            textScale: AppConstants.scaleExtraLarge,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Simple Mode Hints', style: textTheme.titleSmall),
                    subtitle: const Text(
                      'Show plain-language tips under checklist documents',
                    ),
                    value: settings.simpleMode,
                    onChanged: (value) => controller.updateSettings(
                      settings.copyWith(simpleMode: value),
                    ),
                  ),
                  const Divider(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'High-Contrast Borders',
                      style: textTheme.titleSmall,
                    ),
                    subtitle: const Text(
                      'Stronger card and button outlines for better clarity',
                    ),
                    value: settings.highContrast,
                    onChanged: (value) => controller.updateSettings(
                      settings.copyWith(highContrast: value),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(
            title: 'Local Data & Privacy',
            subtitle: 'Everything stays strictly on this phone',
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.verified_user_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: const Text('Privacy, Sources & Disclaimer'),
                  subtitle: const Text(
                    'Independent app statement, permissions & verified links',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => AppRoutes.openPrivacy(context),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(
                    Icons.delete_forever_outlined,
                    color: AppColors.danger,
                  ),
                  title: const Text('Clear all saved data'),
                  subtitle: const Text('Reset checklists, Wallet, notes & bookmarks'),
                  onTap: () => _confirmClearAll(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const PrivacyBanner(
            title: 'No Login • No Cloud • No Tracking',
            message: AppConstants.privacyNote,
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${AppConstants.appName} v${AppConstants.appVersion}',
                    style: textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppConstants.offlineDisclaimer,
                    style: textTheme.bodySmall,
                  ),
                ],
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

class _ScaleChip extends StatelessWidget {
  const _ScaleChip({
    required this.label,
    required this.scale,
    required this.current,
    required this.onTap,
  });

  final String label;
  final double scale;
  final double current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selected = (current - scale).abs() < 0.02;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
