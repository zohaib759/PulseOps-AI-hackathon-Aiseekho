import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pulseops_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class TraceScreen extends StatelessWidget {
  const TraceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PulseOpsProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Expanded(
                child: Text('Antigravity Trace Viewer', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              IconButton(
                icon: const Icon(Icons.refresh, color: AppTheme.neonCyan),
                onPressed: () => p.refreshTraces(),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: p.traces.length,
            itemBuilder: (_, i) {
              final t = p.traces[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GlassCard(
                  accent: _phaseColor(t.phase),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _phaseBadge(t.phase),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(t.agent, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        t.payload['message']?.toString() ??
                            t.payload['decision']?.toString() ??
                            t.payload.toString(),
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Color _phaseColor(String phase) {
    switch (phase) {
      case 'failure':
        return AppTheme.neonRed;
      case 'recovery':
        return AppTheme.neonGreen;
      case 'contradiction':
        return AppTheme.neonOrange;
      case 'decision':
        return AppTheme.neonPurple;
      default:
        return AppTheme.neonCyan;
    }
  }

  Widget _phaseBadge(String phase) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          border: Border.all(color: _phaseColor(phase).withValues(alpha: 0.6)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(phase, style: TextStyle(fontSize: 9, color: _phaseColor(phase))),
      );
}
