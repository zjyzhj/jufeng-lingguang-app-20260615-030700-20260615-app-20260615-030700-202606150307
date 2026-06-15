class AppSettings {
  const AppSettings({
    required this.defaultReturnHours,
    required this.locationLabel,
    required this.lastExportSummary,
  });

  final int defaultReturnHours;
  final String locationLabel;
  final String lastExportSummary;

  AppSettings copyWith({
    int? defaultReturnHours,
    String? locationLabel,
    String? lastExportSummary,
  }) {
    return AppSettings(
      defaultReturnHours: defaultReturnHours ?? this.defaultReturnHours,
      locationLabel: locationLabel ?? this.locationLabel,
      lastExportSummary: lastExportSummary ?? this.lastExportSummary,
    );
  }

  Map<String, dynamic> toJson() => {
        'defaultReturnHours': defaultReturnHours,
        'locationLabel': locationLabel,
        'lastExportSummary': lastExportSummary,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      defaultReturnHours: json['defaultReturnHours'] as int? ?? 8,
      locationLabel: json['locationLabel'] as String? ?? 'Tool crib A',
      lastExportSummary:
          json['lastExportSummary'] as String? ?? 'No export yet',
    );
  }

  static const defaults = AppSettings(
    defaultReturnHours: 8,
    locationLabel: 'Tool crib A',
    lastExportSummary: 'No export yet',
  );
}
