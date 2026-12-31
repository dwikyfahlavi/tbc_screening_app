# TASK-008: Admin Puskesmas & Desa Comparison Leaderboard

- **ID:** TASK-008
- **Priority:** P2
- **Status:** done
- **Related:** TASK-005
- **Owner:** Unassigned

## Summary
Add a dedicated Admin comparison view on the Dashboard showing every Puskesmas and Desa side-by-side (`Total Screened`, `Target`, `% Attainment`, `Suspek Count`, `Contact + Symptoms`) so Admins can quickly spot underperforming areas and high-risk clusters.

## Scope & Files
- Update `lib/presentation/cubit/dashboard/dashboard_cubit.dart` (add aggregation helper producing per-Puskesmas and per-Desa summary rows)
- Create `lib/presentation/widgets/dashboard/region_comparison_table.dart`
- Update `lib/presentation/pages/dashboard_page.dart` (display collapsible or tabbed comparison section for Admins)
- Add unit tests in `test/presentation/cubit/dashboard_cubit_test.dart`

## Acceptance Criteria
- [x] Displays sortable comparison table for Puskesmas and Desa (visible to `admin` role only).
- [x] Shows `Total`, `Target`, `% Attainment` (with color-coded indicator), `Suspek`, and `Kontak + Gejala`.
- [x] Clicking a Puskesmas or Desa row applies the corresponding dashboard filter.
- [x] Responsive across mobile (scrollable table) and desktop (full table).

## Status Notes
- Implemented (`RegionSummaryRow`, `DashboardCubit.getRegionSummaries`, `RegionComparisonTable`, unit tests). Pending local CLI verification.

## Verification
- `fvm flutter analyze`
- `fvm flutter test`
- Manual check in Chrome as an Admin account across `375px` and `1440px`.
