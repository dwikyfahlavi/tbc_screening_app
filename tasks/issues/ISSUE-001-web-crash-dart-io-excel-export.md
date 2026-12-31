# ISSUE-001: Web Build/Runtime Crash from `dart:io` in Excel Export

- **ID:** ISSUE-001
- **Priority:** P0
- **Status:** resolved (pending local verification)
- **Related:** TASK-001
- **Discovered During:** Initial Web Readiness Audit

## Evidence
- `lib/presentation/pages/dashboard_page.dart` lines 1–9 import `dart:io`, `package:path_provider/path_provider.dart`, and `package:open_file/open_file.dart`.
- `_exportToExcel` calls `getApplicationDocumentsDirectory()`, `File(filePath).writeAsBytes(...)`, and `OpenFile.open(filePath)`.

## Impact
Flutter Web compilation/runtime fails because `dart:io` file system APIs are unsupported in browsers.

## Remediation
Move Excel/CSV generation into a pure-Dart helper and isolate saving behind conditional imports (`lib/core/utils/file_exporter/`), completed in [TASK-001](../done/TASK-001-web-file-exporter.md). Pending local `fvm flutter build web --release` verification.
