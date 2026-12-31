import 'package:docura/theme/app_spacing.dart';
import 'package:docura/theme/app_theme.dart';
import 'package:docura/widgets/responsive_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Docura Design System', () {
    test('light and dark themes enable Material 3 and high-contrast borders', () {
      final light = AppTheme.lightTheme();
      final lightHigh = AppTheme.lightTheme(highContrast: true);
      final dark = AppTheme.darkTheme();
      final darkHigh = AppTheme.darkTheme(highContrast: true);

      expect(light.useMaterial3, isTrue);
      expect(dark.useMaterial3, isTrue);

      final lightShape = light.cardTheme.shape! as RoundedRectangleBorder;
      final lightHighShape =
          lightHigh.cardTheme.shape! as RoundedRectangleBorder;
      final darkShape = dark.cardTheme.shape! as RoundedRectangleBorder;
      final darkHighShape = darkHigh.cardTheme.shape! as RoundedRectangleBorder;

      expect(lightHighShape.side.width, greaterThan(lightShape.side.width));
      expect(darkHighShape.side.width, greaterThan(darkShape.side.width));
      expect(AppSpacing.minTouchTarget, greaterThanOrEqualTo(48));
    });

    test('responsive horizontal padding widens with viewport breakpoints', () {
      expect(AppSpacing.horizontalPadding(360).horizontal, 36);
      expect(AppSpacing.horizontalPadding(720).horizontal, 48);
      expect(AppSpacing.horizontalPadding(1200).horizontal, 64);
    });

    testWidgets('ResponsiveContainer constrains content on wide screens',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ResponsiveContainer(
              child: SizedBox(
                key: Key('inner'),
                width: double.infinity,
                height: 40,
              ),
            ),
          ),
        ),
      );

      final size = tester.getSize(find.byKey(const Key('inner')));
      expect(size.width, lessThanOrEqualTo(AppSpacing.maxContentWidth));
    });
  });
}
