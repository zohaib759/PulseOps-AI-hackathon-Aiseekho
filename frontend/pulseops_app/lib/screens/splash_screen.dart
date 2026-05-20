import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onDone;
  const SplashScreen({super.key, required this.onDone});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    Future.delayed(const Duration(seconds: 2), widget.onDone);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.3),
            radius: 1.2,
            colors: [Color(0xFF1A237E), AppTheme.bgDark],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RotationTransition(
                turns: _ctrl,
                child: Icon(Icons.hub, size: 72, color: AppTheme.neonCyan.withValues(alpha: 0.9)),
              ),
              const SizedBox(height: 24),
              Text(
                'PulseOps AI',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppTheme.neonCyan,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Autonomous Crisis Intelligence',
                style: TextStyle(color: AppTheme.textMuted.withValues(alpha: 0.9)),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(color: AppTheme.neonCyan),
            ],
          ),
        ),
      ),
    );
  }
}
