import 'package:material_ui/material_ui.dart';

import '../core/data/service_catalog.dart';
import '../core/enums.dart';
import '../models/gov_service.dart';
import '../providers/docura_controller.dart';
import '../theme/app_spacing.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_container.dart';
import '../widgets/service_card.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({
    super.key,
    required this.controller,
    required this.onOpenService,
    required this.onOpenSearch,
    this.categoryNotifier,
  });

  final DocuraController controller;
  final void Function(GovService service) onOpenService;
  final VoidCallback onOpenSearch;
  final ValueNotifier<String?>? categoryNotifier;

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  String _selectedCategory = 'all';
  ApplicationMode? _selectedMode;
  String _query = '';
  bool _onlyBookmarked = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.categoryNotifier?.addListener(_onExternalCategoryChanged);
  }

  @override
  void dispose() {
    widget.categoryNotifier?.removeListener(_onExternalCategoryChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onExternalCategoryChanged() {
    final incoming = widget.categoryNotifier?.value;
    if (incoming != null && incoming.isNotEmpty) {
      setState(() {
        _selectedCategory = incoming;
        _onlyBookmarked = false;
      });
    }
  }

  bool get _hasActiveFilters =>
      _selectedCategory != 'all' ||
      _selectedMode != null ||
      _onlyBookmarked ||
      _query.trim().isNotEmpty;

  void _resetFilters() {
    _searchController.clear();
    widget.categoryNotifier?.value = null;
    setState(() {
      _query = '';
      _selectedCategory = 'all';
      _selectedMode = null;
      _onlyBookmarked = false;
    });
  }

  void _applyRecentSearch(String query) {
    _searchController.text = query;
    _searchController.selection = TextSelection.collapsed(offset: query.length);
    setState(() => _query = query);
  }

  List<GovService> get _filteredServices {
    final base = ServiceCatalog.servicesByCategory(_selectedCategory);
    final q = _query.trim().toLowerCase();

    return base.where((service) {
      if (_onlyBookmarked && !widget.controller.isBookmarked(service.id)) {
        return false;
      }
      if (_selectedMode != null &&
          !service.scenarios.any((s) => s.mode == _selectedMode)) {
        return false;
      }
      if (q.isEmpty) return true;
      return service.title.toLowerCase().contains(q) ||
          service.issuingAuthority.toLowerCase().contains(q) ||
          service.description.toLowerCase().contains(q) ||
          service.tags.any((t) => t.toLowerCase().contains(q)) ||
          service.scenarios.any((s) =>
              s.title.toLowerCase().contains(q) ||
              s.requirements.any((d) => d.title.toLowerCase().contains(q)));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final services = _filteredServices;
    final recents = widget.controller.recentSearches;
    final textTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth >= 720;

    return SafeArea(
      child: Column(
        children: [
          ResponsiveContainer(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.horizontalPadding(screenWidth).left,
              14,
              AppSpacing.horizontalPadding(screenWidth).right,
              10,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Explore', style: textTheme.headlineMedium),
                          const SizedBox(height: 2),
                          Text(
                            '${ServiceCatalog.services.length} offline guides across ${ServiceCatalog.categories.length} categories',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (_hasActiveFilters)
                      TextButton.icon(
                        onPressed: _resetFilters,
                        icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                        label: const Text('Reset'),
                      ),
                    IconButton(
                      onPressed: widget.onOpenSearch,
                      tooltip: 'Global offline search',
                      icon: const Icon(Icons.manage_search_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  onSubmitted: (value) {
                    if (value.trim().length >= 2) {
                      widget.controller.addRecentSearch(value);
                    }
                  },
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search services, documents (e.g. Nativity, Legal Heir)...',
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
                if (recents.isNotEmpty && _query.trim().isEmpty) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Center(
                            child: Text(
                              'Recent:',
                              style: textTheme.labelSmall,
                            ),
                          ),
                        ),
                        ...recents.take(5).map(
                              (q) => Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ActionChip(
                                  avatar: const Icon(
                                    Icons.history_rounded,
                                    size: 14,
                                  ),
                                  label: Text(q),
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _applyRecentSearch(q),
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
          // Category & Saved chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: AppSpacing.horizontalPadding(screenWidth),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: _selectedCategory == 'all' && !_onlyBookmarked,
                    onSelected: (_) => setState(() {
                      _selectedCategory = 'all';
                      _onlyBookmarked = false;
                    }),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: const Icon(Icons.bookmark_rounded, size: 16),
                    label: const Text('Saved'),
                    selected: _onlyBookmarked,
                    onSelected: (value) =>
                        setState(() => _onlyBookmarked = value),
                  ),
                ),
                ...ServiceCatalog.categories.map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category.title),
                      selected: _selectedCategory == category.id,
                      onSelected: (_) => setState(() {
                        _selectedCategory = category.id;
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // Application mode filters
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: AppSpacing.horizontalPadding(screenWidth),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All Modes'),
                    selected: _selectedMode == null,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => setState(() => _selectedMode = null),
                  ),
                ),
                ...ApplicationMode.values.map(
                  (mode) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(mode.label),
                      selected: _selectedMode == mode,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => setState(() {
                        _selectedMode = _selectedMode == mode ? null : mode;
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: services.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching services',
                    message: _onlyBookmarked
                        ? 'Bookmark any service to keep it handy under Saved, or reset filters to view everything.'
                        : 'Try clearing category, mode, or keyword filters to see all available government guides.',
                    actionLabel: 'Reset filters',
                    onAction: _resetFilters,
                  )
                : ResponsiveContainer(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.horizontalPadding(screenWidth).left,
                      4,
                      AppSpacing.horizontalPadding(screenWidth).right,
                      24,
                    ),
                    child: isWide
                        ? GridView.builder(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              mainAxisExtent: 196,
                            ),
                            itemCount: services.length,
                            itemBuilder: (context, index) {
                              final service = services[index];
                              return ServiceCard(
                                service: service,
                                isBookmarked:
                                    widget.controller.isBookmarked(service.id),
                                onToggleBookmark: () =>
                                    widget.controller.toggleBookmark(service.id),
                                onTap: () => widget.onOpenService(service),
                              );
                            },
                          )
                        : ListView.separated(
                            itemCount: services.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final service = services[index];
                              return ServiceCard(
                                service: service,
                                isBookmarked:
                                    widget.controller.isBookmarked(service.id),
                                onToggleBookmark: () =>
                                    widget.controller.toggleBookmark(service.id),
                                onTap: () => widget.onOpenService(service),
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
