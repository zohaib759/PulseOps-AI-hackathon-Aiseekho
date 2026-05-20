import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/pulseops_provider.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/upload_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/contradiction_screen.dart';
import 'screens/action_chain_screen.dart';
import 'screens/recovery_screen.dart';
import 'screens/trace_screen.dart';
import 'screens/metrics_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    if (kDebugMode) {
      debugPrint('FlutterError: ${details.exceptionAsString()}');
    }
  };

  runApp(const PulseOpsApp());
}

class PulseOpsApp extends StatelessWidget {
  const PulseOpsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PulseOpsProvider(),
      child: MaterialApp(
        title: 'PulseOps AI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const AppShell(),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _showSplash = true;
  int _screenIndex = 0;
  int _navIndex = 0;

  final _screens = const [
    DashboardScreen(),
    UploadScreen(),
    InsightsScreen(),
    ContradictionScreen(),
    ActionChainScreen(),
    RecoveryScreen(),
    TraceScreen(),
    MetricsScreen(),
  ];

  final _labels = [
    'Dashboard',
    'Upload',
    'Insights',
    'Contradictions',
    'Actions',
    'Recovery',
    'Trace',
    'Metrics',
  ];

  final _icons = [
    Icons.dashboard,
    Icons.upload,
    Icons.insights,
    Icons.compare_arrows,
    Icons.account_tree,
    Icons.healing,
    Icons.hub,
    Icons.bar_chart,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PulseOpsProvider>().bootstrap();
    });
  }

  void _goToScreen(int index) {
    setState(() {
      _screenIndex = index;
      _navIndex = index <= 3 ? index : _navIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return SplashScreen(
        onDone: () => setState(() => _showSplash = false),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('PulseOps AI'),
        actions: [
          if (context.watch<PulseOpsProvider>().useMock)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Center(
                child: Text('MOCK', style: TextStyle(fontSize: 10, color: AppTheme.neonOrange)),
              ),
            ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: AppTheme.bgCard,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF1A237E), AppTheme.bgDark]),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.hub, color: AppTheme.neonCyan, size: 40),
                  SizedBox(height: 8),
                  Text('PulseOps AI', style: TextStyle(color: AppTheme.neonCyan, fontSize: 20)),
                  Text('AI COO for Operations', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                ],
              ),
            ),
            for (var i = 0; i < _labels.length; i++)
              ListTile(
                leading: Icon(_icons[i], color: _screenIndex == i ? AppTheme.neonCyan : AppTheme.textMuted),
                title: Text(_labels[i]),
                selected: _screenIndex == i,
                onTap: () {
                  _goToScreen(i);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
      body: _screens[_screenIndex.clamp(0, _screens.length - 1)],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex.clamp(0, 3),
        onDestinationSelected: (i) => _goToScreen(i),
        backgroundColor: AppTheme.bgCard,
        indicatorColor: AppTheme.neonCyan.withValues(alpha: 0.2),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.upload), label: 'Upload'),
          NavigationDestination(icon: Icon(Icons.insights), label: 'Insights'),
          NavigationDestination(icon: Icon(Icons.hub), label: 'Trace'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.read<PulseOpsProvider>().runAnalyze(),
        icon: const Icon(Icons.play_arrow),
        label: const Text('Analyze'),
      ),
    );
  }
}
