---
name: task-board-workflow
description: How to create, transition, audit, and maintain tasks and issues in the repository tasks/ board (backlog, inprog, done, reopen, issues).
---

# Task Board Workflow

All planned work and audit findings for `tbc_screening_app` live in `tasks/`:

```text
tasks/
  README.md       # Board index & status overview
  backlog/        # Approved tasks waiting to be started
  inprog/         # Tasks currently in progress
  done/           # Completed and verified tasks
  reopen/         # Tasks reopened due to regression or failed verification
  issues/         # Audit findings, bugs, weaknesses, and risks
```

## 1. Ticket Naming

- Backlog/feature tasks: `TASK-XXX-short-kebab-title.md`
- Audit issues/bugs: `ISSUE-XXX-short-kebab-title.md`

## 2. Ticket Template

```markdown
# TASK-XXX: Clear Imperative Title

- **ID:** TASK-XXX
- **Priority:** P0 | P1 | P2
- **Status:** backlog | inprog | done | reopen | issue
- **Related:** ISSUE-XXX / TASK-YYY
- **Owner:** Unassigned | <name>

## Summary
Brief description of what needs to be done and why.

## Scope & Files
- `path/to/file.dart`

## Acceptance Criteria
- [ ] Criterion 1
- [ ] Criterion 2

## Verification
- Exact command or manual verification steps.
```

## 3. Lifecycle Transitions

1. **Start work:** Move ticket from `tasks/backlog/` (or `tasks/reopen/`) → `tasks/inprog/`, update **Status:** to `inprog`.
2. **Complete work:** Verify all acceptance criteria, move ticket → `tasks/done/`, update **Status:** to `done`, update `tasks/README.md`.
3. **Regression / Failed QA:** Move ticket from `tasks/done/` → `tasks/reopen/`, note the failure reason, and link any new `ISSUE-XXX`.

## 4. Mandatory Post-Work Audit

After completing any task or major plan creation:
1. Check modified files against `docs/ENGINEERING_STANDARDS.md`.
2. Inspect for:
   - Web blockers (`dart:io`, null route casts, missing scroll/selection UX).
   - Lifecycle leaks (uncancelled streams, missing `mounted` checks).
   - Architecture violations (direct Firebase SDK calls in UI, duplicate Cubits, missing error mapping).
   - Shorebird compatibility (native/asset changes vs Dart-only patch, FVM `3.24.5` alignment).
   - Missing unit/widget tests.
3. Log every weakness or hole as a new `ISSUE-XXX` file in `tasks/issues/` with priority (`P0`/`P1`/`P2`), exact file references, and linked remediation task.
