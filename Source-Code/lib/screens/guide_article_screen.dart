import 'package:material_ui/material_ui.dart';

import '../models/guide_article.dart';
import '../theme/app_colors.dart';
import '../widgets/responsive_container.dart';
import '../widgets/status_badge.dart';

class GuideArticleScreen extends StatelessWidget {
  const GuideArticleScreen({
    super.key,
    required this.article,
  });

  final GuideArticle article;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(article.category)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 8, bottom: 28),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Wrap(
            spacing: 8,
            children: [
              StatusBadge(label: article.category, color: colors.primary),
              StatusBadge(
                label: '${article.readTimeMinutes} min read',
                color: colors.onSurfaceVariant,
                icon: Icons.schedule_rounded,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(article.title, style: textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(article.summary, style: textTheme.bodyLarge),
          const SizedBox(height: 20),
          ...article.sections.map(
            (section) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(section.heading, style: textTheme.titleMedium),
                      const SizedBox(height: 10),
                      ...section.points.map(
                        (point) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 18,
                                  color: AppColors.verified,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(point, style: textTheme.bodyLarge),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
            ],
          ),
        ),
      ),
    );
  }
}
