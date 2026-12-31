# ISSUE-007: Missing Automated Test Coverage

- **ID:** ISSUE-007
- **Priority:** P2
- **Status:** issue
- **Related:** TASK-007
- **Discovered During:** Quality Gate Audit

## Evidence
- `pubspec.yaml` has no `bloc_test` or `mocktail` in `dev_dependencies`.
- Core Cubits (`DashboardCubit`, `LoginCubit`, `ScreeningCubit`, `RegistrationCubit`, `EducationCubit`) and `ScreeningRepository` lack unit tests.

## Impact
Regressions in filtering, sorting, TBC suspicion scoring, export generation, and auth flows can ship undetected (especially dangerous before pushing Shorebird OTA patches).

## Remediation
Add `bloc_test` and `mocktail` and implement AAA-structured unit tests, tracked in [TASK-007](../backlog/TASK-007-architecture-cleanup-and-tests.md).
