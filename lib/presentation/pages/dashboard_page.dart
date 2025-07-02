import 'dart:io';

import 'package:excel/excel.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_cubit.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_state.dart';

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
  };
  int totalScreened = 0;

  // Desa filter for admin
  String? selectedDesa;
  List<String> desaList = [];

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
              setState(() {}); // force rebuild
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (state is DashboardError) {
            return Center(
              child: Text('Error: ${state.message}'),
            );
          }
          final screeningsRaw = state is DashboardSuccess
              ? state.screeningData
              : <ScreeningModel>[];
          final desa = state is DashboardSuccess ? state.desaInfo : null;
          final user = state is DashboardSuccess ? state.user : null;
          final listDesa =
              state is DashboardSuccess ? state.listDesaInfo : null;

          // Desa filter for admin
          List<String> allDesa = [];
          if (user?.role == 'admin') {
            allDesa = (listDesa ?? [])
                .map((e) => e.name)
                .whereType<String>()
                .toSet()
                .toList()
              ..sort();
            allDesa.insert(0, 'Semua Desa');
            if (selectedDesa == null || !allDesa.contains(selectedDesa)) {
              selectedDesa = 'Semua Desa';
            }
            desaList = allDesa;
          }

          // Filter screenings by selectedDesa for admin
          List<ScreeningModel> screenings = screeningsRaw;
          if (user?.role == 'admin' &&
              selectedDesa != null &&
              selectedDesa != 'Semua Desa') {
            screenings =
                screeningsRaw.where((s) => s.desa == selectedDesa).toList();
          }

          // Update statusCounts and totalScreened based on filtered screenings
          statusCounts = context
              .read<DashboardCubit>()
              .getScreeningStatusCounts(screenings);
          totalScreened = (statusCounts['Suspected TBC'] ?? 0) +
              (statusCounts['Not Suspected TBC'] ?? 0);

          // For admin, get target for selected desa
          int target = desa?.screeningTarget ?? 0;
          if (user?.role == 'admin' &&
              selectedDesa != null &&
              selectedDesa != 'Semua Desa') {
            // If you have a list of desa info, you can get the target for selectedDesa
            if (state is DashboardSuccess) {
              final desaInfo = state.listDesaInfo?.firstWhere(
                (d) => d.name == selectedDesa,
                orElse: () => desa!,
              );
              target = desaInfo?.screeningTarget ?? 0;
            }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Desa filter for admin
                if (user?.role == 'admin')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18.0),
                    child: Row(
                      children: [
                        const Text(
                          'Filter Desa:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Color(0xFF222B45),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButton<String>(
                            value: selectedDesa,
                            isExpanded: true,
                            items: desaList
                                .map((desaName) => DropdownMenuItem<String>(
                                      value: desaName,
                                      child: Text(desaName),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedDesa = value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                // Modern Card for Stats
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  color: Colors.white,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text('INFORMASI SKRINING',
                            style: TextStyle(
                                letterSpacing: 4,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.blueGrey.shade800)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            if (user?.role != 'admin')
                              _StatTile(
                                label: 'Target',
                                value: (desa?.screeningTarget ?? 0).toString(),
                                icon: Icons.flag,
                                color: Colors.orangeAccent,
                              ),
                            if (user?.role == 'admin')
                              _StatTile(
                                label: 'Target',
                                value: target.toString(),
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
                              value: statusCounts['Suspected TBC'].toString(),
                              icon: Icons.warning_amber_rounded,
                              color: Colors.redAccent,
                            ),
                            _StatTile(
                              label: 'Aman',
                              value:
                                  statusCounts['Not Suspected TBC'].toString(),
                              icon: Icons.verified_rounded,
                              color: Colors.green,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                // Bar Chart
                _ModernSectionCard(
                  title: 'Statistik Skrining',
                  child: SizedBox(
                    height: 220,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: ([
                                  statusCounts['Suspected TBC']!,
                                  statusCounts['Not Suspected TBC']!
                                ].reduce((a, b) => a > b ? a : b) +
                                2)
                            .toDouble(),
                        barTouchData: BarTouchData(
                          enabled: true,
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              String label = group.x == 0
                                  ? 'Terdeteksi TBC'
                                  : 'Tidak Terdeteksi';
                              return BarTooltipItem(
                                '$label\n${rod.toY.toInt()} orang',
                                const TextStyle(
                                  color: Colors.black87,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 32,
                              getTitlesWidget: (value, meta) => Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: Text(
                                  value.toInt().toString(),
                                  style: const TextStyle(
                                      color: Colors.black54, fontSize: 12),
                                ),
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                switch (value.toInt()) {
                                  case 0:
                                    return const Text(
                                      'Terdeteksi',
                                      style: TextStyle(
                                          color: Colors.redAccent,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13),
                                    );
                                  case 1:
                                    return const Text(
                                      'Tidak Terdeteksi',
                                      style: TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13),
                                    );
                                  default:
                                    return const SizedBox.shrink();
                                }
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: [
                          BarChartGroupData(
                            x: 0,
                            barRods: [
                              BarChartRodData(
                                toY: statusCounts['Suspected TBC']!.toDouble(),
                                color: Colors.redAccent,
                                borderRadius: BorderRadius.circular(8),
                                width: 32,
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: ([
                                            statusCounts['Suspected TBC']!,
                                            statusCounts['Not Suspected TBC']!
                                          ].reduce((a, b) => a > b ? a : b) +
                                          2)
                                      .toDouble(),
                                  color: Colors.redAccent.withOpacity(0.1),
                                ),
                              ),
                            ],
                          ),
                          BarChartGroupData(
                            x: 1,
                            barRods: [
                              BarChartRodData(
                                toY: statusCounts['Not Suspected TBC']!
                                    .toDouble(),
                                color: Colors.green,
                                borderRadius: BorderRadius.circular(8),
                                width: 32,
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: ([
                                            statusCounts['Suspected TBC']!,
                                            statusCounts['Not Suspected TBC']!
                                          ].reduce((a, b) => a > b ? a : b) +
                                          2)
                                      .toDouble(),
                                  color: Colors.green.withOpacity(0.1),
                                ),
                              ),
                            ],
                          ),
                        ],
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: Colors.grey.withOpacity(0.12),
                            strokeWidth: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                // Pie Chart
                _ModernSectionCard(
                  title: 'Persentase Suspek TBC',
                  footer: const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _LegendDot(
                            color: Colors.redAccent, label: 'Terdeteksi TBC'),
                        SizedBox(width: 18),
                        _LegendDot(
                            color: Colors.green, label: 'Tidak Terdeteksi'),
                      ],
                    ),
                  ),
                  child: SizedBox(
                    height: 200,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PieChart(
                          PieChartData(
                            sectionsSpace: 4,
                            centerSpaceRadius: 48,
                            sections: [
                              PieChartSectionData(
                                color: Colors.redAccent,
                                value:
                                    statusCounts['Suspected TBC']!.toDouble(),
                                title: '',
                                radius: 48,
                              ),
                              PieChartSectionData(
                                color: Colors.green,
                                value: statusCounts['Not Suspected TBC']!
                                    .toDouble(),
                                title: '',
                                radius: 38,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${totalScreened == 0 ? 0 : ((statusCounts['Suspected TBC']! / totalScreened) * 100).toStringAsFixed(1)}%',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.redAccent,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Suspek',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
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
                          final state = context.read<DashboardCubit>().state;
                          if (state is DashboardSuccess) {
                            // Export only filtered screenings for admin
                            List<ScreeningModel> exportScreenings =
                                state.screeningData;
                            if (user?.role == 'admin' &&
                                selectedDesa != null &&
                                selectedDesa != 'Semua Desa') {
                              exportScreenings = exportScreenings
                                  .where((s) => s.desa == selectedDesa)
                                  .toList();
                            }
                            await _exportToExcel(context, exportScreenings);
                          }
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: screenings.length,
                  itemBuilder: (context, index) {
                    final screening = screenings[index];
                    return _ModernScreeningCard(screening: screening);
                  },
                ),
              ],
            ),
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Data berhasil diekspor ke $filePath')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengekspor data.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    }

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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Data berhasil diekspor ke $filePath')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengekspor data.')),
        );
      }
    } catch (e) {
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
          radius: 24,
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
              fontWeight: FontWeight.bold, fontSize: 20, color: color),
        ),
        const SizedBox(height: 2),
        Container(
          alignment: Alignment.center,
          width: 50,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 13,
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

// Modern Screening Card
class _ModernScreeningCard extends StatelessWidget {
  final ScreeningModel screening;

  const _ModernScreeningCard({required this.screening});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, '/detailScreening', arguments: screening)
            .then((_) async {
          // Optionally refresh the dashboard after returning from detail page
          await context.read<DashboardCubit>().initData();
        });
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
                backgroundColor: screening.suspectedTBC
                    ? Colors.redAccent.withOpacity(0.13)
                    : Colors.green.withOpacity(0.13),
                radius: 28,
                child: Icon(
                  screening.suspectedTBC
                      ? Icons.warning_amber_rounded
                      : Icons.verified_rounded,
                  color:
                      screening.suspectedTBC ? Colors.redAccent : Colors.green,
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
                    Row(
                      children: [
                        Text(
                          screening.suspectedTBC
                              ? 'TERDUGA TBC'
                              : 'TIDAK TERDUGA TBC',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: screening.suspectedTBC
                                ? Colors.redAccent
                                : Colors.green,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          screening.suspectedTBC
                              ? Icons.error_outline
                              : Icons.check_circle_outline,
                          color: screening.suspectedTBC
                              ? Colors.redAccent
                              : Colors.green,
                          size: 18,
                        ),
                      ],
                    ),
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

  Future<void> _exportToExcel(
      BuildContext context, List<ScreeningModel> screenings) async {
    // Group screenings by 'desa'
    Map<String, List<ScreeningModel>> desaGroups = {};
    for (var screening in screenings) {
      final desaName = screening.desa ?? 'Tanpa Desa';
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Data berhasil diekspor ke $filePath')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengekspor data.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    }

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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Data berhasil diekspor ke $filePath')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengekspor data.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    }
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
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}
