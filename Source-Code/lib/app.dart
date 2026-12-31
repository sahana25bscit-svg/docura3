import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'core/data/service_catalog.dart';
import 'providers/docura_controller.dart';
import 'routes/app_routes.dart';
import 'screens/checklists_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/services_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

class DocuraApp extends StatefulWidget {
  const DocuraApp({super.key, this.controller});

  final DocuraController? controller;

  @override
  State<DocuraApp> createState() => _DocuraAppState();
}

class _DocuraAppState extends State<DocuraApp> {
  late final DocuraController _controller;
  late final bool _ownsController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ?? DocuraController(storage: SharedPrefsStorageService());
    _controller.init();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _openSavedChecklist(BuildContext context, String serviceId, String scenarioId) {
    final service = ServiceCatalog.serviceById(serviceId);
    final scenario = service?.scenarioById(scenarioId);
    if (service == null || scenario == null) return;
    AppRoutes.openChecklistDetail(context, _controller, service, scenario);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final settings = _controller.settings;

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(highContrast: settings.highContrast),
          darkTheme: AppTheme.darkTheme(highContrast: settings.highContrast),
          themeMode: _controller.themeMode,
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear(settings.textScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: Builder(
            builder: (homeContext) {
              final destinations = <Widget>[
                DashboardScreen(
                  controller: _controller,
                  onExploreServices: () => setState(() => _selectedIndex = 1),
                  onOpenChecklists: () => setState(() => _selectedIndex = 2),
                  onOpenSearch: () => AppRoutes.openSearch(homeContext, _controller),
                  onOpenWallet: () => AppRoutes.openWallet(homeContext, _controller),
                  onOpenSettings: () => AppRoutes.openSettings(homeContext, _controller),
                  onOpenService: (service) =>
                      AppRoutes.openServiceDetail(homeContext, _controller, service),
                  onOpenChecklist: (serviceId, scenarioId) =>
                      _openSavedChecklist(homeContext, serviceId, scenarioId),
                ),
                ServicesScreen(
                  controller: _controller,
                  onOpenService: (service) =>
                      AppRoutes.openServiceDetail(homeContext, _controller, service),
                  onOpenSearch: () => AppRoutes.openSearch(homeContext, _controller),
                ),
                ChecklistsScreen(
                  controller: _controller,
                  onExploreServices: () => setState(() => _selectedIndex = 1),
                  onOpenChecklist: (serviceId, scenarioId) =>
                      _openSavedChecklist(homeContext, serviceId, scenarioId),
                  onOpenWallet: () => AppRoutes.openWallet(homeContext, _controller),
                ),
                GuideScreen(
                  onOpenArticle: (article) =>
                      AppRoutes.openArticle(homeContext, article),
                  onOpenSettings: () =>
                      AppRoutes.openSettings(homeContext, _controller),
                  onOpenWallet: () =>
                      AppRoutes.openWallet(homeContext, _controller),
                ),
              ];

              return Scaffold(
                body: IndexedStack(
                  index: _selectedIndex,
                  children: destinations,
                ),
                bottomNavigationBar: NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.explore_outlined),
                      selectedIcon: Icon(Icons.explore_rounded),
                      label: 'Services',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.checklist_outlined),
                      selectedIcon: Icon(Icons.checklist_rounded),
                      label: 'Checklists',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(Icons.menu_book_rounded),
                      label: 'Guide',
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
