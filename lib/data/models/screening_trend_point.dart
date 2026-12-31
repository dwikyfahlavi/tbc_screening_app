import 'package:equatable/equatable.dart';

/// Aggregated time-series bucket for the dashboard screening trend line chart.
class ScreeningTrendPoint extends Equatable {
  final String label;
  final DateTime periodStart;
  final int totalCount;
  final int suspectedCount;

  const ScreeningTrendPoint({
    required this.label,
    required this.periodStart,
    required this.totalCount,
    required this.suspectedCount,
  });

  @override
  List<Object?> get props => [label, periodStart, totalCount, suspectedCount];
}
