abstract final class AppConstants {
  static const String appName = 'Docura';
  static const String appTagline = 'Your offline guide for government documents';
  static const String appVersion = '1.0.0';
  static const String packageId = 'com.example.docura';

  // Local SharedPreferences storage keys (versioned for safe migrations)
  static const String keyChecklists = 'docura_checklists_v1';
  static const String keyWallet = 'docura_wallet_v1';
  static const String keyBookmarks = 'docura_bookmarks_v1';
  static const String keySettings = 'docura_settings_v1';
  static const String keyOnboardingComplete = 'docura_onboarding_v1';
  static const String keyRecentSearches = 'docura_recent_searches_v1';

  // Text scale presets for accessibility
  static const double scaleNormal = 1.0;
  static const double scaleLarge = 1.15;
  static const double scaleExtraLarge = 1.3;

  // Indicative offline guidance disclaimer
  static const String offlineDisclaimer =
      'Docura provides offline-first indicative checklists for Indian government services. '
      'Fees, forms, and state-specific rules may change; please confirm final requirements on the official portal before submitting.';

  static const String privacyNote =
      'Privacy-first: Docura never asks for or stores Aadhaar, PAN, Passport, or bank account numbers. '
      'All checklist progress and personal notes stay strictly on this device.';
}
