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
