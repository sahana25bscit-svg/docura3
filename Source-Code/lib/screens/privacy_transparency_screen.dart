import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/data/guidance_data.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/privacy_banner.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

/// Displays Docura's independent-app disclaimer, privacy statement,
/// minimal-permissions audit, and verified government source references.
class PrivacyTransparencyScreen extends StatelessWidget {
  const PrivacyTransparencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & Transparency')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          top: 8,
          bottom: AppSpacing.screenBottomInset,
        ),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PrivacyBanner(
                icon: Icons.gavel_rounded,
                color: AppColors.warning,
                title: 'Independent Application Disclaimer',
                message:
                    'Docura is an independent digital checklist and guidance app. '
                    'It is NOT affiliated with, endorsed by, sponsored by, or operated by '
                    'the Government of India, UIDAI, MEA, ECI, Income Tax Department, MoRTH, '
                    'NHA, or the Government of Tamil Nadu (TNeGA). Always submit applications '
                    'only on official .gov.in / .tn.gov.in portals or authorized centres.',
              ),
              const SizedBox(height: 20),
              const SectionHeader(
                title: 'Privacy Commitments',
                subtitle: 'Zero account • Zero cloud • Zero tracking',
              ),
              const SizedBox(height: 10),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Column(
                    children: [
                      _BulletRow(
                        icon: Icons.no_accounts_outlined,
                        color: AppColors.verified,
                        title: 'No Login Required',
                        subtitle: 'Use every feature immediately without phone OTP, email, or password.',
                      ),
                      Divider(height: 20),
                      _BulletRow(
                        icon: Icons.lock_outline_rounded,
                        color: AppColors.verified,
                        title: 'No Sensitive ID Collection',
                        subtitle: AppConstants.privacyNote,
                      ),
                      Divider(height: 20),
                      _BulletRow(
                        icon: Icons.cloud_off_rounded,
                        color: AppColors.verified,
                        title: '100% On-Device Storage',
                        subtitle:
                            'Checklists, wallet readiness, notes, bookmarks, and recent searches stay strictly on this phone inside SharedPreferences.',
                      ),
                      Divider(height: 20),
                      _BulletRow(
                        icon: Icons.analytics_outlined,
                        color: AppColors.verified,
                        title: 'No Analytics or Ads',
                        subtitle:
                            'Docura contains zero tracking SDKs, zero advertising libraries, and zero background data uploads.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(
                title: 'Android Permissions Audit',
                subtitle: 'No unnecessary device access requested',
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.verified_user_outlined,
                            color: AppColors.verified,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '0 sensitive runtime permissions',
                            style: textTheme.titleSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Docura does NOT request Camera, Microphone, Location, Contacts, SMS, Call Logs, Notifications, or External Storage permissions.',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(
                title: 'Verified Authoritative Sources',
                subtitle: 'Checked directly against official portals',
              ),
              const SizedBox(height: 10),
              ...GuidanceData.verifiedSources.map(
                (source) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      source.service,
                                      style: textTheme.titleSmall,
                                    ),
                                    Text(
                                      source.authority,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              StatusBadge(
                                label: 'Verified ${source.verifiedDate}',
                                color: AppColors.verified,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(source.notes, style: textTheme.bodySmall),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${source.portalUrl}\nHelpline: ${source.helpline}',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () async {
                                  await Clipboard.setData(
                                    ClipboardData(text: source.portalUrl),
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Copied ${source.portalUrl}',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                tooltip: 'Copy source URL',
                                icon: const Icon(Icons.copy_rounded, size: 18),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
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

class _BulletRow extends StatelessWidget {
  const _BulletRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(subtitle, style: textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
