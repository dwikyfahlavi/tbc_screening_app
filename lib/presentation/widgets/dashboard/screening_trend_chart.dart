import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:tbc_screening_app/data/models/screening_trend_point.dart';

/// Interactive time-series line chart showing total and suspected TBC screenings
/// grouped by week or month.
class ScreeningTrendChart extends StatefulWidget {
  final List<ScreeningModel> screenings;
  final List<ScreeningTrendPoint> Function(
    List<ScreeningModel> screenings, {
    required bool weekly,
  }) buildTrend;

  const ScreeningTrendChart({
    super.key,
    required this.screenings,
    required this.buildTrend,
  });

  @override
  State<ScreeningTrendChart> createState() => _ScreeningTrendChartState();
}

class _ScreeningTrendChartState extends State<ScreeningTrendChart> {
  bool _weekly = false;

  @override
  Widget build(BuildContext context) {
    final points = widget.buildTrend(widget.screenings, weekly: _weekly);

    return Card(
      elevation: 3,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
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
                    Icon(Icons.show_chart_rounded,
                        color: Color(0xFF2F6BFF), size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Tren Skrining',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF222B45),
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Bulanan'),
                      selected: !_weekly,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _weekly = false),
                    ),
                    ChoiceChip(
                      label: const Text('Mingguan'),
                      selected: _weekly,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _weekly = true),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (points.isEmpty)
              const SizedBox(
                height: 160,
                child: Center(
                  child: Text(
                    'Belum ada data tren untuk periode yang dipilih.',
                    style: TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                ),
              )
            else ...[
              SizedBox(
                height: 210,
                child: _TrendLineChartBody(points: points),
              ),
              const SizedBox(height: 12),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _TrendLegend(color: Color(0xFF2F6BFF), label: 'Total Skrining'),
                  SizedBox(width: 20),
                  _TrendLegend(color: Colors.redAccent, label: 'Terduga TBC'),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TrendLineChartBody extends StatelessWidget {
  final List<ScreeningTrendPoint> points;

  const _TrendLineChartBody({required this.points});

  @override
  Widget build(BuildContext context) {
    final maxTotal = points.fold<int>(
      0,
      (prev, p) => p.totalCount > prev ? p.totalCount : prev,
    );
    final maxY = (maxTotal + 2).toDouble();
    final isSinglePoint = points.length == 1;
    final maxX = isSinglePoint ? 1.0 : (points.length - 1).toDouble();

    final totalSpots = [
      for (int i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].totalCount.toDouble()),
    ];
    final suspectedSpots = [
      for (int i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].suspectedCount.toDouble()),
    ];

    final int labelStep = points.length <= 6 ? 1 : (points.length / 6).ceil();

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: maxX,
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: Colors.grey.withOpacity(0.14),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, _) {
                if (value % 1 != 0) return const SizedBox.shrink();
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(color: Colors.black54, fontSize: 11),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 1,
              getTitlesWidget: (value, _) {
                final idx = value.toInt();
                if (value != idx.toDouble() ||
                    idx < 0 ||
                    idx >= points.length ||
                    idx % labelStep != 0) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    points[idx].label,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final idx = spot.x.toInt();
                final label = (idx >= 0 && idx < points.length)
                    ? points[idx].label
                    : '';
                final isTotal = spot.barIndex == 0;
                return LineTooltipItem(
                  '$label\n${isTotal ? "Total" : "Suspek"}: ${spot.y.toInt()}',
                  TextStyle(
                    color: isTotal ? const Color(0xFF2F6BFF) : Colors.redAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: totalSpots,
            isCurved: !isSinglePoint,
            preventCurveOverShooting: true,
            color: const Color(0xFF2F6BFF),
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFF2F6BFF).withOpacity(0.10),
            ),
          ),
          LineChartBarData(
            spots: suspectedSpots,
            isCurved: !isSinglePoint,
            preventCurveOverShooting: true,
            color: Colors.redAccent,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.redAccent.withOpacity(0.08),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendLegend extends StatelessWidget {
  final Color color;
  final String label;

  const _TrendLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
