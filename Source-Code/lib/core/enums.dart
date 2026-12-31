enum RequirementLevel {
  mandatory('Mandatory'),
  conditional('Conditional'),
  optional('Optional');

  const RequirementLevel(this.label);
  final String label;
}

enum DocumentFormat {
  original('Original'),
  photocopy('Photocopy'),
  selfAttested('Self-Attested'),
  digital('Digital / e-Copy');

  const DocumentFormat(this.label);
  final String label;
}

enum ApplicationMode {
  online('Online'),
  offline('Offline'),
  hybrid('Online + Visit');

  const ApplicationMode(this.label);
  final String label;
}

enum ScenarioType {
  newApplication('New Application'),
  correction('Correction'),
  renewal('Renewal'),
  replacement('Replacement');

  const ScenarioType(this.label);
  final String label;
}

enum ChecklistStatus {
  inProgress('In Progress'),
  ready('Ready to Apply'),
  submitted('Submitted');

  const ChecklistStatus(this.label);
  final String label;

  static ChecklistStatus fromName(String? raw) {
    return ChecklistStatus.values.firstWhere(
      (s) => s.name == raw,
      orElse: () => ChecklistStatus.inProgress,
    );
  }
}

enum WalletDocStatus {
  have('Have It'),
  needsRenewal('Needs Renewal'),
  missing('Missing');

  const WalletDocStatus(this.label);
  final String label;

  static WalletDocStatus fromName(String? raw) {
    return WalletDocStatus.values.firstWhere(
      (s) => s.name == raw,
      orElse: () => WalletDocStatus.missing,
    );
  }
}

enum ChecklistFilter {
  all('All'),
  mandatory('Mandatory'),
  conditional('Conditional'),
  optional('Optional'),
  missing('Missing'),
  ready('Ready');

  const ChecklistFilter(this.label);
  final String label;
}

enum SavedChecklistFilter {
  all('All'),
  inProgress('In Progress'),
  ready('Ready');

  const SavedChecklistFilter(this.label);
  final String label;
}

enum AppThemePreference {
  system('System'),
  light('Light'),
  dark('Dark');

  const AppThemePreference(this.label);
  final String label;

  static AppThemePreference fromName(String? raw) {
    return AppThemePreference.values.firstWhere(
      (s) => s.name == raw,
      orElse: () => AppThemePreference.system,
    );
  }
}
