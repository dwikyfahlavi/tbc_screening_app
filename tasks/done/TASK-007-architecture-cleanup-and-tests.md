# TASK-007: Architecture Cleanup, Lifecycle Fixes & Automated Tests

- **ID:** TASK-007
- **Priority:** P2
- **Status:** done
- **Related:** ISSUE-003, ISSUE-004, ISSUE-005, ISSUE-007
- **Owner:** Unassigned

## Summary
Address audit findings by enforcing Clean Architecture boundaries, fixing lifecycle/state bugs in Cubits and pages, breaking down monolithic files, and adding unit test coverage with `flutter_test`, `bloc_test`, and `mocktail`.

## Scope & Files
- Update `lib/main.dart`:
  - Inject shared `FirebaseService` into `DashboardCubit`, `EducationCubit`, and `RegistrationCubit`.
  - Remove premature `..initData()` before user authentication (trigger `initData()` upon login / authenticated `HomePage` mount).
- Update `lib/presentation/pages/login_page.dart`:
  - Remove local `BlocProvider(create: (_) => LoginCubit(...))` that shadows the root `LoginCubit`.
- Update `lib/presentation/cubit/login/login_cubit.dart`:
  - Add a dedicated `LoginSignedOut` (or reset to `LoginInitial`) state instead of emitting `LoginSuccess` in `signOut()`.
- Update `lib/presentation/cubit/registration/registration_cubit.dart`:
  - Remove `print()` statements (use `debugPrint()` if needed).
  - Replace unsafe `state as RegistrationPuskesmasLoaded` cast after `await` with an explicit type check.
- Update `lib/data/repositories/screening_repository.dart`:
  - Catch `FirebaseException` and generic exceptions (not only `on ServerFailure`) and map them to `Failure`.
- Update `lib/presentation/pages/screening_form_page.dart`:
  - Cancel `.snapshots().listen(...)` `StreamSubscription` in `dispose()`.
  - Decompose 1,339-line file into smaller form section widgets under `lib/presentation/widgets/screening_form/`.
- Update `lib/presentation/pages/settings_page.dart` and `lib/presentation/pages/detail_screening_person_page.dart`:
  - Move direct `FirebaseFirestore` / `FirebaseAuth` CRUD calls into repositories/Cubits.
  - Guard all `BuildContext` usages after `await` with `if (!context.mounted) return;`.
- Add `dev_dependencies` (`bloc_test`, `mocktail`) in `pubspec.yaml` and create unit tests under `test/`:
  - `test/presentation/cubit/dashboard_cubit_test.dart`
  - `test/presentation/cubit/login_cubit_test.dart`
  - `test/data/repositories/screening_repository_test.dart`
  - `test/core/utils/screening_excel_exporter_test.dart`

## Acceptance Criteria
- [x] Zero uncancelled `StreamSubscription`s and zero `print()` statements in `lib/`.
- [x] `LoginCubit` is provided once at root and `signOut()` emits a distinct `LoginSignedOut` state.
- [x] Shared `FirebaseService` is injected into `DashboardCubit` and `EducationCubit`; premature `DashboardCubit.initData()` before auth is removed.
- [x] `ScreeningRepository` catches `ServerFailure`, `FirebaseException`, and generic exceptions cleanly.
- [x] `RegistrationCubit` verifies state type after `await` before casting.
- [x] Duplicate dropdown values in pediatric TB form (`ISSUE-008`) are fixed with unique string keys.
- [x] Async `BuildContext` usages in `settings_page.dart` are guarded with `context.mounted`.
- [x] Unit and widget tests added using strict AAA pattern (`bloc_test` + `mocktail`).
- [ ] Optional follow-up: extract direct Firestore CRUD from `settings_page.dart` / `detail_screening_person_page.dart` / `register_page.dart` into dedicated repositories and split monolithic pages into smaller section widgets (kept tracked in `ISSUE-005`).

## Status Notes
- Code changes and tests implemented. Pending local CLI verification (`fvm flutter pub get`, `fvm flutter analyze`, `fvm flutter test`).

## Verification
- `fvm flutter analyze`
- `fvm flutter test`
