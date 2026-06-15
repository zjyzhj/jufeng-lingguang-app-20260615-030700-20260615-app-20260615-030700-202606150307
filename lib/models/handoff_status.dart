import 'package:flutter/material.dart';

enum HandoffStatus {
  draft('draft', 'Draft'),
  captured('captured', 'Captured'),
  inReview('in_review', 'In review'),
  reviewed('reviewed', 'Reviewed'),
  exportReady('export_ready', 'Export ready'),
  exported('exported', 'Exported');

  const HandoffStatus(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static HandoffStatus fromStorage(String value) {
    return HandoffStatus.values.firstWhere(
      (status) => status.storageKey == value,
      orElse: () => HandoffStatus.draft,
    );
  }
}

extension HandoffStatusFlow on HandoffStatus {
  HandoffStatus get next {
    final index = HandoffStatus.values.indexOf(this);
    if (index >= HandoffStatus.values.length - 1) {
      return HandoffStatus.exported;
    }
    return HandoffStatus.values[index + 1];
  }

  Color get color {
    switch (this) {
      case HandoffStatus.draft:
        return const Color(0xFF6B7280);
      case HandoffStatus.captured:
        return const Color(0xFF405B8A);
      case HandoffStatus.inReview:
        return const Color(0xFFBF7D47);
      case HandoffStatus.reviewed:
        return const Color(0xFF10B981);
      case HandoffStatus.exportReady:
        return const Color(0xFFF59E0B);
      case HandoffStatus.exported:
        return const Color(0xFF2563EB);
    }
  }
}
