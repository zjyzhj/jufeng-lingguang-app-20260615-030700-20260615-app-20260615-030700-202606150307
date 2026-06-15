class AppSettings {
  const AppSettings({
    required this.defaultReturnHours,
    required this.locationLabel,
    required this.lastExportSummary,
    required this.lastExportRecordIds,
    required this.evidenceCredits,
    required this.processedPurchaseKeys,
    this.lastSpendSummary = 'No credit spend yet',
    this.complianceReadback = 'iOS compliance ready',
    this.lastExportedAt,
    this.lastCreditSpendAt,
  });

  final int defaultReturnHours;
  final String locationLabel;
  final String lastExportSummary;
  final List<String> lastExportRecordIds;
  final int evidenceCredits;
  final List<String> processedPurchaseKeys;
  final String lastSpendSummary;
  final String complianceReadback;
  final DateTime? lastExportedAt;
  final DateTime? lastCreditSpendAt;

  int get creditBalance => evidenceCredits;

  AppSettings copyWith({
    int? defaultReturnHours,
    String? locationLabel,
    String? lastExportSummary,
    List<String>? lastExportRecordIds,
    int? evidenceCredits,
    int? creditBalance,
    List<String>? processedPurchaseKeys,
    String? lastSpendSummary,
    String? complianceReadback,
    DateTime? lastExportedAt,
    DateTime? lastCreditSpendAt,
  }) {
    return AppSettings(
      defaultReturnHours: defaultReturnHours ?? this.defaultReturnHours,
      locationLabel: locationLabel ?? this.locationLabel,
      lastExportSummary: lastExportSummary ?? this.lastExportSummary,
      lastExportRecordIds: lastExportRecordIds ?? this.lastExportRecordIds,
      evidenceCredits: creditBalance ?? evidenceCredits ?? this.evidenceCredits,
      processedPurchaseKeys:
          processedPurchaseKeys ?? this.processedPurchaseKeys,
      lastSpendSummary: lastSpendSummary ?? this.lastSpendSummary,
      complianceReadback: complianceReadback ?? this.complianceReadback,
      lastExportedAt: lastExportedAt ?? this.lastExportedAt,
      lastCreditSpendAt: lastCreditSpendAt ?? this.lastCreditSpendAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'defaultReturnHours': defaultReturnHours,
        'locationLabel': locationLabel,
        'lastExportSummary': lastExportSummary,
        'lastExportRecordIds': lastExportRecordIds,
        'evidenceCredits': evidenceCredits,
        'creditBalance': creditBalance,
        'processedPurchaseKeys': processedPurchaseKeys,
        'lastSpendSummary': lastSpendSummary,
        'complianceReadback': complianceReadback,
        'lastExportedAt': lastExportedAt?.toIso8601String(),
        'lastCreditSpendAt': lastCreditSpendAt?.toIso8601String(),
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      defaultReturnHours: json['defaultReturnHours'] as int? ?? 8,
      locationLabel: json['locationLabel'] as String? ?? 'Tool crib A',
      lastExportSummary:
          json['lastExportSummary'] as String? ?? 'No export yet',
      lastExportRecordIds:
          (json['lastExportRecordIds'] as List<dynamic>? ?? const [])
              .map((value) => value.toString())
              .toList(),
      evidenceCredits: json['creditBalance'] as int? ??
          json['evidenceCredits'] as int? ??
          100,
      processedPurchaseKeys:
          (json['processedPurchaseKeys'] as List<dynamic>? ?? const [])
              .map((value) => value.toString())
              .toList(),
      lastSpendSummary:
          json['lastSpendSummary'] as String? ?? 'No credit spend yet',
      complianceReadback:
          json['complianceReadback'] as String? ?? 'iOS compliance ready',
      lastExportedAt: json['lastExportedAt'] == null
          ? null
          : DateTime.tryParse(json['lastExportedAt'] as String),
      lastCreditSpendAt: json['lastCreditSpendAt'] == null
          ? null
          : DateTime.tryParse(json['lastCreditSpendAt'] as String),
    );
  }

  static const defaults = AppSettings(
    defaultReturnHours: 8,
    locationLabel: 'Tool crib A',
    lastExportSummary: 'No export yet',
    lastExportRecordIds: [],
    evidenceCredits: 100,
    processedPurchaseKeys: [],
  );
}
