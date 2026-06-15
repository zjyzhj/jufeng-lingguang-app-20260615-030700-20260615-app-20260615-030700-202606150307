# Project Harness

- tech_stack: flutter
- target_branch: dev/1.1.0
- app_name: Tool Room Handoff Log

## Required Commands
- flutter pub get
- flutter analyze
- flutter test
- plutil -lint ios/Runner/Info.plist ios/Flutter/AppFrameworkInfo.plist
- grep compliance checks for ATT, permission macros, protocol URLs, and open-settings absence

## Layout Guardrails
- Keep primary mobile surfaces scrollable with `ScreenScroll`.
- Keep bottom route dock visible and preserve small-screen access to settings, protocol links, and credit store.
- Protocol pages must remain in-app and avoid external open-settings or browser jumps.
