import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Brand & Civic Palette
  static const Color primary = Color(0xFF0B5D6B); // Civic teal-blue
  static const Color primaryDark = Color(0xFF5BC0CE);
  static const Color saffron = Color(0xFFD96B27); // Warm Indian accent
  static const Color saffronSoft = Color(0xFFFFF1E7);
  static const Color verified = Color(0xFF1E7F4E); // Emerald ready state
  static const Color verifiedSoft = Color(0xFFE7F6EE);
  static const Color warning = Color(0xFFB4690E);
  static const Color warningSoft = Color(0xFFFFF4E0);
  static const Color danger = Color(0xFFB42318);
  static const Color dangerSoft = Color(0xFFFEECEB);
  static const Color info = Color(0xFF1D5D9B);
  static const Color infoSoft = Color(0xFFE9F2FC);

  // Neutrals (Light)
  static const Color lightBackground = Color(0xFFF5F7F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEDF2F4);
  static const Color lightBorder = Color(0xFFD5E0E4);
  static const Color lightTextPrimary = Color(0xFF10242A);
  static const Color lightTextSecondary = Color(0xFF4A626A);

  // Neutrals (Dark)
  static const Color darkBackground = Color(0xFF0E1518);
  static const Color darkSurface = Color(0xFF162126);
  static const Color darkSurfaceAlt = Color(0xFF1D2C32);
  static const Color darkBorder = Color(0xFF2C414A);
  static const Color darkTextPrimary = Color(0xFFEAF2F4);
  static const Color darkTextSecondary = Color(0xFFA2B8BF);

  // Category Accents
  static const Color catIdentity = Color(0xFF0B5D6B);
  static const Color catTravel = Color(0xFF1D5D9B);
  static const Color catCivic = Color(0xFF6A4C93);
  static const Color catCertificates = Color(0xFFB4690E);
  static const Color catWelfare = Color(0xFF1E7F4E);
}
