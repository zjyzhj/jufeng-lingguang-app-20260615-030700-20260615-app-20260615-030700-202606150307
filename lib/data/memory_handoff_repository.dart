import '../models/app_settings.dart';
import '../models/handoff_record.dart';
import 'handoff_repository.dart';

class MemoryHandoffRepository implements HandoffRepository {
  MemoryHandoffRepository({
    List<HandoffRecord>? initialHandoffs,
    AppSettings? initialSettings,
  })  : _handoffs = List.of(initialHandoffs ?? const []),
        _settings = initialSettings ?? AppSettings.defaults;

  List<HandoffRecord> _handoffs;
  AppSettings _settings;

  @override
  Future<List<HandoffRecord>> loadHandoffs() async => List.of(_handoffs);

  @override
  Future<void> saveHandoffs(List<HandoffRecord> handoffs) async {
    _handoffs = List.of(handoffs);
  }

  @override
  Future<AppSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }
}
