# TASK-009: Monthly Screening Trend Chart (Time-Series)

- **ID:** TASK-009
- **Priority:** P2
- **Status:** done
- **Related:** TASK-005
- **Owner:** Unassigned

## Summary
Add a time-series line chart using `fl_chart` on the Dashboard displaying total screenings and suspected TBC cases grouped by week or month to visualize screening velocity and outbreak trends over time.

## Scope & Files
- Update `lib/presentation/cubit/dashboard/dashboard_cubit.dart` (add time-bucket aggregation helper supporting weekly and monthly intervals)
- Create `lib/presentation/widgets/dashboard/screening_trend_chart.dart`
- Update `lib/presentation/pages/dashboard_page.dart` (render chart with weekly/monthly toggle respecting active filters)
- Add unit tests in `test/presentation/cubit/dashboard_cubit_test.dart`

## Acceptance Criteria
- [x] Toggle cleanly between **Mingguan (Weekly)** and **Bulanan (Monthly)** buckets.
- [x] Plots two series: total screened and suspected TBC cases with interactive tooltips.
- [x] Updates dynamically when Puskesmas, Desa, Status, Date Range, or Search filters change.
- [x] Handles empty datasets and single-point datasets without chart axis crashes.

## Status Notes
- Implemented (`ScreeningTrendPoint`, `DashboardCubit.getScreeningTrend`, `ScreeningTrendChart`, unit tests). Pending local CLI verification.

## Verification
- `fvm flutter analyze`
- `fvm flutter test`
- Manual check in Chrome with varied date ranges and empty filtered states.
