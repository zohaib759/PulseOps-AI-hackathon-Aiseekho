import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pulseops_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class RecoveryScreen extends StatelessWidget {
  const RecoveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PulseOpsProvider>();
    final workflow = p.recoveryWorkflow;
    final exec = p.lastAnalysis?['execution'] as Map<String, dynamic>?;
    final results = (exec?['execution_results'] as List?) ?? [];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionTitle(title: 'Failure Recovery', icon: Icons.healing),
        GlassCard(
          accent: AppTheme.neonGreen,
          child: const Text(
            'Recovery Agent handles API failures, invalid actions, and rollback. '
            'Use "Analyze with Failure Recovery Demo" on Upload screen.',
            style: TextStyle(fontSize: 12, height: 1.4),
          ),
        ),
        const SizedBox(height: 16),
        const SectionTitle(title: 'Recovery Workflow'),
        if (workflow.isEmpty)
          const GlassCard(child: Text('No recovery run yet', style: TextStyle(fontSize: 12)))
        else
          ...workflow.map((w) => GlassCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline, color: AppTheme.neonGreen, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(w['phase']?.toString().toUpperCase() ?? '', style: const TextStyle(fontSize: 11, color: AppTheme.neonCyan)),
                          Text(w['detail']?.toString() ?? '', style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
        const SizedBox(height: 16),
        const SectionTitle(title: 'Execution Results'),
        ...results.map((r) {
          final m = Map<String, dynamic>.from(r as Map);
          final ok = m['status'] == 'completed';
          return GlassCard(
            accent: ok ? AppTheme.neonGreen : AppTheme.neonRed,
            padding: const EdgeInsets.all(12),
            child: Text(
              'Step ${m['step']}: ${m['action']} — ${m['status']}',
              style: TextStyle(fontSize: 11, color: ok ? AppTheme.neonGreen : AppTheme.neonRed),
            ),
          );
        }),
        const SizedBox(height: 16),
        ...((p.scenarios.isEmpty ? [] : p.scenarios).map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                onPressed: p.loading ? null : () => p.runSimulation(s['id']?.toString() ?? 'api_failure'),
                child: Text('Simulate: ${s['name'] ?? s['id']}'),
              ),
            ))),
        if (p.scenarios.isEmpty)
          ElevatedButton(
            onPressed: () {
              p.loadScenarios();
              p.runSimulation('api_failure');
            },
            child: const Text('Run API Failure Simulation'),
          ),
      ],
    );
  }
}
