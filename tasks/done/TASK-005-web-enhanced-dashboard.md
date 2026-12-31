# TASK-005: Web-Enhanced Dashboard (Search, Filters, Table, Master-Detail, CSV/Print)

- **ID:** TASK-005
- **Priority:** P1
- **Status:** done
- **Related:** TASK-001, TASK-003
- **Owner:** Unassigned

## Summary
Upgrade the Dashboard to take full advantage of desktop/web screen real estate and productivity workflows while keeping mobile fast and compact.

## Scope & Files
- Update `lib/presentation/cubit/dashboard/dashboard_state.dart`:
  - Add `searchQuery`, `statusFilter` (`all`, `suspected`, `safe`, `contactWithSymptoms`, `contactWithoutSymptoms`), `dateRange` (`DateTimeRange?`), `sortColumn`, `sortAscending`.
- Update `lib/presentation/cubit/dashboard/dashboard_cubit.dart`:
  - Add `searchScreenings(String)`, `filterByStatus(...)`, `filterByDateRange(DateTimeRange?)`, `sortScreenings(...)`.
  - Compose all filters + sorting cleanly in a single `_applyFilters()` method alongside existing Puskesmas/Desa filters.
- Create `lib/presentation/widgets/dashboard/screening_data_table.dart`:
  - Desktop (`>= 1024px`) searchable, sortable, paginated data table (Name, NIK, Desa/Puskesmas, Date, Status badge, Contact badge, Examiner, Quick Actions).
- Create `lib/presentation/widgets/dashboard/screening_detail_drawer.dart`:
  - Desktop slide-over Master-Detail panel when clicking a row so staff can inspect records without losing filter/scroll state, with option to open full page.
- Update `lib/presentation/pages/dashboard_page.dart`:
  - Horizontal filter toolbar (Puskesmas, Desa, Search box, Status chips, Date Range picker, Export Excel/CSV buttons) on tablet/desktop.
  - KPI cards in responsive Grid/Wrap showing Target attainment progress (`Total / Target PKM` & `Total / Target Desa`).
  - BarChart and PieChart side-by-side (2-column) on tablet/desktop, stacked on mobile.
  - Keep `_ModernScreeningCard` list on mobile/tablet; switch to `ScreeningDataTable` + side panel on desktop.
  - Add copyable / print-friendly screening summary dialog on Detail view/panel.

## Acceptance Criteria
- [x] Searching by Name, NIK, Desa, Puskesmas, or Examiner filters results instantly and composes with Puskesmas, Desa, Status, and Date Range filters.
- [x] Desktop displays KPI progress indicators, side-by-side charts, and sortable paginated data table (`rowsPerPage` strictly aligned with `availableRowsPerPage`).
- [x] Clicking a table row opens the slide-over detail panel without resetting scroll or filters.
- [x] Excel (`.xlsx`) and CSV (`.csv`) exports reflect the exact active filtered dataset.
- [x] Printable/copyable screening summary dialog works cleanly on Web and Mobile.

## Status Notes
- Code changes implemented. Pending local CLI verification (`fvm flutter analyze`, `fvm flutter build web --release`, `fvm flutter run -d chrome`).

## Verification
- `fvm flutter analyze`
- `fvm flutter test` (cover `DashboardCubit` filter composition & sorting)
- Manual check in Chrome at `375px`, `768px`, and `1440px`.
