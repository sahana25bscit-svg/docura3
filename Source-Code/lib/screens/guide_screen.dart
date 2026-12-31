import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/data/guidance_data.dart';
import '../models/guide_article.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/privacy_banner.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({
    super.key,
    required this.onOpenArticle,
    required this.onOpenGlossary,
    required this.onOpenPrivacy,
    required this.onOpenSettings,
    required this.onOpenWallet,
  });

  final void Function(GuideArticle article) onOpenArticle;
  final VoidCallback onOpenGlossary;
  final VoidCallback onOpenPrivacy;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenWallet;

  IconData _iconFor(String key) => switch (key) {
        'photo' => Icons.photo_camera_outlined,
        'warning' => Icons.warning_amber_rounded,
        'check' => Icons.draw_outlined,
        'shield' => Icons.verified_user_outlined,
        'folder' => Icons.folder_open_outlined,
        _ => Icons.menu_book_outlined,
      };

  Color _colorFor(String key) => switch (key) {
        'photo' => AppColors.info,
        'warning' => AppColors.warning,
        'check' => AppColors.verified,
        'shield' => AppColors.primary,
        'folder' => AppColors.saffron,
        _ => AppColors.primary,
      };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(
          top: 14,
          bottom: AppSpacing.screenBottomInset,
        ),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Guide & Info', style: textTheme.headlineMedium),
                        const SizedBox(height: 2),
                        Text(
                          'Glossary, preparation standards, helplines & verified sources',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onOpenSettings,
                    tooltip: 'Open settings',
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Quick access to Document Glossary & Verified Sources/Privacy
              Row(
                children: [
                  Expanded(
                    child: _GuideQuickTile(
                      icon: Icons.spellcheck_rounded,
                      color: AppColors.catCivic,
                      title: 'Document Glossary',
                      subtitle: '${GuidanceData.glossaryTerms.length} simple terms',
                      onTap: onOpenGlossary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _GuideQuickTile(
                      icon: Icons.verified_user_outlined,
                      color: AppColors.verified,
                      title: 'Sources & Privacy',
                      subtitle: '${GuidanceData.verifiedSources.length} verified portals',
                      onTap: onOpenPrivacy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const SectionHeader(
                title: 'Preparation Guides',
                subtitle: 'Tap any article to read offline',
              ),
              const SizedBox(height: 10),
              ...GuidanceData.articles.map((article) {
                final accent = _colorFor(article.iconKey);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onOpenArticle(article),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _iconFor(article.iconKey),
                                color: accent,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    article.title,
                                    style: textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    article.summary,
                                    style: textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      StatusBadge(
                                        label: article.category,
                                        color: accent,
                                      ),
                                      StatusBadge(
                                        label: '${article.readTimeMinutes} min',
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 18),
              const SectionHeader(
                title: 'Official Helplines',
                subtitle: 'Tap copy icon to save number',
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < GuidanceData.helplines.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        title: Text(
                          GuidanceData.helplines[i].service,
                          style: textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          '${GuidanceData.helplines[i].number} • ${GuidanceData.helplines[i].hours}\n${GuidanceData.helplines[i].portal}',
                          style: textTheme.bodySmall,
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          tooltip: 'Copy helpline number',
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          onPressed: () async {
                            final number = GuidanceData.helplines[i].number;
                            await Clipboard.setData(ClipboardData(text: number));
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Copied $number')),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(
                title: 'Frequently Asked Questions',
              ),
              const SizedBox(height: 10),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var i = 0; i < GuidanceData.faqs.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                      ExpansionTile(
                        title: Text(
                          GuidanceData.faqs[i].question,
                          style: textTheme.titleSmall,
                        ),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              GuidanceData.faqs[i].answer,
                              style: textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    onPressed: onOpenWallet,
                    icon: const Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 18,
                    ),
                    label: const Text('Document Wallet'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onOpenSettings,
                    icon: const Icon(Icons.accessibility_new_rounded, size: 18),
                    label: const Text('Accessibility'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const PrivacyBanner(
                icon: Icons.gavel_rounded,
                color: AppColors.warning,
                title: 'Independent App — Not a Government Portal',
                message: AppConstants.offlineDisclaimer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideQuickTile extends StatelessWidget {
  const _GuideQuickTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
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
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: textTheme.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
