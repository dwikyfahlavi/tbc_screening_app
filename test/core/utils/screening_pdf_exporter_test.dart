import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tbc_screening_app/core/utils/screening_pdf_exporter.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';

ScreeningModel _sampleScreening({bool suspected = true}) {
  return ScreeningModel(
    id: 'doc-1',
    name: 'Budi Santoso',
    nik: '3201000000000001',
    address: 'Jl. Melati No. 10',
    occupation: 'Petani',
    dateOfBirth: DateTime(1985, 4, 12),
    gender: 'male',
    phoneNumber: '08123456789',
    email: 'budi@example.com',
    temperature: 37.8,
    bloodPressure: '120/80',
    weight: 55,
    height: 168,
    bmi: 19.49,
    bmiCategoryMale: 'Normal: 18-25 Kg/m²',
    bmiCategoryFemale: 'Normal: 17-23 Kg/m²',
    contactHistoryTBC: true,
    contactHistoryTBCRO: false,
    diagnosedBeforeTBC: false,
    diagnosedBeforeTBCRO: false,
    everTreatedTBC: false,
    incompleteTBCtreatment: false,
    malnutrition: false,
    smokerPassiveSmoker: true,
    diabetesHistory: false,
    elderly: false,
    pregnantWoman: false,
    cough: suspected,
    weightLoss: false,
    unexplainedFever: suspected,
    bodyWeakness: false,
    nightSweats: false,
    shortnessOfBreath: false,
    swollenLymphNodes: false,
    suspectedTBC: suspected,
    screeningDate: DateTime(2026, 3, 15),
    examinerId: 'ex-1',
    examinerName: 'Dr. Siti',
    examinerEmail: 'siti@example.com',
    desa: 'Desa Maju',
    puskesmas: 'PKM Harapan',
    status: suspected
        ? 'Tersangka TBC - Kontak dengan Gejala'
        : 'Bukan TBC',
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  group('ScreeningPdfExporter', () {
    test('buildReferralPdfBytes generates valid PDF bytes', () async {
      // Arrange
      final screening = _sampleScreening(suspected: true);

      // Act
      final bytes = await ScreeningPdfExporter.buildReferralPdfBytes(screening);

      // Assert
      expect(bytes, isNotEmpty);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    test('buildSummaryReportPdfBytes generates valid PDF bytes', () async {
      // Arrange
      final screenings = [
        _sampleScreening(suspected: true),
        _sampleScreening(suspected: false),
      ];

      // Act
      final bytes = await ScreeningPdfExporter.buildSummaryReportPdfBytes(
        screenings,
        subtitle: 'PKM Harapan',
      );

      // Assert
      expect(bytes, isNotEmpty);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });
  });
}
