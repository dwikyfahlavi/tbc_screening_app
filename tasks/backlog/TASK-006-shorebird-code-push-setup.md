# TASK-006: Shorebird Code Push Setup for Android/iOS (FVM Flutter 3.24.5)

- **ID:** TASK-006
- **Priority:** P1
- **Status:** backlog
- **Related:** ISSUE-006
- **Owner:** Unassigned

## Summary
Integrate Shorebird OTA code push for **Android** (and optional **iOS** on macOS) aligned strictly with `.fvmrc` (**Flutter `3.24.5`**, Dart `3.5.4`), and document the separate Web release pipeline (Firebase Hosting).

## Scope & Files
- Run Shorebird setup locally (generates `shorebird.yaml` with `app_id`).
- Update `pubspec.yaml`: register `shorebird.yaml` under `flutter.assets`.
- Document Web vs Mobile release commands (already outlined in `.agents/skills/shorebird-code-push/SKILL.md`).
- Optional: add `firebase.json` / `.firebaserc` if deploying Flutter Web to Firebase Hosting.

## Acceptance Criteria
- [ ] `shorebird doctor` passes locally.
- [ ] `shorebird.yaml` is created at project root and registered in `pubspec.yaml` `flutter.assets`.
- [ ] Baseline Android release succeeds with `shorebird release android --flutter-version=3.24.5`.
- [ ] Test Dart-only patch succeeds with `shorebird patch android` and applies on a physical/emulator device.
- [ ] Team understands Shorebird covers Android/iOS only and Web updates deploy via hosting reload.

## Verification
- `shorebird doctor`
- `shorebird release android --flutter-version=3.24.5`
- `shorebird patch android` (verify patch download & restart on test device)
