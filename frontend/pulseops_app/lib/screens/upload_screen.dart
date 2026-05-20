import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pulseops_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class UploadScreen extends StatelessWidget {
  const UploadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PulseOpsProvider>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionTitle(title: 'Upload Business Sources', icon: Icons.cloud_upload),
        Text(
          'CSV warehouse data, PDF reports, operational alerts',
          style: TextStyle(color: AppTheme.textMuted.withValues(alpha: 0.9), fontSize: 12),
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            children: [
              Icon(Icons.folder_open, size: 48, color: AppTheme.neonCyan.withValues(alpha: 0.8)),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: p.loading ? null : () => p.pickAndUpload(),
                icon: const Icon(Icons.attach_file),
                label: const Text('Pick Files'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.neonCyan,
                  foregroundColor: AppTheme.bgDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (p.uploadedFiles.isNotEmpty) ...[
          const SectionTitle(title: 'Uploaded'),
          ...p.uploadedFiles.map(
            (f) => GlassCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.description, color: AppTheme.neonPurple, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(f, style: const TextStyle(fontSize: 12))),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: p.loading ? null : () => p.runAnalyze(),
          icon: p.loading
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.psychology),
          label: const Text('Run Full AI Analysis'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.neonPurple,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: p.loading ? null : () => p.runAnalyze(simulateFailure: true),
          child: const Text('Analyze with Failure Recovery Demo'),
        ),
      ],
    );
  }
}
