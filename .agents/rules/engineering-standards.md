---
trigger: always_on
---

# TBC Screening App — Mandatory Workspace Rules

Follow `docs/ENGINEERING_STANDARDS.md` on every task in this repository:

1. **Toolchain (FVM):** This project is pinned in `.fvmrc` to **Flutter `3.24.5`** (Dart `3.5.4`). Always use `fvm flutter ...` in CLI instructions and verify alignment with Shorebird (`--flutter-version=3.24.5`).
2. **Architecture:** Keep strict Clean Architecture separation (`presentation/`, `domain/`, `data/`). Use **BLoC/Cubit** for state management; inject `FirebaseService` and repositories instead of instantiating Firebase SDKs inside widgets or Cubits.
3. **Lifecycle & Safety:**
   - Cancel every `StreamSubscription` in `dispose()`.
   - Guard `BuildContext` and `setState()` with `mounted` / `context.mounted` after `await`.
   - Never use `print()` in production code (use `debugPrint()`).
   - Never force-cast route arguments (`ModalRoute.of(context)!.settings.arguments as ...`) without null checks.
4. **Web Compatibility:** Zero `dart:io`, `path_provider`, or `open_file` imports in shared UI/logic. Use conditional imports under `lib/core/utils/file_exporter/`.
5. **Responsive UI:** Use standard breakpoints (`< 600px` mobile, `600–1023px` tablet, `>= 1024px` desktop) and `maxWidth` constraints (`460` auth, `520` dialogs, `840` settings, `920` forms/detail, `1200` dashboard). Avoid hardcoded `MediaQuery.size.width / N` sizing.
6. **Shorebird Scope:** Shorebird code push is for **Android/iOS only** (Web deploys via Firebase Hosting). Use `shorebird release` for native/asset/plugin changes and `shorebird patch` for Dart-only updates.
7. **Task Board & Audit:** Track work in `tasks/` (`backlog`, `inprog`, `done`, `reopen`, `issues`). After completing changes, audit for weaknesses and log any findings in `tasks/issues/`.
