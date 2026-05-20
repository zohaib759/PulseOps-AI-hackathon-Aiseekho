import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pulseops_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PulseOpsProvider>();
    final signals = p.lastAnalysis?['signals'] as Map<String, dynamic>?;
    final risks = (signals?['risks'] as List?) ?? [];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionTitle(title: 'AI Insights', icon: Icons.insights),
        GlassCard(
          child: Text(
            p.lastAnalysis?['ingestion']?['ingestion_summary']?.toString() ??
                '[Signal Analysis] Multi-source operational stress detected. '
                'Inventory variance elevated; supplier reliability trending down. '
                'Recommend tier-2 supplier activation and cycle count on SKU-4421.',
            style: const TextStyle(fontSize: 12, height: 1.5),
          ),
        ),
        const SizedBox(height: 16),
        const SectionTitle(title: 'Detected Risks'),
        if (risks.isEmpty)
          const GlassCard(child: Text('Run analysis to populate risk graph', style: TextStyle(fontSize: 12)))
        else
          ...risks.map((r) {
            final m = Map<String, dynamic>.from(r as Map);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                accent: m['severity'] == 'critical' ? AppTheme.neonRed : AppTheme.neonOrange,
                child: ListTile(
                  dense: true,
                  title: Text(m['description']?.toString() ?? m['type']?.toString() ?? 'Risk'),
                  subtitle: Text('P=${m['probability']} · ${m['severity']}'),
                  trailing: Text(m['id']?.toString() ?? '', style: const TextStyle(fontSize: 10)),
                ),
              ),
            );
          }),
        const SizedBox(height: 16),
        GlassCard(
          accent: AppTheme.neonGreen,
          child: const ListTile(
            leading: Icon(Icons.auto_awesome, color: AppTheme.neonGreen),
            title: Text('Gemini Reasoning', style: TextStyle(fontSize: 13)),
            subtitle: Text(
              'Mock/live via GEMINI_API_KEY. Agents emit Antigravity traces for audit.',
              style: TextStyle(fontSize: 11),
            ),
          ),
        ),
      ],
    );
  }
}
