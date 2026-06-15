import 'handoff_status.dart';

class HandoffRecord {
  HandoffRecord({
    required this.id,
    required this.barcode,
    required this.toolName,
    required this.borrowerName,
    required this.condition,
    required this.checkoutAt,
    required this.expectedReturnAt,
    this.actualReturnAt,
    int attachmentCount = 0,
    List<String>? mediaRefs,
    List<String>? removedMediaRefs,
    this.revisionReason,
    required this.status,
    required this.history,
  })  : mediaRefs = mediaRefs ??
            List<String>.generate(
              attachmentCount,
              (index) => 'deterministic-media-${index + 1}',
            ),
        attachmentCount = mediaRefs?.length ?? attachmentCount,
        removedMediaRefs = List.unmodifiable(removedMediaRefs ?? const []);

  final String id;
  final String barcode;
  final String toolName;
  final String borrowerName;
  final String condition;
  final DateTime checkoutAt;
  final DateTime expectedReturnAt;
  final DateTime? actualReturnAt;
  final int attachmentCount;
  final List<String> mediaRefs;
  final List<String> removedMediaRefs;
  final String? revisionReason;
  final HandoffStatus status;
  final List<String> history;

  bool get isReturned =>
      actualReturnAt != null || status == HandoffStatus.exported;

  bool get isOverdue {
    if (isReturned) {
      return false;
    }
    return expectedReturnAt.isBefore(DateTime.now());
  }

  HandoffRecord copyWith({
    String? barcode,
    String? toolName,
    String? borrowerName,
    String? condition,
    DateTime? expectedReturnAt,
    DateTime? actualReturnAt,
    int? attachmentCount,
    List<String>? mediaRefs,
    List<String>? removedMediaRefs,
    String? revisionReason,
    bool clearRevisionReason = false,
    HandoffStatus? status,
    List<String>? history,
  }) {
    return HandoffRecord(
      id: id,
      barcode: barcode ?? this.barcode,
      toolName: toolName ?? this.toolName,
      borrowerName: borrowerName ?? this.borrowerName,
      condition: condition ?? this.condition,
      checkoutAt: checkoutAt,
      expectedReturnAt: expectedReturnAt ?? this.expectedReturnAt,
      actualReturnAt: actualReturnAt ?? this.actualReturnAt,
      attachmentCount:
          attachmentCount ?? mediaRefs?.length ?? this.attachmentCount,
      mediaRefs: mediaRefs ?? this.mediaRefs,
      removedMediaRefs: removedMediaRefs ?? this.removedMediaRefs,
      revisionReason:
          clearRevisionReason ? null : revisionReason ?? this.revisionReason,
      status: status ?? this.status,
      history: history ?? this.history,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'barcode': barcode,
        'toolName': toolName,
        'borrowerName': borrowerName,
        'condition': condition,
        'checkoutAt': checkoutAt.toIso8601String(),
        'expectedReturnAt': expectedReturnAt.toIso8601String(),
        'actualReturnAt': actualReturnAt?.toIso8601String(),
        'attachmentCount': attachmentCount,
        'mediaRefs': mediaRefs,
        'removedMediaRefs': removedMediaRefs,
        'revisionReason': revisionReason,
        'status': status.storageKey,
        'history': history,
      };

  factory HandoffRecord.fromJson(Map<String, dynamic> json) {
    return HandoffRecord(
      id: json['id'] as String,
      barcode: json['barcode'] as String,
      toolName: json['toolName'] as String,
      borrowerName: json['borrowerName'] as String,
      condition: json['condition'] as String,
      checkoutAt: DateTime.parse(json['checkoutAt'] as String),
      expectedReturnAt: DateTime.parse(json['expectedReturnAt'] as String),
      actualReturnAt: json['actualReturnAt'] == null
          ? null
          : DateTime.parse(json['actualReturnAt'] as String),
      attachmentCount: json['attachmentCount'] as int? ??
          (json['mediaRefs'] as List<dynamic>? ?? const []).length,
      mediaRefs: (json['mediaRefs'] as List<dynamic>?)
          ?.map((value) => value.toString())
          .toList(),
      removedMediaRefs: (json['removedMediaRefs'] as List<dynamic>?)
          ?.map((value) => value.toString())
          .toList(),
      revisionReason: json['revisionReason'] as String?,
      status: HandoffStatus.fromStorage(json['status'] as String),
      history: List<String>.from(json['history'] as List<dynamic>? ?? const []),
    );
  }
}
