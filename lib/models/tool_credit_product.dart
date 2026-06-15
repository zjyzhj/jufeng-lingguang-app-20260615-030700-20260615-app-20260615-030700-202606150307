import 'package:in_app_purchase/in_app_purchase.dart';

class ToolCreditProduct {
  const ToolCreditProduct({
    required this.productId,
    required this.credits,
    required this.fallbackPrice,
    required this.promotional,
  });

  final String productId;
  final int credits;
  final String fallbackPrice;
  final bool promotional;

  String get displayName => promotional
      ? 'Rush evidence pack · $credits credits'
      : 'Evidence credit pack · $credits credits';
}

class ToolCreditOffer {
  const ToolCreditOffer({required this.product, this.storeDetails});

  final ToolCreditProduct product;
  final ProductDetails? storeDetails;

  String get productId => product.productId;
  int get credits => product.credits;
  bool get promotional => product.promotional;
  String get price => storeDetails?.price ?? product.fallbackPrice;
  String get title => storeDetails?.title ?? product.displayName;
  String get description =>
      storeDetails?.description ??
      'Adds ${product.credits} evidence credits for additional media slots.';
}

const initialEvidenceCreditBalance = 100;
const evidencePhotoCreditCost = 10;
const iapHandoffSpendCost = evidencePhotoCreditCost;
const iapProductRangeReadback = '473900-473926 · 27 consumable credit packs';

const toolCreditCatalog = <ToolCreditProduct>[
  ToolCreditProduct(
      productId: '473900',
      credits: 110,
      fallbackPrice: '\$0.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473901',
      credits: 210,
      fallbackPrice: '\$1.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473902',
      credits: 310,
      fallbackPrice: '\$2.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473903',
      credits: 400,
      fallbackPrice: '\$3.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473904',
      credits: 520,
      fallbackPrice: '\$4.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473905',
      credits: 630,
      fallbackPrice: '\$5.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473906',
      credits: 740,
      fallbackPrice: '\$6.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473907',
      credits: 1000,
      fallbackPrice: '\$8.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473908',
      credits: 1200,
      fallbackPrice: '\$9.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473909',
      credits: 1600,
      fallbackPrice: '\$12.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473910',
      credits: 2000,
      fallbackPrice: '\$15.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473911',
      credits: 2600,
      fallbackPrice: '\$19.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473912',
      credits: 3300,
      fallbackPrice: '\$24.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473913',
      credits: 4200,
      fallbackPrice: '\$29.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473914',
      credits: 4900,
      fallbackPrice: '\$34.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473915',
      credits: 6000,
      fallbackPrice: '\$39.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473916',
      credits: 8000,
      fallbackPrice: '\$49.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473917',
      credits: 14000,
      fallbackPrice: '\$79.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473918',
      credits: 14998,
      fallbackPrice: '\$99.99',
      promotional: false),
  ToolCreditProduct(
      productId: '473919',
      credits: 520,
      fallbackPrice: '\$1.99',
      promotional: true),
  ToolCreditProduct(
      productId: '473920',
      credits: 800,
      fallbackPrice: '\$2.99',
      promotional: true),
  ToolCreditProduct(
      productId: '473921',
      credits: 1300,
      fallbackPrice: '\$4.99',
      promotional: true),
  ToolCreditProduct(
      productId: '473922',
      credits: 1500,
      fallbackPrice: '\$5.99',
      promotional: true),
  ToolCreditProduct(
      productId: '473923',
      credits: 2700,
      fallbackPrice: '\$11.99',
      promotional: true),
  ToolCreditProduct(
      productId: '473924',
      credits: 2900,
      fallbackPrice: '\$12.99',
      promotional: true),
  ToolCreditProduct(
      productId: '473925',
      credits: 7200,
      fallbackPrice: '\$34.99',
      promotional: true),
  ToolCreditProduct(
      productId: '473926',
      credits: 17000,
      fallbackPrice: '\$79.99',
      promotional: true),
];

ToolCreditProduct? toolCreditProductById(String productId) {
  for (final product in toolCreditCatalog) {
    if (product.productId == productId) {
      return product;
    }
  }
  return null;
}
