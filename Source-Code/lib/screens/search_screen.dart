import 'package:material_ui/material_ui.dart';

import '../core/data/guidance_data.dart';
import '../core/data/service_catalog.dart';
import '../models/gov_service.dart';
import '../models/service_scenario.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.onOpenService,
    required this.onOpenChecklist,
  });

  final void Function(GovService service) onOpenService;
  final void Function(GovService service, ServiceScenario scenario)
      onOpenChecklist;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  static const List<String> _suggestions = [
    'Passport',
    'Birth Certificate',
    'Address update',
    'PAN',
    'Voter ID',
    'Income',
    'Driving Licence',
    'Aadhaar',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applySuggestion(String text) {
    _controller.text = text;
    _controller.selection = TextSelection.collapsed(offset: text.length);
    setState(() => _query = text);
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = _query.trim();
    final hits = ServiceCatalog.search(trimmed);
    final faqs = trimmed.isEmpty ? const [] : GuidanceData.searchFaqs(trimmed);
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            hintText: 'Search services, proofs, or FAQs...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
          ),
        ),
      ),
      body: trimmed.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(18),
              children: [
                const SectionHeader(
                  title: 'Quick Searches',
                  subtitle: 'Works completely offline',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _suggestions
                      .map(
                        (s) => ActionChip(
                          avatar: const Icon(Icons.search_rounded, size: 16),
                          label: Text(s),
                          onPressed: () => _applySuggestion(s),
                        ),
                      )
                      .toList(),
                ),
              ],
            )
          : (hits.isEmpty && faqs.isEmpty)
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No offline results found',
                  message:
                      'Try searching with shorter words like "PAN", "bill", "birth", or "address".',
                  actionLabel: 'Clear search',
                  onAction: () {
                    _controller.clear();
                    setState(() => _query = '');
                  },
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
                  children: [
                    if (hits.isNotEmpty) ...[
                      SectionHeader(
                        title: 'Services & Documents (${hits.length})',
                      ),
                      const SizedBox(height: 10),
                      ...hits.map((hit) {
                        final category =
                            ServiceCatalog.categoryById(hit.service.categoryId);
                        final accent = category?.accentColor ?? colors.primary;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () {
                                if (hit.scenario != null) {
                                  widget.onOpenChecklist(
                                    hit.service,
                                    hit.scenario!,
                                  );
                                } else {
                                  widget.onOpenService(hit.service);
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: accent.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        category?.icon ??
                                            Icons.description_outlined,
                                        color: accent,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            hit.service.title,
                                            style: textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 3),
                                          StatusBadge(
                                            label: hit.matchReason,
                                            color: accent,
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
                    ],
                    if (faqs.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      SectionHeader(title: 'Helpful FAQs (${faqs.length})'),
                      const SizedBox(height: 10),
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            for (var i = 0; i < faqs.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              ExpansionTile(
                                title: Text(
                                  faqs[i].question,
                                  style: textTheme.titleSmall,
                                ),
                                childrenPadding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 14),
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      faqs[i].answer,
                                      style: textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
    );
  }
}
