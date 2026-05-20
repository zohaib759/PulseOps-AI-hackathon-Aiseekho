import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pulseops_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class ActionChainScreen extends StatelessWidget {
  const ActionChainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PulseOpsProvider>();
    final chain = p.actionChain;
    final impact = p.impact;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionTitle(title: 'Crisis Action Chain', icon: Icons.account_tree),
        if (impact != null)
          GlassCard(
            accent: AppTheme.neonOrange,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Projected impact', style: Theme.of(context).textTheme.titleSmall),
                Text(
                  '\$${impact['revenue_loss_usd']} revenue at risk',
                  style: const TextStyle(color: AppTheme.neonRed, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${impact['fulfillment_delay_hours']}h fulfillment delay',
                  style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        if (chain.isEmpty)
          const GlassCard(child: Text('Planning agent will generate steps after analyze'))
        else
          ...chain.asMap().entries.map((e) {
            final step = e.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: AppTheme.neonCyan.withValues(alpha: 0.2),
                      child: Text('${step['step']}', style: const TextStyle(fontSize: 11)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(step['action']?.toString() ?? '', style: const TextStyle(fontSize: 12)),
                          Text(
                            '${step['owner']} · ETA ${step['eta_hours']}h',
                            style: const TextStyle(fontSize: 10, color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppTheme.neonPurple, size: 18),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
