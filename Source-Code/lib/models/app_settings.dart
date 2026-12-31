import '../core/constants.dart';
import '../core/enums.dart';

class AppSettings {
  const AppSettings({
    this.themePreference = AppThemePreference.system,
    this.textScale = AppConstants.scaleNormal,
    this.simpleMode = true,
    this.highContrast = false,
  });

  final AppThemePreference themePreference;
  final double textScale;
  final bool simpleMode;
  final bool highContrast;

  AppSettings copyWith({
    AppThemePreference? themePreference,
    double? textScale,
    bool? simpleMode,
    bool? highContrast,
  }) {
    return AppSettings(
      themePreference: themePreference ?? this.themePreference,
      textScale: textScale ?? this.textScale,
      simpleMode: simpleMode ?? this.simpleMode,
      highContrast: highContrast ?? this.highContrast,
    );
  }

  Map<String, dynamic> toJson() => {
        'themePreference': themePreference.name,
        'textScale': textScale,
        'simpleMode': simpleMode,
        'highContrast': highContrast,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final scale = (json['textScale'] as num?)?.toDouble() ?? AppConstants.scaleNormal;
    return AppSettings(
      themePreference:
          AppThemePreference.fromName(json['themePreference'] as String?),
      textScale: scale.clamp(0.9, 1.4),
      simpleMode: json['simpleMode'] as bool? ?? true,
      highContrast: json['highContrast'] as bool? ?? false,
    );
  }
}
