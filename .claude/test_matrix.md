# 1.1.0 Test Matrix — Tool Room Handoff Log

Updated: 2026-06-15T07:12:00Z
Owner: worker-4 tests/evidence/release readiness
Branch: dev/1.1.0

| Area | Required 1.1.0 lane | Automated check | Manual / evidence check | Status |
| --- | --- | --- | --- | --- |
| Fake IAP smoke | IAP Stage 3B | `flutter test test/release_readiness_evidence_test.dart` verifies `in_app_purchase`, `in_app_purchase_storekit`, and `InAppPurchasePlugin` registration. | Worker-1 must provide local StoreKit/fake purchase flow evidence before release promotion. | Covered by fail-closed test/evidence |
| iOS privacy/compliance | iOS compliance Stage 3A | `flutter test test/release_readiness_evidence_test.dart` verifies camera usage text and keeps ATT mismatch as a blocker when present. | Worker-2 must provide final Info.plist/privacy manifest/readiness evidence. | Covered by fail-closed test/evidence |
| Integration glue | integration glue | Existing `test/widget_test.dart` covers route, capture, detail, review, revision, media restore, export, history, and settings readbacks. | Worker-3 must provide integration handoff evidence for any new glue. | Covered by existing tests + pending handoff |
| Release readiness | release readiness | `flutter analyze` and `flutter test` logs are captured under `team_1_1_0/worker-4-tests/logs/`. | `package_quality_verdict.json` remains blocked until UltraQA PASS and worker lane evidence exists. | Blocked until UltraQA PASS |
| Layout audit | release readiness | Widget coverage exercises Settings release readiness card and main chain accessibility. | `.claude/stage4/layout_audit.md` records no known P0 layout blockers from code inspection; simulator/UltraQA still required. | Evidence recorded |

## Required commands

```bash
flutter analyze
flutter test
flutter test test/release_readiness_evidence_test.dart
```

## Fail-closed rule

The package is not release-ready until `.claude/package_quality_verdict.json` has `status: pass` and the blocker list is empty after UltraQA PASS evidence is attached. Worker-4 intentionally leaves blockers visible while upstream lane evidence is incomplete.
