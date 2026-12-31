# TBC Screening App — Task Board

Central tracking board for Web readiness, responsive UI, Web-enhanced features, and audit findings.

See [ENGINEERING_STANDARDS.md](../docs/ENGINEERING_STANDARDS.md) for engineering rules and `.agents/skills/task-board-workflow/SKILL.md` for workflow conventions.

## Folder Structure

- `backlog/` — Planned tasks ready to be picked up.
- `inprog/` — Currently active tasks.
- `done/` — Completed and verified tasks.
- `reopen/` — Reopened tasks after regression or failed QA.
- `issues/` — Audit findings, weaknesses, bugs, and architectural gaps.

## Done Tasks

| ID | Priority | Title | Related Issues |
| --- | --- | --- | --- |
| [TASK-001](done/TASK-001-web-file-exporter.md) | P0 | Cross-Platform File Exporter (Excel & CSV for Web + Mobile) | ISSUE-001 (resolved, pending local build) |
| [TASK-002](done/TASK-002-web-routing-and-config.md) | P0 | Web-Safe Routing, Auth Stream Cleanup & Web Config | ISSUE-002 (resolved, pending local build), ISSUE-003 (partial) |
| [TASK-003](done/TASK-003-responsive-design-system-and-nav.md) | P1 | Responsive Design System, Adaptive Nav Shell & Auth Screens | — |
| [TASK-004](done/TASK-004-responsive-pages-form-detail-edu-settings.md) | P1 | Responsive Screening Form, Detail, Education & Settings Pages | ISSUE-008 (audit finding) |
| [TASK-005](done/TASK-005-web-enhanced-dashboard.md) | P1 | Web-Enhanced Dashboard (Search, Filters, Table, Master-Detail, CSV/Print) | — |
| [TASK-007](done/TASK-007-architecture-cleanup-and-tests.md) | P2 | Architecture Cleanup, Lifecycle Fixes & Automated Tests | ISSUE-003, ISSUE-004, ISSUE-005, ISSUE-007, ISSUE-008 |
| [TASK-015](done/TASK-015-resolve-issue-005-clean-arch-and-theme.md) | P2 | Resolve ISSUE-005 (Clean Architecture, Modularity & Theme Fix) | ISSUE-005 (resolved, pending verify) |
| [TASK-008](done/TASK-008-admin-puskesmas-desa-comparison.md) | P2 | Admin Puskesmas & Desa Comparison Leaderboard | — |
| [TASK-010](done/TASK-010-offline-draft-sync-hive.md) | P1 | Offline Draft & Sync Queue with Hive (Field Examiners) | — |
| [TASK-011](done/TASK-011-pdf-referral-and-report-export.md) | P2 | Cross-Platform PDF Referral & Monthly Report Export | — |
| [TASK-013](done/TASK-013-web-deep-link-screening-urls.md) | P2 | Deep-Linkable Screening URLs on Web (`/screening/:id`) | ISSUE-002 |
| [TASK-009](done/TASK-009-monthly-screening-trend-chart.md) | P2 | Monthly Screening Trend Chart (Time-Series) | — |
| [TASK-012](done/TASK-012-admin-cms-and-bulk-actions.md) | P2 | Admin Education CMS, Examiner Management & Bulk Actions | ISSUE-005 |
| [TASK-016](done/TASK-016-smart-summary-and-forecasting.md) | P2 | Smart Summary & Target Forecasting Card | — |

## Backlog Tasks

| ID | Priority | Title | Related Issues |
| --- | --- | --- | --- |
| [TASK-014](backlog/TASK-014-firebase-hosting-web-deploy.md) | P2 | Firebase Hosting Setup & CI/CD Pipeline for Web | — |

## Audit Issues

| ID | Priority | Summary | Remediation Task |
| --- | --- | --- | --- |
| [ISSUE-001](issues/ISSUE-001-web-crash-dart-io-excel-export.md) | P0 | `dart:io`, `path_provider`, `open_file` in `dashboard_page.dart` break Web | Resolved (TASK-001) |
| [ISSUE-002](issues/ISSUE-002-web-routing-null-cast-detail-page.md) | P0 | Force-cast route arguments on `/detailScreening` crash on Web refresh | Resolved (TASK-002) |
| [ISSUE-003](issues/ISSUE-003-stream-leaks-and-premature-dashboard-init.md) | P1 | Uncancelled streams & premature `DashboardCubit.initData()` before auth | Resolved (TASK-002, TASK-007) |
| [ISSUE-004](issues/ISSUE-004-duplicate-login-cubit-and-logout-state-bug.md) | P1 | Duplicate `LoginCubit` in `login_page.dart` & `signOut()` emits `LoginSuccess` | Resolved (TASK-007) |
| [ISSUE-005](issues/ISSUE-005-clean-architecture-violations-and-monolithic-pages.md) | P2 | Direct Firebase in UI, monolithic pages, unsafe async context & casts, `print()` | Resolved (TASK-015 — pending verify) |
| [ISSUE-007](issues/ISSUE-007-missing-automated-tests.md) | P2 | Zero unit tests for Cubits/Repositories/Exporters | Resolved (TASK-007, TASK-015) |
| [ISSUE-008](issues/ISSUE-008-duplicate-dropdown-values-anak-form.md) | P1 | Duplicate `DropdownMenuItem` values (`3` and `1`) in pediatric TB form crash selection | Resolved (TASK-007) |

## Recommended Execution Order

1. ~~**Unblock Web:** `TASK-001` → `TASK-002`~~ *(Done — verified on Web)*
2. ~~**Responsive Foundation:** `TASK-003` → `TASK-004`~~ *(Done — verified on Web)*
3. ~~**Web Productivity Features:** `TASK-005`~~ *(Done — verified on Web)*
4. ~~**Hardening & Tests:** `TASK-007` → `TASK-015`~~ *(Done — all audit issues resolved)*
5. **Next Enhancement:** `TASK-014` (Firebase Hosting & CI/CD for Web).
