import 'package:material_ui/material_ui.dart';

import '../models/gov_service.dart';
import '../models/guide_article.dart';
import '../models/service_scenario.dart';
import '../providers/docura_controller.dart';
import '../screens/checklist_detail_screen.dart';
import '../screens/document_wallet_screen.dart';
import '../screens/glossary_screen.dart';
import '../screens/guide_article_screen.dart';
import '../screens/next_steps_screen.dart';
import '../screens/privacy_transparency_screen.dart';
import '../screens/search_screen.dart';
import '../screens/service_detail_screen.dart';
import '../screens/settings_screen.dart';
import '../widgets/export_sheet.dart';

abstract final class AppRoutes {
  static void openServiceDetail(
    BuildContext context,
    DocuraController controller,
    GovService service,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => ListenableBuilder(
          listenable: controller,
          builder: (_, _) => ServiceDetailScreen(
            service: service,
            controller: controller,
            onStartChecklist: (srv, sc) =>
                openChecklistDetail(ctx, controller, srv, sc),
            onOpenNextSteps: (srv, sc) =>
                openNextSteps(ctx, controller, srv, sc),
          ),
        ),
      ),
    );
  }

  static void openChecklistDetail(
    BuildContext context,
    DocuraController controller,
    GovService service,
    ServiceScenario scenario,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => ListenableBuilder(
          listenable: controller,
          builder: (_, _) => ChecklistDetailScreen(
            service: service,
            scenario: scenario,
            controller: controller,
            onOpenNextSteps: () =>
                openNextSteps(ctx, controller, service, scenario),
            onShowExport: (progress) => ExportSheet.show(
              context: ctx,
              service: service,
              scenario: scenario,
              progress: progress,
            ),
          ),
        ),
      ),
    );
  }

  static void openNextSteps(
    BuildContext context,
    DocuraController controller,
    GovService service,
    ServiceScenario scenario,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListenableBuilder(
          listenable: controller,
          builder: (_, _) => NextStepsScreen(
            service: service,
            scenario: scenario,
            controller: controller,
          ),
        ),
      ),
    );
  }

  static void openWallet(BuildContext context, DocuraController controller) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListenableBuilder(
          listenable: controller,
          builder: (_, _) => DocumentWalletScreen(controller: controller),
        ),
      ),
    );
  }

  static void openSettings(BuildContext context, DocuraController controller) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListenableBuilder(
          listenable: controller,
          builder: (_, _) => SettingsScreen(controller: controller),
        ),
      ),
    );
  }

  static void openArticle(BuildContext context, GuideArticle article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GuideArticleScreen(article: article),
      ),
    );
  }

  static void openGlossary(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const GlossaryScreen(),
      ),
    );
  }

  static void openPrivacy(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const PrivacyTransparencyScreen(),
      ),
    );
  }

  static void openSearch(BuildContext context, DocuraController controller) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => ListenableBuilder(
          listenable: controller,
          builder: (_, _) => SearchScreen(
            controller: controller,
            onOpenService: (srv) => openServiceDetail(ctx, controller, srv),
            onOpenChecklist: (srv, sc) =>
                openChecklistDetail(ctx, controller, srv, sc),
          ),
        ),
      ),
    );
  }
}
