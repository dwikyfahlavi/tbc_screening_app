# TASK-010: Offline Draft & Sync Queue with Hive

- **ID:** TASK-010
- **Priority:** P1
- **Status:** backlog
- **Related:** —
- **Owner:** Unassigned

## Summary
Enable field examiners working in low-connectivity rural areas to save incomplete or offline screening forms locally using **Hive** and automatically/manually sync queued submissions to Firestore once connectivity returns.

## Scope & Files
- Update `pubspec.yaml` (add `hive` / `hive_flutter` compatible with Dart `3.5.4` & Flutter `3.24.5`)
- Create `lib/data/datasources/screening_local_datasource.dart` (Hive box for drafts & pending sync queue, web-safe via `hive_flutter` IndexedDB backend)
- Update `lib/data/repositories/screening_repository.dart` (queue on offline failure, expose sync method)
- Update `lib/presentation/cubit/screening_cubit.dart` & `lib/presentation/pages/screening_form_page.dart` (save draft, restore draft, show pending sync badge & manual sync button)
- Add unit tests in `test/data/repositories/screening_repository_test.dart`

## Acceptance Criteria
- [ ] Examiners can save/restore a form draft locally across app restarts (Web IndexedDB + Mobile Hive).
- [ ] Failed/offline submissions are queued locally with visible pending count and retry/sync action.
- [ ] Syncing a queued item removes it from the queue only after Firestore confirms write (prevents duplicates/loss).
- [ ] No `dart:io` imports introduced in shared code.

## Verification
- `fvm flutter pub get`
- `fvm flutter analyze`
- `fvm flutter test`
- `fvm flutter build web --release`
- Manual test: save draft offline, reload, restore, reconnect, and sync.
