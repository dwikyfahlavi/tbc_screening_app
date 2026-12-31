import 'package:flutter_test/flutter_test.dart';
import 'package:tbc_screening_app/core/utils/screening_calculator.dart';

void main() {
  group('ScreeningCalculator.calculateBmi', () {
    test('returns 0 when height is zero or negative', () {
      // Arrange / Act / Assert
      expect(ScreeningCalculator.calculateBmi(60, 0), 0.0);
      expect(ScreeningCalculator.calculateBmi(60, -170), 0.0);
    });

    test('computes BMI correctly from kg and cm', () {
      // Arrange
      const weight = 70.0;
      const height = 175.0;

      // Act
      final bmi = ScreeningCalculator.calculateBmi(weight, height);

      // Assert
      expect(bmi, closeTo(22.86, 0.01));
    });
  });

  group('ScreeningCalculator BMI categories', () {
    test('classifies male BMI thresholds accurately', () {
      // Assert
      expect(ScreeningCalculator.bmiCategoryMale(17.5), contains('Kurus'));
      expect(ScreeningCalculator.bmiCategoryMale(22.0), contains('Normal'));
      expect(ScreeningCalculator.bmiCategoryMale(26.0), contains('Kegemukan'));
      expect(ScreeningCalculator.bmiCategoryMale(28.0), contains('Obesitas'));
    });

    test('classifies female BMI thresholds accurately', () {
      // Assert
      expect(ScreeningCalculator.bmiCategoryFemale(16.5), contains('Kurus'));
      expect(ScreeningCalculator.bmiCategoryFemale(21.0), contains('Normal'));
      expect(
          ScreeningCalculator.bmiCategoryFemale(25.0), contains('Kegemukan'));
      expect(ScreeningCalculator.bmiCategoryFemale(28.0), contains('Obesitas'));
    });
  });

  group('ScreeningCalculator adult suspicion', () {
    bool evalAdult({
      bool cough = false,
      bool contactHistoryTBC = false,
      bool contactHistoryTBCRO = false,
      bool diabetesHistory = false,
      bool weightLoss = false,
      bool unexplainedFever = false,
    }) {
      return ScreeningCalculator.isSuspectedAdult(
        cough: cough,
        contactHistoryTBC: contactHistoryTBC,
        contactHistoryTBCRO: contactHistoryTBCRO,
        diagnosedBeforeTBC: false,
        diagnosedBeforeTBCRO: false,
        everTreatedTBC: false,
        incompleteTBCtreatment: false,
        malnutrition: false,
        smokerPassiveSmoker: false,
        diabetesHistory: diabetesHistory,
        elderly: false,
        weightLoss: weightLoss,
        unexplainedFever: unexplainedFever,
        bodyWeakness: false,
        nightSweats: false,
        shortnessOfBreath: false,
        swollenLymphNodes: false,
      );
    }

    test('returns true when cough is present', () {
      expect(evalAdult(cough: true), isTrue);
    });

    test('returns true when contact and secondary symptom are present', () {
      expect(
        evalAdult(contactHistoryTBC: true, unexplainedFever: true),
        isTrue,
      );
    });

    test('returns true when risk factor and secondary symptom are present', () {
      expect(evalAdult(diabetesHistory: true, weightLoss: true), isTrue);
    });

    test('returns false when contact exists without symptoms', () {
      expect(evalAdult(contactHistoryTBCRO: true), isFalse);
    });
  });

  group('ScreeningCalculator pediatric scoring', () {
    test('sums scores and applies threshold of 6', () {
      // Arrange / Act
      final scoreFive = ScreeningCalculator.calculatePediatricScore(
        kontakTb: 2,
        ujiTuberkulin: 3,
      );
      final suspectedFive = ScreeningCalculator.isSuspectedPediatric(
        kontakTb: 2,
        ujiTuberkulin: 3,
      );
      final suspectedSix = ScreeningCalculator.isSuspectedPediatric(
        kontakTb: 3,
        ujiTuberkulin: 3,
      );

      // Assert
      expect(scoreFive, 5);
      expect(suspectedFive, isFalse);
      expect(suspectedSix, isTrue);
    });
  });

  group('ScreeningCalculator status & contact category', () {
    test('returns null contact category when no contact history', () {
      // Act / Assert
      expect(
        ScreeningCalculator.contactCategory(
          contactHistoryTBC: false,
          contactHistoryTBCRO: false,
          hasSymptoms: true,
        ),
        isNull,
      );
    });

    test('buildStatus combines base suspicion and contact category', () {
      // Assert
      expect(
        ScreeningCalculator.buildStatus(
          isSuspected: true,
          contactCategory: 'Kontak dengan Gejala',
        ),
        'Tersangka TBC - Kontak dengan Gejala',
      );
      expect(
        ScreeningCalculator.buildStatus(isSuspected: false),
        'Bukan TBC',
      );
    });
  });
}
