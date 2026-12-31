import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/data/service_catalog.dart';
import '../core/enums.dart';
import '../providers/docura_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/privacy_banner.dart';
import '../widgets/progress_ring.dart';

class DocumentWalletScreen extends StatelessWidget {
  const DocumentWalletScreen({
    super.key,
    required this.controller,
  });

  final DocuraController controller;

  @override
  Widget build(BuildContext context) {
    final docs = ServiceCatalog.masterDocuments;
    final haveCount = controller.walletHaveCount;
    final renewalCount = controller.walletRenewalCount;
    final ratio = docs.isEmpty ? 0.0 : haveCount / docs.length;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My Document Wallet')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  ProgressRing(
                    progress: ratio,
                    size: 68,
                    strokeWidth: 7,
                    activeColor: AppColors.verified,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$haveCount of ${docs.length} ready',
                          style: textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          renewalCount > 0
                              ? '$renewalCount marked for renewal. Tap any status pill below to update.'
                              : 'Mark proofs you already own to auto-match checklists across Docura.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const PrivacyBanner(
            title: 'Status Tracker Only — Zero ID Numbers',
            message: AppConstants.privacyNote,
          ),
          const SizedBox(height: 16),
          ...docs.map((doc) {
            final status = controller.walletStatusOf(doc.id);
            final note = controller.walletNoteOf(doc.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(doc.title, style: textTheme.titleMedium),
                                const SizedBox(height: 2),
                                Text(doc.category, style: textTheme.labelSmall),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                _editNote(context, doc.id, doc.title, note),
                            tooltip: 'Add personal reminder note',
                            icon: Icon(
                              note.isNotEmpty
                                  ? Icons.sticky_note_2_rounded
                                  : Icons.sticky_note_2_outlined,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(doc.description, style: textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(
                        'Used for: ${doc.commonlyUsedFor}',
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (note.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Note: $note',
                          style: textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: WalletDocStatus.values.map((s) {
                          final selected = status == s;
                          final color = switch (s) {
                            WalletDocStatus.have => AppColors.verified,
                            WalletDocStatus.needsRenewal => AppColors.warning,
                            WalletDocStatus.missing =>
                              Theme.of(context).colorScheme.onSurfaceVariant,
                          };
                          return ChoiceChip(
                            label: Text(s.label),
                            selected: selected,
                            selectedColor: color.withValues(alpha: 0.18),
                            side: BorderSide(
                              color: selected
                                  ? color
                                  : Theme.of(context).dividerTheme.color ??
                                      color.withValues(alpha: 0.3),
                            ),
                            labelStyle: TextStyle(
                              fontSize: 12.5,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected ? color : null,
                            ),
                            onSelected: (_) =>
                                controller.setWalletStatus(doc.id, s),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _editNote(
    BuildContext context,
    String docId,
    String title,
    String initial,
  ) async {
    final textController = TextEditingController(text: initial);
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Note for $title'),
        content: TextField(
          controller: textController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'e.g., Stored in home locker; renew before 2028',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, textController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    textController.dispose();
    if (saved != null) {
      await controller.setWalletStatus(
        docId,
        controller.walletStatusOf(docId),
        note: saved,
      );
    }
  }
}
