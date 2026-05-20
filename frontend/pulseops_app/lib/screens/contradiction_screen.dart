import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pulseops_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class ContradictionScreen extends StatelessWidget {
  const ContradictionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<PulseOpsProvider>().contradictions;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionTitle(title: 'Contradiction Detection', icon: Icons.compare_arrows),
        Text(
          'Conflicting claims scored by source credibility',
          style: TextStyle(color: AppTheme.textMuted.withValues(alpha: 0.9), fontSize: 12),
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          const GlassCard(
            child: Text('No contradictions loaded — run Analyze', style: TextStyle(fontSize: 12)),
          )
        else
          ...items.map((c) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                accent: AppTheme.neonRed,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${c['id']} · ${c['severity']}', style: const TextStyle(color: AppTheme.neonRed, fontSize: 11)),
                    const SizedBox(height: 8),
                    _claim('A', c['claim_a']?.toString() ?? ''),
                    _claim('B', c['claim_b']?.toString() ?? ''),
                    const Divider(color: AppTheme.textMuted),
                    Text(
                      'Resolution: ${c['resolution'] ?? 'Pending'}',
                      style: const TextStyle(fontSize: 11, color: AppTheme.neonGreen),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Credibility: ${c['source_a_credibility']} vs ${c['source_b_credibility']}',
                      style: const TextStyle(fontSize: 10, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _claim(String label, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$label: ', style: const TextStyle(color: AppTheme.neonCyan, fontSize: 11)),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 11))),
          ],
        ),
      );
}
