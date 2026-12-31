# ISSUE-007: Missing Automated Test Coverage

- **ID:** ISSUE-007
- **Priority:** P2
- **Status:** resolved (pending local verification)
- **Related:** TASK-007
- **Discovered During:** Quality Gate Audit

## Evidence
- `pubspec.yaml` has no `bloc_test` or `mocktail` in `dev_dependencies`.
- Core Cubits (`DashboardCubit`, `LoginCubit`, `ScreeningCubit`, `RegistrationCubit`, `EducationCubit`) and `ScreeningRepository` lack unit tests.

## Impact
Regressions in filtering, sorting, TBC suspicion scoring, export generation, and auth flows can ship undetected (especially dangerous before pushing Shorebird OTA patches).

## Remediation
Added `bloc_test: ^9.1.7` and `mocktail: ^1.0.4` in `pubspec.yaml` and created AAA-structured tests under `test/` (`dashboard_cubit_test.dart`, `login_cubit_test.dart`, `screening_repository_test.dart`, `screening_excel_exporter_test.dart`, and responsive `widget_test.dart`), completed in [TASK-007](../done/TASK-007-architecture-cleanup-and-tests.md). Pending local `fvm flutter test`.
