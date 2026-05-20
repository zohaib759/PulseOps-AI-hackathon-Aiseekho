/// Data models for PulseOps API responses and mock fallbacks.

class DashboardData {
  final int healthScore;
  final int activeRisks;
  final Map<String, dynamic> kpis;
  final String supplyChainStatus;
  final List<AlertItem> alerts;
  final List<TimelineItem> timeline;

  DashboardData({
    required this.healthScore,
    required this.activeRisks,
    required this.kpis,
    required this.supplyChainStatus,
    required this.alerts,
    required this.timeline,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final report = json['report'] as Map<String, dynamic>? ?? json;
    final metrics = report['metrics'] as Map<String, dynamic>? ?? json;
    final dash = json['dashboard'] as Map<String, dynamic>? ?? json;
    final kpis = (report['kpis'] ?? dash['kpis'] ?? {}) as Map<String, dynamic>;
    final alertsRaw = (report['alerts'] ?? dash['alerts'] ?? []) as List;
    final timelineRaw = (report['timeline'] ?? []) as List;

    return DashboardData(
      healthScore: (metrics['health_score'] ?? dash['health_score'] ?? 62) as int,
      activeRisks: (metrics['active_risks'] ?? dash['active_risks'] ?? 5) as int,
      kpis: Map<String, dynamic>.from(kpis),
      supplyChainStatus:
          (metrics['supply_chain_status'] ?? dash['supply_chain_status'] ?? 'degraded') as String,
      alerts: alertsRaw.map((e) => AlertItem.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      timeline: timelineRaw
          .map((e) => TimelineItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  factory DashboardData.mock() => DashboardData(
        healthScore: 62,
        activeRisks: 5,
        kpis: {
          'otif_percent': 87.2,
          'inventory_accuracy': 94.1,
          'fill_rate': 91.8,
          'supplier_score': 0.73,
        },
        supplyChainStatus: 'degraded',
        alerts: [
          AlertItem(level: 'critical', message: 'SKU-4421 stock mismatch'),
          AlertItem(level: 'warning', message: 'Supplier B delay +18%'),
        ],
        timeline: [
          TimelineItem(agent: 'IngestionAgent', event: 'Sources processed', t: 0),
          TimelineItem(agent: 'SignalAnalysisAgent', event: 'Health score 62', t: 1),
          TimelineItem(agent: 'PlanningAgent', event: 'Action chain ready', t: 4),
        ],
      );
}

class AlertItem {
  final String level;
  final String message;
  AlertItem({required this.level, required this.message});
  factory AlertItem.fromJson(Map<String, dynamic> j) =>
      AlertItem(level: j['level'] as String? ?? 'info', message: j['message'] as String? ?? '');
}

class TimelineItem {
  final String agent;
  final String event;
  final int t;
  TimelineItem({required this.agent, required this.event, required this.t});
  factory TimelineItem.fromJson(Map<String, dynamic> j) => TimelineItem(
        agent: j['agent'] as String? ?? '',
        event: j['event'] as String? ?? '',
        t: j['t'] as int? ?? 0,
      );
}

class TraceEntry {
  final String phase;
  final String agent;
  final Map<String, dynamic> payload;
  final String? timestamp;

  TraceEntry({
    required this.phase,
    required this.agent,
    required this.payload,
    this.timestamp,
  });

  factory TraceEntry.fromJson(Map<String, dynamic> j) => TraceEntry(
        phase: j['phase'] as String? ?? 'observation',
        agent: j['agent'] as String? ?? 'Unknown',
        payload: Map<String, dynamic>.from(j['payload'] as Map? ?? {}),
        timestamp: j['timestamp'] as String?,
      );
}
