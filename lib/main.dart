import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const ToolHandoffApp());
}

class ToolHandoffApp extends StatelessWidget {
  const ToolHandoffApp({super.key, HandoffRepository? repository})
      : _repository = repository;

  final HandoffRepository? _repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tool Room Handoff Log',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF405B8A),
          primary: const Color(0xFF405B8A),
          secondary: const Color(0xFFBF7D47),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F6F9),
        useMaterial3: true,
      ),
      home: HandoffHomePage(
        repository: _repository ?? SharedPreferencesHandoffRepository(),
      ),
    );
  }
}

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
    required this.attachmentCount,
    required this.status,
    required this.history,
  });

  final String id;
  final String barcode;
  final String toolName;
  final String borrowerName;
  final String condition;
  final DateTime checkoutAt;
  final DateTime expectedReturnAt;
  final DateTime? actualReturnAt;
  final int attachmentCount;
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
      attachmentCount: attachmentCount ?? this.attachmentCount,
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
      attachmentCount: json['attachmentCount'] as int,
      status: HandoffStatus.fromStorage(json['status'] as String),
      history: List<String>.from(json['history'] as List<dynamic>? ?? const []),
    );
  }
}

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

abstract class HandoffRepository {
  Future<List<HandoffRecord>> loadHandoffs();
  Future<void> saveHandoffs(List<HandoffRecord> handoffs);
  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings settings);
}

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
    await preferences.setString(
      _handoffsKey,
      jsonEncode(handoffs.map((record) => record.toJson()).toList()),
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

class HandoffHomePage extends StatefulWidget {
  const HandoffHomePage({super.key, required this.repository});

  final HandoffRepository repository;

  @override
  State<HandoffHomePage> createState() => _HandoffHomePageState();
}

class _HandoffHomePageState extends State<HandoffHomePage> {
  static const _pages = [
    _PageSpec('Scan Tool', Icons.qr_code_scanner),
    _PageSpec('Tool Detail Form', Icons.assignment),
    _PageSpec('Handoff Board', Icons.view_kanban),
    _PageSpec('Handoff Detail', Icons.fact_check),
    _PageSpec('History Log', Icons.history),
    _PageSpec('Borrower Lookup', Icons.person_search),
    _PageSpec('Settings', Icons.settings),
  ];

  final _barcodeController = TextEditingController(text: 'TAG-4821');
  final _toolController = TextEditingController(text: 'Torque wrench 20Nm');
  final _borrowerController = TextEditingController(text: 'Maya Chen');
  final _boardSearchController = TextEditingController();
  final _historySearchController = TextEditingController();
  final _borrowerSearchController = TextEditingController(text: 'Maya Chen');
  final _locationController =
      TextEditingController(text: AppSettings.defaults.locationLabel);

  var _pageIndex = 0;
  var _loading = true;
  var _flashEnabled = false;
  var _condition = 'good';
  var _formAttachmentCount = 1;
  var _filter = 'all';
  var _statusMessage = 'Ready to scan tool tags';
  var _selectedRecordId = '';
  var _handoffs = <HandoffRecord>[];
  var _settings = AppSettings.defaults;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _toolController.dispose();
    _borrowerController.dispose();
    _boardSearchController.dispose();
    _historySearchController.dispose();
    _borrowerSearchController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _loadState() async {
    final handoffs = await widget.repository.loadHandoffs();
    final settings = await widget.repository.loadSettings();
    if (!mounted) {
      return;
    }
    setState(() {
      _handoffs = handoffs;
      _settings = settings;
      _locationController.text = settings.locationLabel;
      _selectedRecordId = handoffs.isEmpty ? '' : handoffs.first.id;
      _loading = false;
      _statusMessage = handoffs.isEmpty
          ? 'Empty dock: create the first handoff'
          : 'Restored ${handoffs.length} saved handoff(s)';
    });
  }

  Future<void> _persistHandoffs() => widget.repository.saveHandoffs(_handoffs);

  Future<void> _persistSettings() => widget.repository.saveSettings(_settings);

  HandoffRecord? get _selectedRecord {
    if (_handoffs.isEmpty) {
      return null;
    }
    return _handoffs.firstWhere(
      (record) => record.id == _selectedRecordId,
      orElse: () => _handoffs.first,
    );
  }

  List<HandoffRecord> get _filteredBoardRecords {
    final query = _boardSearchController.text.trim().toLowerCase();
    return _handoffs.where((record) {
      final matchesQuery = query.isEmpty ||
          record.toolName.toLowerCase().contains(query) ||
          record.borrowerName.toLowerCase().contains(query) ||
          record.barcode.toLowerCase().contains(query);
      final matchesFilter = _filter == 'all' ||
          (_filter == 'overdue' && record.isOverdue) ||
          (_filter == 'returned' && record.isReturned);
      return matchesQuery && matchesFilter;
    }).toList();
  }

  Future<void> _captureTag() async {
    setState(() {
      _barcodeController.text =
          'TAG-${DateTime.now().millisecondsSinceEpoch % 9000 + 1000}';
      _statusMessage = 'Draft captured for ${_barcodeController.text}';
      _pageIndex = 1;
    });
  }

  Future<void> _saveHandoff() async {
    final now = DateTime.now();
    final record = HandoffRecord(
      id: 'handoff-${now.microsecondsSinceEpoch}',
      barcode: _barcodeController.text.trim().isEmpty
          ? 'MANUAL-${now.millisecondsSinceEpoch % 1000}'
          : _barcodeController.text.trim(),
      toolName: _toolController.text.trim().isEmpty
          ? 'Unlabeled shop tool'
          : _toolController.text.trim(),
      borrowerName: _borrowerController.text.trim().isEmpty
          ? 'Unassigned borrower'
          : _borrowerController.text.trim(),
      condition: _condition,
      checkoutAt: now,
      expectedReturnAt: now.add(Duration(hours: _settings.defaultReturnHours)),
      attachmentCount: _formAttachmentCount,
      status: HandoffStatus.captured,
      history: [
        'draft: barcode read ${_barcodeController.text.trim()}',
        'captured: saved with $_formAttachmentCount media attachment(s)',
      ],
    );
    setState(() {
      _handoffs = [record, ..._handoffs];
      _selectedRecordId = record.id;
      _statusMessage = 'Saved ${record.toolName} for ${record.borrowerName}';
      _pageIndex = 2;
    });
    await _persistHandoffs();
  }

  Future<void> _advanceStatus(HandoffRecord record) async {
    final nextStatus = record.status.next;
    final updated = record.copyWith(
      status: nextStatus,
      actualReturnAt:
          nextStatus == HandoffStatus.exported ? DateTime.now() : null,
      history: [
        ...record.history,
        '${nextStatus.storageKey}: moved to ${nextStatus.label}',
      ],
    );
    _replaceRecord(updated, 'Status flow now ${nextStatus.storageKey}');
    await _persistHandoffs();
  }

  Future<void> _markReturned(HandoffRecord record) async {
    final updated = record.copyWith(
      status: HandoffStatus.reviewed,
      actualReturnAt: DateTime.now(),
      history: [...record.history, 'reviewed: borrower returned the tool'],
    );
    _replaceRecord(updated, '${record.toolName} marked returned');
    await _persistHandoffs();
  }

  void _replaceRecord(HandoffRecord updated, String message) {
    setState(() {
      _handoffs = _handoffs
          .map((record) => record.id == updated.id ? updated : record)
          .toList();
      _selectedRecordId = updated.id;
      _statusMessage = message;
    });
  }

  Future<void> _exportLog() async {
    final exportReadyCount = _handoffs
        .where((record) => record.status == HandoffStatus.exportReady)
        .length;
    final exportedRecords = _handoffs
        .map((record) => record.status == HandoffStatus.exportReady
            ? record.copyWith(
                status: HandoffStatus.exported,
                actualReturnAt: record.actualReturnAt ?? DateTime.now(),
                history: [
                  ...record.history,
                  'exported: included in settings export'
                ],
              )
            : record)
        .toList();
    setState(() {
      _handoffs = exportedRecords;
      _settings = _settings.copyWith(
        locationLabel: _locationController.text.trim().isEmpty
            ? AppSettings.defaults.locationLabel
            : _locationController.text.trim(),
        lastExportSummary:
            'Exported $exportReadyCount ready handoff(s) from ${_settings.locationLabel}',
      );
      _statusMessage = _settings.lastExportSummary;
    });
    await _persistHandoffs();
    await _persistSettings();
  }

  Future<void> _clearHistory() async {
    setState(() {
      _handoffs = [];
      _selectedRecordId = '';
      _statusMessage = 'Local handoff history cleared';
    });
    await _persistHandoffs();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _StatusHeader(
              pageTitle: _pages[_pageIndex].title,
              statusMessage: _statusMessage,
              recordCount: _handoffs.length,
              locationLabel: _settings.locationLabel,
            ),
            Expanded(child: _buildPage()),
            _RouteDock(
              pages: _pages,
              selectedIndex: _pageIndex,
              onSelected: (index) => setState(() => _pageIndex = index),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage() {
    switch (_pageIndex) {
      case 0:
        return _buildScanTool();
      case 1:
        return _buildToolDetailForm();
      case 2:
        return _buildHandoffBoard();
      case 3:
        return _buildHandoffDetail();
      case 4:
        return _buildHistoryLog();
      case 5:
        return _buildBorrowerLookup();
      case 6:
        return _buildSettings();
      default:
        return _buildScanTool();
    }
  }

  Widget _buildScanTool() {
    return _ScreenScroll(
      children: [
        const _SectionTitle(
          title: 'Scan Tool',
          subtitle:
              'Camera-first entry with reticle, flash, manual fallback, and session counter.',
        ),
        _CameraPlaceholder(
          flashEnabled: _flashEnabled,
          recordCount: _handoffs.length,
          attachmentCount: _formAttachmentCount,
        ),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const Key('capture_tag_button'),
                onPressed: _captureTag,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Capture TAG-4821'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: 'Flash toggle',
              onPressed: () => setState(() => _flashEnabled = !_flashEnabled),
              icon: Icon(_flashEnabled ? Icons.flash_on : Icons.flash_off),
            ),
          ],
        ),
        TextField(
          controller: _barcodeController,
          decoration: const InputDecoration(
            labelText: 'Manual entry fallback',
            prefixIcon: Icon(Icons.keyboard),
            border: OutlineInputBorder(),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => setState(() => _pageIndex = 1),
              icon: const Icon(Icons.edit_note),
              label: const Text('Open Tool Detail Form'),
            ),
            OutlinedButton.icon(
              onPressed: () => setState(() => _pageIndex = 2),
              icon: const Icon(Icons.view_kanban),
              label: const Text('Review Handoff Board'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildToolDetailForm() {
    return _ScreenScroll(
      children: [
        const _SectionTitle(
          title: 'Tool Detail Form',
          subtitle:
              'Record condition, borrower, expected return, and photo evidence immediately after scan.',
        ),
        TextField(
          controller: _barcodeController,
          decoration: const InputDecoration(
            labelText: 'Barcode value display',
            prefixIcon: Icon(Icons.tag),
            border: OutlineInputBorder(),
          ),
        ),
        TextField(
          key: const Key('tool_name_field'),
          controller: _toolController,
          decoration: const InputDecoration(
            labelText: 'Tool name field',
            prefixIcon: Icon(Icons.handyman),
            border: OutlineInputBorder(),
          ),
        ),
        DropdownButtonFormField<String>(
          value: _condition,
          decoration: const InputDecoration(
            labelText: 'Condition picker',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: 'good', child: Text('good')),
            DropdownMenuItem(value: 'fair', child: Text('fair')),
            DropdownMenuItem(
                value: 'needs repair', child: Text('needs repair')),
          ],
          onChanged: (value) => setState(() => _condition = value ?? 'good'),
        ),
        TextField(
          key: const Key('borrower_name_field'),
          controller: _borrowerController,
          decoration: const InputDecoration(
            labelText: 'Borrower name field',
            prefixIcon: Icon(Icons.person),
            border: OutlineInputBorder(),
          ),
        ),
        _ReadbackCard(
          rows: [
            _ReadbackRow('Expected return time picker',
                '${_settings.defaultReturnHours} hours from checkout'),
            const _ReadbackRow(
                'Local persistence', 'SharedPreferences repository'),
          ],
        ),
        _MediaPlaceholder(
          title: 'Photo attachment thumbnail',
          attachmentCount: _formAttachmentCount,
          large: false,
        ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('add_media_button'),
                onPressed: () => setState(() => _formAttachmentCount++),
                icon: const Icon(Icons.add_photo_alternate),
                label: Text('Add media ($_formAttachmentCount)'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.icon(
                key: const Key('save_handoff_button'),
                onPressed: _saveHandoff,
                icon: const Icon(Icons.save),
                label: const Text('Save handoff'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHandoffBoard() {
    final records = _filteredBoardRecords;
    return _ScreenScroll(
      children: [
        const _SectionTitle(
          title: 'Handoff Board',
          subtitle:
              'Search and filter all current and recent tool handoffs as photo-first cards.',
        ),
        TextField(
          key: const Key('board_search_field'),
          controller: _boardSearchController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Search bar',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            _FilterChipButton(
                label: 'all',
                selected: _filter == 'all',
                onTap: () => setState(() => _filter = 'all')),
            _FilterChipButton(
                label: 'overdue',
                selected: _filter == 'overdue',
                onTap: () => setState(() => _filter = 'overdue')),
            _FilterChipButton(
                label: 'returned',
                selected: _filter == 'returned',
                onTap: () => setState(() => _filter = 'returned')),
          ],
        ),
        if (records.isEmpty)
          _EmptyState(
            title: 'No matching handoffs yet',
            actionLabel: 'Create a handoff',
            onPressed: () => setState(() => _pageIndex = 1),
          )
        else
          ...records.map(
            (record) => _HandoffCardView(
              record: record,
              onOpen: () {
                setState(() {
                  _selectedRecordId = record.id;
                  _pageIndex = 3;
                });
              },
            ),
          ),
      ],
    );
  }

  Widget _buildHandoffDetail() {
    final record = _selectedRecord;
    if (record == null) {
      return _ScreenScroll(
        children: [
          const _SectionTitle(
            title: 'Handoff Detail',
            subtitle: 'Full readback appears after the first handoff is saved.',
          ),
          _EmptyState(
            title: 'No handoff selected',
            actionLabel: 'Go to Tool Detail Form',
            onPressed: () => setState(() => _pageIndex = 1),
          ),
        ],
      );
    }
    return _ScreenScroll(
      children: [
        const _SectionTitle(
          title: 'Handoff Detail',
          subtitle:
              'Large photo, checkout metadata, return state, edit path, and history timeline.',
        ),
        _MediaPlaceholder(
          title: 'Large tool photo placeholder',
          attachmentCount: record.attachmentCount,
          large: true,
        ),
        _ReadbackCard(
          rows: [
            _ReadbackRow('Barcode value', record.barcode),
            _ReadbackRow('Tool', record.toolName),
            _ReadbackRow('Borrower name', record.borrowerName),
            _ReadbackRow('Checkout time', _formatDateTime(record.checkoutAt)),
            _ReadbackRow(
                'Expected return', _formatDateTime(record.expectedReturnAt)),
            _ReadbackRow(
                'Actual return',
                record.actualReturnAt == null
                    ? 'not returned'
                    : _formatDateTime(record.actualReturnAt!)),
            _ReadbackRow('Condition at checkout', record.condition),
            _ReadbackRow('Return condition',
                record.isReturned ? 'reviewed at intake' : 'pending'),
            _ReadbackRow('Attachment count',
                '${record.attachmentCount} media placeholder(s)'),
            _ReadbackRow('Status', record.status.storageKey),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () {
                _barcodeController.text = record.barcode;
                _toolController.text = record.toolName;
                _borrowerController.text = record.borrowerName;
                _condition = record.condition;
                setState(() => _pageIndex = 1);
              },
              icon: const Icon(Icons.edit),
              label: const Text('Edit button'),
            ),
            OutlinedButton.icon(
              key: const Key('mark_returned_button'),
              onPressed: () => _markReturned(record),
              icon: const Icon(Icons.assignment_turned_in),
              label: const Text('Mark returned button'),
            ),
            FilledButton.icon(
              key: const Key('advance_status_button'),
              onPressed: () => _advanceStatus(record),
              icon: const Icon(Icons.trending_flat),
              label: Text('Advance to ${record.status.next.storageKey}'),
            ),
          ],
        ),
        _Timeline(history: record.history),
      ],
    );
  }

  Widget _buildHistoryLog() {
    final query = _historySearchController.text.trim().toLowerCase();
    final records = _handoffs.where((record) {
      return query.isEmpty ||
          record.toolName.toLowerCase().contains(query) ||
          record.borrowerName.toLowerCase().contains(query);
    }).toList();
    return _ScreenScroll(
      children: [
        const _SectionTitle(
          title: 'History Log',
          subtitle:
              'Chronological day-grouped rows with search, thumbnails, and return status icons.',
        ),
        TextField(
          controller: _historySearchController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Quick search bar',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
        ),
        const LinearProgressIndicator(value: 1, minHeight: 4),
        Text('Pull-to-refresh indicator · ${records.length} row(s)',
            style: Theme.of(context).textTheme.labelMedium),
        if (records.isEmpty)
          const _PlainCard(child: Text('No completed handoff rows yet.'))
        else
          ...records.map(
            (record) => _PlainCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: record.status.color.withOpacity(0.16),
                  child: Icon(
                      record.isReturned ? Icons.check_circle : Icons.build,
                      color: record.status.color),
                ),
                title: Text(
                    '${_formatDay(record.checkoutAt)} · ${record.toolName}'),
                subtitle: Text(
                    '${record.borrowerName} · ${record.status.label} · ${record.attachmentCount} media'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => setState(() {
                  _selectedRecordId = record.id;
                  _pageIndex = 3;
                }),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBorrowerLookup() {
    final query = _borrowerSearchController.text.trim().toLowerCase();
    final records = _handoffs
        .where((record) =>
            query.isEmpty || record.borrowerName.toLowerCase().contains(query))
        .toList();
    final current = records.where((record) => !record.isReturned).toList();
    final overdueCount = records.where((record) => record.isOverdue).length;
    return _ScreenScroll(
      children: [
        const _SectionTitle(
          title: 'Borrower Lookup',
          subtitle:
              'Find a borrower, their current checkouts, overdue badges, and history route.',
        ),
        TextField(
          key: const Key('borrower_search_field'),
          controller: _borrowerSearchController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Borrower search field',
            prefixIcon: Icon(Icons.person_search),
            border: OutlineInputBorder(),
          ),
        ),
        _PlainCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Borrower profile card',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(query.isEmpty
                  ? 'All borrowers'
                  : _borrowerSearchController.text),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  Chip(label: Text('${current.length} current checkouts')),
                  Chip(label: Text('$overdueCount overdue badge count')),
                ],
              ),
            ],
          ),
        ),
        if (current.isEmpty)
          const _PlainCard(
              child: Text('No current checkouts for this borrower.'))
        else
          ...current.map(
            (record) => _PlainCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(record.toolName),
                subtitle: Text(
                    '${record.barcode} · due ${_formatDateTime(record.expectedReturnAt)}'),
                trailing: Text(record.status.label),
                onTap: () => setState(() {
                  _selectedRecordId = record.id;
                  _pageIndex = 3;
                }),
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () => setState(() => _pageIndex = 4),
          icon: const Icon(Icons.history),
          label: const Text('Checkout history link'),
        ),
      ],
    );
  }

  Widget _buildSettings() {
    return _ScreenScroll(
      children: [
        const _SectionTitle(
          title: 'Settings',
          subtitle:
              'Configure default return time, location label, export options, clear history, and app about.',
        ),
        _PlainCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Default return time picker',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [4, 8, 24].map((hours) {
                  return ChoiceChip(
                    label: Text('$hours hours'),
                    selected: _settings.defaultReturnHours == hours,
                    onSelected: (_) async {
                      setState(() => _settings =
                          _settings.copyWith(defaultReturnHours: hours));
                      await _persistSettings();
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        TextField(
          controller: _locationController,
          onChanged: (value) async {
            _settings = _settings.copyWith(
                locationLabel: value.trim().isEmpty
                    ? AppSettings.defaults.locationLabel
                    : value.trim());
            await _persistSettings();
            setState(() {});
          },
          decoration: const InputDecoration(
            labelText: 'Location label field',
            prefixIcon: Icon(Icons.location_on),
            border: OutlineInputBorder(),
          ),
        ),
        FilledButton.icon(
          key: const Key('export_log_button'),
          onPressed: _exportLog,
          icon: const Icon(Icons.ios_share),
          label: const Text('Export handoff log button'),
        ),
        OutlinedButton.icon(
          onPressed: _clearHistory,
          icon: const Icon(Icons.delete_sweep),
          label: const Text('Clear history button'),
        ),
        _ReadbackCard(
          rows: [
            _ReadbackRow('Last export', _settings.lastExportSummary),
            const _ReadbackRow('About section',
                'Tool Room Handoff Log 0.0.1 · local-first iOS utility'),
          ],
        ),
      ],
    );
  }
}

class _PageSpec {
  const _PageSpec(this.title, this.icon);
  final String title;
  final IconData icon;
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({
    required this.pageTitle,
    required this.statusMessage,
    required this.recordCount,
    required this.locationLabel,
  });

  final String pageTitle;
  final String statusMessage;
  final int recordCount;
  final String locationLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: const BoxDecoration(
        color: Color(0xFF405B8A),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Tool Room Handoff Log',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            pageTitle,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _HeaderPill(
                  icon: Icons.inventory_2,
                  label: '$recordCount session record(s)'),
              _HeaderPill(icon: Icons.location_on, label: locationLabel),
              _HeaderPill(icon: Icons.sync, label: statusMessage),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 230),
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteDock extends StatelessWidget {
  const _RouteDock({
    required this.pages,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_PageSpec> pages;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 12,
      color: Colors.white,
      child: SizedBox(
        height: 78,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          scrollDirection: Axis.horizontal,
          itemBuilder: (context, index) {
            final selected = index == selectedIndex;
            return Semantics(
              button: true,
              selected: selected,
              label: pages[index].title,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => onSelected(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 112,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFF405B8A)
                        : const Color(0xFFF5F6F9),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: selected
                            ? const Color(0xFF405B8A)
                            : const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(pages[index].icon,
                          color:
                              selected ? Colors.white : const Color(0xFF405B8A),
                          size: 18),
                      const SizedBox(height: 4),
                      Text(
                        pages[index].title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color:
                              selected ? Colors.white : const Color(0xFF1A1A2E),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemCount: pages.length,
        ),
      ),
    );
  }
}

class _ScreenScroll extends StatelessWidget {
  const _ScreenScroll({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final child in children) ...[
                  child,
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text(subtitle,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: const Color(0xFF6B7280))),
      ],
    );
  }
}

class _CameraPlaceholder extends StatelessWidget {
  const _CameraPlaceholder({
    required this.flashEnabled,
    required this.recordCount,
    required this.attachmentCount,
  });

  final bool flashEnabled;
  final int recordCount;
  final int attachmentCount;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.05,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            colors: [Color(0xFF101827), Color(0xFF405B8A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: const [
            BoxShadow(
                color: Color(0x22000000), blurRadius: 18, offset: Offset(0, 8))
          ],
        ),
        child: Stack(
          children: [
            const Center(
              child: Icon(Icons.qr_code_2, size: 144, color: Colors.white24),
            ),
            Center(
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFBF7D47), width: 4),
                  borderRadius: BorderRadius.circular(26),
                ),
                child: const Center(
                  child: Text('scanning reticle overlay',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w800)),
                ),
              ),
            ),
            Positioned(
              left: 14,
              top: 14,
              child: _DarkPill(label: 'session counter pill · $recordCount'),
            ),
            Positioned(
              right: 14,
              top: 14,
              child: _DarkPill(label: flashEnabled ? 'flash on' : 'flash off'),
            ),
            Positioned(
              left: 14,
              bottom: 14,
              child: _DarkPill(label: '$attachmentCount media slot(s)'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DarkPill extends StatelessWidget {
  const _DarkPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.45),
          borderRadius: BorderRadius.circular(999)),
      child: Text(label,
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

class _MediaPlaceholder extends StatelessWidget {
  const _MediaPlaceholder({
    required this.title,
    required this.attachmentCount,
    required this.large,
  });

  final String title;
  final int attachmentCount;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: large ? 270 : 150,
      decoration: BoxDecoration(
        color: const Color(0xFFE8EDF5),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFD0DAEA)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.photo_camera,
              size: large ? 72 : 42, color: const Color(0xFF405B8A)),
          const SizedBox(height: 10),
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text('$attachmentCount attachment(s) · media placeholder大图',
              key: const Key('attachment_count_readback')),
        ],
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton(
      {required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _HandoffCardView extends StatelessWidget {
  const _HandoffCardView({required this.record, required this.onOpen});

  final HandoffRecord record;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return _PlainCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EDF5),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.photo, color: Color(0xFF405B8A)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(record.toolName,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Chip(label: Text(record.borrowerName)),
                        Chip(
                            label: Text(
                                'due ${_formatDateTime(record.expectedReturnAt)}')),
                        Chip(label: Text('${record.attachmentCount} media')),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.circle, color: record.status.color, size: 14),
              const SizedBox(width: 6),
              Expanded(
                  child: Text(
                      '${record.status.storageKey} · checkout ${_formatDateTime(record.checkoutAt)}')),
              TextButton(onPressed: onOpen, child: const Text('Open detail')),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReadbackRow {
  const _ReadbackRow(this.label, this.value);

  final String label;
  final String value;
}

class _ReadbackCard extends StatelessWidget {
  const _ReadbackCard({required this.rows});

  final List<_ReadbackRow> rows;

  @override
  Widget build(BuildContext context) {
    return _PlainCard(
      child: Column(
        children: rows
            .map(
              (row) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(row.label,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF6B7280))),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(row.value,
                          textAlign: TextAlign.right,
                          key: Key('readback_${row.label}')),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.history});

  final List<String> history;

  @override
  Widget build(BuildContext context) {
    return _PlainCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('History timeline',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          for (final item in history)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle,
                      size: 16, color: Color(0xFF10B981)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState(
      {required this.title,
      required this.actionLabel,
      required this.onPressed});

  final String title;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _PlainCard(
      child: Column(
        children: [
          const Icon(Icons.inventory_2_outlined,
              size: 48, color: Color(0xFF405B8A)),
          const SizedBox(height: 10),
          Text(title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          FilledButton(onPressed: onPressed, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class _PlainCard extends StatelessWidget {
  const _PlainCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFFE5E7EB))),
      child: Padding(padding: const EdgeInsets.all(14), child: child),
    );
  }
}

String _formatDateTime(DateTime value) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(value.month)}/${two(value.day)} ${two(value.hour)}:${two(value.minute)}';
}

String _formatDay(DateTime value) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${value.year}-${two(value.month)}-${two(value.day)}';
}
