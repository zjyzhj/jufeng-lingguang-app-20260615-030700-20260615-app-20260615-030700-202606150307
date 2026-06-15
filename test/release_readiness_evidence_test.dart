import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final repoRoot = Directory.current;

  String readRepoFile(String relativePath) =>
      File('${repoRoot.path}/$relativePath').readAsStringSync();

  Map<String, dynamic> readJsonFile(String relativePath) =>
      jsonDecode(readRepoFile(relativePath)) as Map<String, dynamic>;

  group('1.1.0 release readiness evidence', () {
    test(
        'fake IAP smoke verifies StoreKit dependency and iOS plugin registrant',
        () {
      final pubspec = readRepoFile('pubspec.yaml');
      final lockfile = readRepoFile('pubspec.lock');
      final registrant = readRepoFile('ios/Runner/GeneratedPluginRegistrant.m');

      expect(pubspec, contains('in_app_purchase:'));
      expect(lockfile, contains('in_app_purchase_storekit'));
      expect(registrant, contains('InAppPurchasePlugin'));
      expect(registrant, contains('registerWithRegistrar'));
    });

    test('iOS privacy readiness is represented in fail-closed verdict', () {
      final pubspec = readRepoFile('pubspec.yaml');
      final infoPlist = readRepoFile('ios/Runner/Info.plist');
      final verdict = readJsonFile('.claude/package_quality_verdict.json');
      final blockers = (verdict['blockers'] as List<dynamic>).cast<String>();

      expect(infoPlist, contains('NSCameraUsageDescription'));
      if (pubspec.contains('app_tracking_transparency:') &&
          !infoPlist.contains('NSUserTrackingUsageDescription')) {
        expect(
          blockers,
          contains('att_usage_description_missing_if_tracking_runtime_ships'),
          reason:
              'ATT dependency without an Info.plist usage string must stay a release blocker.',
        );
      }
    });

    test('test and feature matrices cover 1.1.0 lanes and UltraQA blocker', () {
      final testMatrix = readRepoFile('.claude/test_matrix.md');
      final coverageMatrix = readRepoFile('.claude/feature_coverage_matrix.md');
      final layoutAudit = readRepoFile('.claude/stage4/layout_audit.md');
      final verdict = readJsonFile('.claude/package_quality_verdict.json');
      final corpus = [
        testMatrix,
        coverageMatrix,
        layoutAudit,
        jsonEncode(verdict),
      ].join('\n').toLowerCase();

      for (final expected in <String>[
        'iap',
        'stage 3b',
        'ios compliance',
        'stage 3a',
        'integration',
        'release readiness',
      ]) {
        expect(corpus, contains(expected));
      }

      expect(layoutAudit, contains('Settings release readiness card'));
      expect(verdict['status'], 'blocked');
      expect(verdict['blockers'], contains('ultraqa_pass_evidence_missing'));
    });
  });
}
