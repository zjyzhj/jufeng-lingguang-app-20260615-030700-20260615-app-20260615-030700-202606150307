import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
import 'package:tool_room_handoff_log/main.dart';

class FakeIapPlatform extends InAppPurchasePlatform {
  final StreamController<List<PurchaseDetails>> _controller =
      StreamController<List<PurchaseDetails>>.broadcast();

  String? lastBoughtProductId;
  bool? lastAutoConsume;
  int completedPurchases = 0;
  int availabilityChecks = 0;
  int productQueryCount = 0;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _controller.stream;

  @override
  Future<bool> isAvailable() async {
    availabilityChecks += 1;
    return true;
  }

  @override
  Future<ProductDetailsResponse> queryProductDetails(
      Set<String> identifiers) async {
    productQueryCount += 1;
    return ProductDetailsResponse(
      productDetails: [
        for (final id in identifiers)
          ProductDetails(
            id: id,
            title: 'Evidence Pack $id',
            description: 'Fake StoreKit pack $id',
            price: toolCreditProductById(id)?.fallbackPrice ?? r'$0.99',
            rawPrice: 0.99,
            currencyCode: 'USD',
            currencySymbol: r'$',
          ),
      ],
      notFoundIDs: const [],
    );
  }

  @override
  Future<bool> buyConsumable({
    required PurchaseParam purchaseParam,
    bool autoConsume = true,
  }) async {
    lastBoughtProductId = purchaseParam.productDetails.id;
    lastAutoConsume = autoConsume;
    final purchase = PurchaseDetails(
      purchaseID: 'fake-${purchaseParam.productDetails.id}-tx',
      productID: purchaseParam.productDetails.id,
      verificationData: PurchaseVerificationData(
        localVerificationData: 'local-${purchaseParam.productDetails.id}',
        serverVerificationData: 'server-${purchaseParam.productDetails.id}',
        source: 'fake_storekit',
      ),
      transactionDate: DateTime(2026, 6, 15).millisecondsSinceEpoch.toString(),
      status: PurchaseStatus.purchased,
    )..pendingCompletePurchase = true;
    _controller.add([purchase]);
    return true;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    completedPurchases += 1;
  }

  Future<void> dispose() => _controller.close();
}

void main() {
  group('IAP Stage 3B evidence credit contract', () {
    test('catalog has the required 27 consumable product IDs and defaults', () {
      expect(initialEvidenceCreditBalance, 100);
      expect(evidencePhotoCreditCost, 10);
      expect(toolCreditCatalog, hasLength(27));
      expect(toolCreditCatalog.map((product) => product.productId).toSet(),
          hasLength(27));
      expect(toolCreditCatalog.first.productId, '473900');
      expect(toolCreditCatalog.last.productId, '473926');
      expect(toolCreditCatalog.where((product) => product.promotional),
          hasLength(8));
      expect(toolCreditProductById('473900')?.credits, 110);
      expect(toolCreditProductById('473926')?.credits, 17000);
      expect(toolCreditProductById('missing'), isNull);
    });

    testWidgets('home page does not trigger StoreKit before Credit Store entry',
        (tester) async {
      final fakePlatform = FakeIapPlatform();
      InAppPurchasePlatform.instance = fakePlatform;

      await tester.pumpWidget(
        MaterialApp(
          home: HandoffHomePage(repository: MemoryHandoffRepository()),
        ),
      );
      await tester.pumpAndSettle();

      expect(fakePlatform.availabilityChecks, 0);
      expect(fakePlatform.productQueryCount, 0);
      expect(fakePlatform.lastBoughtProductId, isNull);

      await fakePlatform.dispose();
    });

    testWidgets('wallet entry opens credit store with 27 purchase buttons',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HandoffHomePage(
            repository: MemoryHandoffRepository(),
            initialPageId: creditStorePageId,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Credit Store'), findsWidgets);
      expect(find.byKey(const Key('wallet_summary_card')), findsOneWidget);
      expect(find.textContaining('Evidence Credits: 100'), findsWidgets);
      expect(find.textContaining('27 consumable products'), findsOneWidget);
      expect(find.textContaining('fixed 10-credit cost'), findsOneWidget);
      for (final product in toolCreditCatalog) {
        expect(find.byKey(Key('buy_credits_${product.productId}')),
            findsOneWidget);
      }
    });

    testWidgets(
        'fake StoreKit purchase delivers credits and completes transaction',
        (tester) async {
      final fakePlatform = FakeIapPlatform();
      InAppPurchasePlatform.instance = fakePlatform;
      final repository = MemoryHandoffRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: HandoffHomePage(
            repository: repository,
            initialPageId: creditStorePageId,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(
          find.byType(SingleChildScrollView).first, const Offset(0, -170));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('buy_credits_473900')));
      await tester.pumpAndSettle();

      expect(fakePlatform.lastBoughtProductId, '473900');
      expect(fakePlatform.lastAutoConsume, isTrue);
      expect(fakePlatform.completedPurchases, 1);
      expect(
          find.textContaining('Delivered 110 evidence credits'), findsWidgets);
      final settings = await repository.loadSettings();
      expect(settings.evidenceCredits, 210);
      expect(settings.processedPurchaseKeys, contains('fake-473900-tx'));

      await fakePlatform.dispose();
    });

    testWidgets(
        'restored consumable callback is completed without adding credits',
        (tester) async {
      final fakePlatform = FakeIapPlatform();
      InAppPurchasePlatform.instance = fakePlatform;
      final repository = MemoryHandoffRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: HandoffHomePage(
            repository: repository,
            initialPageId: creditStorePageId,
          ),
        ),
      );
      await tester.pumpAndSettle();

      fakePlatform._controller.add([
        PurchaseDetails(
          purchaseID: 'restored-473900-tx',
          productID: '473900',
          verificationData: PurchaseVerificationData(
            localVerificationData: 'local-restored',
            serverVerificationData: 'server-restored',
            source: 'fake_storekit',
          ),
          transactionDate:
              DateTime(2026, 6, 15).millisecondsSinceEpoch.toString(),
          status: PurchaseStatus.restored,
        )..pendingCompletePurchase = true,
      ]);
      await tester.pumpAndSettle();

      expect(fakePlatform.completedPurchases, 1);
      final settings = await repository.loadSettings();
      expect(settings.evidenceCredits, 100);
      expect(settings.processedPurchaseKeys, isEmpty);
      expect(find.textContaining('Restored transaction cleaned'), findsWidgets);

      await fakePlatform.dispose();
    });

    testWidgets('saving a new handoff does not spend evidence credits',
        (tester) async {
      final repository = MemoryHandoffRepository();
      await tester.pumpWidget(ToolHandoffApp(repository: repository));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('capture_tag_button')));
      await tester.tap(find.byKey(const Key('capture_tag_button')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('save_handoff_button')));
      await tester.tap(find.byKey(const Key('save_handoff_button')));
      await tester.pumpAndSettle();

      final settings = await repository.loadSettings();
      expect(settings.evidenceCredits, 100);
      expect(settings.lastSpendSummary, 'No credit spend yet');
      expect(find.textContaining('spent 10 credits'), findsNothing);
    });

    testWidgets(
        'adding extra media spends exactly 10 persisted evidence credits',
        (tester) async {
      final repository = MemoryHandoffRepository();
      await tester.pumpWidget(ToolHandoffApp(repository: repository));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('capture_tag_button')));
      await tester.tap(find.byKey(const Key('capture_tag_button')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('add_media_button')));
      await tester.tap(find.byKey(const Key('add_media_button')));
      await tester.pumpAndSettle();

      expect(find.textContaining('spent 10 credits'), findsWidgets);
      expect(find.textContaining('90 left'), findsWidgets);
      final settings = await repository.loadSettings();
      expect(settings.evidenceCredits, 90);
    });

    testWidgets(
        'insufficient evidence credits routes to credit store instead of adding media',
        (tester) async {
      final repository = MemoryHandoffRepository(
        initialSettings: AppSettings.defaults.copyWith(evidenceCredits: 5),
      );
      await tester.pumpWidget(ToolHandoffApp(repository: repository));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('capture_tag_button')));
      await tester.tap(find.byKey(const Key('capture_tag_button')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('add_media_button')));
      await tester.tap(find.byKey(const Key('add_media_button')));
      await tester.pumpAndSettle();

      expect(find.text('Credit Store'), findsWidgets);
      final settings = await repository.loadSettings();
      expect(settings.evidenceCredits, 5);
    });
  });
}
