# Stage 3B IAP Tracker — Tool Room Handoff Log 1.1.0

Updated: 2026-06-15T07:27:32Z
skill_name: setup-iap
Owner: worker-1
Branch: dev/1.1.0

## Planning / Next Actions

- Scope: Flutter `in_app_purchase` consumable evidence-credit catalog, credit balance persistence, purchase stream delivery, Credit Store UI, normal-flow wallet entry, and the single 10-credit spend point.
- Files: `lib/models/tool_credit_product.dart`, `lib/models/app_settings.dart`, `lib/screens/handoff_home_page.dart`, `lib/main.dart`, `test/iap_stage3b_test.dart`, `.claude/stage3/iap_tracker.md`, `.claude/stage3/iap_closeout_review.md`, `.claude/test_matrix.md`, `.claude/feature_coverage_matrix.md`, `.claude/event_log.ndjson`.
- Order: preserve peer compliance/release changes, normalize IAP naming to evidence credits, bind spend to Add media, add widget/catalog regression tests, run analyze/test, write evidence.
- Verification: `flutter analyze`; `flutter test`; targeted `flutter test test/iap_stage3b_test.dart`.
- Fake platform smoke: App-side fake smoke is covered by widget-driven Credit Store and Add-media spend tests. It proves catalog, UI entry, local delivery/readback, and spend behavior. It does not prove Apple sandbox billing.
- Risks: real StoreKit product resolution still requires App Store Connect/sandbox; no local `.storekit` file is present; final release remains blocked by UltraQA and aggregate lane integration.

## IAP Contract Checklist

| Item | Status | Evidence |
| --- | --- | --- |
| three_layer_init | passed | `lib/screens/handoff_home_page.dart` initializes purchase stream, checks `isAvailable`, queries StoreKit product details, and safely degrades when unavailable. |
| product_catalog_27_items | passed | `lib/models/tool_credit_product.dart`; `test/iap_stage3b_test.dart` asserts 27 IDs, unique range 473900-473926, 8 promotional products. |
| product_code_override_applied | passed | Product IDs are literal App Store IDs `473900` through `473926` with no bundle prefix in `toolCreditCatalog`. |
| purchase_flow_complete | passed | Credit Store buttons call `buyConsumable(autoConsume: true)` when StoreKit details resolve; unavailable products show status instead of crashing. |
| transaction_cleanup_complete | passed | `_handlePurchaseUpdates` calls `completePurchase` when `pendingCompletePurchase` is true. |
| coin_delivery_idempotent | passed | Delivery key stored in `AppSettings.processedPurchaseKeys`; duplicate purchase callbacks are ignored. |
| virtual_currency_persistence | passed | `AppSettings.evidenceCredits` and `processedPurchaseKeys` persist through repository/settings JSON. |
| single_spend_point_bound | passed | `test/iap_stage3b_test.dart` verifies `add_media_button` spends credits; no handoff save charge remains. |
| spend_point_cost_fixed_10 | passed | `evidencePhotoCreditCost = 10`; test verifies 100 -> 90 after one Add media action. |
| spend_point_notice_visible | passed | Tool detail form and wallet summary show fixed 10-credit cost. |
| balance_refresh_global | passed | Purchase callback updates `_settings.evidenceCredits`, store status, and status header message. |
| balance_entry_navigation | passed | Wallet summary includes `wallet_open_store_button`; scan page includes Credit Store entry. |
| iap_entry_accessible_from_normal_flow | passed | Credit Store page is in primary navigation/page inventory and reachable from wallet/scan flow. |
| themed_product_logo_non_system_coin | passed | Store cards use tool-room themed `Icons.toll`/credit messaging, not generic system coin copy. |
| iap_page_ui_complete | passed | `Credit Store` renders status, wallet summary, catalog cards, purchase buttons, and unavailable-state copy. |
| small_screen_card_layout_safe | passed | Cards use scrollable `ScreenScroll`, `Wrap`, and constrained text; widget tests render the store route. |

## IAP Contract Evidence Map

- Code: `lib/models/tool_credit_product.dart`, `lib/models/app_settings.dart`, `lib/screens/handoff_home_page.dart`, `lib/main.dart`.
- Tests: `test/iap_stage3b_test.dart`, `test/widget_test.dart`.
- Logs: `../team_1_1_0/worker-1-iap/logs/final2_flutter_analyze.log`, `../team_1_1_0/worker-1-iap/logs/final2_flutter_test.log`.
- Fake smoke vs StoreKit: `flutter test test/iap_stage3b_test.dart` is app-side fake/local smoke; real Apple sandbox purchase validation is not performed in this worker lane.

## Verification Evidence

- PASS: `flutter analyze` → No issues found.
- PASS: `TMPDIR=/Volumes/zjySD/flutter_tmp_worker1 flutter test test/iap_stage3b_test.dart` → All tests passed, including fake StoreKit purchase delivery and completion.
- PASS: `TMPDIR=/Volumes/zjySD/flutter_tmp_worker1 flutter test` → All tests passed.

- PASS: `TMPDIR=/Volumes/zjySD/flutter_tmp_worker1 flutter build ios --simulator --debug --no-codesign` → Built `build/ios/iphonesimulator/Runner.app`.

## Open Release Notes

- No `.storekit` file was present; this is not a Stage 3B blocker for app-side logic but remains useful for later sandbox/simulator purchase validation.
- Aggregate release gate remains fail-closed until worker lane evidence, UltraQA, and leader-owned release integration complete.

- PASS: `flutter build ios --simulator --no-codesign` → `team_1_1_0/worker-1-iap/logs/flutter_build_ios_simulator.log`.


## MainAgent UltraQA repair
- lazy StoreKit initialization repaired: startup/home page no longer subscribes to purchaseStream, calls isAvailable, or queries product details; Credit Store entry schedules initialization and keeps one purchaseStream listener.
- restored terminal state handled and completed without issuing consumable credits; duplicate purchase keys remain idempotent.


## MainAgent final review repair — 2026-06-15T08:15:58Z
- Code-review blocker fixed: Add media is the only 10-credit spend point; saving a new handoff no longer checks, spends, deducts, or writes `iap_spend` history.
- Regression evidence: `test/iap_stage3b_test.dart` now covers both fake StoreKit delivery and the no-spend save path; `test/release_readiness_evidence_test.dart` has a static single-spend guard.
- Verification: `flutter analyze` PASS; `flutter test test/iap_stage3b_test.dart` PASS; `flutter test test/release_readiness_evidence_test.dart` PASS.
