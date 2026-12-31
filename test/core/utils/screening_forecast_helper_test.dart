import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tbc_screening_app/core/utils/screening_forecast_helper.dart';
import 'package:tbc_screening_app/data/models/region_summary_model.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';

ScreeningModel _makeScreening({
  required DateTime date,
  bool suspected = false,
  bool contact = false,
  bool cough = false,
}) {
  return ScreeningModel(
    id: 'id',
    name: 'Test',
    nik: '3201000000000001',
    address: 'Jl. A',
    occupation: 'Guru',
    dateOfBirth: DateTime(1990, 1, 1),
    gender: 'male',
    phoneNumber: '0812',
    email: 't@t.com',
    temperature: 36.5,
    bloodPressure: '120/80',
    weight: 60,
    height: 170,
    bmi: 20.76,
    bmiCategoryMale: 'Normal',
    bmiCategoryFemale: 'Normal',
    contactHistoryTBC: contact,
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
    cough: cough,
    weightLoss: false,
    unexplainedFever: false,
    bodyWeakness: false,
    nightSweats: false,
    shortnessOfBreath: false,
    swollenLymphNodes: false,
    suspectedTBC: suspected,
    screeningDate: date,
    examinerId: 'ex-1',
    examinerName: 'Dr. A',
    examinerEmail: 'a@t.com',
    desa: 'Desa A',
    puskesmas: 'PKM 1',
    status: suspected ? 'Tersangka TBC' : 'Bukan TBC',
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  group('ScreeningForecastHelper.analyze', () {
    test('reports target achieved with surplus when screened >= target', () {
      // Arrange
      final now = DateTime(2026, 5, 10);
      final screenings = List.generate(
        12,
        (i) => _makeScreening(date: now.subtract(Duration(days: i % 5))),
      );

      // Act
      final res = ScreeningForecastHelper.analyze(
        screenings: screenings,
        target: 10,
        targetLabel: 'Desa',
        now: now,
      );

      // Assert
      expect(res.remaining, 0);
      expect(res.surplus, 2);
      expect(res.insights.first.severity, InsightSeverity.positive);
    });

    test('computes required pace and estimated completion date when lagging', () {
      // Arrange: 14 screenings in last 14 days => 1.0/day; target 30 => 16 remaining
      final now = DateTime(2026, 5, 20);
      final screenings = List.generate(
        14,
        (i) => _makeScreening(date: now.subtract(Duration(days: i))),
      );

      // Act
      final res = ScreeningForecastHelper.analyze(
        screenings: screenings,
        target: 30,
        targetLabel: 'Desa',
        horizon: ForecastHorizon.endOfMonth,
        now: now,
      );

      // Assert
      expect(res.remaining, 16);
      expect(res.currentDailyPace, closeTo(1.0, 0.01));
      expect(res.daysLeftInPeriod, 12); // May 20..31 inclusive
      expect(res.estimatedCompletionDate, DateTime(2026, 6, 5));
      expect(res.insights.first.severity, InsightSeverity.warning);
    });

    test('flags high suspected TBC ratio, urgent contacts, and lagging region',
        () {
      // Arrange
      final now = DateTime(2026, 5, 10);
      final screenings = [
        _makeScreening(date: now, suspected: true, contact: true, cough: true),
        _makeScreening(date: now, suspected: false),
      ];
      const regions = [
        RegionSummaryRow(
          name: 'Desa Tertinggal',
          totalScreened: 2,
          target: 20,
          suspectedCount: 1,
          contactWithSymptomsCount: 1,
        ),
      ];

      // Act
      final res = ScreeningForecastHelper.analyze(
        screenings: screenings,
        target: 20,
        targetLabel: 'Puskesmas',
        regionRows: regions,
        now: now,
      );

      // Assert
      expect(
        res.insights.any((i) => i.severity == InsightSeverity.critical),
        isTrue,
      );
      expect(
        res.insights.any((i) => i.title.contains('Kontak Erat Bergejala')),
        isTrue,
      );
      expect(
        res.insights.any((i) => i.title.contains('Desa Tertinggal')),
        isTrue,
      );
    });
  });
}
