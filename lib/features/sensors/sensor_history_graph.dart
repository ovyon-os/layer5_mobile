import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:ovyon_mobile/api/models/entity.dart';

class SensorHistoryGraph extends StatelessWidget {
  final Entity entity;
  final List<HistoryDataPoint> dataPoints;

  const SensorHistoryGraph({
    super.key,
    required this.entity,
    required this.dataPoints,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unit = entity.attributes['unit_of_measurement']?.toString() ?? '';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Historique', style: theme.textTheme.titleSmall),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: dataPoints.isEmpty
                  ? Center(
                      child: Text(
                        'Aucune donnée historique',
                        style: theme.textTheme.bodySmall,
                      ),
                    )
                  : LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
                            strokeWidth: 1,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              getTitlesWidget: (value, meta) => Text(
                                '${value.toStringAsFixed(0)}${unit.isNotEmpty ? ' $unit' : ''}',
                                style: theme.textTheme.labelSmall,
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              interval: _timeInterval(),
                              getTitlesWidget: (value, meta) {
                                final dt =
                                    DateTime.fromMillisecondsSinceEpoch(value.toInt());
                                return Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}',
                                    style: theme.textTheme.labelSmall,
                                  ),
                                );
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles:
                              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: dataPoints
                                .map((p) => FlSpot(
                                      p.timestamp.millisecondsSinceEpoch.toDouble(),
                                      p.value,
                                    ))
                                .toList(),
                            isCurved: true,
                            color: theme.colorScheme.primary,
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: theme.colorScheme.primary.withValues(alpha: 0.1),
                            ),
                          ),
                        ],
                        lineTouchData: LineTouchData(
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipItems: (spots) => spots.map((spot) {
                              final dt = DateTime.fromMillisecondsSinceEpoch(
                                  spot.x.toInt());
                              return LineTooltipItem(
                                '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}\n'
                                    '${spot.y.toStringAsFixed(1)}$unit',
                                TextStyle(
                                  color: theme.colorScheme.onPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  double _timeInterval() {
    if (dataPoints.isEmpty) return 1;
    final diff = dataPoints.last.timestamp.difference(dataPoints.first.timestamp);
    if (diff.inHours > 4) return diff.inMilliseconds / 4;
    return diff.inMilliseconds / 6;
  }
}

class HistoryDataPoint {
  final DateTime timestamp;
  final double value;

  const HistoryDataPoint({required this.timestamp, required this.value});
}
