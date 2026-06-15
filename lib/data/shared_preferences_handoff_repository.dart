import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import 'media_reference_paths.dart';
import '../models/handoff_record.dart';
import 'handoff_repository.dart';

class SharedPreferencesHandoffRepository implements HandoffRepository {
  static const _handoffsKey = 'tool_room_handoffs_v001';
  static const _settingsKey = 'tool_room_settings_v001';

  @override
  Future<List<HandoffRecord>> loadHandoffs() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_handoffsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => HandoffRecord.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveHandoffs(List<HandoffRecord> handoffs) async {
    final preferences = await SharedPreferences.getInstance();
    final relativeRecords = handoffs
        .map((record) => record.copyWith(
              mediaRefs: record.mediaRefs
                  .map(ToolRoomMediaReferencePaths.normalizeRelativeMediaRef)
                  .toList(),
              removedMediaRefs: record.removedMediaRefs
                  .map(ToolRoomMediaReferencePaths.normalizeRelativeMediaRef)
                  .toList(),
            ))
        .toList();
    await preferences.setString(
      _handoffsKey,
      jsonEncode(relativeRecords.map((record) => record.toJson()).toList()),
    );
  }

  @override
  Future<AppSettings> loadSettings() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_settingsKey);
    if (raw == null || raw.isEmpty) {
      return AppSettings.defaults;
    }
    return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_settingsKey, jsonEncode(settings.toJson()));
  }
}
