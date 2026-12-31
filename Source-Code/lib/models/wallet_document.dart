import '../core/enums.dart';

class MasterDocument {
  const MasterDocument({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.commonlyUsedFor,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final String commonlyUsedFor;
}

class WalletEntry {
  const WalletEntry({
    required this.masterDocId,
    required this.status,
    this.note = '',
    required this.updatedAt,
  });

  final String masterDocId;
  final WalletDocStatus status;
  final String note;
  final DateTime updatedAt;

  WalletEntry copyWith({
    WalletDocStatus? status,
    String? note,
    DateTime? updatedAt,
  }) {
    return WalletEntry(
      masterDocId: masterDocId,
      status: status ?? this.status,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'masterDocId': masterDocId,
        'status': status.name,
        'note': note,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory WalletEntry.fromJson(Map<String, dynamic> json) {
    return WalletEntry(
      masterDocId: json['masterDocId'] as String? ?? '',
      status: WalletDocStatus.fromName(json['status'] as String?),
      note: json['note'] as String? ?? '',
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
