import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pulseops_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/ops_charts.dart';

class MetricsScreen extends StatelessWidget {
  const MetricsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final d = context.watch<PulseOpsProvider>().dashboard;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionTitle(title: 'Metrics Visualization', icon: Icons.bar_chart),
        const GlassCard(child: KpiLineChart()),
        const SizedBox(height: 16),
        const GlassCard(child: RiskBarChart()),
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(child: GlassCard(child: ImpactPieChart())),
            const SizedBox(width: 12),
            Expanded(
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Mock Analytics', style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 8),
                    _metricRow('Supplier score', '${d.kpis['supplier_score'] ?? 0.73}'),
                    _metricRow('Complaints / 1k', '4.2'),
                    _metricRow('Resolution hrs', '18.5'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _metricRow(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
            Text(v, style: const TextStyle(fontSize: 10, color: AppTheme.neonCyan)),
          ],
        ),
      );
}
