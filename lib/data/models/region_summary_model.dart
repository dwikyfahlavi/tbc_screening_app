import 'package:equatable/equatable.dart';

/// Aggregated screening metrics for a Puskesmas or Desa row in the Admin leaderboard.
class RegionSummaryRow extends Equatable {
  final String name;
  final String? parentName;
  final int totalScreened;
  final int target;
  final int suspectedCount;
  final int contactWithSymptomsCount;

  const RegionSummaryRow({
    required this.name,
    this.parentName,
    required this.totalScreened,
    required this.target,
    required this.suspectedCount,
    required this.contactWithSymptomsCount,
  });

  double get attainmentPercent =>
      target <= 0 ? 0.0 : (totalScreened / target) * 100.0;

  @override
  List<Object?> get props => [
        name,
        parentName,
        totalScreened,
        target,
        suspectedCount,
        contactWithSymptomsCount,
      ];
}
