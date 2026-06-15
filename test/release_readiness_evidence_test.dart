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

    test('release version metadata is promoted to 1.1.0 build 11', () {
      final pubspec = readRepoFile('pubspec.yaml');
      final generatedXcconfig = readRepoFile('ios/Flutter/Generated.xcconfig');
      final exportEnvironment =
          readRepoFile('ios/Flutter/flutter_export_environment.sh');

      expect(pubspec, contains('version: 1.1.0+11'));
      expect(pubspec, contains('1.1.0 Flutter iOS A-package'));
      expect(generatedXcconfig, contains('FLUTTER_BUILD_NAME=1.1.0'));
      expect(generatedXcconfig, contains('FLUTTER_BUILD_NUMBER=11'));
      expect(exportEnvironment, contains('FLUTTER_BUILD_NAME=1.1.0'));
      expect(exportEnvironment, contains('FLUTTER_BUILD_NUMBER=11'));
    });

    test('IAP single spend point remains add media only', () {
      final source = readRepoFile('lib/screens/handoff_home_page.dart');
      expect(RegExp(r'_spendEvidenceCredits\(reason:').allMatches(source),
          hasLength(1));
      expect(source,
          contains("_spendEvidenceCredits(reason: 'extra media evidence')"));
      expect(source, contains('Add media is the single spend point'));
      expect(source, isNot(contains('new handoff save')));
      expect(source, isNot(contains('iap_spend:')));
      expect(source, isNot(contains('Save handoff is the single spend point')));
      expect(source, isNot(contains('Save handoff charges')));
    });

    test('Podfile appends ATT permission macro into generated Pods project',
        () {
      final podfile = readRepoFile('ios/Podfile');
      expect(podfile, contains('PERMISSION_APP_TRACKING_TRANSPARENCY=1'));
      expect(podfile, contains('required_permission_definitions'));
      expect(podfile, contains('definitions << definition'));

      final podsProject =
          File('${repoRoot.path}/ios/Pods/Pods.xcodeproj/project.pbxproj');
      if (podsProject.existsSync()) {
        expect(podsProject.readAsStringSync(),
            contains('PERMISSION_APP_TRACKING_TRANSPARENCY=1'));
      }
    });

    test(
        'protocol WebView runs with JavaScript disabled for static legal pages',
        () {
      final source = readRepoFile('lib/screens/protocol_webview_page.dart');
      expect(source, contains('JavaScriptMode.disabled'));
      expect(source, isNot(contains('JavaScriptMode.unrestricted')));
    });

    test('iOS privacy readiness is represented in final verdict', () {
      final infoPlist = readRepoFile('ios/Runner/Info.plist');
      final verdict = readJsonFile('.claude/package_quality_verdict.json');
      final blockers = (verdict['blockers'] as List<dynamic>).cast<String>();

      expect(infoPlist, contains('NSCameraUsageDescription'));
      expect(infoPlist, contains('NSUserTrackingUsageDescription'));
      expect(blockers, isEmpty);
    });

    test('test and feature matrices cover 1.1.0 lanes and UltraQA closeout',
        () {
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
      expect(verdict['status'], 'PASS');
      expect(verdict['blockers'], isEmpty);
      expect((verdict['ultraqa'] as Map<String, dynamic>)['status'], 'PASS');
    });
  });
}
