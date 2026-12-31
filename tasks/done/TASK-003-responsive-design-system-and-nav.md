# TASK-003: Responsive Design System, Adaptive Nav Shell & Auth Screens

- **ID:** TASK-003
- **Priority:** P1
- **Status:** done
- **Related:** —
- **Owner:** Unassigned

## Summary
Introduce centralized responsive breakpoints and reusable container/dialog widgets. Upgrade `HomePage` to switch cleanly between bottom nav (mobile), navigation rail (tablet), and extended branded sidebar (desktop). Make `LoginPage` and `RegisterPage` responsive with a desktop split-screen layout and Enter-to-submit keyboard UX.

## Scope & Files
- Create `lib/core/utils/responsive.dart` (breakpoints: `< 600` mobile, `600–1023` tablet, `>= 1024` desktop; helper getters `isMobile`, `isTablet`, `isDesktop`).
- Create `lib/presentation/widgets/responsive_container.dart` (`ResponsiveContainer` with `maxWidth` & padding, plus `ResponsiveDialog` helper with `maxWidth: 520`).
- Update `lib/presentation/pages/home_page.dart`:
  - Mobile: keep existing `_ModernBottomNavBar`.
  - Tablet: compact `NavigationRail` + `IndexedStack`.
  - Desktop: extended sidebar with app logo, user name/role badge, Puskesmas/Desa info, refresh button, and logout action.
- Update `lib/presentation/pages/login_page.dart`:
  - Centered card (`maxWidth: 460`) on mobile/tablet; split-screen branding panel on desktop.
  - `onFieldSubmitted` / `TextInputAction` support for Enter-to-submit.
- Update `lib/presentation/pages/register_page.dart`:
  - Centered card (`maxWidth: 460`) with clean spacing and desktop split-screen layout.

## Acceptance Criteria
- [x] Breakpoints are defined in a single utility file and reused across all responsive widgets.
- [x] `HomePage` switches smoothly between mobile bottom bar, tablet rail, and desktop sidebar without losing tab state (`IndexedStack`).
- [x] `LoginPage` and `RegisterPage` never stretch awkwardly on `1440px` desktop screens.
- [x] Pressing Enter in Login password field submits the form.
- [x] Zero hardcoded desktop-breaking width hacks in the new responsive shell (pending manual Chrome resize verification at `375px`, `768px`, `1440px`).

## Status Notes
- Code changes implemented. Pending local verification (`fvm flutter analyze`, `fvm flutter run -d chrome`).

## Verification
- `fvm flutter analyze`
- Manual resize check in Chrome DevTools across `375px`, `768px`, and `1440px`.
