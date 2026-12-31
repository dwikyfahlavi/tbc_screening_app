import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:tbc_screening_app/core/utils/file_exporter/file_exporter.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';

/// Pure-Dart generator and cross-platform exporter for TBC screening reports.
class ScreeningExcelExporter {
  static const String _xlsxMimeType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
  static const String _csvMimeType = 'text/csv;charset=utf-8';
  static const String _fallbackSheetName = 'Data Skrining';
  static final RegExp _invalidSheetChars = RegExp(r'[\\/*?:\[\]]');

  static const List<String> _headers = [
    'Desa',
    'Nama',
    'NIK',
    'Alamat',
    'Pekerjaan',
    'Tanggal Lahir',
    'Jenis Kelamin',
    'No. Telepon',
    'Email',
    'Suhu Tubuh',
    'Tekanan Darah',
    'Berat Badan',
    'Tinggi Badan',
    'BMI',
    'Kategori BMI Laki-laki',
    'Kategori BMI Perempuan',
    'Riwayat Kontak TBC',
    'Riwayat Kontak TBC RO',
    'Pernah Didiagnosis TBC',
    'Pernah Didiagnosis TBC RO',
    'Pernah Diobati TBC',
    'Nama Obat TBC Pernah Diobati',
    'Pengobatan TBC Tidak Tuntas',
    'Malnutrisi',
    'Perokok/Perokok Pasif',
    'Riwayat Diabetes',
    'Lansia',
    'Ibu Hamil',
    'Batuk',
    'Penurunan Berat Badan',
    'Demam Tidak Jelas',
    'Lemas',
    'Berkeringat Malam',
    'Sesak Napas',
    'Pembesaran Kelenjar',
    'Gejala Lain',
    'Suspek TBC',
    'Tanggal Skrining',
    'ID Pemeriksa',
    'Nama Pemeriksa',
    'Email Pemeriksa',
    'Status',
    // Children-specific properties
    'Tipe Peserta',
    'Nilai Kontak TB',
    'Nilai Uji Tuberkulin',
    'Nilai Gizi',
    'Nilai Demam',
    'Nilai Batuk Kronik',
    'Nilai Pembesaran Kelenjar',
    'Nilai Pembengkakan',
    'Nilai Foto Toraks',
  ];

  /// Sanitizes an Excel sheet name (removes forbidden chars, trims, max 31
  /// chars) and guarantees uniqueness against [usedNames].
  static String _sanitizeSheetName(String rawName, Set<String> usedNames) {
    final cleaned = rawName.replaceAll(_invalidSheetChars, '_').trim();
    final base = cleaned.isEmpty ? 'Desa' : cleaned;
    String candidate = base.length > 31 ? base.substring(0, 31) : base;

    int suffix = 2;
    while (usedNames.contains(candidate.toLowerCase())) {
      final tag = '_$suffix';
      final maxBaseLength = 31 - tag.length;
      final truncated =
          base.length > maxBaseLength ? base.substring(0, maxBaseLength) : base;
      candidate = '$truncated$tag';
      suffix++;
    }

    usedNames.add(candidate.toLowerCase());
    return candidate;
  }

  static List<String> _rowValues(ScreeningModel screening) {
    final dateFmt = DateFormat('dd-MM-yyyy');
    return [
      screening.desa,
      screening.name,
      screening.nik,
      screening.address,
      screening.occupation,
      dateFmt.format(screening.dateOfBirth),
      screening.gender,
      screening.phoneNumber,
      screening.email,
      screening.temperature.toString(),
      screening.bloodPressure,
      screening.weight.toString(),
      screening.height.toString(),
      screening.bmi.toString(),
      screening.bmiCategoryMale,
      screening.bmiCategoryFemale,
      screening.contactHistoryTBC ? 'Ya' : 'Tidak',
      screening.contactHistoryTBCRO ? 'Ya' : 'Tidak',
      screening.diagnosedBeforeTBC ? 'Ya' : 'Tidak',
      screening.diagnosedBeforeTBCRO ? 'Ya' : 'Tidak',
      screening.everTreatedTBC ? 'Ya' : 'Tidak',
      screening.treatedTBCMedicineName ?? '',
      screening.incompleteTBCtreatment ? 'Ya' : 'Tidak',
      screening.malnutrition ? 'Ya' : 'Tidak',
      screening.smokerPassiveSmoker ? 'Ya' : 'Tidak',
      screening.diabetesHistory ? 'Ya' : 'Tidak',
      screening.elderly ? 'Ya' : 'Tidak',
      screening.pregnantWoman ? 'Ya' : 'Tidak',
      screening.cough ? 'Ya' : 'Tidak',
      screening.weightLoss ? 'Ya' : 'Tidak',
      screening.unexplainedFever ? 'Ya' : 'Tidak',
      screening.bodyWeakness ? 'Ya' : 'Tidak',
      screening.nightSweats ? 'Ya' : 'Tidak',
      screening.shortnessOfBreath ? 'Ya' : 'Tidak',
      screening.swollenLymphNodes ? 'Ya' : 'Tidak',
      screening.otherSymptoms ?? '',
      screening.suspectedTBC ? 'Ya' : 'Tidak',
      dateFmt.format(screening.screeningDate),
      screening.examinerId,
      screening.examinerName,
      screening.examinerEmail,
      screening.status,
      // Children-specific properties
      screening.participantType ?? '',
      screening.kontakTbValue?.toString() ?? '',
      screening.ujiTuberkulinValue?.toString() ?? '',
      screening.giziValue?.toString() ?? '',
      screening.demamValue?.toString() ?? '',
      screening.batukKronikValue?.toString() ?? '',
      screening.pembesaranKelenjarValue?.toString() ?? '',
      screening.pembengkakanValue?.toString() ?? '',
      screening.fotoToraksValue?.toString() ?? '',
    ];
  }

  /// Builds `.xlsx` bytes grouped into one sheet per `desa`.
  ///
  /// When [screenings] is empty, emits a single sheet with headers so the
  /// resulting workbook remains valid.
  static Uint8List? buildExcelBytes(List<ScreeningModel> screenings) {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    final headerCells = _headers.map(TextCellValue.new).toList();

    if (screenings.isEmpty) {
      final sheet = excel[_fallbackSheetName];
      sheet.appendRow(headerCells);
      if (defaultSheet != null && defaultSheet != _fallbackSheetName) {
        excel.delete(defaultSheet);
      }
    } else {
      final Map<String, List<ScreeningModel>> desaGroups = {};
      for (final screening in screenings) {
        desaGroups.putIfAbsent(screening.desa, () => []).add(screening);
      }

      final usedNames = <String>{};
      desaGroups.forEach((desaName, desaScreenings) {
        final sheetName = _sanitizeSheetName(desaName, usedNames);
        final sheet = excel[sheetName];
        sheet.appendRow(headerCells);
        for (final screening in desaScreenings) {
          sheet.appendRow(_rowValues(screening).map(TextCellValue.new).toList());
        }
      });

      if (defaultSheet != null && !usedNames.contains(defaultSheet.toLowerCase())) {
        excel.delete(defaultSheet);
      }
    }

    final encoded = excel.encode();
    if (encoded == null) return null;
    return Uint8List.fromList(encoded);
  }

  /// Escapes a single CSV field according to RFC 4180.
  static String _escapeCsvField(String value) {
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  /// Builds UTF-8 (with BOM) CSV bytes for Excel compatibility.
  static Uint8List buildCsvBytes(List<ScreeningModel> screenings) {
    final buffer = StringBuffer('\uFEFF');
    buffer.writeln(_headers.map(_escapeCsvField).join(','));
    for (final screening in screenings) {
      buffer.writeln(_rowValues(screening).map(_escapeCsvField).join(','));
    }
    return Uint8List.fromList(utf8.encode(buffer.toString()));
  }

  static String _timestamp() =>
      DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());

  /// Generates and downloads/opens an `.xlsx` file for [screenings].
  static Future<String> exportExcel(List<ScreeningModel> screenings) async {
    final bytes = buildExcelBytes(screenings);
    if (bytes == null) {
      throw StateError('Gagal membuat file Excel.');
    }
    final fileName = 'data_skrining_tbc_${_timestamp()}.xlsx';
    return saveAndOpenFile(
      bytes: bytes,
      fileName: fileName,
      mimeType: _xlsxMimeType,
    );
  }

  /// Generates and downloads/opens a `.csv` file for [screenings].
  static Future<String> exportCsv(List<ScreeningModel> screenings) async {
    final bytes = buildCsvBytes(screenings);
    final fileName = 'data_skrining_tbc_${_timestamp()}.csv';
    return saveAndOpenFile(
      bytes: bytes,
      fileName: fileName,
      mimeType: _csvMimeType,
    );
  }
}
