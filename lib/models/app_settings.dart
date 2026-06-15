class AppSettings {
  const AppSettings({
    required this.defaultReturnHours,
    required this.locationLabel,
    required this.lastExportSummary,
    required this.lastExportRecordIds,
    this.lastExportedAt,
  });

  final int defaultReturnHours;
  final String locationLabel;
  final String lastExportSummary;
  final List<String> lastExportRecordIds;
  final DateTime? lastExportedAt;

  AppSettings copyWith({
    int? defaultReturnHours,
    String? locationLabel,
    String? lastExportSummary,
    List<String>? lastExportRecordIds,
    DateTime? lastExportedAt,
  }) {
    return AppSettings(
      defaultReturnHours: defaultReturnHours ?? this.defaultReturnHours,
      locationLabel: locationLabel ?? this.locationLabel,
      lastExportSummary: lastExportSummary ?? this.lastExportSummary,
      lastExportRecordIds: lastExportRecordIds ?? this.lastExportRecordIds,
      lastExportedAt: lastExportedAt ?? this.lastExportedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'defaultReturnHours': defaultReturnHours,
        'locationLabel': locationLabel,
        'lastExportSummary': lastExportSummary,
        'lastExportRecordIds': lastExportRecordIds,
        'lastExportedAt': lastExportedAt?.toIso8601String(),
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
      lastExportedAt: json['lastExportedAt'] == null
          ? null
          : DateTime.tryParse(json['lastExportedAt'] as String),
    );
  }

  static const defaults = AppSettings(
    defaultReturnHours: 8,
    locationLabel: 'Tool crib A',
    lastExportSummary: 'No export yet',
    lastExportRecordIds: [],
  );
}
