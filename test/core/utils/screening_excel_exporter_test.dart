import 'dart:convert';

import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbc_screening_app/core/utils/screening_excel_exporter.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';

ScreeningModel _buildSample({required String desa, required String address}) {
  return ScreeningModel(
    name: 'Andi, "S.Pd"',
    nik: '3201000000000001',
    address: address,
    occupation: 'Guru',
    dateOfBirth: DateTime(1990, 1, 1),
    gender: 'male',
    phoneNumber: '08123456789',
    email: 'andi@example.com',
    temperature: 36.5,
    bloodPressure: '120/80',
    weight: 60,
    height: 170,
    bmi: 20.76,
    bmiCategoryMale: 'Normal',
    bmiCategoryFemale: 'Normal',
    contactHistoryTBC: true,
    contactHistoryTBCRO: false,
    diagnosedBeforeTBC: false,
    diagnosedBeforeTBCRO: false,
    everTreatedTBC: false,
    incompleteTBCtreatment: false,
    malnutrition: false,
    smokerPassiveSmoker: false,
    diabetesHistory: false,
    elderly: false,
    pregnantWoman: false,
    cough: true,
    weightLoss: false,
    unexplainedFever: false,
    bodyWeakness: false,
    nightSweats: false,
    shortnessOfBreath: false,
    swollenLymphNodes: false,
    suspectedTBC: true,
    screeningDate: DateTime(2026, 1, 10),
    examinerId: 'ex-1',
    examinerName: 'Dr. Budi',
    examinerEmail: 'budi@example.com',
    desa: desa,
    status: 'Tersangka TBC',
  );
}

void main() {
  group('ScreeningExcelExporter', () {
    test('buildExcelBytes handles empty list with valid header sheet', () {
      // Arrange
      final screenings = <ScreeningModel>[];

      // Act
      final bytes = ScreeningExcelExporter.buildExcelBytes(screenings);

      // Assert
      expect(bytes, isNotNull);
      expect(bytes!, isNotEmpty);
      final decoded = Excel.decodeBytes(bytes);
      expect(decoded.tables.keys, contains('Data Skrining'));
    });

    test('buildExcelBytes sanitizes long and forbidden sheet names', () {
      // Arrange
      final screenings = [
        _buildSample(
          desa: 'Desa/A?B*C[1]:2_Nama_Sangat_Panjang_Sekali_12345',
          address: 'Jl. Merdeka',
        ),
        _buildSample(
          desa: 'Desa/A?B*C[1]:2_Nama_Sangat_Panjang_Sekali_99999',
          address: 'Jl. Sudirman',
        ),
      ];

      // Act
      final bytes = ScreeningExcelExporter.buildExcelBytes(screenings);

      // Assert
      expect(bytes, isNotNull);
      final decoded = Excel.decodeBytes(bytes!);
      expect(decoded.tables.length, 2);
      for (final sheetName in decoded.tables.keys) {
        expect(sheetName.length, lessThanOrEqualTo(31));
        expect(RegExp(r'[\\/*?:\[\]]').hasMatch(sheetName), isFalse);
      }
    });

    test('buildCsvBytes includes UTF-8 BOM and RFC 4180 escaping', () {
      // Arrange
      final screenings = [
        _buildSample(desa: 'Desa A', address: 'Jl. Mawar, RT 01\nRW 02'),
      ];

      // Act
      final bytes = ScreeningExcelExporter.buildCsvBytes(screenings);
      final csv = utf8.decode(bytes);

      // Assert
      expect(bytes.sublist(0, 3), [0xEF, 0xBB, 0xBF]);
      expect(csv, contains('"Andi, ""S.Pd"""'));
      expect(csv, contains('"Jl. Mawar, RT 01\nRW 02"'));
    });
  });
}
