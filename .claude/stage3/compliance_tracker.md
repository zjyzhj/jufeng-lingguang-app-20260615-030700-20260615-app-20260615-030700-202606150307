# Stage 3A iOS Compliance Tracker

## Planning / Next Actions
- Scope: ATT before runApp, camera/photo read/photo add/microphone permissions, Podfile macros, Info.plist strings, protocol WebView entries, light mode, iOS 14 minimum, relative media reference storage/rebuild.
- Files: `lib/main.dart`, `lib/services/ios_compliance_service.dart`, `lib/data/deterministic_scanner_adapter.dart`, `lib/data/media_reference_paths.dart`, `lib/data/shared_preferences_handoff_repository.dart`, `lib/screens/handoff_home_page.dart`, `lib/screens/protocol_webview_page.dart`, `ios/Runner/Info.plist`, `ios/Podfile`, `ios/Flutter/AppFrameworkInfo.plist`, `.claude/test_matrix.md`, `.claude/event_log.ndjson`.
- Order: audit existing implementation, add missing Flutter dependencies/services, wire real user flows, patch native iOS configuration, update evidence artifacts, run analyze/tests/plist/static compliance checks.
- Verification: `flutter analyze`, `flutter test`, `plutil -lint`, targeted grep for ATT + permissions + developer.apple.com WebView + no `openAppSettings`.
- Risks: iOS native prompts cannot be visually accepted in headless tests; WebView loading is represented by route/widget/static URL evidence; relative path rebuild is utility-backed because media previews are deterministic local refs.

## Compliance Contract Checklist
| Item | Status | Evidence |
| --- | --- | --- |
| att_requested_at_app_start | passed | `lib/main.dart` awaits `ToolRoomIosComplianceService.resolveToolRoomAttBeforeRunApp()` before `runApp`; `flutter analyze` PASS. |
| att_prefixed_storage_key | passed | `lib/services/ios_compliance_service.dart` key `toolRoomHandoffLogAttRequested`; grep PASS. |
| tracking_usage_description_localized | passed | `ios/Runner/Info.plist` `NSUserTrackingUsageDescription`; `plutil -lint` PASS. |
| permission_keys_complete | passed | `ios/Runner/Info.plist` contains tracking/camera/photos/photos add/microphone keys; grep PASS. |
| permission_copy_matches_real_usage | passed | Info.plist strings mention scanner, library evidence import, audit export, voice-note audits; `plutil -lint` PASS. |
| podfile_macros_configured | passed | `ios/Podfile` has `PERMISSION_CAMERA`, `PERMISSION_MICROPHONE`, `PERMISSION_PHOTOS`, `PERMISSION_PHOTOS_ADD_ONLY`, `PERMISSION_APP_TRACKING_TRANSPARENCY`; grep PASS. |
| relative_path_storage_only | passed | `ToolRoomMediaReferencePaths.normalizeRelativeMediaRef` and repository save sanitization; `flutter test` PASS. |
| runtime_path_rebuild_correct | passed | `ToolRoomMediaReferencePaths.rebuildFullMediaPath` rebuilds under app documents dir; `flutter analyze` PASS. |
| image_refill_uses_rebuilt_full_path | passed | deterministic preview refs are normalized before Image.memory rendering; no absolute refs persisted; `flutter test` PASS. |
| privacy_policy_entry_present | passed | Settings `privacy_policy_link` opens `ProtocolWebViewPage`; widget tests PASS. |
| user_agreement_entry_present | passed | Settings `user_agreement_link` opens `ProtocolWebViewPage`; widget tests PASS. |
| protocol_webview_accessible | passed | `ProtocolWebViewPage` loads `https://developer.apple.com/support/terms/`; grep PASS. |
| small_screen_protocol_layout_safe | passed | Settings uses `ScreenScroll`; `flutter test` PASS. |

## Compliance Contract Evidence Map
- ATT startup: `lib/main.dart`, `lib/services/ios_compliance_service.dart`.
- Native permissions: `ios/Runner/Info.plist`, `ios/Podfile`, `lib/services/ios_compliance_service.dart`.
- Protocol entries: `lib/screens/handoff_home_page.dart`, `lib/screens/protocol_webview_page.dart`.
- Relative storage/rebuild: `lib/data/media_reference_paths.dart`, `lib/data/shared_preferences_handoff_repository.dart`, `lib/widgets/handoff_widgets.dart`.
- Verification: worker evidence under `team_1_1_0/worker-2-compliance/`.

## Blockers
- None for Stage 3A source compliance. Native iOS prompt appearance remains device/simulator runtime evidence, not headless widget-test evidence.


## MainAgent final review repair — 2026-06-15T08:15:58Z
- Podfile macro generation repaired: `GCC_PREPROCESSOR_DEFINITIONS` now appends required permission macros instead of using `||=`, preserving `PERMISSION_APP_TRACKING_TRANSPARENCY=1` even when CocoaPods seeds inherited definitions.
- `pod install` PASS regenerated `ios/Pods/Pods.xcodeproj/project.pbxproj`; grep confirmed `PERMISSION_APP_TRACKING_TRANSPARENCY=1` in the generated Pods project.
- Protocol WebView hardening: static legal pages now use `JavaScriptMode.disabled`.
- Verification: `flutter analyze` PASS; `flutter test test/release_readiness_evidence_test.dart` PASS.
