import 'package:flutter/material.dart';

enum HandoffStatus {
  draft('draft', 'Draft'),
  captured('captured', 'Captured'),
  inReview('in_review', 'In review'),
  needsRevision('needs_revision', 'Needs revision'),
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
    switch (this) {
      case HandoffStatus.draft:
        return HandoffStatus.captured;
      case HandoffStatus.captured:
        return HandoffStatus.inReview;
      case HandoffStatus.inReview:
        return HandoffStatus.reviewed;
      case HandoffStatus.needsRevision:
        return HandoffStatus.reviewed;
      case HandoffStatus.reviewed:
        return HandoffStatus.exportReady;
      case HandoffStatus.exportReady:
      case HandoffStatus.exported:
        return HandoffStatus.exported;
    }
  }

  Color get color {
    switch (this) {
      case HandoffStatus.draft:
        return const Color(0xFF6B7280);
      case HandoffStatus.captured:
        return const Color(0xFF405B8A);
      case HandoffStatus.inReview:
        return const Color(0xFFBF7D47);
      case HandoffStatus.needsRevision:
        return const Color(0xFFDC2626);
      case HandoffStatus.reviewed:
        return const Color(0xFF10B981);
      case HandoffStatus.exportReady:
        return const Color(0xFFF59E0B);
      case HandoffStatus.exported:
        return const Color(0xFF2563EB);
    }
  }
}
