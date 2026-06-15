import '../models/app_settings.dart';
import '../models/handoff_record.dart';

abstract class HandoffRepository {
  Future<List<HandoffRecord>> loadHandoffs();
  Future<void> saveHandoffs(List<HandoffRecord> handoffs);
  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings settings);
}
