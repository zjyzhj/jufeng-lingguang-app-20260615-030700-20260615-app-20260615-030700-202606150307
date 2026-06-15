import '../services/ios_compliance_service.dart';

class ScannerResult {
  const ScannerResult({required this.barcode, required this.source});

  final String barcode;
  final String source;
}

class DeterministicScannerAdapter {
  const DeterministicScannerAdapter();

  Future<bool> requestCameraPermission() =>
      ToolRoomIosComplianceService.requestToolRoomCameraAccess();

  Future<ScannerResult> scanNextTag({String fallback = 'TAG-4821'}) async {
    return ScannerResult(
      barcode: fallback,
      source: 'deterministic-ios-scanner-adapter',
    );
  }
}
