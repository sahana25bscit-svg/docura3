import '../core/enums.dart';

class NextStep {
  const NextStep({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.locationOrPortal,
    required this.estimatedTime,
    required this.mode,
    this.tip,
  });

  final int stepNumber;
  final String title;
  final String description;
  final String locationOrPortal;
  final String estimatedTime;
  final ApplicationMode mode;
  final String? tip;
}
