---
name: shorebird-code-push
description: Setup, release, patch, and audit workflow for Shorebird OTA code push on Android/iOS in tbc_screening_app (FVM Flutter 3.24.5).
---

# Shorebird Code Push Workflow

Use this skill when setting up, releasing, patching, or auditing Shorebird OTA updates for `tbc_screening_app`.

## 1. Platform Scope

- **Supported by Shorebird:** Android and iOS builds.
- **Not supported by Shorebird:** **Flutter Web**. Web releases are deployed via hosting (e.g., Firebase Hosting: `fvm flutter build web --release` → `firebase deploy --only hosting`). Browsers pull the latest build automatically on refresh.

## 2. SDK Pinning

`.fvmrc` pins **Flutter `3.24.5`** (Dart `3.5.4`). Always pass `--flutter-version=3.24.5` when creating releases so Shorebird compiles with the exact same Flutter revision as local development.

## 3. One-Time Setup (Windows PowerShell)

Run these commands directly in the project root:

```powershell
# 1. Install Shorebird CLI (if not already installed)
Set-ExecutionPolicy RemoteSigned -scope CurrentUser
iwr -UseBasicParsing 'https://raw.githubusercontent.com/shorebirdtech/install/main/install.ps1' | iex

# 2. Verify installation
shorebird doctor

# 3. Sign in to your Shorebird account
shorebird login

# 4. Initialize Shorebird in the project (creates shorebird.yaml)
shorebird init
```

After `shorebird init`, ensure `shorebird.yaml` is registered in `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/images/
    - shorebird.yaml
```

Commit `shorebird.yaml` and `pubspec.yaml` to version control (it contains your public `app_id`, not a secret).

## 4. Release vs Patch Workflow

### Store Release (Baseline Binary)
Use when creating a new version or when native/asset/plugin code changed:
```powershell
shorebird release android --flutter-version=3.24.5
```
(Optional iOS on macOS: `shorebird release ios --flutter-version=3.24.5`)

### OTA Patch (Dart-Only Fix)
Use when ONLY Dart code changed since the target release:
```powershell
shorebird patch android
```
(Specify `--release-version=1.0.0+1` when patching a specific older release.)

## 5. Decision Matrix: Patch vs New Release

| Change Type | `shorebird patch`? | Action Required |
| --- | --- | --- |
| Bug fix in Cubit/UI/validation (Dart only) | Yes | `shorebird patch android` |
| Responsive layout tweak (Dart only) | Yes | `shorebird patch android` |
| New/updated image or asset file | No | `shorebird release` |
| Adding/upgrading plugin with native code | No | `shorebird release` |
| `AndroidManifest.xml` / `build.gradle` / `Info.plist` edit | No | `shorebird release` |
| Flutter/Dart SDK upgrade | No | `shorebird release` |
| Web UI/logic update | N/A | `fvm flutter build web --release` + Firebase Hosting |

## 6. Pre-Release & Pre-Patch Audit Checklist

1. `fvm flutter analyze` passes with 0 errors.
2. `fvm flutter test` passes.
3. Confirm `shorebird.yaml` is present in `pubspec.yaml` `assets`.
4. Confirm version in `pubspec.yaml` (`version: X.Y.Z+BUILD`) matches the intended release/patch target.
5. Check `git diff` against the last release tag to ensure no native/asset changes slipped into a patch.
6. Test rollback readiness via Shorebird Console (`shorebird.dev`).
