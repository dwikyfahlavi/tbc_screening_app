# TASK-012: Admin Education CMS, Examiner Management & Bulk Actions

- **ID:** TASK-012
- **Priority:** P2
- **Status:** done
- **Related:** TASK-005, ISSUE-005
- **Owner:** Unassigned

## Summary
Expand Admin workflows across Education, User Management, and the Dashboard Data Table:
1. **Edit/Delete TB Education items** (currently Admin can only add items).
2. **Examiner/User Management** (list registered users, update role or assigned Puskesmas/Desa).
3. **Bulk Status Update** on the desktop Data Table (select multiple screening rows and update status in a single Firestore batch, e.g., `"Dirujuk"` or `"Selesai"`).

## Scope & Files
- Create `lib/data/repositories/admin_repository.dart` (encapsulate `tb_info`, `users`, and batch `screenings` status updates; keeps Firestore out of UI pages)
- Update `lib/presentation/pages/education_page.dart` (Admin edit/delete actions with confirmation dialog)
- Update `lib/presentation/pages/settings_page.dart` (add User/Examiner Management screen/dialog for Admins)
- Update `lib/presentation/widgets/dashboard/screening_data_table.dart` & `lib/presentation/pages/dashboard_page.dart` (optional multi-select checkboxes + bulk status bar for Admins on desktop)
- Add unit tests for `AdminRepository` batch/update logic

## Acceptance Criteria
- [x] Admins can edit and delete `basic` and `faq` items in `tb_info`.
- [x] Admins can view registered examiners and update their assigned Puskesmas/Desa/role.
- [x] Admins can multi-select rows in desktop `ScreeningDataTable` and batch-update `status`.
- [x] Non-admin users never see Admin CMS or bulk update controls.
- [x] All dialogs use `ResponsiveDialog` and guard `context.mounted` after `await`.

## Status Notes
- Implemented (`AdminRepository`, `EditTbInfoDialog`, `UserManagementDialog`, `EducationPage` CMS actions, `SettingsPage` user management, `ScreeningDataTable`/`DashboardPage` bulk status actions, unit tests). Pending local CLI verification.

## Verification
- `fvm flutter analyze`
- `fvm flutter test`
- Manual check in Chrome as both Admin and Examiner roles.
