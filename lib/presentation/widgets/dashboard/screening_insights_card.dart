import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tbc_screening_app/core/utils/screening_forecast_helper.dart';
import 'package:tbc_screening_app/data/models/region_summary_model.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';

/// Dashboard card displaying target forecasting, velocity, and actionable insights.
class ScreeningInsightsCard extends StatefulWidget {
  final List<ScreeningModel> screenings;
  final int target;
  final String targetLabel;
  final List<RegionSummaryRow>? regionRows;

  const ScreeningInsightsCard({
    super.key,
    required this.screenings,
    required this.target,
    required this.targetLabel,
    this.regionRows,
  });

  @override
  State<ScreeningInsightsCard> createState() => _ScreeningInsightsCardState();
}

class _ScreeningInsightsCardState extends State<ScreeningInsightsCard> {
  ForecastHorizon _horizon = ForecastHorizon.endOfMonth;
  static final DateFormat _dateFmt = DateFormat('dd MMM yyyy', 'id_ID');

  (Color, IconData) _styleFor(InsightSeverity severity) {
    switch (severity) {
      case InsightSeverity.positive:
        return (Colors.green, Icons.check_circle_outline_rounded);
      case InsightSeverity.info:
        return (const Color(0xFF2F6BFF), Icons.insights_rounded);
      case InsightSeverity.warning:
        return (Colors.deepOrange, Icons.trending_up_rounded);
      case InsightSeverity.critical:
        return (Colors.redAccent, Icons.warning_amber_rounded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = ScreeningForecastHelper.analyze(
      screenings: widget.screenings,
      target: widget.target,
      targetLabel: widget.targetLabel,
      horizon: _horizon,
      regionRows: widget.regionRows,
    );

    return Card(
      elevation: 3,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_graph_rounded,
                        color: Color(0xFF2F6BFF), size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Ringkasan & Proyeksi Target',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF222B45),
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  children: ForecastHorizon.values.map((h) {
                    return ChoiceChip(
                      label: Text(
                        ScreeningForecastHelper.horizonLabel(h),
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      selected: _horizon == h,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _horizon = h),
                    );
                  }).toList(),
                ),
              ],
            ),
            if (widget.target > 0) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _MetricChip(
                    icon: Icons.speed_rounded,
                    label:
                        'Kecepatan 14h: ${result.currentDailyPace.toStringAsFixed(1)}/hari',
                    color: const Color(0xFF2F6BFF),
                  ),
                  if (result.remaining > 0)
                    _MetricChip(
                      icon: Icons.flag_outlined,
                      label:
                          'Perlu: ${result.requiredDailyPace.ceil()}/hari (${result.requiredWeeklyPace.ceil()}/minggu)',
                      color: Colors.deepOrange,
                    ),
                  if (result.estimatedCompletionDate != null)
                    _MetricChip(
                      icon: Icons.event_available_rounded,
                      label:
                          'Estimasi Tercapai: ${_dateFmt.format(result.estimatedCompletionDate!)}',
                      color: Colors.teal,
                    ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            ...result.insights.map((insight) {
              final (color, icon) = _styleFor(insight.severity);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withOpacity(0.25)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: color, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            insight.title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                              color: color,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            insight.message,
                            style: const TextStyle(
                              fontSize: 12.5,
                              height: 1.4,
                              color: Color(0xFF222B45),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MetricChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
