---
name: flutter-web-responsive
description: Guide for making Flutter features web-compatible and responsive across mobile, tablet, and desktop in tbc_screening_app using FVM Flutter 3.24.5.
---

# Flutter Web & Responsive Workflow

Use this skill whenever implementing web compatibility, responsive layouts, adaptive navigation, file downloads, or desktop productivity features in `tbc_screening_app`.

## 1. Breakpoints & Layout Rules

Standard breakpoints (defined in `lib/core/utils/responsive.dart`):
- **Mobile:** `width < 600`
- **Tablet:** `600 <= width < 1024`
- **Desktop:** `width >= 1024`

Max-width caps:
- Auth card: `460px` (split-screen hero on desktop)
- Dialogs: `520px`
- Settings: `840px`
- Forms & Detail views: `920px`
- Dashboard: `1200px` (or fluid with side padding)

Rules:
- Wrap centered content in `ResponsiveContainer(maxWidth: ...)`.
- Never use `MediaQuery.of(context).size.width / N` for text or row children — use `Expanded`, `Flexible`, or `LayoutBuilder`.
- Prefer `GridView` / `Wrap` / responsive `Row` over hardcoded narrow columns on tablet/desktop.

## 2. Adaptive Navigation Shell

In `HomePage`:
- **Mobile (`< 600px`):** Floating bottom navigation bar (`_ModernBottomNavBar`).
- **Tablet (`600–1023px`):** Compact `NavigationRail` on the left + `IndexedStack`.
- **Desktop (`>= 1024px`):** Extended sidebar (`NavigationRail(extended: true)` or branded sidebar) showing app logo, current user name/role badge, Puskesmas/Desa context, refresh, and sign-out action.

## 3. Web-Safe File Exports (Conditional Imports)

Never import `dart:io`, `path_provider`, or `open_file` in UI pages or shared exporters.

Structure:
```text
lib/core/utils/file_exporter/
  file_exporter.dart        // Conditional export barrel
  file_exporter_stub.dart   // UnsupportedError fallback
  file_exporter_io.dart     // Mobile/Desktop: path_provider + File + open_file
  file_exporter_web.dart    // Web: Blob download via package:web + dart:js_interop
```

Barrel pattern:
```dart
export 'file_exporter_stub.dart'
    if (dart.library.js_interop) 'file_exporter_web.dart'
    if (dart.library.io) 'file_exporter_io.dart';
```

Keep Excel/CSV byte generation pure Dart (e.g., `lib/core/utils/screening_excel_exporter.dart`), then hand `Uint8List` bytes, filename, and MIME type to `saveAndOpenFile(...)`.

## 4. Web Routing & Scroll Behavior

- Guard named route arguments in `onGenerateRoute` / `routes`:
  ```dart
  final args = ModalRoute.of(context)?.settings.arguments;
  if (args is! ScreeningModel) {
    return const HomePage();
  }
  return DetailScreeningPersonPage(screening: args);
  ```
- Enable mouse/trackpad drag scrolling on `MaterialApp.scrollBehavior`:
  ```dart
  class AppScrollBehavior extends MaterialScrollBehavior {
    @override
    Set<PointerDeviceKind> get dragDevices => {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.stylus,
        };
  }
  ```
- Add `SelectableText` (or copy-to-clipboard buttons) for NIK, phone numbers, and emails.
- Update `web/index.html` (title, metadata, boot loading indicator) and `web/manifest.json` (`orientation: "any"`).

## 5. Verification Commands (FVM Flutter 3.24.5)

Run locally (or hand to the user if sandbox blocks/hangs):
```powershell
fvm flutter analyze
fvm flutter test
fvm flutter build web --release
fvm flutter run -d chrome
```
Test at `375px` (mobile), `768px` (tablet), and `1440px` (desktop).
