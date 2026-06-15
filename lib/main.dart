import 'package:flutter/material.dart';

import 'app.dart';

export 'app.dart';
export 'data/handoff_repository.dart';
export 'data/memory_handoff_repository.dart';
export 'data/shared_preferences_handoff_repository.dart';
export 'models/app_settings.dart';
export 'models/handoff_record.dart';
export 'models/handoff_status.dart';
export 'screens/handoff_home_page.dart';
export 'state/handoff_page_inventory.dart';

void main() {
  runApp(const ToolHandoffApp());
}
