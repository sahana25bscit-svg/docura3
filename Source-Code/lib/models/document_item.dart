import '../core/enums.dart';

class DocumentItem {
  const DocumentItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.requirementLevel,
    required this.formats,
    this.masterDocId,
    this.acceptedAlternatives = const [],
    this.validityNote,
    this.simpleHint,
  });

  final String id;
  final String? masterDocId;
  final String title;
  final String subtitle;
  final RequirementLevel requirementLevel;
  final List<DocumentFormat> formats;
  final List<String> acceptedAlternatives;
  final String? validityNote;
  final String? simpleHint;

  bool get isMandatory => requirementLevel == RequirementLevel.mandatory;
  bool get isConditional => requirementLevel == RequirementLevel.conditional;
  bool get isOptional => requirementLevel == RequirementLevel.optional;
}
