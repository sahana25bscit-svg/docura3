import 'package:material_ui/material_ui.dart';

import '../core/data/service_catalog.dart';
import '../models/gov_service.dart';
import '../providers/docura_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/service_card.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({
    super.key,
    required this.controller,
    required this.onOpenService,
    required this.onOpenSearch,
  });

  final DocuraController controller;
  final void Function(GovService service) onOpenService;
  final VoidCallback onOpenSearch;

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  String _selectedCategory = 'all';
  String _query = '';
  bool _onlyBookmarked = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GovService> get _filteredServices {
    final base = ServiceCatalog.servicesByCategory(_selectedCategory);
    final q = _query.trim().toLowerCase();

    return base.where((service) {
      if (_onlyBookmarked && !widget.controller.isBookmarked(service.id)) {
        return false;
      }
      if (q.isEmpty) return true;
      return service.title.toLowerCase().contains(q) ||
          service.issuingAuthority.toLowerCase().contains(q) ||
          service.description.toLowerCase().contains(q) ||
          service.tags.any((t) => t.toLowerCase().contains(q)) ||
          service.scenarios.any((s) => s.title.toLowerCase().contains(q));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final services = _filteredServices;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Services', style: textTheme.headlineMedium),
                          const SizedBox(height: 2),
                          Text(
                            '${ServiceCatalog.services.length} offline guides across ${ServiceCatalog.categories.length} categories',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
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
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Filter services (e.g. Passport, PAN, caste)...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            tooltip: 'Clear filter',
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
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
          const SizedBox(height: 8),
          Expanded(
            child: services.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching services',
                    message: _onlyBookmarked
                        ? 'Bookmark any service to keep it handy here for quick access.'
                        : 'Try clearing filters or searching by document name.',
                    actionLabel: 'Reset filters',
                    onAction: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                        _selectedCategory = 'all';
                        _onlyBookmarked = false;
                      });
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                    itemCount: services.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final service = services[index];
                      return ServiceCard(
                        service: service,
                        isBookmarked: widget.controller.isBookmarked(service.id),
                        onToggleBookmark: () =>
                            widget.controller.toggleBookmark(service.id),
                        onTap: () => widget.onOpenService(service),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
