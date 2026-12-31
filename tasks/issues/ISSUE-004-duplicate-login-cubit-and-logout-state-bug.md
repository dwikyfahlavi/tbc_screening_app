# ISSUE-004: Duplicate `LoginCubit` Provider & Misleading `signOut()` State

- **ID:** ISSUE-004
- **Priority:** P1
- **Status:** resolved (pending local verification)
- **Related:** TASK-007
- **Discovered During:** BLoC State Management Audit

## Evidence
1. `lib/main.dart` lines 68–69 already provide `LoginCubit(_auth)` at the root `MultiBlocProvider`.
2. `lib/presentation/pages/login_page.dart` lines 44–45 create a second local `BlocProvider(create: (context) => LoginCubit(FirebaseAuth.instance))` that shadows the root provider.
3. `lib/presentation/cubit/login/login_cubit.dart` lines 81–91 emit `LoginSuccess(message: 'Logged out successfully.')` inside `signOut()`.

## Impact
Any listener on the root `LoginCubit` never observes login events from `LoginPage`, and listeners reacting to `LoginSuccess` (such as navigating to `/home`) can misfire on logout.

## Remediation
Removed the shadowed `BlocProvider` in `login_page.dart` and emit `LoginSignedOut` on `signOut()`, completed in [TASK-007](../done/TASK-007-architecture-cleanup-and-tests.md). Pending local verification (`login_cubit_test.dart`).
