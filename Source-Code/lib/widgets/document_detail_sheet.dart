import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import '../models/document_item.dart';
import '../theme/app_colors.dart';
import '../utils/privacy_guard.dart';
import 'status_badge.dart';

class DocumentDetailSheet extends StatefulWidget {
  const DocumentDetailSheet({
    super.key,
    required this.document,
    required this.isChecked,
    required this.initialNote,
    required this.onToggleChecked,
    required this.onSaveNote,
    this.walletStatus,
  });

  final DocumentItem document;
  final bool isChecked;
  final String initialNote;
  final WalletDocStatus? walletStatus;
  final VoidCallback onToggleChecked;
  final ValueChanged<String> onSaveNote;

  static Future<void> show({
    required BuildContext context,
    required DocumentItem document,
    required bool isChecked,
    required String initialNote,
    required VoidCallback onToggleChecked,
    required ValueChanged<String> onSaveNote,
    WalletDocStatus? walletStatus,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => DocumentDetailSheet(
        document: document,
        isChecked: isChecked,
        initialNote: initialNote,
        walletStatus: walletStatus,
        onToggleChecked: onToggleChecked,
        onSaveNote: onSaveNote,
      ),
    );
  }

  @override
  State<DocumentDetailSheet> createState() => _DocumentDetailSheetState();
}

class _DocumentDetailSheetState extends State<DocumentDetailSheet> {
  late final TextEditingController _noteController;
  late bool _checked;

  @override
  void initState() {
    super.initState();
    _checked = widget.isChecked;
    _noteController = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.document;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final reqColor = switch (doc.requirementLevel) {
      RequirementLevel.mandatory => AppColors.danger,
      RequirementLevel.conditional => AppColors.warning,
      RequirementLevel.optional => AppColors.info,
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(doc.title, style: textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(doc.subtitle, style: textTheme.bodyLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                StatusBadge(
                  label: doc.requirementLevel.label,
                  color: reqColor,
                  filled: true,
                ),
                ...doc.formats.map(
                  (f) => StatusBadge(label: f.label, color: colors.primary),
                ),
                if (widget.walletStatus == WalletDocStatus.have)
                  const StatusBadge(
                    label: 'Marked in Wallet',
                    color: AppColors.verified,
                    icon: Icons.account_balance_wallet_outlined,
                  ),
              ],
            ),
            if (doc.acceptedAlternatives.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Accepted Alternatives', style: textTheme.titleSmall),
              const SizedBox(height: 6),
              ...doc.acceptedAlternatives.map(
                (alt) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: AppColors.verified,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(alt, style: textTheme.bodyMedium)),
                    ],
                  ),
                ),
              ),
            ],
            if (doc.validityNote != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.event_available_outlined,
                      size: 18,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        doc.validityNote!,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (doc.simpleHint != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 18,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        doc.simpleHint!,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text('Personal Note (Saved Offline)', style: textTheme.titleSmall),
            const SizedBox(height: 6),
            TextField(
              controller: _noteController,
              maxLines: 2,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'e.g., Need 2 photocopies, kept in blue folder',
              ),
            ),
            if (PrivacyGuard.warningFor(_noteController.text) != null) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.shield_outlined,
                    size: 15,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      PrivacyGuard.warningFor(_noteController.text)!,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _checked = !_checked);
                      widget.onToggleChecked();
                    },
                    icon: Icon(
                      _checked
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      color: _checked ? AppColors.verified : null,
                    ),
                    label: Text(_checked ? 'Ready' : 'Mark Ready'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      widget.onSaveNote(_noteController.text);
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: const Text('Save Note'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
