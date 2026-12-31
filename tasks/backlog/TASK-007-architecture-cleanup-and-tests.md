# TASK-007: Architecture Cleanup, Lifecycle Fixes & Automated Tests

- **ID:** TASK-007
- **Priority:** P2
- **Status:** backlog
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
- [ ] Zero direct `FirebaseFirestore` / `FirebaseAuth` calls inside presentation pages.
- [ ] Zero uncancelled `StreamSubscription`s and zero `print()` statements in `lib/`.
- [ ] `LoginCubit` is provided once at root and `signOut()` emits a distinct signed-out/initial state.
- [ ] All unit tests pass using strict AAA pattern (`Arrange` / `Act` / `Assert`).

## Verification
- `fvm flutter analyze`
- `fvm flutter test`
