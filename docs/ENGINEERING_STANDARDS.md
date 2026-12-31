# TBC Screening App — Engineering Standards

These standards define the architecture, coding practices, cross-platform rules, release workflow, and quality gates for `tbc_screening_app`.

## 1. Toolchain & Version Pinning

- **Version Manager:** Use **FVM** for all Flutter/Dart commands. Do not rely on a globally installed Flutter SDK.
- **Pinned SDK:** `.fvmrc` pins **Flutter `3.24.5`** (which ships **Dart `3.5.4`**).
- **Standard CLI Prefix:**
  - `fvm flutter pub get`
  - `fvm flutter analyze`
  - `fvm flutter test`
  - `fvm flutter build web --release`
  - `fvm flutter run -d chrome`
- Keep `.fvmrc` and Shorebird's `--flutter-version=3.24.5` strictly aligned.

## 2. Architecture & State Management

- **Clean Architecture:** Maintain strict separation between:
  - **Presentation:** Pages, reusable widgets, and Cubits/BLoCs. Zero business logic or direct Firebase SDK calls inside UI widgets.
  - **Domain:** Entities, failure types (`core/error/failures.dart`), and use cases (when business orchestration grows).
  - **Data:** Models (`fromJson`/`toJson`), DataSources, Repositories, and `FirebaseService`.
- **State Management:** Use **BLoC / Cubit** (`flutter_bloc` + `equatable`).
  - Inject dependencies (`FirebaseService`, repositories, `FirebaseAuth`) through constructors instead of instantiating them inline inside Cubits.
  - Never shadow a root `BlocProvider` by creating a duplicate Cubit of the same type inside a child page.
  - Do not trigger authenticated data fetches (e.g., `DashboardCubit.initData()`) before verifying the user session.
- **Local Storage:** Default to **Hive** for fast local key-value storage / offline caching when adding persistence.
- **Error Handling:**
  - Catch concrete data/network exceptions in the Data layer and map them to domain `Failure` objects (`ServerFailure`, `ConnectionFailure`). Never catch only `on ServerFailure` when calling SDKs that throw `FirebaseException` or generic exceptions.
  - Avoid unsafe casts on BLoC state after `await` gaps (always re-check `if (state is! ExpectedState) return;`).

## 3. Code Quality & Lifecycle Safety

- **DRY & Modularity:** Keep widgets focused and composable. Avoid monolithic page files (>400–500 lines); extract sections into feature widget files under `lib/presentation/widgets/<feature>/`.
- **Logging:** Never use `print()` in production code. Use `debugPrint()` or a structured logger.
- **Async `BuildContext`:** Always check `if (!context.mounted) return;` (or `if (!mounted) return;`) before using `BuildContext` or calling `setState()` after any `await`.
- **Stream Lifecycle:** Store every `StreamSubscription` (`authStateChanges()`, Firestore `.snapshots()`) and cancel it inside `dispose()`.
- **Null Safety & Typing:** Avoid force-unwrapping (`!`) on route arguments, nullable model fields, or map lookups. Guard and provide safe fallbacks.
- **Zero Deprecated APIs:** Avoid deprecated Flutter APIs (e.g., `withOpacity` can be migrated carefully when upgrading Flutter, keep current SDK `3.24.5` warnings clean).

## 4. Cross-Platform Web & Mobile Rules

- **No `dart:io` in Shared Code:** Shared code under `lib/presentation/`, `lib/domain/`, and `lib/data/` must never import `dart:io`, `path_provider`, or `open_file`.
- **Conditional Imports:** Isolate platform-specific implementations behind a barrel file using conditional imports:
  ```dart
  export 'file_exporter_stub.dart'
      if (dart.library.js_interop) 'file_exporter_web.dart'
      if (dart.library.io) 'file_exporter_io.dart';
  ```
- **Web-Safe Routing:** Never assume `ModalRoute.of(context)!.settings.arguments` is non-null on Web (browser refresh or direct URL access drops in-memory arguments). Always validate arguments and fall back safely (e.g., redirect to `/home` or fetch by ID).
- **Web Scroll & Selection UX:**
  - Enable mouse/trackpad drag scrolling via a custom `MaterialScrollBehavior`.
  - Use `SelectableText` or copy-to-clipboard actions for key identifiers (NIK, phone numbers, emails).
- **External Links:** On Web, ensure `url_launcher` handles external links cleanly (new tab / `_blank`).

## 5. Responsive Design Standards

Standard breakpoints (centralized in `lib/core/utils/responsive.dart`):

| Breakpoint | Width | Navigation | Layout Pattern |
| --- | --- | --- | --- |
| **Mobile** | `< 600px` | Floating Bottom Nav Bar | Single column, stacked cards |
| **Tablet** | `600px – 1023px` | Compact `NavigationRail` | 2-column grids where appropriate |
| **Desktop** | `>= 1024px` | Extended Sidebar | Multi-column, Master-Detail, Data Table |

Recommended `maxWidth` constraints:
- **Auth Cards & Dialogs:** `460px` (dialogs up to `520px`)
- **Settings:** `840px`
- **Forms & Detail Views:** `920px`
- **Dashboard:** `1200px` (or full fluid width with generous horizontal padding)

Never size text or widgets with raw `MediaQuery.of(context).size.width / N` ratios — use `Expanded`, `Flexible`, `LayoutBuilder`, or `ConstrainedBox`.

## 6. Shorebird Code Push & Release Rules

- **Platform Scope:** Shorebird OTA code push supports **Android and iOS only**. **Flutter Web** is deployed separately (e.g., Firebase Hosting) where users automatically receive new builds on reload.
- **SDK Alignment:** Always pin the Flutter version to match `.fvmrc`:
  - `shorebird release android --flutter-version=3.24.5`
  - `shorebird patch android`
- **Asset Registration:** `shorebird.yaml` must be listed under `flutter.assets` in `pubspec.yaml`.
- **Patch vs Release Discipline:**
  - **Patchable (`shorebird patch`):** Dart-only logic, UI, and BLoC fixes.
  - **Requires New Release (`shorebird release`):** Adding/updating native plugins (`pubspec.yaml` dependencies with native code), changing `assets/`, changing Android/iOS native configs, updating Flutter/Dart SDK version, or modifying `AndroidManifest.xml` / `Info.plist`.
- **Pre-Patch Gate:** Run `fvm flutter analyze` and `fvm flutter test` before every release or patch.

## 7. Testing Standards

- **Frameworks:** `flutter_test`, `bloc_test`, and `mocktail`.
- **Coverage Priority:**
  1. Cubits/BLoCs (state emission sequences, filter composition, error paths).
  2. Repositories & Exporters (failure mapping, Excel/CSV generation).
  3. Critical responsive widgets & routing fallbacks.
- **Structure:** Follow strict **Arrange – Act – Assert (AAA)** comments in every test.

## 8. Task Board & Audit Discipline

All tracked engineering work lives in `tasks/`:
- `tasks/backlog/` — Planned, not started.
- `tasks/inprog/` — Actively being implemented.
- `tasks/done/` — Implemented and verified.
- `tasks/reopen/` — Regressions or failed verification.
- `tasks/issues/` — Audit findings, technical debt, weaknesses, and risks.

Workflow rule:
1. Move a ticket file when its status changes (`backlog` → `inprog` → `done` or `reopen`).
2. After completing any feature or setup, run an audit against these standards and log any newly discovered weakness or gap as an `ISSUE-XXX` file in `tasks/issues/`.
