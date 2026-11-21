import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class LineBarChart extends StatelessWidget {
  final List<double> values;
  final Map<double, String> titles;
  final Color color;

  const LineBarChart({
    super.key,
    required this.values,
    required this.color,
    required this.titles,
  });

  @override
  Widget build(BuildContext context) {
    if (values.length <= 1) {
      return const Center(child: Text('Not enough points to draw a chart.'));
    }

    final spots = List<FlSpot>.generate(
      values.length,
      (index) => FlSpot(
        index.toDouble(),
        double.parse(values[index].toStringAsFixed(2)),
      ),
    );

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          show: true,
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 50,
              interval: 5,
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                return Padding(
                  padding: const EdgeInsetsGeometry.fromLTRB(50, 10, 0, 0),
                  child: Text(
                    titles[value]!.split(" ").first,
                    style: const TextStyle(
                      color: Color(0xFF1E3A5F),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            color: color,
            barWidth: 2.5,
            isCurved: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: color.withValues(alpha: 0.3),
            ),
          ),
        ],
      ),
    );
  }
}
