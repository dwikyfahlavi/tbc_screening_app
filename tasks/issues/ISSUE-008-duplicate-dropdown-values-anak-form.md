# ISSUE-008: Duplicate Dropdown Values in Pediatric (Anak) Screening Form

- **ID:** ISSUE-008
- **Priority:** P1
- **Status:** resolved (pending local verification)
- **Related:** TASK-007
- **Discovered During:** TASK-004 Responsive Refactor Audit

## Evidence
In `lib/presentation/pages/screening_form_page.dart` (`Pemeriksaan Kontak TB Anak` section):
1. `Uji Tuberkulin` has two `DropdownMenuItem<int>` entries with the same `value: 3`:
   - `'Belum Diuji'` (`value: 3`)
   - `'Positif >= 10 mm atau >= 5 mm pada imunokompromais'` (`value: 3`)
2. `Pembengkakan tulang/sendi/panggul/lutut/falang` has two `DropdownMenuItem<int>` entries with the same `value: 1`:
   - `'Sulit dinilai'` (`value: 1`)
   - `'Ada pembengkakan'` (`value: 1`)

## Impact
Flutter's `DropdownButton` asserts `"There should be exactly one item with [DropdownButton]'s value"` when the user selects either duplicated score value, crashing the dropdown interaction (and potentially failing in Web debug/release).

## Remediation
Updated `Uji Tuberkulin` and `Pembengkakan` dropdowns in `lib/presentation/pages/screening_form_page.dart` to use unique string keys (`_ujiTuberkulinKey`, `_pembengkakanKey`) mapped cleanly to their numeric TB scores, and reset all pediatric fields on form submission success. Completed in [TASK-007](../done/TASK-007-architecture-cleanup-and-tests.md).
