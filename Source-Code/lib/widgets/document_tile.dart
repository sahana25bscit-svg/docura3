import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import '../models/document_item.dart';
import '../theme/app_colors.dart';
import 'status_badge.dart';

class DocumentTile extends StatelessWidget {
  const DocumentTile({
    super.key,
    required this.document,
    required this.isChecked,
    required this.onToggle,
    required this.onTapDetails,
    this.walletStatus,
    this.note,
    this.simpleMode = true,
  });

  final DocumentItem document;
  final bool isChecked;
  final VoidCallback onToggle;
  final VoidCallback onTapDetails;
  final WalletDocStatus? walletStatus;
  final String? note;
  final bool simpleMode;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final reqColor = switch (document.requirementLevel) {
      RequirementLevel.mandatory => AppColors.danger,
      RequirementLevel.conditional => AppColors.warning,
      RequirementLevel.optional => AppColors.info,
    };

    final hasNote = note != null && note!.trim().isNotEmpty;

    return Card(
      color: isChecked
          ? AppColors.verified.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark ? 0.14 : 0.05,
            )
          : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTapDetails,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 10, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                label: 'Mark ${document.title} as ${isChecked ? 'not ready' : 'ready'}',
                checked: isChecked,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Checkbox(
                    value: isChecked,
                    onChanged: (_) => onToggle(),
                    activeColor: AppColors.verified,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.title,
                        style: textTheme.titleMedium?.copyWith(
                          decoration:
                              isChecked ? TextDecoration.lineThrough : null,
                          color: isChecked
                              ? colors.onSurfaceVariant
                              : colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        document.subtitle,
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          StatusBadge(
                            label: document.requirementLevel.label,
                            color: reqColor,
                          ),
                          ...document.formats.map(
                            (f) => StatusBadge(
                              label: f.label,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          if (walletStatus == WalletDocStatus.have)
                            const StatusBadge(
                              label: 'In Wallet',
                              color: AppColors.verified,
                              icon: Icons.account_balance_wallet_outlined,
                            ),
                          if (walletStatus == WalletDocStatus.needsRenewal)
                            const StatusBadge(
                              label: 'Renew in Wallet',
                              color: AppColors.warning,
                              icon: Icons.warning_amber_rounded,
                            ),
                        ],
                      ),
                      if (simpleMode && document.simpleHint != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 15,
                              color: AppColors.saffron,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                document.simpleHint!,
                                style: textTheme.bodySmall?.copyWith(
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (hasNote) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.sticky_note_2_outlined,
                                size: 14,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  note!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.onSurface,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: onTapDetails,
                tooltip: 'View document details',
                icon: Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
