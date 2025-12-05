import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/fuel_log.dart';
import '../services/fuel_service.dart';

class FuelEfficiencyChart extends StatelessWidget {
  final String motorcycleId;

  const FuelEfficiencyChart({
    super.key,
    required this.motorcycleId,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<FuelLog>>(
      stream: FuelService().getFuelLogs(motorcycleId),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final logs = snapshot.data!
            .where((log) => log.fuelEfficiency != null)
            .toList()
            .reversed
            .take(10)
            .toList();

        if (logs.isEmpty) {
          return const SizedBox.shrink();
        }

        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Fuel Efficiency Trend',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 5,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: const Color(0xFF161a1d),
                            strokeWidth: 1,
                          );
                        },
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() >= logs.length) {
                                return const Text('');
                              }
                              return const Text(
                                '',
                                style: TextStyle(
                                  color: Color(0xFFb1a7a6),
                                  fontSize: 10,
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 5,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toInt().toString(),
                                style: const TextStyle(
                                  color: Color(0xFFb1a7a6),
                                  fontSize: 12,
                                ),
                              );
                            },
                            reservedSize: 40,
                          ),
                        ),
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: Border.all(
                          color: const Color(0xFF161a1d),
                        ),
                      ),
                      minX: 0,
                      maxX: (logs.length - 1).toDouble(),
                      minY: logs
                          .map((log) => log.fuelEfficiency!)
                          .reduce((a, b) => a < b ? a : b) - 5,
                      maxY: logs
                          .map((log) => log.fuelEfficiency!)
                          .reduce((a, b) => a > b ? a : b) + 5,
                      lineBarsData: [
                        LineChartBarData(
                          spots: logs.asMap().entries.map((entry) {
                            return FlSpot(
                              entry.key.toDouble(),
                              entry.value.fuelEfficiency!,
                            );
                          }).toList(),
                          isCurved: true,
                          color: const Color(0xFFa4161a),
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) {
                              return FlDotCirclePainter(
                                radius: 4,
                                color: Colors.white,
                                strokeWidth: 2,
                                strokeColor: const Color(0xFFa4161a),
                              );
                            },
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            color: const Color(0xFFa4161a).withValues(alpha: 0.2),
                          ),
                        ),
                      ],
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipItems: (List<LineBarSpot> touchedSpots) {
                            return touchedSpots.map((spot) {
                              return LineTooltipItem(
                                '${spot.y.toStringAsFixed(2)} km/L',
                                TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              );
                            }).toList();
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    'Last 10 fuel logs',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFFb1a7a6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}