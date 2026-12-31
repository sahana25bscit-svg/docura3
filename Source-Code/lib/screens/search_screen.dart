import 'package:material_ui/material_ui.dart';

import '../core/data/guidance_data.dart';
import '../core/data/service_catalog.dart';
import '../core/enums.dart';
import '../models/gov_service.dart';
import '../models/service_scenario.dart';
import '../providers/docura_controller.dart';
import '../theme/app_spacing.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.controller,
    required this.onOpenService,
    required this.onOpenChecklist,
  });

  final DocuraController controller;
  final void Function(GovService service) onOpenService;
  final void Function(GovService service, ServiceScenario scenario)
      onOpenChecklist;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _textController = TextEditingController();
  String _query = '';
  String _categoryFilter = 'all';
  ApplicationMode? _modeFilter;
  bool _onlySaved = false;

  static const List<String> _suggestions = [
    'Passport',
    'Birth Certificate',
    'Community',
    'Nativity',
    'Legal Heir',
    'PAN',
    'Voter ID',
    'Driving Licence',
    'Aadhaar',
  ];

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  bool get _hasFilters =>
      _categoryFilter != 'all' ||
      _modeFilter != null ||
      _onlySaved ||
      _query.trim().isNotEmpty;

  void _applyQuery(String text, {bool saveRecent = true}) {
    _textController.text = text;
    _textController.selection = TextSelection.collapsed(offset: text.length);
    setState(() => _query = text);
    if (saveRecent && text.trim().length >= 2) {
      widget.controller.addRecentSearch(text);
    }
  }

  void _resetAll() {
    _textController.clear();
    setState(() {
      _query = '';
      _categoryFilter = 'all';
      _modeFilter = null;
      _onlySaved = false;
    });
  }

  List<SearchHit> _computeHits() {
    final trimmed = _query.trim();
    final List<SearchHit> base;
    if (trimmed.isNotEmpty) {
      base = ServiceCatalog.search(trimmed);
    } else if (_hasFilters) {
      base = ServiceCatalog.services
          .map(
            (s) => SearchHit(
              service: s,
              matchReason: s.issuingAuthority,
            ),
          )
          .toList();
    } else {
      return const [];
    }

    return base.where((hit) {
      if (_categoryFilter != 'all' &&
          hit.service.categoryId != _categoryFilter) {
        return false;
      }
      if (_onlySaved && !widget.controller.isBookmarked(hit.service.id)) {
        return false;
      }
      if (_modeFilter != null) {
        if (hit.scenario != null) {
          return hit.scenario!.mode == _modeFilter;
        }
        return hit.service.scenarios.any((sc) => sc.mode == _modeFilter);
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = _query.trim();
    final hits = _computeHits();
    final faqs = trimmed.isEmpty ? const [] : GuidanceData.searchFaqs(trimmed);
    final recents = widget.controller.recentSearches;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _textController,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: (value) => setState(() => _query = value),
          onSubmitted: (value) {
            if (value.trim().length >= 2) {
              widget.controller.addRecentSearch(value);
            }
          },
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
                      _textController.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
          ),
        ),
        actions: [
          if (_hasFilters)
            TextButton(
              onPressed: _resetAll,
              child: const Text('Reset'),
            ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: AppSpacing.horizontalPadding(screenWidth),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    avatar: const Icon(Icons.bookmark_rounded, size: 15),
                    label: const Text('Saved'),
                    selected: _onlySaved,
                    visualDensity: VisualDensity.compact,
                    onSelected: (v) => setState(() => _onlySaved = v),
                  ),
                ),
                ...ApplicationMode.values.map(
                  (mode) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(mode.label),
                      selected: _modeFilter == mode,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => setState(() {
                        _modeFilter = _modeFilter == mode ? null : mode;
                      }),
                    ),
                  ),
                ),
                ...ServiceCatalog.categories.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(cat.title),
                      selected: _categoryFilter == cat.id,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => setState(() {
                        _categoryFilter =
                            _categoryFilter == cat.id ? 'all' : cat.id;
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: !_hasFilters
                ? SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: ResponsiveContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (recents.isNotEmpty) ...[
                            SectionHeader(
                              title: 'Recent Searches',
                              subtitle: 'Saved locally on this device',
                              actionLabel: 'Clear',
                              onAction: widget.controller.clearRecentSearches,
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: recents
                                  .map(
                                    (r) => InputChip(
                                      avatar: const Icon(
                                        Icons.history_rounded,
                                        size: 16,
                                      ),
                                      label: Text(r),
                                      onPressed: () =>
                                          _applyQuery(r, saveRecent: false),
                                      onDeleted: () => widget.controller
                                          .removeRecentSearch(r),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 22),
                          ],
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
                                    avatar: const Icon(
                                      Icons.search_rounded,
                                      size: 16,
                                    ),
                                    label: Text(s),
                                    onPressed: () => _applyQuery(s),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  )
                : (hits.isEmpty && faqs.isEmpty)
                    ? EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No offline results found',
                        message:
                            'No services matched your keyword and selected filters. Reset filters or try shorter words like "PAN", "birth", or "heir".',
                        actionLabel: 'Reset filters',
                        onAction: _resetAll,
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.only(top: 12, bottom: 28),
                        child: ResponsiveContainer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (hits.isNotEmpty) ...[
                                SectionHeader(
                                  title: 'Services & Documents (${hits.length})',
                                ),
                                const SizedBox(height: 10),
                                ...hits.map((hit) {
                                  final category = ServiceCatalog.categoryById(
                                    hit.service.categoryId,
                                  );
                                  final accent =
                                      category?.accentColor ?? colors.primary;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Card(
                                      clipBehavior: Clip.antiAlias,
                                      child: InkWell(
                                        onTap: () {
                                          if (trimmed.length >= 2) {
                                            widget.controller
                                                .addRecentSearch(trimmed);
                                          }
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
                                                  color: accent.withValues(
                                                    alpha: 0.14,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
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
                                                      style:
                                                          textTheme.titleMedium,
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
                                SectionHeader(
                                  title: 'Helpful FAQs (${faqs.length})',
                                ),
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
                                              const EdgeInsets.fromLTRB(
                                            16,
                                            0,
                                            16,
                                            14,
                                          ),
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
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
