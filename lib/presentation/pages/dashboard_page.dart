import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tbc_screening_app/core/utils/responsive.dart';
import 'package:tbc_screening_app/core/utils/screening_excel_exporter.dart';
import 'package:tbc_screening_app/core/utils/screening_pdf_exporter.dart';
import 'package:tbc_screening_app/data/models/desa_model.dart';
import 'package:tbc_screening_app/data/models/puskesmas_model.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:tbc_screening_app/data/repositories/admin_repository.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_cubit.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_state.dart';
import 'package:tbc_screening_app/presentation/widgets/dashboard/region_comparison_table.dart';
import 'package:tbc_screening_app/presentation/widgets/dashboard/screening_data_table.dart';
import 'package:tbc_screening_app/presentation/widgets/dashboard/screening_detail_drawer.dart';
import 'package:tbc_screening_app/presentation/widgets/dashboard/screening_insights_card.dart';
import 'package:tbc_screening_app/presentation/widgets/dashboard/screening_trend_chart.dart';
import 'package:tbc_screening_app/presentation/widgets/responsive_container.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedScreeningIds = {};
  static final DateFormat _shortDateFmt = DateFormat('dd MMM yy', 'id_ID');

  Future<void> _showBulkStatusDialog(BuildContext context) async {
    if (_selectedScreeningIds.isEmpty) return;
    final statusController = TextEditingController(text: 'Dirujuk');
    final newStatus = await showDialog<String>(
      context: context,
      builder: (dialogContext) => ResponsiveDialog(
        maxWidth: 440,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ubah Status (${_selectedScreeningIds.length} Data)',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: statusController,
                decoration: InputDecoration(
                  labelText: 'Status Baru (mis. Dirujuk, Selesai)',
                  filled: true,
                  fillColor: Colors.blueGrey[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(null),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      final trimmed = statusController.text.trim();
                      if (trimmed.isEmpty) return;
                      Navigator.of(dialogContext).pop(trimmed);
                    },
                    child: const Text('Terapkan'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    statusController.dispose();
    if (newStatus == null || !context.mounted) return;

    try {
      await context.read<AdminRepository>().batchUpdateScreeningStatus(
            screeningIds: _selectedScreeningIds.toList(),
            status: newStatus,
          );
      if (!context.mounted) return;
      final count = _selectedScreeningIds.length;
      setState(() => _selectedScreeningIds.clear());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$count data diperbarui ke status "$newStatus"'),
          backgroundColor: Colors.green,
        ),
      );
      context.read<DashboardCubit>().initData();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui batch status: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange(
    BuildContext context,
    DateTimeRange? currentRange,
  ) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: currentRange,
      builder: (ctx, child) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520, maxHeight: 620),
            child: child,
          ),
        );
      },
    );
    if (picked == null || !context.mounted) return;
    context.read<DashboardCubit>().filterByDateRange(picked);
  }

  Future<void> _openFullDetail(
    BuildContext context,
    ScreeningModel screening,
  ) async {
    final routeName = screening.id != null && screening.id!.isNotEmpty
        ? '/screening/${screening.id}'
        : '/detailScreening';
    await Navigator.pushNamed(context, routeName, arguments: screening);
    if (!context.mounted) return;
    context.read<DashboardCubit>().initData();
  }

  void _resetAllFilters(BuildContext context) {
    _searchController.clear();
    context.read<DashboardCubit>().resetFilters();
  }

  Future<void> _exportFile(
    BuildContext context,
    List<ScreeningModel> screenings, {
    required bool asCsv,
  }) async {
    if (screenings.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Tidak ada data skrining untuk diekspor.')),
      );
      return;
    }

    try {
      final result = asCsv
          ? await ScreeningExcelExporter.exportCsv(screenings)
          : await ScreeningExcelExporter.exportExcel(screenings);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            kIsWeb
                ? 'File $result berhasil diunduh'
                : 'Data berhasil diekspor ke $result',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Dashboard Skrining TBC',
          style: TextStyle(
            color: Color(0xFF222B45),
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF222B45)),
            onPressed: () => context.read<DashboardCubit>().initData(),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(strokeWidth: 3),
                  SizedBox(height: 16),
                  Text(
                    'Memuat data skrining...',
                    style: TextStyle(color: Colors.black54, fontSize: 14),
                  ),
                ],
              ),
            );
          } else if (state is DashboardError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.cloud_off_rounded,
                        size: 48, color: Colors.redAccent.withOpacity(0.7)),
                    const SizedBox(height: 12),
                    Text(
                      'Gagal memuat data\n${state.message}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () =>
                          context.read<DashboardCubit>().initData(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is! DashboardSuccess) {
            return const SizedBox.shrink();
          }

          final user = state.user;
          final desa = state.desaInfo;
          final screenings = state.activeScreenings;
          final totalRawCount = state.screeningData.length;
          final listPuskesmas = state.listPuskesmas ?? [];
          final filteredDesaList =
              state.filteredDesaList ?? state.listDesaInfo ?? [];

          final statusCounts = context
              .read<DashboardCubit>()
              .getScreeningStatusCounts(screenings);
          final totalScreened = (statusCounts['Suspected TBC'] ?? 0) +
              (statusCounts['Not Suspected TBC'] ?? 0);

          // Calculate Target Puskesmas and Target Desa
          int targetPuskesmas = 0;
          int targetDesa = 0;

          if (user?.role == 'admin') {
            if (state.selectedDesa != null) {
              final desaInfo = (state.listDesaInfo ?? []).firstWhere(
                (d) => d.name == state.selectedDesa,
                orElse: () => DesaModel(),
              );
              targetDesa = desaInfo.screeningTarget ?? 0;

              final parentPuskName = desaInfo.puskesmas;
              if (parentPuskName != null) {
                final puskInfo = listPuskesmas.firstWhere(
                  (p) => p.name == parentPuskName,
                  orElse: () => PuskesmasModel(),
                );
                targetPuskesmas = puskInfo.screeningTarget ?? 0;
              } else if (state.selectedPuskesmas != null) {
                final puskInfo = listPuskesmas.firstWhere(
                  (p) => p.name == state.selectedPuskesmas,
                  orElse: () => PuskesmasModel(),
                );
                targetPuskesmas = puskInfo.screeningTarget ?? 0;
              }
            } else if (state.selectedPuskesmas != null) {
              final puskInfo = listPuskesmas.firstWhere(
                (p) => p.name == state.selectedPuskesmas,
                orElse: () => PuskesmasModel(),
              );
              targetPuskesmas = puskInfo.screeningTarget ?? 0;
              targetDesa = filteredDesaList.fold<int>(
                  0, (sum, d) => sum + (d.screeningTarget ?? 0));
            } else {
              targetPuskesmas = listPuskesmas.fold<int>(
                  0, (sum, p) => sum + (p.screeningTarget ?? 0));
              targetDesa = (state.listDesaInfo ?? [])
                  .fold<int>(0, (sum, d) => sum + (d.screeningTarget ?? 0));
            }
          } else {
            targetPuskesmas = state.puskesmasInfo?.screeningTarget ?? 0;
            targetDesa = desa?.screeningTarget ?? 0;
          }

          final horizontalPad = Responsive.horizontalPadding(context);

          final barChartCard = _ModernSectionCard(
            title: 'Statistik Skrining',
            child: SizedBox(
              height: 200,
              child: _ContactBarChart(
                kontakGejala: statusCounts['Contact With Symptoms'] ?? 0,
                kontakTanpaGejala:
                    statusCounts['Contact Without Symptoms'] ?? 0,
              ),
            ),
          );

          final pieChartCard = _ModernSectionCard(
            title: 'Kontak & Gejala',
            footer: const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LegendDot(color: Colors.deepOrange, label: 'Dgn Gejala'),
                  SizedBox(width: 16),
                  _LegendDot(color: Colors.teal, label: 'Tanpa Gejala'),
                ],
              ),
            ),
            child: SizedBox(
              height: 168,
              child: Center(
                child: _PercentagePie(
                  primaryValue:
                      (statusCounts['Contact With Symptoms'] ?? 0).toDouble(),
                  secondaryValue:
                      (statusCounts['Contact Without Symptoms'] ?? 0)
                          .toDouble(),
                  primaryColor: Colors.deepOrange,
                  secondaryColor: Colors.teal,
                  centerLabel: 'Gejala',
                ),
              ),
            ),
          );

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding:
                    EdgeInsets.fromLTRB(horizontalPad, 20, horizontalPad, 0),
                sliver: SliverToBoxAdapter(
                  child: ResponsiveContainer(
                    maxWidth: Responsive.dashboardMaxWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Search & Filter Toolbar
                        _FilterToolbarCard(
                          isAdmin: user?.role == 'admin',
                          state: state,
                          listPuskesmas: listPuskesmas,
                          filteredDesaList: filteredDesaList,
                          searchController: _searchController,
                          shortDateFmt: _shortDateFmt,
                          totalRawCount: totalRawCount,
                          activeCount: screenings.length,
                          onSearchChanged: (value) {
                            context
                                .read<DashboardCubit>()
                                .searchScreenings(value);
                          },
                          onClearSearch: () {
                            _searchController.clear();
                            context.read<DashboardCubit>().searchScreenings('');
                          },
                          onPickDateRange: () =>
                              _pickDateRange(context, state.dateRange),
                          onClearDateRange: () => context
                              .read<DashboardCubit>()
                              .filterByDateRange(null),
                          onResetAll: () => _resetAllFilters(context),
                        ),
                        const SizedBox(height: 16),
                        // KPI Stats + Target Progress Bars
                        Card(
                          elevation: 4,
                          margin: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          color: Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                            child: Column(
                              children: [
                                Text(
                                  'INFORMASI SKRINING',
                                  style: TextStyle(
                                    letterSpacing: 3,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.blueGrey.shade800,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                context.isMobile
                                    ? Wrap(
                                        alignment: WrapAlignment.spaceEvenly,
                                        spacing: 12,
                                        runSpacing: 14,
                                        children: [
                                          _StatTile(
                                            label: 'Target PKM',
                                            value: targetPuskesmas.toString(),
                                            icon: Icons.local_hospital,
                                            color: Colors.indigo,
                                          ),
                                          _StatTile(
                                            label: 'Target Desa',
                                            value: targetDesa.toString(),
                                            icon: Icons.flag,
                                            color: Colors.orangeAccent,
                                          ),
                                          _StatTile(
                                            label: 'Total',
                                            value: totalScreened.toString(),
                                            icon: Icons.people_alt_rounded,
                                            color: Colors.blueAccent,
                                          ),
                                          _StatTile(
                                            label: 'Suspek',
                                            value: statusCounts['Suspected TBC']
                                                .toString(),
                                            icon: Icons.warning_amber_rounded,
                                            color: Colors.redAccent,
                                          ),
                                          _StatTile(
                                            label: 'Aman',
                                            value: statusCounts[
                                                    'Not Suspected TBC']
                                                .toString(),
                                            icon: Icons.verified_rounded,
                                            color: Colors.green,
                                          ),
                                        ],
                                      )
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          _StatTile(
                                            label: 'Target PKM',
                                            value: targetPuskesmas.toString(),
                                            icon: Icons.local_hospital,
                                            color: Colors.indigo,
                                          ),
                                          _StatTile(
                                            label: 'Target Desa',
                                            value: targetDesa.toString(),
                                            icon: Icons.flag,
                                            color: Colors.orangeAccent,
                                          ),
                                          _StatTile(
                                            label: 'Total',
                                            value: totalScreened.toString(),
                                            icon: Icons.people_alt_rounded,
                                            color: Colors.blueAccent,
                                          ),
                                          _StatTile(
                                            label: 'Suspek',
                                            value: statusCounts['Suspected TBC']
                                                .toString(),
                                            icon: Icons.warning_amber_rounded,
                                            color: Colors.redAccent,
                                          ),
                                          _StatTile(
                                            label: 'Aman',
                                            value: statusCounts[
                                                    'Not Suspected TBC']
                                                .toString(),
                                            icon: Icons.verified_rounded,
                                            color: Colors.green,
                                          ),
                                        ],
                                      ),
                                if (targetPuskesmas > 0 || targetDesa > 0) ...[
                                  const SizedBox(height: 18),
                                  const Divider(height: 1),
                                  const SizedBox(height: 14),
                                  ResponsiveTwoColumn(
                                    spacing: 24,
                                    runSpacing: 12,
                                    children: [
                                      if (targetPuskesmas > 0)
                                        _TargetProgressBar(
                                          label: 'Capaian Target Puskesmas',
                                          current: totalScreened,
                                          target: targetPuskesmas,
                                          color: Colors.indigo,
                                        ),
                                      if (targetDesa > 0)
                                        _TargetProgressBar(
                                          label: 'Capaian Target Desa',
                                          current: totalScreened,
                                          target: targetDesa,
                                          color: Colors.orangeAccent,
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ScreeningInsightsCard(
                          screenings: screenings,
                          target: targetDesa > 0 ? targetDesa : targetPuskesmas,
                          targetLabel: targetDesa > 0 ? 'Desa' : 'Puskesmas',
                          regionRows: user?.role == 'admin'
                              ? context
                                  .read<DashboardCubit>()
                                  .getRegionSummaries(state, byDesa: true)
                              : null,
                        ),
                        const SizedBox(height: 16),
                        if (user?.role == 'admin') ...[
                          RegionComparisonTable(
                            puskesmasRows: context
                                .read<DashboardCubit>()
                                .getRegionSummaries(state, byDesa: false),
                            desaRows: context
                                .read<DashboardCubit>()
                                .getRegionSummaries(state, byDesa: true),
                            onSelectPuskesmas: (puskName) {
                              context
                                  .read<DashboardCubit>()
                                  .filterByPuskesmas(puskName);
                            },
                            onSelectDesa: (desaName, puskName) {
                              final cubit = context.read<DashboardCubit>();
                              if (puskName != null && puskName.isNotEmpty) {
                                cubit.filterByPuskesmas(puskName);
                              }
                              cubit.filterByDesa(desaName);
                            },
                          ),
                          const SizedBox(height: 16),
                        ],
                        // Side-by-side charts on Tablet/Desktop, stacked on Mobile
                        if (context.isTabletOrDesktop)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 6, child: barChartCard),
                              const SizedBox(width: 16),
                              Expanded(flex: 5, child: pieChartCard),
                            ],
                          )
                        else ...[
                          barChartCard,
                          const SizedBox(height: 16),
                          pieChartCard,
                        ],
                        const SizedBox(height: 16),
                        ScreeningTrendChart(
                          screenings: screenings,
                          buildTrend:
                              context.read<DashboardCubit>().getScreeningTrend,
                        ),
                        const SizedBox(height: 20),
                        // List Header + Export Buttons
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 10,
                          children: [
                            Text(
                              'Daftar Orang yang Telah Diskrining',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.blueGrey.shade800,
                                letterSpacing: 0.2,
                              ),
                            ),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.redAccent,
                                    side: const BorderSide(
                                      color: Colors.redAccent,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 11),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: const Icon(
                                      Icons.picture_as_pdf_outlined,
                                      size: 18),
                                  label: const Text(
                                    'Export PDF',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  onPressed: () async {
                                    if (screenings.isEmpty) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              'Tidak ada data skrining untuk diekspor.'),
                                        ),
                                      );
                                      return;
                                    }
                                    await ScreeningPdfExporter
                                        .printSummaryReportPdf(
                                      screenings,
                                      subtitle: [
                                        if (state.selectedPuskesmas != null)
                                          state.selectedPuskesmas!,
                                        if (state.selectedDesa != null)
                                          state.selectedDesa!,
                                      ].join(' • '),
                                    );
                                  },
                                ),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF2F6BFF),
                                    side: const BorderSide(
                                      color: Color(0xFF2F6BFF),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 11),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: const Icon(Icons.table_chart_outlined,
                                      size: 18),
                                  label: const Text(
                                    'Export CSV',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  onPressed: () => _exportFile(
                                    context,
                                    screenings,
                                    asCsv: true,
                                  ),
                                ),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF2F6BFF),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 11),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 2,
                                  ),
                                  icon: const Icon(Icons.download_rounded,
                                      size: 18),
                                  label: const Text(
                                    'Export Excel',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  onPressed: () => _exportFile(
                                    context,
                                    screenings,
                                    asCsv: false,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
              if (screenings.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                        horizontalPad, 24, horizontalPad, 40),
                    child: _EmptyScreeningState(
                      hasActiveFilters: state.hasActiveFilters,
                      onResetFilters: () => _resetAllFilters(context),
                    ),
                  ),
                )
              else if (context.isDesktop)
                SliverPadding(
                  padding:
                      EdgeInsets.fromLTRB(horizontalPad, 0, horizontalPad, 32),
                  sliver: SliverToBoxAdapter(
                    child: ResponsiveContainer(
                      maxWidth: Responsive.dashboardMaxWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (user?.role == 'admin' &&
                              _selectedScreeningIds.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Card(
                                color: Colors.indigo.shade50,
                                margin: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  side:
                                      BorderSide(color: Colors.indigo.shade200),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 10),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.checklist_rounded,
                                          color: Colors.indigo),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          '${_selectedScreeningIds.length} data skrining dipilih',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF222B45),
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () => setState(() =>
                                            _selectedScreeningIds.clear()),
                                        child: const Text('Batal'),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.indigo,
                                        ),
                                        icon: const Icon(Icons.edit_note_rounded,
                                            size: 18),
                                        label: const Text('Ubah Status'),
                                        onPressed: () =>
                                            _showBulkStatusDialog(context),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ScreeningDataTable(
                            screenings: screenings,
                            sortColumn: state.sortColumn,
                            sortAscending: state.sortAscending,
                            enableSelection: user?.role == 'admin',
                            selectedIds: _selectedScreeningIds,
                            onToggleSelect: (id, selected) {
                              setState(() {
                                if (selected) {
                                  _selectedScreeningIds.add(id);
                                } else {
                                  _selectedScreeningIds.remove(id);
                                }
                              });
                            },
                            onSort: (column, ascending) {
                              context
                                  .read<DashboardCubit>()
                                  .sortScreenings(column, ascending);
                            },
                            onSelect: (screening) {
                              ScreeningDetailPanel.showAsDrawer(
                                context,
                                screening: screening,
                                onOpenFullDetail: () =>
                                    _openFullDetail(context, screening),
                              );
                            },
                            onOpenFullDetail: (screening) =>
                                _openFullDetail(context, screening),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding:
                      EdgeInsets.fromLTRB(horizontalPad, 0, horizontalPad, 28),
                  sliver: SliverList.builder(
                    itemCount: screenings.length,
                    itemBuilder: (context, index) {
                      final screening = screenings[index];
                      return ResponsiveContainer(
                        maxWidth: Responsive.formMaxWidth,
                        child: _ModernScreeningCard(
                          screening: screening,
                          onTap: () => _openFullDetail(context, screening),
                          onShowSummary: () =>
                              ScreeningDetailPanel.showPrintableSummaryDialog(
                            context,
                            screening,
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterToolbarCard extends StatelessWidget {
  final bool isAdmin;
  final DashboardSuccess state;
  final List<PuskesmasModel> listPuskesmas;
  final List<DesaModel> filteredDesaList;
  final TextEditingController searchController;
  final DateFormat shortDateFmt;
  final int totalRawCount;
  final int activeCount;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onPickDateRange;
  final VoidCallback onClearDateRange;
  final VoidCallback onResetAll;

  const _FilterToolbarCard({
    required this.isAdmin,
    required this.state,
    required this.listPuskesmas,
    required this.filteredDesaList,
    required this.searchController,
    required this.shortDateFmt,
    required this.totalRawCount,
    required this.activeCount,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onPickDateRange,
    required this.onClearDateRange,
    required this.onResetAll,
  });

  @override
  Widget build(BuildContext context) {
    final activeRange = state.dateRange;
    final dateLabel = activeRange == null
        ? 'Filter Tanggal'
        : '${shortDateFmt.format(activeRange.start)} – ${shortDateFmt.format(activeRange.end)}';

    const statusItems = [
      (ScreeningStatusFilter.all, 'Semua', Color(0xFF2F6BFF)),
      (ScreeningStatusFilter.suspected, 'Suspek TBC', Colors.redAccent),
      (ScreeningStatusFilter.safe, 'Aman', Colors.green),
      (
        ScreeningStatusFilter.contactWithSymptoms,
        'Kontak + Gejala',
        Colors.deepOrange
      ),
      (
        ScreeningStatusFilter.contactWithoutSymptoms,
        'Kontak − Gejala',
        Colors.teal
      ),
    ];

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                const Icon(Icons.filter_list_rounded,
                    size: 20, color: Color(0xFF2F6BFF)),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Pencarian & Filter Data',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF222B45),
                    ),
                  ),
                ),
                if (state.hasActiveFilters)
                  Text(
                    'Menampilkan $activeCount dari $totalRawCount',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blueGrey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // Search box + Date Range button
            if (context.isTabletOrDesktop)
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _buildSearchField(),
                  ),
                  const SizedBox(width: 12),
                  _buildDateRangeButton(dateLabel, activeRange != null),
                ],
              )
            else ...[
              _buildSearchField(),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: _buildDateRangeButton(dateLabel, activeRange != null),
              ),
            ],
            // Admin cascading Puskesmas / Desa dropdowns
            if (isAdmin) ...[
              const SizedBox(height: 12),
              ResponsiveTwoColumn(
                spacing: 12,
                runSpacing: 12,
                children: [
                  DropdownButtonFormField<String>(
                    value: state.selectedPuskesmas,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Puskesmas',
                      prefixIcon: const Icon(Icons.local_hospital,
                          color: Colors.blueAccent),
                      filled: true,
                      fillColor: Colors.blueGrey[50],
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    hint: const Text('Semua Puskesmas'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Semua Puskesmas'),
                      ),
                      ...listPuskesmas
                          .where((p) => p.name != null)
                          .map((p) => DropdownMenuItem<String>(
                                value: p.name,
                                child: Text(p.name!),
                              )),
                    ],
                    onChanged: (value) {
                      context.read<DashboardCubit>().filterByPuskesmas(value);
                    },
                  ),
                  DropdownButtonFormField<String>(
                    value: state.selectedDesa,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Desa',
                      prefixIcon: const Icon(Icons.location_on,
                          color: Colors.blueAccent),
                      filled: true,
                      fillColor: Colors.blueGrey[50],
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    hint: const Text('Semua Desa'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Semua Desa'),
                      ),
                      ...filteredDesaList
                          .where((d) => d.name != null)
                          .map((d) => DropdownMenuItem<String>(
                                value: d.name,
                                child: Text(d.name!),
                              )),
                    ],
                    onChanged: state.selectedPuskesmas == null
                        ? null
                        : (value) {
                            context.read<DashboardCubit>().filterByDesa(value);
                          },
                    disabledHint: const Text('Pilih Puskesmas'),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            // Status Filter Chips + Reset Button
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ...statusItems.map((item) {
                  final selected = state.statusFilter == item.$1;
                  final color = item.$3;
                  return ChoiceChip(
                    label: Text(item.$2),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: color.withOpacity(0.15),
                    backgroundColor: const Color(0xFFF6F8FB),
                    side: BorderSide(
                      color:
                          selected ? color : Colors.blueGrey.withOpacity(0.2),
                    ),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                      color: selected ? color : Colors.blueGrey.shade700,
                    ),
                    onSelected: (_) {
                      context.read<DashboardCubit>().filterByStatus(item.$1);
                    },
                  );
                }),
                if (state.hasActiveFilters)
                  ActionChip(
                    avatar: const Icon(Icons.restart_alt_rounded,
                        size: 16, color: Colors.redAccent),
                    label: const Text(
                      'Reset Filter',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.redAccent,
                      ),
                    ),
                    backgroundColor: Colors.redAccent.withOpacity(0.08),
                    side: BorderSide(color: Colors.redAccent.withOpacity(0.3)),
                    onPressed: onResetAll,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: searchController,
      onChanged: onSearchChanged,
      decoration: InputDecoration(
        hintText: 'Cari nama, NIK, desa, atau pemeriksa...',
        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF2F6BFF)),
        suffixIcon: searchController.text.isNotEmpty
            ? IconButton(
                tooltip: 'Hapus pencarian',
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: onClearSearch,
              )
            : null,
        filled: true,
        fillColor: const Color(0xFFF6F8FB),
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildDateRangeButton(String label, bool hasRange) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor:
            hasRange ? const Color(0xFF2F6BFF) : Colors.blueGrey.shade700,
        backgroundColor: hasRange
            ? const Color(0xFF2F6BFF).withOpacity(0.08)
            : const Color(0xFFF6F8FB),
        side: BorderSide(
          color: hasRange
              ? const Color(0xFF2F6BFF)
              : Colors.blueGrey.withOpacity(0.2),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: const Icon(Icons.date_range_rounded, size: 18),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
          if (hasRange) ...[
            const SizedBox(width: 6),
            InkWell(
              onTap: onClearDateRange,
              child: const Icon(Icons.close_rounded, size: 16),
            ),
          ],
        ],
      ),
      onPressed: onPickDateRange,
    );
  }
}

class _TargetProgressBar extends StatelessWidget {
  final String label;
  final int current;
  final int target;
  final Color color;

  const _TargetProgressBar({
    required this.label,
    required this.current,
    required this.target,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = target == 0 ? 0.0 : (current / target).clamp(0.0, 1.0);
    final pct = target == 0 ? 0.0 : (current / target) * 100;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF222B45),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$current / $target (${pct.toStringAsFixed(1)}%)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: color.withOpacity(0.12),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _ContactBarChart extends StatelessWidget {
  final int kontakGejala;
  final int kontakTanpaGejala;

  const _ContactBarChart({
    required this.kontakGejala,
    required this.kontakTanpaGejala,
  });

  @override
  Widget build(BuildContext context) {
    final maxVal =
        kontakGejala > kontakTanpaGejala ? kontakGejala : kontakTanpaGejala;
    final maxY = (maxVal + 2).toDouble();

    const barLabels = [
      ('Kontak +\nGejala', Colors.deepOrange),
      ('Kontak −\nGejala', Colors.teal),
    ];
    final barValues = [kontakGejala, kontakTanpaGejala];

    BarChartGroupData makeGroup(int x) {
      final color = barLabels[x].$2;
      return BarChartGroupData(
        x: x,
        barRods: [
          BarChartRodData(
            toY: barValues[x].toDouble(),
            color: color,
            borderRadius: BorderRadius.circular(6),
            width: 28,
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: maxY,
              color: color.withOpacity(0.1),
            ),
          ),
        ],
      );
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final label = barLabels[group.x].$1.replaceAll('\n', ' ');
              return BarTooltipItem(
                '$label\n${rod.toY.toInt()} orang',
                const TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: const TextStyle(color: Colors.black54, fontSize: 11),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 34,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= barLabels.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    barLabels[i].$1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: barLabels[i].$2,
                      fontWeight: FontWeight.bold,
                      fontSize: 10.5,
                    ),
                  ),
                );
              },
            ),
          ),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(barLabels.length, makeGroup),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey.withOpacity(0.12),
            strokeWidth: 1,
          ),
        ),
      ),
    );
  }
}

// Modern Stat Tile
class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.12),
          radius: 19,
          child: Icon(icon, color: color, size: 21),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
              fontWeight: FontWeight.bold, fontSize: 16, color: color),
        ),
        const SizedBox(height: 2),
        SizedBox(
          width: 68,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              height: 1.15,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

// Modern Section Card
class _ModernSectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? footer;

  const _ModernSectionCard({
    required this.title,
    required this.child,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF222B45),
              ),
            ),
            const SizedBox(height: 12),
            child,
            if (footer != null) footer!,
          ],
        ),
      ),
    );
  }
}

// Compact donut/pie chart showing the percentage of the primary value.
class _PercentagePie extends StatelessWidget {
  final double primaryValue;
  final double secondaryValue;
  final Color primaryColor;
  final Color secondaryColor;
  final String centerLabel;

  const _PercentagePie({
    required this.primaryValue,
    required this.secondaryValue,
    required this.primaryColor,
    required this.secondaryColor,
    required this.centerLabel,
  });

  @override
  Widget build(BuildContext context) {
    final total = primaryValue + secondaryValue;
    final percentage = total == 0 ? 0.0 : (primaryValue / total) * 100;
    return SizedBox(
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 38,
              sections: total == 0
                  ? [
                      PieChartSectionData(
                        color: Colors.grey.withOpacity(0.2),
                        value: 1,
                        title: '',
                        radius: 26,
                      ),
                    ]
                  : [
                      PieChartSectionData(
                        color: primaryColor,
                        value: primaryValue,
                        title: '',
                        radius: 32,
                      ),
                      PieChartSectionData(
                        color: secondaryColor,
                        value: secondaryValue,
                        title: '',
                        radius: 26,
                      ),
                    ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${percentage.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              Text(
                centerLabel,
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Modern Screening Card (Mobile & Tablet)
class _ModernScreeningCard extends StatelessWidget {
  final ScreeningModel screening;
  final VoidCallback onTap;
  final VoidCallback onShowSummary;

  const _ModernScreeningCard({
    required this.screening,
    required this.onTap,
    required this.onShowSummary,
  });

  bool get _hasContact =>
      screening.contactHistoryTBC || screening.contactHistoryTBCRO;

  bool get _hasSymptoms =>
      screening.cough ||
      screening.weightLoss ||
      screening.unexplainedFever ||
      screening.bodyWeakness ||
      screening.nightSweats ||
      screening.shortnessOfBreath ||
      screening.swollenLymphNodes;

  String? get _contactCategory {
    if (!_hasContact) return null;
    return _hasSymptoms ? 'KONTAK DENGAN GEJALA' : 'KONTAK TANPA GEJALA';
  }

  @override
  Widget build(BuildContext context) {
    final contactCategory = _contactCategory;
    final contactColor = _hasSymptoms ? Colors.deepOrange : Colors.teal;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Card(
        elevation: 2,
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.blueAccent.withOpacity(0.13),
                radius: 28,
                child: const Icon(
                  Icons.person,
                  color: Colors.blueAccent,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nama: ${screening.name}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('NIK: ${screening.nik}',
                        style: const TextStyle(fontSize: 13)),
                    Text(
                      'Tanggal: ${DateFormat('dd-MM-yyyy').format(screening.screeningDate)}',
                      style: const TextStyle(fontSize: 13),
                    ),
                    Text(
                      'Status: ${screening.status}',
                      style: const TextStyle(fontSize: 13),
                    ),
                    if (contactCategory != null) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: contactColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                          border:
                              Border.all(color: contactColor.withOpacity(0.4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _hasSymptoms
                                  ? Icons.coronavirus_rounded
                                  : Icons.people_outline_rounded,
                              size: 16,
                              color: contactColor,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                contactCategory,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  letterSpacing: 0.3,
                                  color: contactColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text('Pemeriksa: ${screening.examinerName}',
                        style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Ringkasan',
                icon: const Icon(Icons.summarize_outlined,
                    color: Colors.blueGrey, size: 22),
                onPressed: onShowSummary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Legend Dot Widget
class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// Empty state shown when there are no screenings to display
class _EmptyScreeningState extends StatelessWidget {
  final bool hasActiveFilters;
  final VoidCallback onResetFilters;

  const _EmptyScreeningState({
    required this.hasActiveFilters,
    required this.onResetFilters,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 34,
          backgroundColor: Colors.blueGrey.withOpacity(0.08),
          child: Icon(
            hasActiveFilters ? Icons.search_off_rounded : Icons.inbox_rounded,
            size: 34,
            color: Colors.blueGrey.shade300,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          hasActiveFilters
              ? 'Tidak ada data yang cocok dengan filter'
              : 'Belum ada data skrining',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Colors.blueGrey.shade700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          hasActiveFilters
              ? 'Coba ubah kata kunci pencarian atau reset filter.'
              : 'Data yang telah diskrining akan muncul di sini.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade400),
        ),
        if (hasActiveFilters) ...[
          const SizedBox(height: 14),
          OutlinedButton.icon(
            icon: const Icon(Icons.restart_alt_rounded, size: 18),
            label: const Text('Reset Filter'),
            onPressed: onResetFilters,
          ),
        ],
      ],
    );
  }
}
