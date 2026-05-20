import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class KpiLineChart extends StatelessWidget {
  final List<double> values;
  const KpiLineChart({super.key, this.values = const [72, 68, 65, 62, 58, 62]});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (v) => FlLine(
              color: AppTheme.neonCyan.withValues(alpha: 0.08),
              strokeWidth: 1,
            ),
          ),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(
                values.length,
                (i) => FlSpot(i.toDouble(), values[i]),
              ),
              isCurved: true,
              color: AppTheme.neonCyan,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: AppTheme.neonCyan.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RiskBarChart extends StatelessWidget {
  const RiskBarChart({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 100,
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  const labels = ['Sup', 'Inv', 'Log', 'CX', 'API'];
                  final i = v.toInt();
                  if (i < 0 || i >= labels.length) return const SizedBox();
                  return Text(labels[i], style: const TextStyle(fontSize: 10, color: AppTheme.textMuted));
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          barGroups: [
            _bar(0, 78, AppTheme.neonRed),
            _bar(1, 91, AppTheme.neonOrange),
            _bar(2, 65, AppTheme.neonPurple),
            _bar(3, 55, AppTheme.neonCyan),
            _bar(4, 42, AppTheme.neonGreen),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _bar(int x, double y, Color c) => BarChartGroupData(
        x: x,
        barRods: [BarChartRodData(toY: y, color: c, width: 16, borderRadius: BorderRadius.circular(4))],
      );
}

class ImpactPieChart extends StatelessWidget {
  const ImpactPieChart({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 36,
          sections: [
            PieChartSectionData(value: 45, color: AppTheme.neonRed, title: 'Rev'),
            PieChartSectionData(value: 25, color: AppTheme.neonOrange, title: 'Delay'),
            PieChartSectionData(value: 20, color: AppTheme.neonPurple, title: 'Ops'),
            PieChartSectionData(value: 10, color: AppTheme.neonCyan, title: 'CX'),
          ],
        ),
      ),
    );
  }
}
