# ISSUE-003: Uncancelled Streams & Premature `DashboardCubit.initData()`

- **ID:** ISSUE-003
- **Priority:** P1
- **Status:** resolved (pending local verification)
- **Related:** TASK-002, TASK-007
- **Discovered During:** Lifecycle & State Audit

## Evidence
1. `lib/presentation/pages/splashscreen_page.dart` lines 24–35 attach `FirebaseAuth.instance.authStateChanges().listen(...)` without storing or cancelling the `StreamSubscription`.
2. `lib/presentation/pages/screening_form_page.dart` line 106 attaches `_firebaseService.getUserCollection().snapshots().listen(...)` without storing or cancelling the `StreamSubscription`.
3. `lib/main.dart` lines 74–75 call `DashboardCubit()..initData()` immediately at app startup before checking whether a user is logged in, triggering unnecessary `'No user is currently logged in'` errors on every cold start.

## Impact
Memory leaks, duplicate navigation callbacks on auth state flips, and spurious error states on initial load.

## Remediation
Cancel all `StreamSubscription`s in `dispose()` and only call `DashboardCubit.initData()` after authentication succeeds. Completed in [TASK-002](../done/TASK-002-web-routing-and-config.md) (`SplashScreenPage`) and [TASK-007](../done/TASK-007-architecture-cleanup-and-tests.md) (`screening_form_page.dart`, `main.dart`, `home_page.dart`). Pending local verification.
