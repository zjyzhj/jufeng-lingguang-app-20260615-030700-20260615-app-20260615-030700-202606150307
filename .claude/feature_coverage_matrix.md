# 1.1.0 Feature Coverage Matrix

Updated: 2026-06-15T07:12:00Z
Product: Tool Room Handoff Log

| Feature / contract | Source of truth | Current coverage | Release risk |
| --- | --- | --- | --- |
| IAP Stage 3B | `pubspec.yaml`, `pubspec.lock`, `ios/Runner/GeneratedPluginRegistrant.m` | Static fake-IAP smoke test confirms StoreKit package and plugin registration. | Needs worker-1 fake purchase/local StoreKit behavior evidence. |
| iOS compliance Stage 3A | `ios/Runner/Info.plist`, compliance artifacts | Camera usage description is present. ATT dependency currently requires either `NSUserTrackingUsageDescription` or removal/no-runtime-use proof. | Blocked until worker-2 compliance evidence closes ATT/privacy scope. |
| integration glue | `lib/`, `test/widget_test.dart` | Existing widget suite covers seven screens and handoff lifecycle readbacks. | Needs worker-3 handoff for any new route/service glue. |
| release readiness | `.claude/package_quality_verdict.json`, `team_1_1_0/worker-4-tests/` | Worker-4 captures analyze/test logs, dirty-worktree start/end, and fail-closed verdict. | Blocked until UltraQA PASS and all worker evidence is integrated. |
| Layout/readback | `lib/screens/handoff_home_page.dart`, `.claude/stage4/layout_audit.md` | Settings release readiness card and existing MVP flow readback are covered by widget tests. | Simulator/visual UltraQA still required for final release branch promotion. |

## Worker-1 Stage 3B update

- skill_name: setup-iap
- Status: passed for local app-side IAP Stage 3B behavior.
- Evidence: `test/iap_stage3b_test.dart`, `.claude/stage3/iap_tracker.md`, `.claude/stage3/iap_closeout_review.md`.
- Commands: `flutter analyze` PASS; `flutter test test/iap_stage3b_test.dart` PASS; `flutter test` PASS.
- Fake smoke boundary: local/widget fake smoke covers catalog, entry, spend, persistence, and safe StoreKit-unavailable UI; real Apple sandbox billing remains manual handoff.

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
