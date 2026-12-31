/// Pure-Dart medical calculation helpers for adult and pediatric TBC screening.
class ScreeningCalculator {
  const ScreeningCalculator._();

  static const int pediatricSuspectedThreshold = 6;

  static double calculateBmi(double weightKg, double heightCm) {
    if (heightCm <= 0) return 0.0;
    final heightInMeters = heightCm / 100.0;
    return weightKg / (heightInMeters * heightInMeters);
  }

  static String bmiCategoryMale(double bmi) {
    if (bmi < 18) return 'Kurus: < 18 Kg/m²';
    if (bmi <= 25) return 'Normal: 18-25 Kg/m²';
    if (bmi <= 27) return 'Kegemukan: 25-27 Kg/m²';
    return 'Obesitas: > 27 Kg/m²';
  }

  static String bmiCategoryFemale(double bmi) {
    if (bmi < 17) return 'Kurus: < 17 Kg/m²';
    if (bmi <= 23) return 'Normal: 17-23 Kg/m²';
    if (bmi <= 27) return 'Kegemukan: 23-27 Kg/m²';
    return 'Obesitas: > 27 Kg/m²';
  }

  static bool hasAdultSymptoms({
    required bool cough,
    required bool weightLoss,
    required bool unexplainedFever,
    required bool bodyWeakness,
    required bool nightSweats,
    required bool shortnessOfBreath,
    required bool swollenLymphNodes,
  }) {
    return cough ||
        weightLoss ||
        unexplainedFever ||
        bodyWeakness ||
        nightSweats ||
        shortnessOfBreath ||
        swollenLymphNodes;
  }

  static bool hasContact({
    required bool contactHistoryTBC,
    required bool contactHistoryTBCRO,
  }) {
    return contactHistoryTBC || contactHistoryTBCRO;
  }

  static String? contactCategory({
    required bool contactHistoryTBC,
    required bool contactHistoryTBCRO,
    required bool hasSymptoms,
  }) {
    if (!hasContact(
      contactHistoryTBC: contactHistoryTBC,
      contactHistoryTBCRO: contactHistoryTBCRO,
    )) {
      return null;
    }
    return hasSymptoms ? 'Kontak dengan Gejala' : 'Kontak tanpa Gejala';
  }

  static bool isSuspectedAdult({
    required bool cough,
    required bool contactHistoryTBC,
    required bool contactHistoryTBCRO,
    required bool diagnosedBeforeTBC,
    required bool diagnosedBeforeTBCRO,
    required bool everTreatedTBC,
    required bool incompleteTBCtreatment,
    required bool malnutrition,
    required bool smokerPassiveSmoker,
    required bool diabetesHistory,
    required bool elderly,
    required bool weightLoss,
    required bool unexplainedFever,
    required bool bodyWeakness,
    required bool nightSweats,
    required bool shortnessOfBreath,
    required bool swollenLymphNodes,
  }) {
    if (cough) return true;

    final hasSecondarySymptom = weightLoss ||
        unexplainedFever ||
        bodyWeakness ||
        nightSweats ||
        shortnessOfBreath ||
        swollenLymphNodes;

    if (!hasSecondarySymptom) return false;

    if (hasContact(
      contactHistoryTBC: contactHistoryTBC,
      contactHistoryTBCRO: contactHistoryTBCRO,
    )) {
      return true;
    }

    final hasRiskFactor = diagnosedBeforeTBC ||
        diagnosedBeforeTBCRO ||
        everTreatedTBC ||
        incompleteTBCtreatment ||
        malnutrition ||
        smokerPassiveSmoker ||
        diabetesHistory ||
        elderly;

    return hasRiskFactor;
  }

  static int calculatePediatricScore({
    int? kontakTb,
    int? ujiTuberkulin,
    int? gizi,
    int? demam,
    int? batukKronik,
    int? pembesaranKelenjar,
    int? pembengkakan,
    int? fotoToraks,
  }) {
    return (kontakTb ?? 0) +
        (ujiTuberkulin ?? 0) +
        (gizi ?? 0) +
        (demam ?? 0) +
        (batukKronik ?? 0) +
        (pembesaranKelenjar ?? 0) +
        (pembengkakan ?? 0) +
        (fotoToraks ?? 0);
  }

  static bool isSuspectedPediatric({
    int? kontakTb,
    int? ujiTuberkulin,
    int? gizi,
    int? demam,
    int? batukKronik,
    int? pembesaranKelenjar,
    int? pembengkakan,
    int? fotoToraks,
  }) {
    return calculatePediatricScore(
          kontakTb: kontakTb,
          ujiTuberkulin: ujiTuberkulin,
          gizi: gizi,
          demam: demam,
          batukKronik: batukKronik,
          pembesaranKelenjar: pembesaranKelenjar,
          pembengkakan: pembengkakan,
          fotoToraks: fotoToraks,
        ) >=
        pediatricSuspectedThreshold;
  }

  static String buildStatus({
    required bool isSuspected,
    String? contactCategory,
  }) {
    final base = isSuspected ? 'Tersangka TBC' : 'Bukan TBC';
    if (contactCategory == null) return base;
    return '$base - $contactCategory';
  }
}
