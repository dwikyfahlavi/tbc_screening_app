# TBC Screening App — Build & Deployment Guide

All builds use **FVM Flutter `3.24.5`** (Dart `3.5.4`) pinned in `.fvmrc`.

## 1. Pre-Release Quality Gate

Run static analysis and all unit/widget tests before every release:

```powershell
fvm flutter analyze
fvm flutter test
```

Or via `Makefile` (Git Bash / WSL):

```bash
make verify
```

---

## 2. Web Deployment (Firebase Hosting)

### One-Time Setup
1. Install Firebase CLI (if not installed):
   ```powershell
   npm install -g firebase-tools
   ```
2. Sign in and select the project (`screeningtbc` from `lib/firebase_options.dart`):
   ```powershell
   firebase login
   Copy-Item .firebaserc.example .firebaserc
   firebase use screeningtbc
   ```

### Build & Deploy
```powershell
fvm flutter build web --release
firebase deploy --only hosting
```

Or via `Makefile`:

```bash
make deploy-web
```

### Preview Channel (Optional Testing Before Production)
```powershell
fvm flutter build web --release
firebase hosting:channel:deploy preview
```

### Caching & Deep-Link Notes
- [firebase.json](../firebase.json) rewrites all routes (`**` → `/index.html`) so deep links like `/screening/:id` and `/home` work on browser refresh.
- `index.html`, `flutter_bootstrap.js`, `flutter_service_worker.js`, `main.dart.js`, and `version.json` use `no-cache` headers so users always receive new Web releases on reload.

---

## 3. Mobile Releases (Android & iOS)

Bump `version: X.Y.Z+BUILD` in `pubspec.yaml` before building.

### Android
```powershell
fvm flutter build apk --release
fvm flutter build appbundle --release
```
Or via `Makefile`:
```bash
make build-apk
make build-appbundle
```

### iOS (macOS only)
```bash
fvm flutter build ipa --release
```

---

## 4. Continuous Integration

[.github/workflows/ci_web.yml](../.github/workflows/ci_web.yml) automatically runs `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter build web --release` on every push or pull request to `main` / `master` using Flutter `3.24.5`.
