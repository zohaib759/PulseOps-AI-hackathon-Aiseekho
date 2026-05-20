import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pulseops_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/ops_charts.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PulseOpsProvider>();
    final d = p.dashboard;

    return RefreshIndicator(
      onRefresh: () => p.bootstrap(),
      color: AppTheme.neonCyan,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (p.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(p.error!, style: const TextStyle(color: AppTheme.neonOrange, fontSize: 11)),
            ),
          GlassCard(
            child: Row(
              children: [
                HealthRing(score: d.healthScore),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Business Health', style: Theme.of(context).textTheme.titleMedium),
                      Text('${d.activeRisks} active risks', style: const TextStyle(color: AppTheme.textMuted)),
                      const SizedBox(height: 8),
                      _statusChip(d.supplyChainStatus),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionTitle(title: 'Operational KPIs', icon: Icons.analytics),
          GlassCard(child: KpiLineChart()),
          const SizedBox(height: 8),
          Row(
            children: [
              _kpiTile('OTIF', '${d.kpis['otif_percent'] ?? 87.2}%'),
              _kpiTile('Inv Acc', '${d.kpis['inventory_accuracy'] ?? 94.1}%'),
              _kpiTile('Fill', '${d.kpis['fill_rate'] ?? 91.8}%'),
            ],
          ),
          const SizedBox(height: 16),
          const SectionTitle(title: 'AI Alerts', icon: Icons.warning_amber),
          ...d.alerts.map((a) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GlassCard(
                  accent: a.level == 'critical' ? AppTheme.neonRed : AppTheme.neonOrange,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: _alertColor(a.level)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(a.message, style: const TextStyle(fontSize: 12))),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 16),
          const SectionTitle(title: 'Agent Activity Timeline', icon: Icons.timeline),
          GlassCard(
            child: Column(
              children: [
                if (d.timeline.isEmpty)
                  const Text('Run Analyze to populate timeline')
                else
                  ...d.timeline.map(
                    (t) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.smart_toy, color: AppTheme.neonPurple, size: 18),
                      title: Text(t.agent, style: const TextStyle(fontSize: 12)),
                      subtitle: Text(t.event, style: const TextStyle(fontSize: 11)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _kpiTile(String label, String value) => Expanded(
        child: GlassCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.neonCyan)),
              Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
            ],
          ),
        ),
      );

  Widget _statusChip(String status) {
    final c = status == 'stable' ? AppTheme.neonGreen : AppTheme.neonOrange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: c.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text('Supply: $status', style: TextStyle(color: c, fontSize: 11)),
    );
  }

  Color _alertColor(String level) {
    switch (level) {
      case 'critical':
        return AppTheme.neonRed;
      case 'warning':
        return AppTheme.neonOrange;
      default:
        return AppTheme.neonCyan;
    }
  }
}
