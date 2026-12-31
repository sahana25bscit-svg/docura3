import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'core/data/service_catalog.dart';
import 'providers/docura_controller.dart';
import 'routes/app_routes.dart';
import 'screens/checklists_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/services_screen.dart';
import 'screens/splash_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

class DocuraApp extends StatefulWidget {
  const DocuraApp({
    super.key,
    this.controller,
    this.showSplash,
  });

  final DocuraController? controller;
  final bool? showSplash;

  @override
  State<DocuraApp> createState() => _DocuraAppState();
}

class _DocuraAppState extends State<DocuraApp> {
  late final DocuraController _controller;
  late final bool _ownsController;
  final ValueNotifier<String?> _exploreCategoryNotifier =
      ValueNotifier<String?>(null);

  int _selectedIndex = 0;
  late bool _splashDone;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ??
        DocuraController(storage: SharedPrefsStorageService());
    final shouldShowSplash = widget.showSplash ?? _ownsController;
    _splashDone = !shouldShowSplash;
    _controller.init();
  }

  @override
  void dispose() {
    _exploreCategoryNotifier.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _openExploreWithCategory(String categoryId) {
    _exploreCategoryNotifier.value = null;
    _exploreCategoryNotifier.value = categoryId;
    setState(() => _selectedIndex = 1);
  }

  void _openSavedChecklist(
    BuildContext context,
    String serviceId,
    String scenarioId,
  ) {
    final resolved = ServiceCatalog.resolveTarget(serviceId, scenarioId);
    if (resolved == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This saved checklist is no longer available in the catalogue. You can remove it from My Checklists.',
          ),
        ),
      );
      return;
    }
    AppRoutes.openChecklistDetail(
      context,
      _controller,
      resolved.service,
      resolved.scenario,
    );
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
          home: _buildRoot(),
        );
      },
    );
  }

  Widget _buildRoot() {
    if (!_splashDone || !_controller.isLoaded) {
      return SplashScreen(
        onFinished: () {
          if (mounted) {
            setState(() => _splashDone = true);
          }
        },
      );
    }

    if (!_controller.onboardingComplete) {
      return OnboardingScreen(
        onComplete: _controller.completeOnboarding,
      );
    }

    return Builder(
      builder: (homeContext) {
        final destinations = <Widget>[
          DashboardScreen(
            controller: _controller,
            onExploreServices: () => setState(() => _selectedIndex = 1),
            onSelectCategory: _openExploreWithCategory,
            onOpenChecklists: () => setState(() => _selectedIndex = 2),
            onOpenGuide: () => setState(() => _selectedIndex = 3),
            onOpenArticle: (article) =>
                AppRoutes.openArticle(homeContext, article),
            onOpenSearch: () => AppRoutes.openSearch(homeContext, _controller),
            onOpenWallet: () => AppRoutes.openWallet(homeContext, _controller),
            onOpenSettings: () =>
                AppRoutes.openSettings(homeContext, _controller),
            onOpenService: (service) =>
                AppRoutes.openServiceDetail(homeContext, _controller, service),
            onOpenChecklist: (serviceId, scenarioId) =>
                _openSavedChecklist(homeContext, serviceId, scenarioId),
          ),
          ServicesScreen(
            controller: _controller,
            categoryNotifier: _exploreCategoryNotifier,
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
            onOpenGlossary: () => AppRoutes.openGlossary(homeContext),
            onOpenPrivacy: () => AppRoutes.openPrivacy(homeContext),
            onOpenSettings: () =>
                AppRoutes.openSettings(homeContext, _controller),
            onOpenWallet: () => AppRoutes.openWallet(homeContext, _controller),
          ),
        ];

        return PopScope(
          canPop: _selectedIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _selectedIndex != 0) {
              setState(() => _selectedIndex = 0);
            }
          },
          child: Scaffold(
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
                  label: 'Explore',
                ),
                NavigationDestination(
                  icon: Icon(Icons.checklist_outlined),
                  selectedIcon: Icon(Icons.checklist_rounded),
                  label: 'My Checklists',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded),
                  label: 'Guide & Info',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
