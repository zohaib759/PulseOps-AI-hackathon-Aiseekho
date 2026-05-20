import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import '../models/ops_models.dart';
import '../services/api_service.dart';

/// Central app state — dashboard, analysis, traces, simulations.
class PulseOpsProvider extends ChangeNotifier {
  final ApiService api = ApiService();

  bool loading = false;
  String? error;
  bool useMock = false;

  DashboardData dashboard = DashboardData.mock();
  Map<String, dynamic>? lastAnalysis;
  List<TraceEntry> traces = [];
  List<Map<String, dynamic>> contradictions = [];
  List<Map<String, dynamic>> actionChain = [];
  List<Map<String, dynamic>> recoveryWorkflow = [];
  Map<String, dynamic>? impact;
  List<Map<String, dynamic>> scenarios = [];
  List<String> uploadedFiles = [];
  Map<String, dynamic>? lastSimulation;

  Future<void> bootstrap() async {
    loading = true;
    notifyListeners();
    try {
      await api.getRoot();
      useMock = false;
      final dash = await api.getDashboard();
      dashboard = DashboardData.fromJson(dash);
    } catch (e) {
      useMock = true;
      error = 'Offline mode — using mock data ($e)';
      dashboard = DashboardData.mock();
    }
    loading = false;
    notifyListeners();
  }

  Future<void> pickAndUpload() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['csv', 'pdf', 'txt', 'json'],
    );
    if (result == null || result.files.isEmpty) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      if (!useMock) {
        final res = await api.uploadFiles(result.files);
        uploadedFiles = (res['files'] as List?)
                ?.map((f) => (f as Map)['name']?.toString() ?? '')
                .toList() ??
            result.files.map((f) => f.name).toList();
      } else {
        uploadedFiles = result.files.map((f) => f.name).toList();
      }
    } catch (e) {
      error = e.toString();
      uploadedFiles = result.files.map((f) => f.name).toList();
    }
    loading = false;
    notifyListeners();
  }

  Future<void> runAnalyze({bool simulateFailure = false}) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      if (useMock) {
        lastAnalysis = _mockAnalysis();
      } else {
        lastAnalysis = await api.analyze(simulateFailure: simulateFailure);
      }
      _hydrateFromAnalysis(lastAnalysis!);
      if (!useMock) {
        final logs = await api.getLogs();
        traces = logs.map((e) => TraceEntry.fromJson(e)).toList();
      }
    } catch (e) {
      error = e.toString();
      lastAnalysis = _mockAnalysis();
      _hydrateFromAnalysis(lastAnalysis!);
    }
    loading = false;
    notifyListeners();
  }

  Future<void> runSimulation(String scenarioId) async {
    loading = true;
    notifyListeners();
    try {
      if (useMock) {
        lastSimulation = {'scenario_id': scenarioId, 'outcome': 'recovered_with_rollback'};
        lastAnalysis = _mockAnalysis();
      } else {
        final res = await api.simulate(scenarioId: scenarioId, injectFailure: true);
        lastSimulation = res['simulation'] as Map<String, dynamic>?;
        lastAnalysis = res['analysis'] as Map<String, dynamic>?;
      }
      if (lastAnalysis != null) _hydrateFromAnalysis(lastAnalysis!);
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<void> refreshTraces() async {
    try {
      if (!useMock) {
        final logs = await api.getLogs();
        traces = logs.map((e) => TraceEntry.fromJson(e)).toList();
      } else {
        traces = _mockTraces();
      }
    } catch (_) {
      traces = _mockTraces();
    }
    notifyListeners();
  }

  Future<void> loadScenarios() async {
    try {
      scenarios = await api.getScenarios();
    } catch (_) {
      scenarios = [
        {'id': 'supplier_failure', 'name': 'Supplier Failure'},
        {'id': 'logistics_delay', 'name': 'Logistics Delay'},
        {'id': 'inventory_shortage', 'name': 'Inventory Shortage'},
        {'id': 'api_failure', 'name': 'API Failure'},
      ];
    }
    notifyListeners();
  }

  void _hydrateFromAnalysis(Map<String, dynamic> data) {
    dashboard = DashboardData.fromJson(data);
    final c = data['contradictions'] as Map<String, dynamic>?;
    contradictions = List<Map<String, dynamic>>.from(c?['contradictions'] as List? ?? []);
    final p = data['planning'] as Map<String, dynamic>?;
    actionChain = List<Map<String, dynamic>>.from(p?['action_chain'] as List? ?? []);
    final r = data['recovery'] as Map<String, dynamic>?;
    recoveryWorkflow = List<Map<String, dynamic>>.from(r?['recovery_workflow'] as List? ?? []);
    final i = data['impact'] as Map<String, dynamic>?;
    impact = i?['impact'] as Map<String, dynamic>?;
    final traceList = data['trace'] as List? ?? [];
    if (traceList.isNotEmpty) {
      traces = traceList.map((e) => TraceEntry.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } else {
      traces = _mockTraces();
    }
  }

  Map<String, dynamic> _mockAnalysis() => {
        'report': {
          'metrics': {'health_score': 58, 'active_risks': 6, 'supply_chain_status': 'critical'},
          'alerts': [
            {'level': 'critical', 'message': 'SKU-4421 ERP vs WMS mismatch'},
          ],
          'timeline': dashboard.timeline.map((t) => {'agent': t.agent, 'event': t.event, 't': t.t}).toList(),
          'kpis': dashboard.kpis,
        },
        'contradictions': {
          'contradictions': [
            {
              'id': 'C1',
              'claim_a': 'WMS: 12,400 units',
              'claim_b': 'ERP: 0 pickable',
              'severity': 'critical',
            },
          ],
        },
        'planning': {
          'action_chain': [
            {'step': 1, 'action': 'Freeze transfers', 'owner': 'Ops', 'eta_hours': 2},
            {'step': 2, 'action': 'Activate backup supplier', 'owner': 'Procurement', 'eta_hours': 8},
          ],
        },
        'impact': {
          'impact': {
            'revenue_loss_usd': 420000,
            'fulfillment_delay_hours': 96,
            'operational_disruption_score': 0.82,
          },
        },
        'recovery': {
          'recovery_workflow': [
            {'phase': 'detect', 'detail': 'Execution failure'},
            {'phase': 'rollback', 'detail': 'Runbook R-2024-OPS-7'},
          ],
        },
        'trace': _mockTraces().map((t) => {
              'phase': t.phase,
              'agent': t.agent,
              'payload': t.payload,
              'timestamp': t.timestamp,
            }).toList(),
      };

  List<TraceEntry> _mockTraces() => [
        TraceEntry(
          phase: 'observation',
          agent: 'IngestionAgent',
          payload: {'message': 'Parsed warehouse_stock.csv — 3 low-stock signals'},
        ),
        TraceEntry(
          phase: 'contradiction',
          agent: 'ContradictionDetectionAgent',
          payload: {'id': 'C1', 'claim_a': 'WMS stock', 'claim_b': 'ERP pickable'},
        ),
        TraceEntry(
          phase: 'decision',
          agent: 'PlanningAgent',
          payload: {'decision': 'Execute 5-step crisis chain', 'confidence': 0.87},
        ),
        TraceEntry(
          phase: 'failure',
          agent: 'ExecutionAgent',
          payload: {'error': 'Simulated API timeout'},
        ),
        TraceEntry(
          phase: 'recovery',
          agent: 'RecoveryAgent',
          payload: {'phase': 'rollback', 'detail': 'Restore routing v12'},
        ),
        TraceEntry(
          phase: 'outcome',
          agent: 'ReportingAgent',
          payload: {'message': 'Executive report ready'},
        ),
      ];
}
