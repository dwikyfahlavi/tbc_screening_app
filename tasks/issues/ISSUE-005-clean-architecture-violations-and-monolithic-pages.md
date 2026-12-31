# ISSUE-005: Clean Architecture Violations, Monolithic Pages & Safety Gaps

- **ID:** ISSUE-005
- **Priority:** P2
- **Status:** partially resolved
- **Related:** TASK-007
- **Discovered During:** Architecture & Code Quality Audit

## Evidence
1. **Direct Firebase SDK calls in UI pages:** `settings_page.dart`, `detail_screening_person_page.dart`, `register_page.dart`, and `screening_form_page.dart` call `FirebaseFirestore.instance` / `FirebaseAuth.instance` directly.
2. **Inline `FirebaseService` creation in Cubits:** `dashboard_cubit.dart` and `education_cubit.dart` instantiate `FirebaseService` internally instead of receiving it via constructor injection.
3. **Monolithic UI files:** `screening_form_page.dart` (1,339 lines), `dashboard_page.dart` (1,101 lines), `settings_page.dart` (951 lines).
4. **Unguarded `BuildContext` across async gaps:** `settings_page.dart` (profile edit save) and `detail_screening_person_page.dart` (status edit save) call `Navigator.pop(context)` / `ScaffoldMessenger.of(context)` after `await` without checking `context.mounted`.
5. **Debug `print()` in production code:** `lib/presentation/cubit/registration/registration_cubit.dart` lines 26–28 print Firestore documents.
6. **Unsafe state cast after `await`:** `registration_cubit.dart` line 62 runs `final updatedState = state as RegistrationPuskesmasLoaded;` after an async Firestore query without verifying current state.
7. **Overly narrow exception catch:** `lib/data/repositories/screening_repository.dart` line 17 catches only `on ServerFailure` instead of handling `FirebaseException` / unexpected exceptions.
8. **Hardcoded ratio sizing:** `lib/presentation/pages/detail_screening_person_page.dart` line 109 uses `MediaQuery.of(context).size.width / 1.5`, breaking proportions on desktop/web.
9. **Theme gotcha:** `lib/main.dart` line 161 sets `TextButtonThemeData` `backgroundColor: Colors.blue` globally, forcing white text on blue background for all `TextButton`s (breaks standard flat cancel/link buttons).

## Impact
Harder to test, fragile on Web/Desktop, risk of runtime crashes after async gaps, and noisy production logs.

## Remediation
Resolved in [TASK-004](../done/TASK-004-responsive-pages-form-detail-edu-settings.md) and [TASK-007](../done/TASK-007-architecture-cleanup-and-tests.md): items #2 (constructor injection in `DashboardCubit`/`EducationCubit`), #4 (`context.mounted` guards), #5 (`print()` removed), #6 (safe state type check after `await`), #7 (`FirebaseException` + generic catch in `ScreeningRepository`), and #8 (`MediaQuery.width / 1.5` replaced with `Expanded`).

Remaining optional refactoring: item #1 (moving direct Firestore/Auth CRUD out of `settings_page.dart`, `detail_screening_person_page.dart`, and `register_page.dart`), item #3 (splitting monolithic page files into smaller section widgets), and item #9 (revising global blue `TextButton` background theme).
