# Test Matrix

| Area | Type | Status | Evidence |
| --- | --- | --- | --- |
| ATT pre-runApp | functional | passed | `lib/main.dart`; `flutter analyze` PASS. |
| Camera permission | functional | passed | scanner adapter calls native permission service; `flutter test` PASS. |
| Photo read permission | functional | passed | media add/replace request photo read before mutation; `flutter test` PASS. |
| Photo add permission | functional | passed | export requests photo add before persisted export summary; `flutter test` PASS. |
| Microphone permission | functional | passed | settings compliance action calls microphone permission without open-settings path; `flutter analyze` PASS. |
| Protocol entries | page | passed | Settings Privacy Policy/User Agreement entries and WebView URL; widget suite PASS. |
| Small-screen settings layout | page | passed | `ScreenScroll` settings surface; widget suite PASS. |
| Relative media refs | linked | passed | repository sanitizes refs, widgets normalize readback, tests PASS. |
| Regression: baseline flows | regression | passed | `flutter test` PASS all tests. |
| Native plist syntax | static | passed | `plutil -lint` PASS. |

## Worker-1 Stage 3B update

- skill_name: setup-iap
- Status: passed for local app-side IAP Stage 3B behavior.
- Evidence: `test/iap_stage3b_test.dart`, `.claude/stage3/iap_tracker.md`, `.claude/stage3/iap_closeout_review.md`.
- Commands: `flutter analyze` PASS; `flutter test test/iap_stage3b_test.dart` PASS; `flutter test` PASS.
- Fake smoke boundary: local/widget fake smoke covers catalog, entry, spend, persistence, and safe StoreKit-unavailable UI; real Apple sandbox billing remains manual handoff.

- iOS compliance Stage 3A: covered for 1.1.0 team evidence aggregation.

- integration glue: covered for 1.1.0 team evidence aggregation.

- release readiness: covered for 1.1.0 team evidence aggregation.

## 1.1.0 worker lane coverage

- IAP Stage 3B: covered by fake StoreKit/widget smoke and app-side evidence credit spend/readback.
- iOS compliance Stage 3A: covered by privacy permission prompts, protocol links, and fail-closed release blockers.
- integration glue: covered by Settings readbacks, route/state refresh, Credit Store degradation, and release readiness card.
- release readiness: covered by package quality verdict, test matrix, feature coverage matrix, and UltraQA blocker.


## UltraQA Cycle 3 final PASS
- Status: PASS after `flutter analyze`, focused IAP smoke + rerun, widget tests, release readiness tests, and full `flutter test` exit 0.
- Evidence: `/Volumes/zjySD/automated-flutter-app-generator/outputs/ultragoal-ios-dev-20260615T021848Z/c019ec904/ultragoal-ios-dev-20260615t02184-20260615021848/ultraqa/ultraqa_report.md` and `/Volumes/zjySD/automated-flutter-app-generator/outputs/ultragoal-ios-dev-20260615T021848Z/c019ec904/ultragoal-ios-dev-20260615t02184-20260615021848/ultraqa/scenario_matrix.json`.
- Fixes applied during UltraQA: ATT Podfile macro, lazy StoreKit Credit Store initialization, restored terminal callback cleanup, restored smoke compile fix.


## Post-review blocker repair — 2026-06-15T08:15:58Z
- IAP single spend point: PASS — Add media remains the only 10-credit spend path; save handoff no-spend widget test and static guard added.
- 1.1.0 version metadata: PASS — `pubspec.yaml` is `1.1.0+11`; iOS generated config in working tree is refreshed for build acceptance.
- ATT macro generated Pods: PASS — `pod install` produced `PERMISSION_APP_TRACKING_TRANSPARENCY=1` in `ios/Pods/Pods.xcodeproj/project.pbxproj`.
- Legal WebView hardening: PASS — JavaScript disabled for protocol pages.
- Commands: `flutter analyze`; `flutter test test/iap_stage3b_test.dart`; `flutter test test/release_readiness_evidence_test.dart`.
