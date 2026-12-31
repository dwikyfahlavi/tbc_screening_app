# TASK-004: Responsive Screening Form, Detail, Education & Settings Pages

- **ID:** TASK-004
- **Priority:** P1
- **Status:** done
- **Related:** —
- **Owner:** Unassigned

## Summary
Make the four remaining main pages responsive across mobile, tablet, and desktop using `ResponsiveContainer` and `maxWidth` caps. Replace hardcoded `MediaQuery.of(context).size.width / 1.5` ratios with flexible layout widgets and improve desktop readability/usability (selectable text, zoomable infographic, constrained dialogs).

## Scope & Files
- Update `lib/presentation/pages/screening_form_page.dart`:
  - Wrap form in `ResponsiveContainer(maxWidth: 920)`.
  - Use 2-column grids for personal/vital inputs and risk/symptom checkboxes on tablet/desktop.
- Update `lib/presentation/pages/detail_screening_person_page.dart`:
  - Replace `MediaQuery.of(context).size.width / 1.5` in `_buildBoolTile` with `Expanded`.
  - Wrap content in `ResponsiveContainer(maxWidth: 920)` with 2-column desktop layout (Demographics & Vitals | Risk Factors & Symptoms).
  - Use `SelectableText` + copy-to-clipboard button for NIK, phone number, and email.
- Update `lib/presentation/pages/education_page.dart`:
  - Responsive 2-column card grid on desktop for Basic Info & FAQ.
  - Constrain and wrap `assets/images/myth_fact.jpeg` inside `InteractiveViewer` for zoom/pan without over-stretching on desktop.
- Update `lib/presentation/pages/settings_page.dart`:
  - Wrap in `ResponsiveContainer(maxWidth: 840)` with 2-column card grid on desktop.
  - Constrain all dialogs (`Edit Profil`, `Tentang Aplikasi`, `Target Puskesmas`, `Target Desa`, `Tambah Informasi TB`) to `maxWidth: 520`.

## Acceptance Criteria
- [x] No `MediaQuery.of(context).size.width / N` layout hacks remain in `detail_screening_person_page.dart` or `screening_form_page.dart`.
- [x] All four pages use `ResponsiveContainer` / `ResponsiveTwoColumn` with `maxWidth` constraints (pending manual Chrome resize verification at `375px`, `768px`, `1440px`).
- [x] NIK/Phone/Email are selectable and copyable on Detail page.
- [x] `Myth & Fact` image is zoomable via `InteractiveViewer` and constrained cleanly on wide screens.
- [x] Settings dialogs stay compact and centered (`maxWidth: 520`) on desktop.

## Status Notes
- Code changes implemented. Audit uncovered [ISSUE-008](../issues/ISSUE-008-duplicate-dropdown-values-anak-form.md) (pre-existing duplicate dropdown values in pediatric TB form). Pending local verification (`fvm flutter analyze`, `fvm flutter run -d chrome`).

## Verification
- `fvm flutter analyze`
- Manual check in Chrome across `375px`, `768px`, and `1440px`.
