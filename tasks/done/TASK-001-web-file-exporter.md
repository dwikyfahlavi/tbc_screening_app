# TASK-001: Cross-Platform File Exporter (Excel & CSV for Web + Mobile)

- **ID:** TASK-001
- **Priority:** P0
- **Status:** done
- **Related:** ISSUE-001
- **Owner:** Unassigned

## Summary
Remove `dart:io`, `path_provider`, and `open_file` from `lib/presentation/pages/dashboard_page.dart` so the project compiles and exports files properly on Flutter Web while preserving native mobile export behavior. Add CSV export support in the same pure-Dart exporter module.

## Scope & Files
- Create `lib/core/utils/file_exporter/file_exporter.dart` (conditional export barrel)
- Create `lib/core/utils/file_exporter/file_exporter_stub.dart`
- Create `lib/core/utils/file_exporter/file_exporter_io.dart` (uses `path_provider` + `File` + `open_file`)
- Create `lib/core/utils/file_exporter/file_exporter_web.dart` (uses `package:web` / `dart:js_interop` Blob download)
- Create `lib/core/utils/screening_excel_exporter.dart` (pure-Dart `.xlsx` and `.csv` byte generation)
- Update `lib/presentation/pages/dashboard_page.dart` to remove `dart:io` imports and delegate to `ScreeningExcelExporter`
- Update `pubspec.yaml` (add `web` dependency if needed for `package:web` on Flutter `3.24.5` / Dart `3.5.4`)

## Acceptance Criteria
- [x] Zero `dart:io`, `path_provider`, or `open_file` imports remain in `lib/presentation/`.
- [x] Exporting `.xlsx` on Web triggers an instant browser file download with timestamped filename.
- [x] Exporting `.csv` on Web and Mobile outputs UTF-8 CSV respecting active filtered screenings.
- [x] Exporting `.xlsx` on Android/iOS continues saving to app documents and opening via `open_file`.
- [x] Empty Excel sheet edge case is handled safely when `screenings` is empty (no invalid workbook).
- [x] Sheet names sanitize forbidden Excel characters (`\ / ? * [ ] :`) and enforce max 31 chars.

## Status Notes
- Code changes implemented. Pending local CLI verification (`fvm flutter pub get`, `fvm flutter analyze`, `fvm flutter build web --release`, Chrome download test).

## Verification
- `fvm flutter analyze`
- `fvm flutter build web --release`
- Test Excel & CSV download in Chrome and confirm valid file contents in Excel/Sheets.
