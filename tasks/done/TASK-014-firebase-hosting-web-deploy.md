# TASK-014: Firebase Hosting Setup & CI/CD Pipeline for Web

- **ID:** TASK-014
- **Priority:** P2
- **Status:** done
- **Related:** —
- **Owner:** Unassigned

## Summary
Configure **Firebase Hosting** (`firebase.json`, `.firebaserc`) for single-command Flutter Web deployments (with SPA rewrite rules for deep links) and document a lightweight CI/CD workflow for Web & standard Android builds.

## Scope & Files
- Create `firebase.json` (serving `build/web`, SPA rewrite `**` → `/index.html`, appropriate cache headers for `flutter_service_worker.js` / `index.html` vs hashed assets)
- Create `.firebaserc.example` (project ID `screeningtbc` from `lib/firebase_options.dart`)
- Create `docs/DEPLOYMENT.md` (Web via Firebase Hosting + Mobile via standard `fvm flutter build apk` / `appbundle` pinned to Flutter `3.24.5`)
- Optional: add `.github/workflows/ci_web.yml` running `flutter analyze`, `flutter test`, and `flutter build web --release`

## Acceptance Criteria
- [x] `firebase.json` serves `build/web` with SPA rewrites supporting `/screening/:id` and `/home`.
- [x] `index.html` and bootstrap JS files use `no-cache` headers so users always get fresh Web releases on reload.
- [x] `docs/DEPLOYMENT.md` clearly covers Web (Firebase Hosting) and Android/iOS (`fvm flutter build` `3.24.5`).
- [x] `.firebaserc.example` and `.github/workflows/ci_web.yml` added.

## Status Notes
- Implemented. Pending local `firebase deploy --only hosting` test with your Firebase CLI session.

## Verification
- Run `fvm flutter build web --release` and `firebase deploy --only hosting` (or Firebase Hosting preview channel) locally.
- Verify direct route refresh works on the deployed URL.
