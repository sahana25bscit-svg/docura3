import 'package:material_ui/material_ui.dart';

import '../core/data/guidance_data.dart';
import '../theme/app_spacing.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_container.dart';
import '../widgets/status_badge.dart';

/// Searchable offline glossary explaining Indian government document terms
/// in plain, simple language.
class GlossaryScreen extends StatefulWidget {
  const GlossaryScreen({super.key});

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final terms = GuidanceData.searchGlossary(_query);
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      appBar: AppBar(title: const Text('Document Glossary')),
      body: Column(
        children: [
          ResponsiveContainer(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.horizontalPadding(screenWidth).left,
              8,
              AppSpacing.horizontalPadding(screenWidth).right,
              10,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Simple explanations of common Indian & Tamil Nadu government document terms.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search term (e.g., CAN, Non-ECR, PoA, VAO)...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: terms.isEmpty
                ? EmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'No matching terms',
                    message:
                        'Try a shorter word such as "PoI", "CAN", "EPIC", or "KYC".',
                    actionLabel: 'Show all terms',
                    onAction: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  )
                : ResponsiveContainer(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.horizontalPadding(screenWidth).left,
                      4,
                      AppSpacing.horizontalPadding(screenWidth).right,
                      24,
                    ),
                    child: ListView.separated(
                      itemCount: terms.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = terms[index];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.term,
                                        style: textTheme.titleMedium,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    StatusBadge(
                                      label: item.category,
                                      color: colors.primary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.shortMeaning,
                                  style: textTheme.bodyLarge,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Example: ${item.example}',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
