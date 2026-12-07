import '../../domain/entities/rider_entities.dart';

int _int(dynamic v) => (v as num?)?.toInt() ?? 0;
List<Map<String, dynamic>> _list(dynamic v) => ((v as List?) ?? const []).cast<Map<String, dynamic>>();

RiderStop stopFromJson(Map<String, dynamic> j) {
  final c = (j['customer'] as Map<String, dynamic>?) ?? const {};
  final instructions = (j['instructions'] as String?)?.trim();
  return RiderStop(
    deliveryId: _int(j['delivery_id']),
    seq: _int(j['seq']),
    status: j['status'] as String,
    reasonCode: j['reason'] as String?,
    reasonLabel: j['reason_label'] as String?,
    name: (c['name'] as String?) ?? 'Customer',
    address: (c['address'] as String?) ?? '',
    lat: (c['lat'] as num?)?.toDouble(),
    lng: (c['lng'] as num?)?.toDouble(),
    phone: c['phone'] as String?,
    instructions: (instructions == null || instructions.isEmpty) ? null : instructions,
    items: _list(j['items']).map((i) => StopItem(name: i['name'] as String, unit: (i['unit'] as String?) ?? '', qty: _int(i['qty']))).toList(),
    emptiesDue: _int(j['empties_due']),
  );
}

TimeAnchor? anchorFromJson(Map<String, dynamic> j) {
  final token = j['time_anchor'] as String?;
  final serverMs = (j['server_time'] as num?)?.toInt();
  return (token == null || serverMs == null) ? null : TimeAnchor(token: token, serverMs: serverMs);
}

RiderRoute routeFromJson(Map<String, dynamic> j, {bool fromCache = false}) => RiderRoute(
      date: j['date'] as String,
      lockoutTime: (j['lockout_time'] as String?) ?? '07:00',
      lockoutAtMs: (j['lockout_at'] as num?)?.toInt(),
      stops: _list(j['stops']).map(stopFromJson).toList(),
      loadSummary: _list(j['load_summary']).map((l) => LoadLine(name: l['name'] as String, unit: (l['unit'] as String?) ?? '', qty: _int(l['qty']))).toList(),
      // A cached route's anchor would be hours old, so it is never trusted.
      anchor: fromCache ? null : anchorFromJson(j),
      fromCache: fromCache,
    );

/// The body POSTed to /rider/sync.
Map<String, dynamic> actionToApi(QueuedAction a) => {
      'client_action_id': a.clientActionId,
      'delivery_id': a.deliveryId,
      'outcome': a.outcome,
      if (a.reason != null) 'reason': a.reason,
      if (a.proof != null) 'proof': a.proof,
      'empties_collected': a.emptiesCollected,
      if (a.anchorToken != null) 'anchor_token': a.anchorToken,
      if (a.elapsedMs != null) 'elapsed_ms': a.elapsedMs,
      'device_ms': a.deviceMs,
      if (a.anchorDeviceMs != null) 'anchor_device_ms': a.anchorDeviceMs,
    };

Map<String, dynamic> actionToJson(QueuedAction a) => {...actionToApi(a), 'created_at_ms': a.createdAtMs};

QueuedAction actionFromJson(Map<String, dynamic> j) => QueuedAction(
      clientActionId: j['client_action_id'] as String,
      deliveryId: _int(j['delivery_id']),
      outcome: j['outcome'] as String,
      reason: j['reason'] as String?,
      proof: (j['proof'] as Map?)?.cast<String, dynamic>(),
      emptiesCollected: _int(j['empties_collected']),
      anchorToken: j['anchor_token'] as String?,
      elapsedMs: (j['elapsed_ms'] as num?)?.toInt(),
      deviceMs: _int(j['device_ms']),
      anchorDeviceMs: (j['anchor_device_ms'] as num?)?.toInt(),
      createdAtMs: _int(j['created_at_ms']),
    );

SyncOutcome outcomeFromJson(Map<String, dynamic> j) => SyncOutcome(
      results: _list(j['results']).map((r) {
        final s = r['status'];
        return ActionResult(
          clientActionId: r['client_action_id'] as String,
          status: s == 'rejected' ? ActionStatus.rejected : s == 'duplicate' ? ActionStatus.duplicate : ActionStatus.applied,
          message: r['message'] as String?,
        );
      }).toList(),
      anchor: anchorFromJson(j),
    );

LeaderboardEntry _entry(Map<String, dynamic> j) => LeaderboardEntry(
      riderId: _int(j['rider_id']),
      name: j['name'] as String,
      streak: _int(j['streak']),
      earlyDays: _int(j['early_days']),
      windowDays: _int(j['window_days']),
    );

Leaderboard leaderboardFromJson(Map<String, dynamic> j) => Leaderboard(
      riders: _list(j['riders']).map(_entry).toList(),
      me: j['me'] == null ? null : _entry(j['me'] as Map<String, dynamic>),
    );
