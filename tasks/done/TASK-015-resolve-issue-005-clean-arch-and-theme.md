# TASK-015: Resolve ISSUE-005 (Clean Architecture, Modularity & Theme Fix)

- **ID:** TASK-015
- **Priority:** P2
- **Status:** done
- **Related:** ISSUE-005
- **Owner:** Completed

## Summary
Eliminate remaining direct `FirebaseFirestore` / `FirebaseAuth` calls inside presentation pages, extract pure calculation logic (`ScreeningCalculator`), decompose monolithic `settings_page.dart` and `screening_form_page.dart` into reusable widgets/dialogs, fix the global blue `TextButton` background theme gotcha, and add unit tests for the new logic and repository methods.

## Scope & Files
- Data / Cubit layer:
  - `lib/data/datasources/screening_remote_datasource.dart` (add status update, delete, profile stream, `currentUserId`)
  - `lib/data/repositories/screening_repository.dart` (add status update, delete, profile stream, `currentUserId`)
  - `lib/data/repositories/settings_repository.dart` (profile CRUD, batched target saves, TB info creation)
  - `lib/presentation/cubit/screening_cubit.dart`
  - `lib/presentation/cubit/registration/registration_state.dart` & `registration_cubit.dart` (move `registerUser` out of UI)
- Pure logic & modular widgets:
  - `lib/core/utils/screening_calculator.dart`
  - `lib/presentation/widgets/screening_form/screening_form_widgets.dart`
  - `lib/presentation/widgets/settings/settings_dialogs.dart`
- App & Presentation pages:
  - `lib/main.dart` (`MultiRepositoryProvider` + fixed `textButtonTheme`)
  - `lib/presentation/pages/settings_page.dart`
  - `lib/presentation/pages/screening_form_page.dart`
  - `lib/presentation/pages/detail_screening_person_page.dart`
  - `lib/presentation/pages/register_page.dart`
  - `lib/presentation/pages/login_page.dart`
  - `lib/presentation/pages/home_page.dart`
  - `lib/presentation/pages/splashscreen_page.dart`
- Tests:
  - `test/core/utils/screening_calculator_test.dart`
  - `test/data/repositories/screening_repository_test.dart`

## Acceptance Criteria
- [x] Zero direct `FirebaseFirestore.instance` / `FirebaseAuth.instance` calls in `lib/presentation/pages/`.
- [x] `SettingsRepository` batches target updates atomically via `WriteBatch`.
- [x] `settings_page.dart` and `screening_form_page.dart` decomposed into focused widgets/dialogs with proper `TextEditingController` disposal.
- [x] Global `TextButtonThemeData` uses `foregroundColor: Colors.blueAccent` instead of forced blue background.
- [x] AAA unit tests added for `ScreeningCalculator` and `ScreeningRepository` update/delete methods.

## Status Notes
- Code and tests implemented. Pending local CLI verification (`fvm flutter analyze`, `fvm flutter test`, `fvm flutter build web --release`).
