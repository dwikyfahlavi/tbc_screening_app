import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';
import 'package:tbc_screening_app/data/models/region_summary_model.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';

/// Target deadline horizon for computing required screening pace.
enum ForecastHorizon {
  endOfMonth,
  endOfQuarter,
  endOfYear,
}

/// Visual severity level for actionable summary insights.
enum InsightSeverity {
  positive,
  info,
  warning,
  critical,
}

/// Single rule-based recommendation or status insight.
class ScreeningInsight extends Equatable {
  final InsightSeverity severity;
  final String title;
  final String message;

  const ScreeningInsight({
    required this.severity,
    required this.title,
    required this.message,
  });

  @override
  List<Object?> get props => [severity, title, message];
}

/// Complete forecast & summary snapshot computed from screening records and target.
class ScreeningForecastResult extends Equatable {
  final int totalScreened;
  final int target;
  final int remaining;
  final int surplus;
  final double attainmentPercent;
  final double currentDailyPace;
  final double requiredDailyPace;
  final double requiredWeeklyPace;
  final int daysLeftInPeriod;
  final DateTime? estimatedCompletionDate;
  final List<ScreeningInsight> insights;

  const ScreeningForecastResult({
    required this.totalScreened,
    required this.target,
    required this.remaining,
    required this.surplus,
    required this.attainmentPercent,
    required this.currentDailyPace,
    required this.requiredDailyPace,
    required this.requiredWeeklyPace,
    required this.daysLeftInPeriod,
    required this.estimatedCompletionDate,
    required this.insights,
  });

  @override
  List<Object?> get props => [
        totalScreened,
        target,
        remaining,
        surplus,
        attainmentPercent,
        currentDailyPace,
        requiredDailyPace,
        requiredWeeklyPace,
        daysLeftInPeriod,
        estimatedCompletionDate,
        insights,
      ];
}

/// Pure-Dart rule-based forecasting & summary engine for TBC screening data.
class ScreeningForecastHelper {
  const ScreeningForecastHelper._();

  static const int _velocityWindowDays = 14;
  static const double _highSuspectedRatePercent = 15.0;

  static DateTime _periodEndDate(DateTime today, ForecastHorizon horizon) {
    switch (horizon) {
      case ForecastHorizon.endOfMonth:
        return DateTime(today.year, today.month + 1, 0);
      case ForecastHorizon.endOfQuarter:
        final quarterEndMonth = ((today.month - 1) ~/ 3 + 1) * 3;
        return DateTime(today.year, quarterEndMonth + 1, 0);
      case ForecastHorizon.endOfYear:
        return DateTime(today.year, 12, 31);
    }
  }

  static String horizonLabel(ForecastHorizon horizon) {
    switch (horizon) {
      case ForecastHorizon.endOfMonth:
        return 'Akhir Bulan';
      case ForecastHorizon.endOfQuarter:
        return 'Akhir Kuartal';
      case ForecastHorizon.endOfYear:
        return 'Akhir Tahun';
    }
  }

  static bool _hasSymptoms(ScreeningModel s) =>
      s.cough ||
      s.weightLoss ||
      s.unexplainedFever ||
      s.bodyWeakness ||
      s.nightSweats ||
      s.shortnessOfBreath ||
      s.swollenLymphNodes;

  static bool _hasContact(ScreeningModel s) =>
      s.contactHistoryTBC || s.contactHistoryTBCRO;

  /// Computes velocity, completion forecast, required pace, and clinical alerts.
  static ScreeningForecastResult analyze({
    required List<ScreeningModel> screenings,
    required int target,
    required String targetLabel,
    ForecastHorizon horizon = ForecastHorizon.endOfMonth,
    List<RegionSummaryRow>? regionRows,
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final today =
        DateTime(referenceNow.year, referenceNow.month, referenceNow.day);
    final totalScreened = screenings.length;
    final remaining = math.max(0, target - totalScreened);
    final surplus = math.max(0, totalScreened - target);
    final attainmentPercent =
        target <= 0 ? 0.0 : (totalScreened / target) * 100.0;

    // Velocity over the trailing 14-day window (inclusive of today).
    final windowStart =
        today.subtract(const Duration(days: _velocityWindowDays - 1));
    final recentCount = screenings.where((s) {
      final d = DateTime(
        s.screeningDate.year,
        s.screeningDate.month,
        s.screeningDate.day,
      );
      return !d.isBefore(windowStart) && !d.isAfter(today);
    }).length;
    final currentDailyPace = recentCount / _velocityWindowDays;

    // Remaining days in selected horizon (at least 1 to avoid division by zero).
    final periodEnd = _periodEndDate(today, horizon);
    final daysLeftInPeriod = math.max(1, periodEnd.difference(today).inDays + 1);
    final requiredDailyPace = remaining / daysLeftInPeriod;
    final requiredWeeklyPace = requiredDailyPace * 7;

    DateTime? estimatedCompletionDate;
    if (target > 0 && remaining > 0 && currentDailyPace > 0) {
      final daysNeeded = (remaining / currentDailyPace).ceil();
      estimatedCompletionDate = today.add(Duration(days: daysNeeded));
    }

    final insights = <ScreeningInsight>[];
    final dateFmt = DateFormat('dd MMM yyyy', 'id_ID');

    // 1. Target attainment & pace insights
    if (target <= 0) {
      insights.add(
        ScreeningInsight(
          severity: InsightSeverity.info,
          title: 'Target $targetLabel Belum Diatur',
          message:
              'Atur target skrining $targetLabel di menu Pengaturan untuk melihat proyeksi pencapaian.',
        ),
      );
    } else if (remaining == 0) {
      insights.add(
        ScreeningInsight(
          severity: InsightSeverity.positive,
          title: 'Target $targetLabel Tercapai (${attainmentPercent.toStringAsFixed(0)}%)',
          message: surplus > 0
              ? 'Melampaui target sebanyak +$surplus orang. Pertahankan pemantauan kasus kontak erat.'
              : 'Target 100% telah terpenuhi. Lanjutkan pemantauan kasus berisiko.',
        ),
      );
    } else {
      final reqDailyCeil = requiredDailyPace.ceil();
      final reqWeeklyCeil = requiredWeeklyPace.ceil();
      final severity = attainmentPercent >= 75
          ? InsightSeverity.info
          : InsightSeverity.warning;

      final forecastSuffix = estimatedCompletionDate != null
          ? ' Dengan kecepatan saat ini (${currentDailyPace.toStringAsFixed(1)}/hari), target diperkirakan tercapai pada ${dateFmt.format(estimatedCompletionDate)}.'
          : ' Belum ada aktivitas skrining 14 hari terakhir — jadwalkan skrining lapangan.';

      insights.add(
        ScreeningInsight(
          severity: severity,
          title:
              'Kurang $remaining Orang Menuju Target $targetLabel (${attainmentPercent.toStringAsFixed(1)}%)',
          message:
              'Untuk mencapai target sebelum ${horizonLabel(horizon).toLowerCase()} (sisa $daysLeftInPeriod hari), dibutuhkan ~$reqDailyCeil skrining/hari (atau ~$reqWeeklyCeil/minggu).$forecastSuffix',
        ),
      );
    }

    // 2. Clinical suspected TBC ratio alert
    if (totalScreened > 0) {
      final suspectedCount = screenings.where((s) => s.suspectedTBC).length;
      final suspectedRate = (suspectedCount / totalScreened) * 100.0;
      if (suspectedRate >= _highSuspectedRatePercent && suspectedCount > 0) {
        insights.add(
          ScreeningInsight(
            severity: InsightSeverity.critical,
            title:
                'Rasio Terduga TBC Tinggi (${suspectedRate.toStringAsFixed(1)}%)',
            message:
                '$suspectedCount dari $totalScreened peserta terindikasi terduga TBC. Prioritaskan rujukan pemeriksaan dahak/TCM dan pelacakan kontak erat.',
          ),
        );
      }
    }

    // 3. Contact with symptoms follow-up alert
    final contactWithSymptomsCount =
        screenings.where((s) => _hasContact(s) && _hasSymptoms(s)).length;
    if (contactWithSymptomsCount > 0) {
      insights.add(
        ScreeningInsight(
          severity: InsightSeverity.warning,
          title: '$contactWithSymptomsCount Kontak Erat Bergejala',
          message:
              'Terdapat $contactWithSymptomsCount peserta dengan riwayat kontak TBC sekaligus gejala aktif yang memerlukan tindak lanjut segera.',
        ),
      );
    }

    // 4. Admin bottleneck region alert (lowest attainment among regions with target > 0)
    if (regionRows != null && regionRows.isNotEmpty) {
      final lagging = regionRows
          .where((r) => r.target > 0 && r.attainmentPercent < 75.0)
          .toList()
        ..sort((a, b) => a.attainmentPercent.compareTo(b.attainmentPercent));
      if (lagging.isNotEmpty) {
        final lowest = lagging.first;
        insights.add(
          ScreeningInsight(
            severity: InsightSeverity.info,
            title: 'Prioritas Wilayah: ${lowest.name}',
            message:
                'Capaian ${lowest.name} baru ${lowest.attainmentPercent.toStringAsFixed(1)}% (${lowest.totalScreened}/${lowest.target}). Disarankan memfokuskan tim lapangan ke wilayah ini.',
          ),
        );
      }
    }

    return ScreeningForecastResult(
      totalScreened: totalScreened,
      target: target,
      remaining: remaining,
      surplus: surplus,
      attainmentPercent: attainmentPercent,
      currentDailyPace: currentDailyPace,
      requiredDailyPace: requiredDailyPace,
      requiredWeeklyPace: requiredWeeklyPace,
      daysLeftInPeriod: daysLeftInPeriod,
      estimatedCompletionDate: estimatedCompletionDate,
      insights: insights,
    );
  }
}
