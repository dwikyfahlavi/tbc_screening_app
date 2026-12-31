# TBC Screening App — Task Board

Central tracking board for Web readiness, responsive UI, Web-enhanced features, Shorebird code push, and audit findings.

See [ENGINEERING_STANDARDS.md](../docs/ENGINEERING_STANDARDS.md) for engineering rules and `.agents/skills/task-board-workflow/SKILL.md` for workflow conventions.

## Folder Structure

- `backlog/` — Planned tasks ready to be picked up.
- `inprog/` — Currently active tasks.
- `done/` — Completed and verified tasks.
- `reopen/` — Reopened tasks after regression or failed QA.
- `issues/` — Audit findings, weaknesses, bugs, and architectural gaps.

## Backlog Tasks

| ID | Priority | Title | Related Issues |
| --- | --- | --- | --- |
| [TASK-001](backlog/TASK-001-web-file-exporter.md) | P0 | Cross-Platform File Exporter (Excel & CSV for Web + Mobile) | ISSUE-001 |
| [TASK-002](backlog/TASK-002-web-routing-and-config.md) | P0 | Web-Safe Routing, Auth Stream Cleanup & Web Config | ISSUE-002, ISSUE-003 |
| [TASK-003](backlog/TASK-003-responsive-design-system-and-nav.md) | P1 | Responsive Design System, Adaptive Nav Shell & Auth Screens | — |
| [TASK-004](backlog/TASK-004-responsive-pages-form-detail-edu-settings.md) | P1 | Responsive Screening Form, Detail, Education & Settings Pages | — |
| [TASK-005](backlog/TASK-005-web-enhanced-dashboard.md) | P1 | Web-Enhanced Dashboard (Search, Filters, Table, Master-Detail, CSV/Print) | — |
| [TASK-006](backlog/TASK-006-shorebird-code-push-setup.md) | P1 | Shorebird Code Push Setup for Android/iOS (FVM Flutter 3.24.5) | ISSUE-006 |
| [TASK-007](backlog/TASK-007-architecture-cleanup-and-tests.md) | P2 | Architecture Cleanup, Lifecycle Fixes & Automated Tests | ISSUE-003, ISSUE-004, ISSUE-005, ISSUE-007 |

## Audit Issues

| ID | Priority | Summary | Remediation Task |
| --- | --- | --- | --- |
| [ISSUE-001](issues/ISSUE-001-web-crash-dart-io-excel-export.md) | P0 | `dart:io`, `path_provider`, `open_file` in `dashboard_page.dart` break Web | TASK-001 |
| [ISSUE-002](issues/ISSUE-002-web-routing-null-cast-detail-page.md) | P0 | Force-cast route arguments on `/detailScreening` crash on Web refresh | TASK-002 |
| [ISSUE-003](issues/ISSUE-003-stream-leaks-and-premature-dashboard-init.md) | P1 | Uncancelled streams & premature `DashboardCubit.initData()` before auth | TASK-002, TASK-007 |
| [ISSUE-004](issues/ISSUE-004-duplicate-login-cubit-and-logout-state-bug.md) | P1 | Duplicate `LoginCubit` in `login_page.dart` & `signOut()` emits `LoginSuccess` | TASK-007 |
| [ISSUE-005](issues/ISSUE-005-clean-architecture-violations-and-monolithic-pages.md) | P2 | Direct Firebase in UI, monolithic pages, unsafe async context & casts, `print()` | TASK-007 |
| [ISSUE-006](issues/ISSUE-006-shorebird-platform-scope-and-fvm-alignment.md) | P2 | Shorebird is Android/iOS only; requires FVM `3.24.5` pin & `shorebird.yaml` asset | TASK-006 |
| [ISSUE-007](issues/ISSUE-007-missing-automated-tests.md) | P2 | Zero unit tests for Cubits/Repositories/Exporters | TASK-007 |

## Recommended Execution Order

1. **Unblock Web:** `TASK-001` → `TASK-002`
2. **Responsive Foundation:** `TASK-003` → `TASK-004`
3. **Web Productivity Features:** `TASK-005`
4. **Mobile OTA Code Push:** `TASK-006`
5. **Hardening & Tests:** `TASK-007`
