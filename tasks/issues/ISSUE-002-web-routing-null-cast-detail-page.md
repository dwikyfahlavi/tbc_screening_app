# ISSUE-002: Web Routing Null-Cast Crash on `/detailScreening`

- **ID:** ISSUE-002
- **Priority:** P0
- **Status:** resolved (pending local verification)
- **Related:** TASK-002
- **Discovered During:** Initial Web Readiness Audit

## Evidence
- `lib/main.dart` lines 179–183:
  ```dart
  '/detailScreening': (context) => DetailScreeningPersonPage(
        screening: ModalRoute.of(context)!.settings.arguments as ScreeningModel,
      ),
  ```

## Impact
Refreshing the browser or opening `/detailScreening` directly on Web passes `null` route arguments, triggering a runtime type cast crash (`Null` is not a subtype of `ScreeningModel`).

## Remediation
Use `onGenerateRoute` with a safe `args is ScreeningModel` guard that falls back to `HomePage`, completed in [TASK-002](../done/TASK-002-web-routing-and-config.md). Pending local `fvm flutter build web --release` verification.
