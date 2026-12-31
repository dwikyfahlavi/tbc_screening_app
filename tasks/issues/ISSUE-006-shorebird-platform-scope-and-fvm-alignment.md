# ISSUE-006: Shorebird Platform Scope & FVM `3.24.5` Alignment

- **ID:** ISSUE-006
- **Priority:** P2
- **Status:** issue
- **Related:** TASK-006
- **Discovered During:** Release & Code Push Audit

## Evidence
- `.fvmrc` pins `"flutter": "3.24.5"` (Dart `3.5.4`).
- `shorebird.yaml` does not exist yet at project root and is not registered in `pubspec.yaml` `flutter.assets`.
- Shorebird OTA code push supports **Android and iOS only** — it does **not** patch Flutter Web.

## Impact
Without explicit SDK pinning (`--flutter-version=3.24.5`) and `shorebird.yaml` asset bundling, Shorebird releases/patches can fail or compile with a mismatched Flutter engine. Expecting Shorebird to patch Web would leave Web deployments unmanaged.

## Remediation
Complete [TASK-006](../backlog/TASK-006-shorebird-code-push-setup.md) and follow `.agents/skills/shorebird-code-push/SKILL.md` (Android/iOS via Shorebird, Web via Firebase Hosting).
