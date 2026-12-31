# TASK-002: Web-Safe Routing, Auth Stream Cleanup & Web Config

- **ID:** TASK-002
- **Priority:** P0
- **Status:** backlog
- **Related:** ISSUE-002, ISSUE-003
- **Owner:** Unassigned

## Summary
Eliminate Web refresh crashes on `/detailScreening`, clean up the uncancelled auth listener in `SplashScreenPage`, enable mouse/trackpad drag scrolling, fix external link launching on Web, and replace boilerplate metadata in `web/index.html` and `web/manifest.json`.

## Scope & Files
- Update `lib/main.dart`:
  - Replace unsafe force-cast on `/detailScreening` route with safe `onGenerateRoute` guard (fall back to `HomePage` when arguments are missing or invalid).
  - Add custom `AppScrollBehavior` extending `MaterialScrollBehavior` with mouse/trackpad/touch/stylus `dragDevices`.
- Update `lib/presentation/pages/splashscreen_page.dart`:
  - Store `StreamSubscription<User?>` and cancel in `dispose()` (or use `authStateChanges().first`).
- Update `lib/presentation/pages/settings_page.dart`:
  - Handle `url_launcher` for Web cleanly (`LaunchMode.platformDefault` / `webOnlyWindowName: '_blank'`).
- Update `web/index.html`:
  - Set `<title>TBC Screening App</title>`, accurate meta description, and a lightweight CSS loading indicator during Flutter bootstrap.
- Update `web/manifest.json`:
  - Set proper `name`/`short_name`/`description` and `"orientation": "any"`.

## Acceptance Criteria
- [ ] Refreshing browser on `/detailScreening` does not throw a null cast exception.
- [ ] `SplashScreenPage` cancels its auth subscription cleanly and never navigates after dispose.
- [ ] Mouse drag and trackpad scrolling work across lists, charts, and tabs on Web.
- [ ] WhatsApp/external links open in a new tab on Web without breaking the current app tab.
- [ ] `web/index.html` and `web/manifest.json` contain branded metadata and `orientation: "any"`.

## Verification
- `fvm flutter analyze`
- `fvm flutter build web --release`
- Run in Chrome, navigate to detail page, hit browser refresh, and verify graceful fallback.
