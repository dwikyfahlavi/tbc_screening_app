# TASK-016: Smart Summary & Target Forecasting Card

- **ID:** TASK-016
- **Priority:** P2
- **Status:** done
- **Related:** TASK-005, TASK-008
- **Owner:** Completed

## Summary
Add rule-based target forecasting and actionable clinical/regional insights to the Dashboard (`ScreeningForecastHelper` + `ScreeningInsightsCard`).

## Scope & Files
- Create `lib/core/utils/screening_forecast_helper.dart`
- Create `lib/presentation/widgets/dashboard/screening_insights_card.dart`
- Update `lib/presentation/pages/dashboard_page.dart`
- Create `test/core/utils/screening_forecast_helper_test.dart`

## Acceptance Criteria
- [x] Computes remaining gap/surplus, 14-day screening velocity, estimated completion date, and required daily/weekly pace for *Akhir Bulan*, *Akhir Kuartal*, and *Akhir Tahun*.
- [x] Flags high suspected TBC ratios (`>= 15%`), contacts with active symptoms, and lagging Admin regions.
- [x] Pure-Dart engine verified with AAA unit tests.
