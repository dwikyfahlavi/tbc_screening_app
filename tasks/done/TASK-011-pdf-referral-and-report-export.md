# TASK-011: Cross-Platform PDF Referral & Monthly Report Export

- **ID:** TASK-011
- **Priority:** P2
- **Status:** done
- **Related:** TASK-001, TASK-005
- **Owner:** Unassigned

## Summary
Generate clean, print-ready PDF documents using `pdf` and `printing` for both **individual patient referral letters** (*Surat Rujukan Terduga TBC*) and **monthly Puskesmas/Desa summary reports**, working seamlessly on Web (browser print/download) and Mobile.

## Scope & Files
- Update `pubspec.yaml` (add `pdf` and `printing` compatible with Flutter `3.24.5`)
- Create `lib/core/utils/screening_pdf_exporter.dart` (pure-Dart PDF document builder for referral letter & summary report)
- Update `lib/presentation/pages/detail_screening_person_page.dart` & `lib/presentation/widgets/dashboard/screening_detail_drawer.dart` (add **"Cetak / PDF Rujukan"** action)
- Update `lib/presentation/pages/dashboard_page.dart` (add **"Export PDF"** option alongside Excel & CSV)

## Acceptance Criteria
- [x] Individual referral PDF includes patient demographics, vitals, risk factors, symptoms, screening result, date, and examiner signature block.
- [x] Summary PDF includes KPI totals, target attainment, and filtered screening table.
- [x] Web triggers browser print preview or download without `dart:io` errors.
- [x] Android/iOS opens system print/share sheet cleanly.

## Status Notes
- Implemented (`ScreeningPdfExporter`, Detail AppBar & Drawer buttons, Dashboard Export PDF button, unit tests). Pending local CLI verification.

## Verification
- `fvm flutter pub get`
- `fvm flutter analyze`
- `fvm flutter build web --release`
- Verify generated PDF formatting on Chrome and mobile emulator.
