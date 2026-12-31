import 'package:material_ui/material_ui.dart';

/// Shared spacing, radius, sizing, and responsive breakpoint tokens for Docura.
abstract final class AppSpacing {
  // 4dp baseline spacing scale
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;

  // Screen & list padding
  static const double screenHorizontal = 18;
  static const double screenBottomInset = 28;
  static const double bottomBarClearance = 108;

  // Corner radii
  static const double radiusBadge = 8;
  static const double radiusChip = 12;
  static const double radiusControl = 14;
  static const double radiusCard = 18;
  static const double radiusHero = 22;

  // Accessible hit-target & component sizing
  static const double minTouchTarget = 48;
  static const double navBarHeight = 70;
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double iconContainer = 44;

  // Responsive layout breakpoints (logical pixels)
  static const double compactMaxWidth = 600;
  static const double mediumMaxWidth = 960;
  static const double maxContentWidth = 840;

  static EdgeInsets horizontalPadding(double width) {
    if (width >= mediumMaxWidth) {
      return const EdgeInsets.symmetric(horizontal: xxl);
    }
    if (width >= compactMaxWidth) {
      return const EdgeInsets.symmetric(horizontal: xl);
    }
    return const EdgeInsets.symmetric(horizontal: screenHorizontal);
  }
}
