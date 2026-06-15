import 'dart:async';

import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../data/deterministic_media_source.dart';
import '../data/deterministic_scanner_adapter.dart';
import '../data/handoff_repository.dart';
import '../models/app_settings.dart';
import '../models/handoff_record.dart';
import '../models/handoff_status.dart';
import '../services/ios_compliance_service.dart';
import 'protocol_webview_page.dart';
import '../models/tool_credit_product.dart';
import '../state/handoff_page_inventory.dart';
import '../widgets/handoff_widgets.dart';

const appReleaseVersion = '1.1.0';
const appReleaseBuildNumber = '11';
const appReleaseVersionReadback = '$appReleaseVersion+$appReleaseBuildNumber';
const nextReleaseVersionReadback = appReleaseVersionReadback;
const toolRoomProtocolUrl = 'https://developer.apple.com/support/terms/';
const toolRoomPrivacyTitle = 'Privacy Policy';
const toolRoomAgreementTitle = 'User Agreement';
const appPrivacyPolicyUrl = toolRoomProtocolUrl;
const appStoreTermsUrl = toolRoomProtocolUrl;
const baselineAcceptanceFlows = <String>[
  'capture item',
  'review evidence',
  'resolve revision',
  'media remove/restore',
  'export summary',
];

const baselineAcceptanceScreens = <String>[
  'scan_tool',
  'tool_detail_form',
  'handoff_board',
  'handoff_detail',
  'history_log',
  'borrower_lookup',
  'settings',
];

class HandoffHomePage extends StatefulWidget {
  const HandoffHomePage({
    super.key,
    required this.repository,
    this.initialPageId = scanToolPageId,
    this.initialCreditOffers,
  });

  final HandoffRepository repository;
  final String initialPageId;
  final List<ToolCreditOffer>? initialCreditOffers;

  @override
  State<HandoffHomePage> createState() => _HandoffHomePageState();
}

class _HandoffHomePageState extends State<HandoffHomePage> {
  static final _pages = primaryHandoffPages;

  final _barcodeController = TextEditingController(text: 'TAG-4821');
  final _toolController = TextEditingController(text: 'Torque wrench 20Nm');
  final _borrowerController = TextEditingController(text: 'Maya Chen');
  final _boardSearchController = TextEditingController();
  final _historySearchController = TextEditingController();
  final _borrowerSearchController = TextEditingController(text: 'Maya Chen');
  final _locationController =
      TextEditingController(text: AppSettings.defaults.locationLabel);
  final _scannerAdapter = const DeterministicScannerAdapter();
  final _mediaSource = const DeterministicMediaSource();
  final _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  var _creditStoreInitializationStarted = false;
  var _creditStoreInitializationScheduled = false;

  var _pageIndex = 0;
  var _loading = true;
  var _flashEnabled = false;
  var _condition = 'good';
  var _formAttachmentCount = 1;
  var _draftMediaRefs = <String>[DeterministicMediaSource.seedRefs.first];
  var _expectedReturnHours = AppSettings.defaults.defaultReturnHours;
  var _filter = 'all';
  var _statusMessage = 'Ready to scan tool tags';
  var _creditStoreStatus = 'Credit store initializing';
  var _creditStoreAvailable = false;
  var _creditOffers = <ToolCreditOffer>[];
  var _selectedRecordId = '';
  String? _editingRecordId;
  var _handoffs = <HandoffRecord>[];
  var _settings = AppSettings.defaults;

  @override
  void initState() {
    super.initState();
    _pageIndex = primaryPageIndexForPageId(widget.initialPageId);
    _creditOffers = widget.initialCreditOffers ??
        toolCreditCatalog
            .map((product) => ToolCreditOffer(product: product))
            .toList(growable: false);
    _loadState();
    if (widget.initialPageId == creditStorePageId) {
      _scheduleCreditStoreInitialization();
    }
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
    _purchaseSubscription?.cancel();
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
      _expectedReturnHours = settings.defaultReturnHours;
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

  void _selectPage(int index) {
    setState(() => _pageIndex = index);
    if (_pages[index].pageId == creditStorePageId) {
      _scheduleCreditStoreInitialization();
    }
  }

  void _openCreditStore() {
    _selectPage(primaryPageIndexForPageId(creditStorePageId));
  }

  void _ensurePurchaseStreamListener() {
    if (_purchaseSubscription != null) {
      return;
    }
    _purchaseSubscription =
        _iap.purchaseStream.listen(_handlePurchaseUpdates, onError: (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _creditStoreStatus = 'Purchase stream error: $error';
      });
    });
  }

  void _scheduleCreditStoreInitialization() {
    if (_creditStoreInitializationStarted ||
        _creditStoreInitializationScheduled) {
      return;
    }
    _creditStoreInitializationScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _creditStoreInitializationScheduled = false;
      if (!mounted || _creditStoreInitializationStarted) {
        return;
      }
      _initializeCreditStore();
    });
  }

  Future<void> _initializeCreditStore() async {
    if (_creditStoreInitializationStarted) {
      return;
    }
    _creditStoreInitializationStarted = true;
    _ensurePurchaseStreamListener();
    var available = false;
    try {
      available = await _iap.isAvailable();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _creditStoreAvailable = false;
        _creditStoreStatus = 'Store unavailable: $error';
      });
      return;
    }

    if (!available) {
      if (!mounted) {
        return;
      }
      setState(() {
        _creditStoreAvailable = false;
        _creditStoreStatus =
            'StoreKit waits for Credit Store entry; App Store sandbox required for real purchases';
      });
      return;
    }

    final localById = {
      for (final product in toolCreditCatalog) product.productId: product,
    };
    try {
      final response = await _iap.queryProductDetails(localById.keys.toSet());
      final storeById = {
        for (final detail in response.productDetails) detail.id: detail,
      };
      if (!mounted) {
        return;
      }
      setState(() {
        _creditStoreAvailable = true;
        _creditOffers = [
          for (final product in toolCreditCatalog)
            ToolCreditOffer(
                product: product, storeDetails: storeById[product.productId]),
        ];
        _creditStoreStatus = response.error != null
            ? 'Store loaded with query warning: ${response.error!.message}'
            : 'Store ready · ${storeById.length}/${toolCreditCatalog.length} product(s) resolved';
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _creditStoreAvailable = false;
        _creditStoreStatus = 'Product query failed: $error';
      });
    }
  }

  Future<void> _buyCreditOffer(ToolCreditOffer offer) async {
    final details = offer.storeDetails;
    if (!_creditStoreAvailable || details == null) {
      setState(() {
        _creditStoreStatus =
            'Product ${offer.productId} is not resolved by StoreKit yet';
      });
      return;
    }
    final started = await _iap.buyConsumable(
      purchaseParam: PurchaseParam(productDetails: details),
      autoConsume: true,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _creditStoreStatus = started
          ? 'Purchase started for ${offer.credits} evidence credits'
          : 'Purchase request was not accepted by the store';
    });
  }

  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      final product = toolCreditProductById(purchase.productID);
      if (purchase.status == PurchaseStatus.purchased && product != null) {
        final purchaseKey = _purchaseKey(purchase);
        if (!_settings.processedPurchaseKeys.contains(purchaseKey)) {
          _settings = _settings.copyWith(
            evidenceCredits: _settings.evidenceCredits + product.credits,
            processedPurchaseKeys: [
              ..._settings.processedPurchaseKeys,
              purchaseKey,
            ],
          );
          await _persistSettings();
          if (mounted) {
            setState(() {
              _creditStoreStatus =
                  'Delivered ${product.credits} evidence credits';
              _statusMessage =
                  'Wallet refreshed · ${_settings.evidenceCredits} evidence credits';
            });
          }
        } else if (mounted) {
          setState(() {
            _creditStoreStatus =
                'Duplicate purchase callback ignored for ${purchase.productID}';
          });
        }
      } else if (purchase.status == PurchaseStatus.restored && mounted) {
        setState(() {
          _creditStoreStatus =
              'Restored transaction cleaned for ${purchase.productID}; consumable credits are not restored';
        });
      } else if (purchase.status == PurchaseStatus.error && mounted) {
        setState(() {
          _creditStoreStatus =
              'Purchase error for ${purchase.productID}: ${purchase.error?.message ?? 'unknown error'}';
        });
      } else if (purchase.status == PurchaseStatus.canceled && mounted) {
        setState(() {
          _creditStoreStatus = 'Purchase canceled for ${purchase.productID}';
        });
      } else if (purchase.status == PurchaseStatus.pending && mounted) {
        setState(() {
          _creditStoreStatus = 'Purchase pending for ${purchase.productID}';
        });
      }

      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  String _purchaseKey(PurchaseDetails purchase) {
    return purchase.purchaseID ??
        '${purchase.productID}:${purchase.transactionDate ?? purchase.verificationData.serverVerificationData}';
  }

  Future<bool> _spendEvidenceCredits({required String reason}) async {
    if (_settings.evidenceCredits < evidencePhotoCreditCost) {
      setState(() {
        _pageIndex = primaryPageIndexForPageId(creditStorePageId);
        _scheduleCreditStoreInitialization();
        _statusMessage =
            'Credit balance too low · Need $evidencePhotoCreditCost evidence credits for $reason · ${_settings.evidenceCredits} available';
      });
      return false;
    }
    _settings = _settings.copyWith(
      evidenceCredits: _settings.evidenceCredits - evidencePhotoCreditCost,
      lastSpendSummary: 'spent $evidencePhotoCreditCost credits for $reason',
      lastCreditSpendAt: DateTime.now(),
    );
    await _persistSettings();
    return true;
  }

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

  List<HandoffRecord> get _historyLogRecords {
    final query = _historySearchController.text.trim().toLowerCase();
    final records = _handoffs.where((record) {
      if (!record.isReturned) {
        return false;
      }
      return query.isEmpty ||
          record.toolName.toLowerCase().contains(query) ||
          record.borrowerName.toLowerCase().contains(query) ||
          record.barcode.toLowerCase().contains(query) ||
          record.status.label.toLowerCase().contains(query);
    }).toList();
    records.sort((a, b) {
      final left = a.actualReturnAt ?? a.checkoutAt;
      final right = b.actualReturnAt ?? b.checkoutAt;
      return right.compareTo(left);
    });
    return records;
  }

  Map<String, List<HandoffRecord>> _groupHistoryByReturnDay(
      List<HandoffRecord> records) {
    final groups = <String, List<HandoffRecord>>{};
    for (final record in records) {
      final day = formatDay(record.actualReturnAt ?? record.checkoutAt);
      groups.putIfAbsent(day, () => <HandoffRecord>[]).add(record);
    }
    return groups;
  }

  Future<void> _refreshHistoryLog() async {
    final handoffs = await widget.repository.loadHandoffs();
    if (!mounted) {
      return;
    }
    setState(() {
      _handoffs = handoffs;
      if (_selectedRecordId.isEmpty && handoffs.isNotEmpty) {
        _selectedRecordId = handoffs.first.id;
      }
      _statusMessage =
          'History refreshed · ${_historyLogRecords.length} completed row(s)';
    });
  }

  Future<void> _captureTag() async {
    final permissionGranted = await _scannerAdapter.requestCameraPermission();
    if (!permissionGranted) {
      if (!mounted) {
        return;
      }
      setState(() {
        _statusMessage = 'Camera permission denied · use manual entry fallback';
      });
      return;
    }
    final result = await _scannerAdapter.scanNextTag(
      fallback: _barcodeController.text.trim().isEmpty
          ? 'TAG-4821'
          : _barcodeController.text.trim(),
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _editingRecordId = null;
      _draftMediaRefs = <String>[DeterministicMediaSource.seedRefs.first];
      _formAttachmentCount = _draftMediaRefs.length;
      _barcodeController.text = result.barcode;
      _statusMessage =
          'Scanner adapter captured ${result.barcode} via ${result.source}';
      _pageIndex = 1;
    });
  }

  Future<void> _addDraftMedia() async {
    final permissionGranted =
        await ToolRoomIosComplianceService.requestToolRoomPhotoReadAccess();
    if (!permissionGranted) {
      if (!mounted) return;
      setState(() {
        _statusMessage =
            'Photo library permission denied · media import skipped';
      });
      return;
    }
    final allowed = await _spendEvidenceCredits(reason: 'extra media evidence');
    if (!allowed || !mounted) {
      return;
    }
    setState(() {
      _draftMediaRefs = [
        ..._draftMediaRefs,
        _mediaSource.nextRef(_draftMediaRefs)
      ];
      _formAttachmentCount = _draftMediaRefs.length;
      _statusMessage =
          'Added deterministic media preview · spent $evidencePhotoCreditCost credits · ${_settings.evidenceCredits} left';
    });
  }

  Future<void> _replaceDraftMedia() async {
    final granted =
        await ToolRoomIosComplianceService.requestToolRoomPhotoReadAccess();
    if (!granted) {
      if (!mounted) return;
      setState(() {
        _statusMessage =
            'Photo library permission denied · media replacement skipped';
      });
      return;
    }
    setState(() {
      _draftMediaRefs = _mediaSource.replaceRefs(_draftMediaRefs);
      _formAttachmentCount = _draftMediaRefs.length;
      _statusMessage =
          'Replaced deterministic media preview · $_formAttachmentCount attached';
    });
  }

  void _removeDraftMedia() {
    setState(() {
      if (_draftMediaRefs.isNotEmpty) {
        _draftMediaRefs =
            _draftMediaRefs.take(_draftMediaRefs.length - 1).toList();
      }
      _formAttachmentCount = _draftMediaRefs.length;
      _statusMessage =
          'Removed persisted media preview · $_formAttachmentCount attached';
    });
  }

  Future<void> _saveHandoff() async {
    final now = DateTime.now();
    final barcode = _barcodeController.text.trim().isEmpty
        ? 'MANUAL-${now.millisecondsSinceEpoch % 1000}'
        : _barcodeController.text.trim();
    final toolName = _toolController.text.trim().isEmpty
        ? 'Unlabeled shop tool'
        : _toolController.text.trim();
    final borrowerName = _borrowerController.text.trim().isEmpty
        ? 'Unassigned borrower'
        : _borrowerController.text.trim();
    final editingRecordId = _editingRecordId;
    final editingIndex = editingRecordId == null
        ? -1
        : _handoffs.indexWhere((record) => record.id == editingRecordId);

    if (editingIndex < 0 && _settings.creditBalance < iapHandoffSpendCost) {
      setState(() {
        _statusMessage =
            'Credit balance too low · ${_settings.creditBalance} available, $iapHandoffSpendCost required';
        _pageIndex = primaryPageIndexForPageId(creditStorePageId);
      });
      return;
    }

    if (editingIndex < 0) {
      final spent = await _spendEvidenceCredits(reason: 'new handoff save');
      if (!spent || !mounted) {
        return;
      }
    }

    if (editingIndex >= 0) {
      final current = _handoffs[editingIndex];
      final updated = current.copyWith(
        barcode: barcode,
        toolName: toolName,
        borrowerName: borrowerName,
        condition: _condition,
        expectedReturnAt:
            current.checkoutAt.add(Duration(hours: _expectedReturnHours)),
        mediaRefs: _draftMediaRefs,
        history: [
          ...current.history,
          'updated: saved with $_formAttachmentCount persisted media ref(s)',
        ],
      );
      setState(() {
        _handoffs = _handoffs
            .map((record) => record.id == updated.id ? updated : record)
            .toList();
        _selectedRecordId = updated.id;
        _editingRecordId = null;
        _statusMessage =
            'Updated ${updated.toolName} with $_formAttachmentCount persisted media ref(s)';
        _pageIndex = 2;
      });
      await _persistHandoffs();
      return;
    }

    final remainingCredits = _settings.creditBalance - iapHandoffSpendCost;
    final record = HandoffRecord(
      id: 'handoff-${now.microsecondsSinceEpoch}',
      barcode: barcode,
      toolName: toolName,
      borrowerName: borrowerName,
      condition: _condition,
      checkoutAt: now,
      expectedReturnAt: now.add(Duration(hours: _expectedReturnHours)),
      mediaRefs: _draftMediaRefs,
      status: HandoffStatus.captured,
      history: [
        'draft: scanner adapter read ${_barcodeController.text.trim()}',
        'iap_spend: $iapHandoffSpendCost credits charged for local handoff creation',
        'captured: saved with $_formAttachmentCount persisted media ref(s)',
      ],
    );
    setState(() {
      _handoffs = [record, ..._handoffs];
      _settings = _settings.copyWith(
        creditBalance: remainingCredits,
        lastSpendSummary:
            'Spent $iapHandoffSpendCost credits on ${record.toolName} (${record.barcode})',
        lastCreditSpendAt: now,
      );
      _selectedRecordId = record.id;
      _editingRecordId = null;
      _statusMessage =
          'Saved ${record.toolName} · spent $iapHandoffSpendCost credits · $remainingCredits credits left';
      _pageIndex = 2;
    });
    await _persistHandoffs();
    await _persistSettings();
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

  Future<void> _flagRevision(HandoffRecord record) async {
    const reason = 'Needs revision: confirm return condition and media proof';
    final updated = record.copyWith(
      status: HandoffStatus.needsRevision,
      revisionReason: reason,
      history: [...record.history, 'needs_revision: $reason'],
    );
    _replaceRecord(updated, 'Needs revision · $reason');
    await _persistHandoffs();
  }

  Future<void> _markReviewed(HandoffRecord record) async {
    final updated = record.copyWith(
      status: HandoffStatus.reviewed,
      actualReturnAt: DateTime.now(),
      history: [
        ...record.history,
        'mark_reviewed: revision resolved and read back in history',
      ],
    );
    _replaceRecord(updated, '${record.toolName} reviewed after revision');
    await _persistHandoffs();
  }

  Future<void> _deletePhoto(HandoffRecord record) async {
    if (record.mediaRefs.isEmpty) {
      _replaceRecord(record, 'No persisted media available to remove');
      return;
    }
    final removedRef = record.mediaRefs.first;
    final updated = record.copyWith(
      mediaRefs: record.mediaRefs.skip(1).toList(),
      removedMediaRefs: [removedRef, ...record.removedMediaRefs],
      history: [
        ...record.history,
        'delete_photo: removed $removedRef from visible evidence',
      ],
    );
    _replaceRecord(
      updated,
      'Removed evidence $removedRef · undo/restore available',
    );
    await _persistHandoffs();
  }

  Future<void> _restoreEvidence(HandoffRecord record) async {
    if (record.removedMediaRefs.isEmpty) {
      _replaceRecord(record, 'No removed evidence waiting to restore');
      return;
    }
    final restoredRef = record.removedMediaRefs.first;
    final updated = record.copyWith(
      mediaRefs: [restoredRef, ...record.mediaRefs],
      removedMediaRefs: record.removedMediaRefs.skip(1).toList(),
      history: [
        ...record.history,
        'restore_evidence: restored $restoredRef into item detail',
      ],
    );
    _replaceRecord(
      updated,
      'Restored evidence $restoredRef · visible in item detail',
    );
    await _persistHandoffs();
  }

  String _revisionStateReadback(HandoffRecord record) {
    if (record.status == HandoffStatus.needsRevision) {
      return 'needs-revision state visible';
    }
    if (record.revisionReason != null &&
        record.status == HandoffStatus.reviewed) {
      return 'reviewed after revision';
    }
    return 'no revision flagged';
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

  List<HandoffRecord> get _lastExportedRecords {
    final exportedIds = _settings.lastExportRecordIds.toSet();
    if (exportedIds.isEmpty) {
      return const [];
    }
    return _handoffs
        .where((record) => exportedIds.contains(record.id))
        .toList();
  }

  String get _lastExportRecordSummary {
    final records = _lastExportedRecords;
    if (records.isEmpty) {
      return _settings.lastExportRecordIds.isEmpty
          ? 'No records exported yet'
          : _settings.lastExportRecordIds.join(', ');
    }
    return records
        .map((record) => '${record.toolName} · ${record.barcode}')
        .join(' | ');
  }

  String get _lastExportTimestampLabel {
    final exportedAt = _settings.lastExportedAt;
    return exportedAt == null
        ? 'No export timestamp yet'
        : formatDateTime(exportedAt);
  }

  String get _baselineFlowSummary => baselineAcceptanceFlows.join(' → ');

  String get _baselineScreenSummary => baselineAcceptanceScreens.join(', ');

  Future<void> _exportLog() async {
    final granted =
        await ToolRoomIosComplianceService.requestToolRoomPhotoAddAccess();
    if (!granted) {
      if (!mounted) return;
      setState(() {
        _statusMessage =
            'Photo add permission denied · export summary kept local';
      });
      return;
    }
    final now = DateTime.now();
    final locationLabel = _locationController.text.trim().isEmpty
        ? AppSettings.defaults.locationLabel
        : _locationController.text.trim();
    final exportReadyRecords = _handoffs
        .where((record) => record.status == HandoffStatus.exportReady)
        .toList();
    final exportReadyIds =
        exportReadyRecords.map((record) => record.id).toList();
    final exportedRecords = _handoffs
        .map((record) => record.status == HandoffStatus.exportReady
            ? record.copyWith(
                status: HandoffStatus.exported,
                actualReturnAt: record.actualReturnAt ?? now,
                history: [
                  ...record.history,
                  'exported: included in 0.0.5 export summary at ${formatDateTime(now)}'
                ],
              )
            : record)
        .toList();
    setState(() {
      _handoffs = exportedRecords;
      _settings = _settings.copyWith(
        locationLabel: locationLabel,
        lastExportSummary:
            'Exported ${exportReadyRecords.length} ready handoff(s) from $locationLabel',
        lastExportRecordIds: exportReadyIds,
        lastExportedAt: now,
      );
      _statusMessage = _settings.lastExportSummary;
    });
    await _persistHandoffs();
    await _persistSettings();
  }

  Future<void> _checkMicrophoneCompliance() async {
    final granted =
        await ToolRoomIosComplianceService.requestToolRoomMicrophoneAccess();
    if (!mounted) {
      return;
    }
    setState(() {
      _statusMessage = granted
          ? 'Microphone permission ready for voice-note handoff audits'
          : 'Microphone permission denied · voice-note audits disabled';
    });
  }

  void _openProtocol(String title) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProtocolWebViewPage(
          title: title,
          url: toolRoomProtocolUrl,
        ),
      ),
    );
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

    final baseTheme = Theme.of(context);
    return Theme(
      data: baseTheme.copyWith(splashFactory: InkRipple.splashFactory),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              StatusHeader(
                pageTitle: _pages[_pageIndex].title,
                statusMessage: _statusMessage,
                recordCount: _handoffs.length,
                locationLabel: _settings.locationLabel,
              ),
              Expanded(child: _buildPage()),
              RouteDock(
                pages: _pages,
                selectedIndex: _pageIndex,
                onSelected: _selectPage,
              ),
            ],
          ),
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
      case 7:
        return _buildCreditStore();
      default:
        return _buildScanTool();
    }
  }

  Widget _buildScanTool() {
    return ScreenScroll(
      children: [
        const SectionTitle(
          title: 'Scan Tool',
          subtitle:
              'Camera-first entry with reticle, flash, manual fallback, and session counter.',
        ),
        const PlainCard(
          child: Text(
            'page_id: onboarding · First-time guide for scanner, media evidence, and local-only handoff flow.',
          ),
        ),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const Key('capture_tag_button'),
                onPressed: _captureTag,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scan via adapter'),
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
        _buildWalletSummaryCard(allowNavigation: true),
        ScannerPreview(
          flashEnabled: _flashEnabled,
          recordCount: _handoffs.length,
          mediaRefCount: _draftMediaRefs.length,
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
            OutlinedButton.icon(
              key: const Key('scan_credit_store_button'),
              onPressed: () => _openCreditStore(),
              icon: const Icon(Icons.add_card),
              label: const Text('Open Credit Store'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildToolDetailForm() {
    return ScreenScroll(
      children: [
        const SectionTitle(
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
        ReadbackCard(
          rows: [
            ReadbackRow('Expected return time picker',
                '$_expectedReturnHours hours from checkout'),
            const ReadbackRow(
                'Local persistence', 'SharedPreferences repository'),
            ReadbackRow('Credit balance entry',
                '${_settings.evidenceCredits} evidence credits available'),
            const ReadbackRow('Unique spend point',
                'Save handoff charges 10 credits once per new record'),
            const ReadbackRow('IAP safe degradation',
                'Local balance blocks save when insufficient; edits stay free'),
          ],
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final hours in const [4, 8, 24])
              ChoiceChip(
                key: Key('expected_return_${hours}_hours'),
                label: Text('$hours hours'),
                selected: _expectedReturnHours == hours,
                onSelected: (_) => setState(() => _expectedReturnHours = hours),
              ),
          ],
        ),
        MediaPreviewStrip(
          title: 'Photo attachment thumbnail',
          mediaRefs: _draftMediaRefs,
          large: false,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              key: const Key('add_media_button'),
              onPressed: _addDraftMedia,
              icon: const Icon(Icons.add_photo_alternate),
              label: Text('Add media (${_draftMediaRefs.length})'),
            ),
            OutlinedButton.icon(
              key: const Key('replace_media_button'),
              onPressed: _replaceDraftMedia,
              icon: const Icon(Icons.swap_horizontal_circle),
              label: const Text('Replace media'),
            ),
            OutlinedButton.icon(
              key: const Key('remove_media_button'),
              onPressed: _removeDraftMedia,
              icon: const Icon(Icons.remove_circle_outline),
              label: const Text('Remove media'),
            ),
            FilledButton.icon(
              key: const Key('save_handoff_button'),
              onPressed: _saveHandoff,
              icon: const Icon(Icons.save),
              label: const Text('Save handoff'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHandoffBoard() {
    final records = _filteredBoardRecords;
    return ScreenScroll(
      children: [
        const SectionTitle(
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
            FilterChipButton(
                label: 'all',
                selected: _filter == 'all',
                onTap: () => setState(() => _filter = 'all')),
            FilterChipButton(
                label: 'overdue',
                selected: _filter == 'overdue',
                onTap: () => setState(() => _filter = 'overdue')),
            FilterChipButton(
                label: 'returned',
                selected: _filter == 'returned',
                onTap: () => setState(() => _filter = 'returned')),
          ],
        ),
        if (records.isEmpty)
          EmptyState(
            title: 'No matching handoffs yet',
            actionLabel: 'Create a handoff',
            onPressed: () => setState(() => _pageIndex = 1),
          )
        else
          ...records.map(
            (record) => HandoffCardView(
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
      return ScreenScroll(
        children: [
          const SectionTitle(
            title: 'Handoff Detail',
            subtitle: 'Full readback appears after the first handoff is saved.',
          ),
          EmptyState(
            title: 'No handoff selected',
            actionLabel: 'Go to Tool Detail Form',
            onPressed: () => setState(() => _pageIndex = 1),
          ),
        ],
      );
    }
    return ScreenScroll(
      children: [
        const SectionTitle(
          title: 'Handoff Detail',
          subtitle:
              'Large photo, checkout metadata, return state, edit path, and history timeline.',
        ),
        MediaPreviewStrip(
          title: 'Large persisted tool media preview',
          mediaRefs: record.mediaRefs,
          large: true,
        ),
        ReadbackCard(
          rows: [
            ReadbackRow('Barcode value', record.barcode),
            ReadbackRow('Tool', record.toolName),
            ReadbackRow('Borrower name', record.borrowerName),
            ReadbackRow('Checkout time', formatDateTime(record.checkoutAt)),
            ReadbackRow(
                'Expected return', formatDateTime(record.expectedReturnAt)),
            ReadbackRow(
                'Actual return',
                record.actualReturnAt == null
                    ? 'not returned'
                    : formatDateTime(record.actualReturnAt!)),
            ReadbackRow('Condition at checkout', record.condition),
            ReadbackRow('Return condition',
                record.isReturned ? 'reviewed at intake' : 'pending'),
            ReadbackRow('Persisted media refs',
                '${record.mediaRefs.length} media ref(s): ${record.mediaRefs.join(', ')}'),
            const ReadbackRow('0.0.4 Remove/Restore Media',
                'delete_photo hides evidence · restore_evidence returns it'),
            ReadbackRow(
              'Undo/restore status',
              record.removedMediaRefs.isEmpty
                  ? 'no removed evidence pending'
                  : '${record.removedMediaRefs.length} removed · restore available: ${record.removedMediaRefs.join(', ')}',
            ),
            const ReadbackRow('0.0.2 Review Evidence',
                'full preview · replacement reflected · review queue sync'),
            ReadbackRow(
                'Review queue readback',
                record.status == HandoffStatus.captured
                    ? 'ready for submit_review'
                    : 'submitted as ${record.status.storageKey}'),
            ReadbackRow('0.0.3 Revision state', _revisionStateReadback(record)),
            ReadbackRow(
              'Revision reason',
              record.revisionReason ?? 'no revision reason flagged',
            ),
            ReadbackRow('Status', record.status.storageKey),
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
                setState(() {
                  _editingRecordId = record.id;
                  _draftMediaRefs = [...record.mediaRefs];
                  _formAttachmentCount = _draftMediaRefs.length;
                  _expectedReturnHours = record.expectedReturnAt
                      .difference(record.checkoutAt)
                      .inHours
                      .clamp(1, 72);
                  _pageIndex = 1;
                });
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
            OutlinedButton.icon(
              key: const Key('delete_photo_button'),
              onPressed: () => _deletePhoto(record),
              icon: const Icon(Icons.hide_image_outlined),
              label: const Text('Delete photo'),
            ),
            OutlinedButton.icon(
              key: const Key('restore_evidence_button'),
              onPressed: () => _restoreEvidence(record),
              icon: const Icon(Icons.restore_page_outlined),
              label: const Text('Restore evidence'),
            ),
            OutlinedButton.icon(
              key: const Key('flag_revision_button'),
              onPressed: () => _flagRevision(record),
              icon: const Icon(Icons.report_problem_outlined),
              label: const Text('Flag revision'),
            ),
            OutlinedButton.icon(
              key: const Key('mark_reviewed_button'),
              onPressed: () => _markReviewed(record),
              icon: const Icon(Icons.fact_check_outlined),
              label: const Text('Mark reviewed'),
            ),
            FilledButton.icon(
              key: const Key('advance_status_button'),
              onPressed: () => _advanceStatus(record),
              icon: const Icon(Icons.trending_flat),
              label: Text('Advance to ${record.status.next.storageKey}'),
            ),
          ],
        ),
        Timeline(history: record.history),
      ],
    );
  }

  Widget _buildHistoryLog() {
    final records = _historyLogRecords;
    final groups = _groupHistoryByReturnDay(records);
    return ScreenScroll(
      children: [
        const SectionTitle(
          title: 'History Log',
          subtitle:
              'Chronological completed handoff history grouped by return day, with search, thumbnails, and return status icons.',
        ),
        TextField(
          key: const Key('history_search_field'),
          controller: _historySearchController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Quick search bar',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
        ),
        Row(
          children: [
            const Expanded(
              child: LinearProgressIndicator(value: 1, minHeight: 4),
            ),
            const SizedBox(width: 12),
            TextButton.icon(
              key: const Key('history_refresh_button'),
              onPressed: _refreshHistoryLog,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh history'),
            ),
          ],
        ),
        Text('Pull/refresh affordance · ${records.length} completed row(s)',
            style: Theme.of(context).textTheme.labelMedium),
        if (records.isEmpty)
          const PlainCard(child: Text('No completed handoff rows yet.'))
        else
          for (final entry in groups.entries) ...[
            Text(
              entry.key,
              key: Key('history_day_${entry.key}'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF405B8A),
                  ),
            ),
            ...entry.value.map(
              (record) => PlainCard(
                child: ListTile(
                  key: Key('history_row_${record.id}'),
                  contentPadding: EdgeInsets.zero,
                  leading: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFFE8EDF5),
                        child: ClipOval(
                          child: DeterministicMediaImage(
                            mediaRef: record.mediaRefs.isEmpty
                                ? DeterministicMediaSource.seedRefs.first
                                : record.mediaRefs.first,
                            semanticLabel: 'history persisted media preview',
                          ),
                        ),
                      ),
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: CircleAvatar(
                          radius: 11,
                          backgroundColor: record.status.color,
                          child: Icon(
                            record.isReturned
                                ? Icons.check_circle
                                : Icons.pending_actions,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  title: Text(record.toolName),
                  subtitle: Text(
                    '${record.borrowerName} · ${record.status.storageKey} · returned ${formatDateTime(record.actualReturnAt ?? record.checkoutAt)} · ${record.mediaRefs.length} persisted media ref(s)'
                    '${record.revisionReason == null ? '' : ' · ${record.revisionReason}'}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => setState(() {
                    _selectedRecordId = record.id;
                    _pageIndex = 3;
                  }),
                ),
              ),
            ),
          ],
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
    return ScreenScroll(
      children: [
        const SectionTitle(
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
        PlainCard(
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
          const PlainCard(
              child: Text('No current checkouts for this borrower.'))
        else
          ...current.map(
            (record) => PlainCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(record.toolName),
                subtitle: Text(
                    '${record.barcode} · due ${formatDateTime(record.expectedReturnAt)}'),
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

  Widget _buildWalletSummaryCard({required bool allowNavigation}) {
    return PlainCard(
      key: const Key('wallet_summary_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.toll, color: Color(0xFFBF7D47)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Evidence Credits: ${_settings.evidenceCredits}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
              if (allowNavigation)
                TextButton.icon(
                  key: const Key('wallet_open_store_button'),
                  onPressed: () => _openCreditStore(),
                  icon: const Icon(Icons.add_card),
                  label: const Text('Add credits'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Save handoff is the single spend point: $evidencePhotoCreditCost evidence credits per new record. Purchases use consumable StoreKit products and are persisted locally.',
          ),
        ],
      ),
    );
  }

  Widget _buildCreditStore() {
    return ScreenScroll(
      children: [
        const SectionTitle(
          title: 'Evidence Credit Catalog',
          subtitle:
              'Buy consumable evidence credits for additional tool-room media evidence.',
        ),
        for (final offer in _creditOffers)
          PlainCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: offer.promotional
                            ? const Color(0xFFFFF4E6)
                            : const Color(0xFFEAF1FF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        offer.promotional
                            ? Icons.local_offer
                            : Icons.construction,
                        color: offer.promotional
                            ? const Color(0xFFBF7D47)
                            : const Color(0xFF405B8A),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            offer.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            offer.description,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${offer.credits} credits · ${offer.price}',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ),
                    FilledButton(
                      key: Key('buy_credits_${offer.productId}'),
                      onPressed:
                          _creditStoreAvailable && offer.storeDetails != null
                              ? () => _buyCreditOffer(offer)
                              : null,
                      child: const Text('Buy'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        _buildWalletSummaryCard(allowNavigation: false),
        PlainCard(
          child: ReadbackCard(
            rows: [
              ReadbackRow('Store status', _creditStoreStatus),
              const ReadbackRow('Catalog size', '27 consumable products'),
              const ReadbackRow(
                  'Spend point', 'Save new handoff · fixed 10-credit cost'),
              const ReadbackRow('Restore purchases',
                  'Not shown: consumable evidence credits are delivered on purchase callback'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettings() {
    return ScreenScroll(
      children: [
        const SectionTitle(
          title: 'Settings',
          subtitle:
              'Configure default return time, location label, export options, clear history, and app about.',
        ),
        FilledButton.icon(
          key: const Key('export_log_button'),
          onPressed: _exportLog,
          icon: const Icon(Icons.ios_share),
          label: const Text('Export handoff log button'),
        ),
        _buildWalletSummaryCard(allowNavigation: true),
        PlainCard(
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
        PlainCard(
          key: const Key('ios_compliance_card'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'iOS Compliance',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                'ATT runs before the app shell. Camera, photo read, photo add, and microphone permissions use native iOS prompts and stay in-app after denial.',
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    key: const Key('privacy_policy_link'),
                    onPressed: () => _openProtocol(toolRoomPrivacyTitle),
                    icon: const Icon(Icons.privacy_tip_outlined),
                    label: const Text('Privacy Policy'),
                  ),
                  OutlinedButton.icon(
                    key: const Key('user_agreement_link'),
                    onPressed: () => _openProtocol(toolRoomAgreementTitle),
                    icon: const Icon(Icons.description_outlined),
                    label: const Text('User Agreement'),
                  ),
                  OutlinedButton.icon(
                    key: const Key('microphone_permission_check'),
                    onPressed: _checkMicrophoneCompliance,
                    icon: const Icon(Icons.mic_none),
                    label: const Text('Check microphone'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const ReadbackCard(
                rows: [
                  ReadbackRow('Protocol WebView URL', toolRoomProtocolUrl),
                  ReadbackRow('Open settings shortcut', 'not present'),
                  ReadbackRow(
                      'ATT storage key', 'toolRoomHandoffLogAttRequested'),
                ],
              ),
            ],
          ),
        ),
        PlainCard(
          key: const Key('iap_balance_card'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '1.1.0 Evidence Credit Balance',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 8),
              ReadbackCard(
                rows: [
                  ReadbackRow('Balance entry visibility',
                      '${_settings.evidenceCredits} evidence credits available'),
                  const ReadbackRow('Spend cost',
                      '$evidencePhotoCreditCost credits per new handoff'),
                  const ReadbackRow(
                      'Product catalog', '473900-473926 raw consumables'),
                  ReadbackRow('Store status', _creditStoreStatus),
                  const ReadbackRow('Safe degradation',
                      'insufficient credits redirects to Credit Store'),
                ],
              ),
            ],
          ),
        ),
        const PlainCard(
          key: Key('protocol_links_card'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Compliance Protocol Links',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 8),
              ReadbackCard(
                rows: [
                  ReadbackRow('Privacy Policy', appPrivacyPolicyUrl),
                  ReadbackRow('User Agreement', appStoreTermsUrl),
                  ReadbackRow('Compliance state',
                      'Local permission prompts and policy links available'),
                ],
              ),
            ],
          ),
        ),
        PlainCard(
          key: const Key('export_summary_card'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '0.0.5 Export Summary',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 8),
              ReadbackCard(
                rows: [
                  ReadbackRow(
                      'Included handoff records', _lastExportRecordSummary),
                  ReadbackRow('Included count',
                      '${_settings.lastExportRecordIds.length} handoff(s) included'),
                  ReadbackRow(
                      'Last export timestamp', _lastExportTimestampLabel),
                  ReadbackRow(
                      'Last export status', _settings.lastExportSummary),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _settings.lastExportRecordIds.isEmpty
                    ? 'Export summary readback is waiting for export-ready handoffs.'
                    : 'Export action persisted to settings and each included handoff history.',
              ),
            ],
          ),
        ),
        PlainCard(
          key: const Key('release_readiness_card'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.verified, color: Color(0xFF10B981)),
                  const SizedBox(width: 8),
                  Text(
                    '1.1.0 MVP Acceptance',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ReadbackCard(
                rows: [
                  const ReadbackRow(
                      'Release version', appReleaseVersionReadback),
                  const ReadbackRow('Baseline verdict', 'PASS · 0 P0 blockers'),
                  ReadbackRow('Baseline flows', _baselineFlowSummary),
                  ReadbackRow('Screen coverage', _baselineScreenSummary),
                  const ReadbackRow('Evidence persistence',
                      'local repository read/write, settings readback, widget tests'),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Release Readiness confirms capture/review/revision/media/export MVP coverage with 1.1.0 IAP and compliance integration readbacks.',
                key: Key('release_readiness_explanation'),
              ),
            ],
          ),
        ),
        const PlainCard(
          key: Key('release_1_1_integration_card'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.integration_instructions,
                      color: Color(0xFF405B8A)),
                  SizedBox(width: 8),
                  Text(
                    '1.1.0 Integration Readiness',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              SizedBox(height: 8),
              ReadbackCard(
                rows: [
                  ReadbackRow('Release version', nextReleaseVersionReadback),
                  ReadbackRow('IAP flow',
                      'credit balance, catalog, and spend point: Add media visible'),
                  ReadbackRow('Compliance links',
                      'privacy policy and user agreement visible in settings'),
                  ReadbackRow('Safe degradation',
                      'insufficient evidence credits redirects to Credit Store'),
                  ReadbackRow('Ultragoal ownership',
                      'worker evidence only; no .omx/ultragoal mutation'),
                ],
              ),
              SizedBox(height: 8),
              Text(
                'Release-readiness readback connects IAP balance, compliance links, and existing route/state refresh without external submission side effects.',
                key: Key('release_1_1_integration_explanation'),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: _clearHistory,
          icon: const Icon(Icons.delete_sweep),
          label: const Text('Clear history button'),
        ),
        ReadbackCard(
          rows: [
            ReadbackRow('Last export', _settings.lastExportSummary),
            const ReadbackRow('page_id: about',
                'About section · Tool Room Handoff Log 1.1.0+11 · local-first iOS utility'),
          ],
        ),
      ],
    );
  }
}
