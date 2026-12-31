import '../core/enums.dart';

class ChecklistProgress {
  const ChecklistProgress({
    required this.serviceId,
    required this.scenarioId,
    required this.status,
    required this.checkedDocIds,
    required this.docNotes,
    required this.createdAt,
    required this.updatedAt,
    this.customTitle,
    this.preparationNote = '',
  });

  final String serviceId;
  final String scenarioId;
  final ChecklistStatus status;
  final Set<String> checkedDocIds;
  final Map<String, String> docNotes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? customTitle;
  final String preparationNote;

  String get key => makeKey(serviceId, scenarioId);

  static String makeKey(String serviceId, String scenarioId) =>
      '${serviceId.trim()}::${scenarioId.trim()}';

  ChecklistProgress copyWith({
    ChecklistStatus? status,
    Set<String>? checkedDocIds,
    Map<String, String>? docNotes,
    DateTime? updatedAt,
    String? customTitle,
    bool clearCustomTitle = false,
    String? preparationNote,
  }) {
    return ChecklistProgress(
      serviceId: serviceId,
      scenarioId: scenarioId,
      status: status ?? this.status,
      checkedDocIds: checkedDocIds ?? this.checkedDocIds,
      docNotes: docNotes ?? this.docNotes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      customTitle: clearCustomTitle ? null : (customTitle ?? this.customTitle),
      preparationNote: preparationNote ?? this.preparationNote,
    );
  }

  Map<String, dynamic> toJson() => {
        'serviceId': serviceId,
        'scenarioId': scenarioId,
        'status': status.name,
        'checkedDocIds': checkedDocIds.toList(),
        'docNotes': docNotes,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        if (customTitle != null && customTitle!.trim().isNotEmpty)
          'customTitle': customTitle!.trim(),
        if (preparationNote.trim().isNotEmpty)
          'preparationNote': preparationNote.trim(),
      };

  factory ChecklistProgress.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    final rawTitle = (json['customTitle'] as String?)?.trim();
    return ChecklistProgress(
      serviceId: (json['serviceId'] as String? ?? '').trim(),
      scenarioId: (json['scenarioId'] as String? ?? '').trim(),
      status: ChecklistStatus.fromName(json['status'] as String?),
      checkedDocIds: (json['checkedDocIds'] as List<dynamic>? ?? [])
          .whereType<String>()
          .toSet(),
      docNotes: (json['docNotes'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, v.toString())),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? now,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? now,
      customTitle: (rawTitle == null || rawTitle.isEmpty) ? null : rawTitle,
      preparationNote: (json['preparationNote'] as String? ?? '').trim(),
    );
  }
}
