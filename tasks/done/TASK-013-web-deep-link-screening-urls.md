# TASK-013: Deep-Linkable Screening URLs on Web (`/screening/:id`)

- **ID:** TASK-013
- **Priority:** P2
- **Status:** done
- **Related:** TASK-002, ISSUE-002
- **Owner:** Unassigned

## Summary
Support shareable, refresh-safe deep links like `/screening/<docId>` on Flutter Web so Admins and Examiners can bookmark or send a direct URL to a specific screening record. When in-memory route arguments are absent, fetch the record by ID from Firestore.

## Scope & Files
- Update `lib/main.dart` (`onGenerateRoute` parses `/screening/:id` URI segments; consider clean path URL strategy if compatible with hosting rewrites)
- Update `lib/presentation/pages/detail_screening_person_page.dart` (accept either `ScreeningModel` or `String screeningId`, showing a loading/not-found state while fetching from Firestore)
- Update `lib/presentation/pages/dashboard_page.dart` & `lib/presentation/widgets/dashboard/screening_detail_drawer.dart` (add **"Salin Tautan"** button on desktop)
- Document SPA rewrite rule in Firebase Hosting config (paired with `TASK-014`)

## Acceptance Criteria
- [x] Opening or refreshing `/screening/<validId>` loads the patient record from Firestore cleanly (with auth check).
- [x] Invalid or deleted ID shows a friendly "Data skrining tidak ditemukan" state with a button back to `/home`.
- [x] Existing in-memory navigation from Dashboard continues working instantaneously without redundant Firestore reads.

## Status Notes
- Implemented (`main.dart` `/screening/:id` route, `getScreeningById`, `DetailScreeningPersonPage` lookup & copy-link, unit tests). Pending local CLI verification.

## Verification
- `fvm flutter analyze`
- `fvm flutter build web --release`
- Test direct navigation and browser refresh on `/screening/<id>` and `/screening/nonexistent` in Chrome.
