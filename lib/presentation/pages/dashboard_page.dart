import 'dart:io';

import 'package:excel/excel.dart' hide Border;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_cubit.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_state.dart';

import '../../data/models/desa_model.dart';
import '../../data/models/puskesmas_model.dart';
import '../../data/models/screening_model.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Map<String, int> statusCounts = {
    'Suspected TBC': 0,
    'Not Suspected TBC': 0,
    'Contact With Symptoms': 0,
    'Contact Without Symptoms': 0,
  };
  int totalScreened = 0;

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
            onPressed: () {
              context.read<DashboardCubit>().initData();
            },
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

          // Use the active (filtered) screenings from state
          final screenings = state.activeScreenings;

          // Puskesmas + Desa filter lists for admin
          final listPuskesmas = state.listPuskesmas ?? [];
          final filteredDesaList =
              state.filteredDesaList ?? state.listDesaInfo ?? [];

          // Update statusCounts and totalScreened based on filtered screenings
          statusCounts = context
              .read<DashboardCubit>()
              .getScreeningStatusCounts(screenings);
          totalScreened = (statusCounts['Suspected TBC'] ?? 0) +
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
            final puskInfo = state.puskesmasInfo;
            targetPuskesmas = puskInfo?.screeningTarget ?? 0;
            targetDesa = desa?.screeningTarget ?? 0;
          }

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Puskesmas + Desa cascading filter for admin
                    if (user?.role == 'admin')
                      Padding(
                        padding: const EdgeInsets.only(bottom: 18.0),
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Filter Data',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Color(0xFF222B45),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                // Dropdown: Puskesmas
                                DropdownButtonFormField<String>(
                                  value: state.selectedPuskesmas,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: 'Puskesmas',
                                    prefixIcon: const Icon(Icons.local_hospital,
                                        color: Colors.blueAccent),
                                    filled: true,
                                    fillColor: Colors.blueGrey[50],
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
                                    context
                                        .read<DashboardCubit>()
                                        .filterByPuskesmas(value);
                                  },
                                ),
                                const SizedBox(height: 12),
                                // Dropdown: Desa (depends on Puskesmas)
                                DropdownButtonFormField<String>(
                                  value: state.selectedDesa,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: 'Desa',
                                    prefixIcon: const Icon(Icons.location_on,
                                        color: Colors.blueAccent),
                                    filled: true,
                                    fillColor: Colors.blueGrey[50],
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
                                          context
                                              .read<DashboardCubit>()
                                              .filterByDesa(value);
                                        },
                                  disabledHint: const Text('Pilih Puskesmas'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    // Modern Card for Stats
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                        child: Column(
                          children: [
                            Text('INFORMASI SKRINING',
                                style: TextStyle(
                                    letterSpacing: 3,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.blueGrey.shade800)),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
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
                                  value:
                                      statusCounts['Suspected TBC'].toString(),
                                  icon: Icons.warning_amber_rounded,
                                  color: Colors.redAccent,
                                ),
                                _StatTile(
                                  label: 'Aman',
                                  value: statusCounts['Not Suspected TBC']
                                      .toString(),
                                  icon: Icons.verified_rounded,
                                  color: Colors.green,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Bar Chart
                    _ModernSectionCard(
                      title: 'Statistik Skrining',
                      child: SizedBox(
                        height: 200,
                        child: Builder(
                          builder: (context) {
                            final kontakGejala =
                                statusCounts['Contact With Symptoms']!;
                            final kontakTanpaGejala =
                                statusCounts['Contact Without Symptoms']!;
                            final maxVal = [
                              kontakGejala,
                              kontakTanpaGejala,
                            ].reduce((a, b) => a > b ? a : b);
                            final maxY = (maxVal + 2).toDouble();

                            const barLabels = [
                              ('Kontak +\nGejala', Colors.deepOrange),
                              ('Kontak −\nGejala', Colors.teal),
                            ];
                            final barValues = [
                              kontakGejala,
                              kontakTanpaGejala,
                            ];

                            BarChartGroupData makeGroup(int x) {
                              final color = barLabels[x].$2;
                              return BarChartGroupData(
                                x: x,
                                barRods: [
                                  BarChartRodData(
                                    toY: barValues[x].toDouble(),
                                    color: color,
                                    borderRadius: BorderRadius.circular(6),
                                    width: 26,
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
                                    getTooltipItem:
                                        (group, groupIndex, rod, rodIndex) {
                                      final label = barLabels[group.x]
                                          .$1
                                          .replaceAll('\n', ' ');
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
                                        style: const TextStyle(
                                            color: Colors.black54,
                                            fontSize: 11),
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
                                          padding:
                                              const EdgeInsets.only(top: 4.0),
                                          child: Text(
                                            barLabels[i].$1,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                                color: barLabels[i].$2,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 10),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  topTitles: const AxisTitles(
                                      sideTitles:
                                          SideTitles(showTitles: false)),
                                  rightTitles: const AxisTitles(
                                      sideTitles:
                                          SideTitles(showTitles: false)),
                                ),
                                borderData: FlBorderData(show: false),
                                barGroups:
                                    List.generate(barLabels.length, makeGroup),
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
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Pie Chart (Kontak & Gejala)
                    _ModernSectionCard(
                      title: 'Kontak & Gejala',
                      footer: const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _LegendDot(
                                color: Colors.deepOrange, label: 'Dgn Gejala'),
                            SizedBox(width: 16),
                            _LegendDot(
                                color: Colors.teal, label: 'Tanpa Gejala'),
                          ],
                        ),
                      ),
                      child: _PercentagePie(
                        primaryValue:
                            statusCounts['Contact With Symptoms']!.toDouble(),
                        secondaryValue:
                            statusCounts['Contact Without Symptoms']!
                                .toDouble(),
                        primaryColor: Colors.deepOrange,
                        secondaryColor: Colors.teal,
                        centerLabel: 'Gejala',
                      ),
                    ),
                    const SizedBox(height: 16),
                    // List Section
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Daftar Orang yang Telah Diskrining',
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.blueGrey.shade800,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 3,
                            ),
                            icon: const Icon(Icons.download_rounded, size: 18),
                            label: const Text(
                              'Export Excel',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                letterSpacing: 0.2,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            onPressed: () async {
                              final state =
                                  context.read<DashboardCubit>().state;
                              if (state is DashboardSuccess) {
                                // Export only filtered screenings
                                await _exportToExcel(
                                    context, state.activeScreenings);
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),
                  ]),
                ),
              ),
              if (screenings.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 24, 20, 40),
                    child: _EmptyScreeningState(),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  sliver: SliverList.builder(
                    itemCount: screenings.length,
                    itemBuilder: (context, index) {
                      final screening = screenings[index];
                      return _ModernScreeningCard(screening: screening);
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _exportToExcel(
      BuildContext context, List<ScreeningModel> screenings) async {
    // Group screenings by 'desa'
    Map<String, List<ScreeningModel>> desaGroups = {};
    for (var screening in screenings) {
      final desaName = screening.desa;
      desaGroups.putIfAbsent(desaName, () => []).add(screening);
    }

    // Create a new Excel document
    var excel = Excel.createExcel();
    // Remove the default 'Sheet1'
    excel.delete(excel.getDefaultSheet()!);

    // Header row
    final headerRow = [
      TextCellValue('Desa'),
      TextCellValue('Nama'),
      TextCellValue('NIK'),
      TextCellValue('Alamat'),
      TextCellValue('Pekerjaan'),
      TextCellValue('Tanggal Lahir'),
      TextCellValue('Jenis Kelamin'),
      TextCellValue('No. Telepon'),
      TextCellValue('Email'),
      TextCellValue('Suhu Tubuh'),
      TextCellValue('Tekanan Darah'),
      TextCellValue('Berat Badan'),
      TextCellValue('Tinggi Badan'),
      TextCellValue('BMI'),
      TextCellValue('Kategori BMI Laki-laki'),
      TextCellValue('Kategori BMI Perempuan'),
      TextCellValue('Riwayat Kontak TBC'),
      TextCellValue('Riwayat Kontak TBC RO'),
      TextCellValue('Pernah Didiagnosis TBC'),
      TextCellValue('Pernah Didiagnosis TBC RO'),
      TextCellValue('Pernah Diobati TBC'),
      TextCellValue('Nama Obat TBC Pernah Diobati'),
      TextCellValue('Pengobatan TBC Tidak Tuntas'),
      TextCellValue('Malnutrisi'),
      TextCellValue('Perokok/Perokok Pasif'),
      TextCellValue('Riwayat Diabetes'),
      TextCellValue('Lansia'),
      TextCellValue('Ibu Hamil'),
      TextCellValue('Batuk'),
      TextCellValue('Penurunan Berat Badan'),
      TextCellValue('Demam Tidak Jelas'),
      TextCellValue('Lemas'),
      TextCellValue('Berkeringat Malam'),
      TextCellValue('Sesak Napas'),
      TextCellValue('Pembesaran Kelenjar'),
      TextCellValue('Gejala Lain'),
      TextCellValue('Suspek TBC'),
      TextCellValue('Tanggal Skrining'),
      TextCellValue('ID Pemeriksa'),
      TextCellValue('Nama Pemeriksa'),
      TextCellValue('Email Pemeriksa'),
      TextCellValue('Status'),
      // Children-specific properties
      TextCellValue('Tipe Peserta'),
      TextCellValue('Nilai Kontak TB'),
      TextCellValue('Nilai Uji Tuberkulin'),
      TextCellValue('Nilai Gizi'),
      TextCellValue('Nilai Demam'),
      TextCellValue('Nilai Batuk Kronik'),
      TextCellValue('Nilai Pembesaran Kelenjar'),
      TextCellValue('Nilai Pembengkakan'),
      TextCellValue('Nilai Foto Toraks'),
    ];

    // For each desa, create a sheet and add data
    desaGroups.forEach((desaName, desaScreenings) {
      // Sheet name max 31 chars for Excel
      final sheetName =
          desaName.length > 31 ? desaName.substring(0, 31) : desaName;
      final sheet = excel[sheetName];
      sheet.appendRow(headerRow);

      for (var screening in desaScreenings) {
        sheet.appendRow([
          TextCellValue(screening.desa),
          TextCellValue(screening.name),
          TextCellValue(screening.nik),
          TextCellValue(screening.address),
          TextCellValue(screening.occupation),
          TextCellValue(DateFormat('dd-MM-yyyy').format(screening.dateOfBirth)),
          TextCellValue(screening.gender),
          TextCellValue(screening.phoneNumber),
          TextCellValue(screening.email),
          TextCellValue(screening.temperature.toString()),
          TextCellValue(screening.bloodPressure),
          TextCellValue(screening.weight.toString()),
          TextCellValue(screening.height.toString()),
          TextCellValue(screening.bmi.toString()),
          TextCellValue(screening.bmiCategoryMale),
          TextCellValue(screening.bmiCategoryFemale),
          TextCellValue(screening.contactHistoryTBC ? 'Ya' : 'Tidak'),
          TextCellValue(screening.contactHistoryTBCRO ? 'Ya' : 'Tidak'),
          TextCellValue(screening.diagnosedBeforeTBC ? 'Ya' : 'Tidak'),
          TextCellValue(screening.diagnosedBeforeTBCRO ? 'Ya' : 'Tidak'),
          TextCellValue(screening.everTreatedTBC ? 'Ya' : 'Tidak'),
          TextCellValue(screening.treatedTBCMedicineName ?? ''),
          TextCellValue(screening.incompleteTBCtreatment ? 'Ya' : 'Tidak'),
          TextCellValue(screening.malnutrition ? 'Ya' : 'Tidak'),
          TextCellValue(screening.smokerPassiveSmoker ? 'Ya' : 'Tidak'),
          TextCellValue(screening.diabetesHistory ? 'Ya' : 'Tidak'),
          TextCellValue(screening.elderly ? 'Ya' : 'Tidak'),
          TextCellValue(screening.pregnantWoman ? 'Ya' : 'Tidak'),
          TextCellValue(screening.cough ? 'Ya' : 'Tidak'),
          TextCellValue(screening.weightLoss ? 'Ya' : 'Tidak'),
          TextCellValue(screening.unexplainedFever ? 'Ya' : 'Tidak'),
          TextCellValue(screening.bodyWeakness ? 'Ya' : 'Tidak'),
          TextCellValue(screening.nightSweats ? 'Ya' : 'Tidak'),
          TextCellValue(screening.shortnessOfBreath ? 'Ya' : 'Tidak'),
          TextCellValue(screening.swollenLymphNodes ? 'Ya' : 'Tidak'),
          TextCellValue(screening.otherSymptoms ?? ''),
          TextCellValue(screening.suspectedTBC ? 'Ya' : 'Tidak'),
          TextCellValue(
              DateFormat('dd-MM-yyyy').format(screening.screeningDate)),
          TextCellValue(screening.examinerId),
          TextCellValue(screening.examinerName),
          TextCellValue(screening.examinerEmail),
          TextCellValue(screening.status),
          // Children-specific properties
          TextCellValue(screening.participantType ?? ''),
          TextCellValue(screening.kontakTbValue?.toString() ?? ''),
          TextCellValue(screening.ujiTuberkulinValue?.toString() ?? ''),
          TextCellValue(screening.giziValue?.toString() ?? ''),
          TextCellValue(screening.demamValue?.toString() ?? ''),
          TextCellValue(screening.batukKronikValue?.toString() ?? ''),
          TextCellValue(screening.pembesaranKelenjarValue?.toString() ?? ''),
          TextCellValue(screening.pembengkakanValue?.toString() ?? ''),
          TextCellValue(screening.fotoToraksValue?.toString() ?? ''),
        ]);
      }
    });

    // Save the file to device
    try {
      final directory = await getApplicationDocumentsDirectory();
      String filePath =
          '${directory.path}/data_skrining_tbc_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx';
      final fileBytes = excel.encode();
      if (fileBytes != null) {
        final file = File(filePath);
        await file.writeAsBytes(fileBytes, flush: true);

        // Open the exported file automatically
        await OpenFile.open(filePath);

        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Data berhasil diekspor ke $filePath')),
        );
      } else {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengekspor data.')),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    }
  }
}

// Modern Stat Tile
class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatTile(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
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
          width: 58,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 10,
                height: 1.1,
                color: Colors.black54,
                fontWeight: FontWeight.w500),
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

  const _ModernSectionCard(
      {required this.title, required this.child, this.footer});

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
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF222B45))),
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
      height: 130,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 34,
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
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Modern Screening Card
class _ModernScreeningCard extends StatelessWidget {
  final ScreeningModel screening;

  const _ModernScreeningCard({required this.screening});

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

  /// Contact-based category, or null when there is no contact history.
  String? get _contactCategory {
    if (!_hasContact) return null;
    return _hasSymptoms ? 'KONTAK DENGAN GEJALA' : 'KONTAK TANPA GEJALA';
  }

  @override
  Widget build(BuildContext context) {
    final contactCategory = _contactCategory;
    final contactColor = _hasSymptoms ? Colors.deepOrange : Colors.teal;

    return InkWell(
      onTap: () async {
        await Navigator.pushNamed(context, '/detailScreening',
            arguments: screening);
        if (!context.mounted) return;
        context.read<DashboardCubit>().initData();
      },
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
                            Text(
                              contactCategory,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12.5,
                                letterSpacing: 0.3,
                                color: contactColor,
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
  const _EmptyScreeningState();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 34,
          backgroundColor: Colors.blueGrey.withOpacity(0.08),
          child: Icon(
            Icons.inbox_rounded,
            size: 34,
            color: Colors.blueGrey.shade300,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Belum ada data skrining',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Colors.blueGrey.shade700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Data yang telah diskrining akan muncul di sini.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade400),
        ),
      ],
    );
  }
}
