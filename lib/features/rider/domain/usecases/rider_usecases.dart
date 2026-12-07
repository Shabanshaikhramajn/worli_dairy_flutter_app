import 'package:uuid/uuid.dart';

import '../entities/rider_entities.dart';
import '../repositories/rider_repository.dart';
import '../services/time_anchor_tracker.dart';

class GetRiderRoute {
  GetRiderRoute(this._r);
  final RiderRepository _r;
  Future<RiderRoute> call() => _r.getRoute();
}

class ReorderRoute {
  ReorderRoute(this._r);
  final RiderRepository _r;
  Future<RiderRoute> call(String date, List<int> ids) => _r.reorder(date, ids);
}

class GetLeaderboard {
  GetLeaderboard(this._r);
  final RiderRepository _r;
  Future<Leaderboard> call() => _r.getLeaderboard();
}

class LoadQueue {
  LoadQueue(this._r);
  final RiderRepository _r;
  Future<List<QueuedAction>> call() => _r.loadQueue();
}

/// Records Delivered / Not delivered. It never waits for the network: the action is stamped with the
/// monotonic time proof, given a permanent id, and saved to disk. [SyncQueue] sends it later.
class RecordDeliveryAction {
  RecordDeliveryAction(this._r);
  final RiderRepository _r;
  static const Uuid _uuid = Uuid();

  Future<List<QueuedAction>> call({
    required List<QueuedAction> queue,
    required int deliveryId,
    required String outcome,
    String? reason,
    Map<String, dynamic>? proof,
    int empties = 0,
    required TimeAnchorTracker tracker,
  }) async {
    final stamp = tracker.stamp();
    final action = QueuedAction(
      clientActionId: _uuid.v4(),
      deliveryId: deliveryId,
      outcome: outcome,
      reason: reason,
      proof: proof,
      emptiesCollected: empties,
      anchorToken: stamp.token,
      elapsedMs: stamp.elapsedMs,
      deviceMs: stamp.deviceMs,
      anchorDeviceMs: stamp.anchorDeviceMs,
      createdAtMs: stamp.deviceMs,
    );
    final next = [...queue, action];
    await _r.saveQueue(next);
    return next;
  }
}

/// Sends up to 200 queued actions and removes every one the server has answered. applied, duplicate and
/// rejected are all FINAL answers (the server has dealt with that id); an unanswered action stays queued.
/// A network failure throws and leaves the queue untouched.
class SyncQueue {
  SyncQueue(this._r);
  final RiderRepository _r;

  Future<({List<QueuedAction> remaining, List<String> rejections, TimeAnchor? anchor})> call(List<QueuedAction> queue) async {
    if (queue.isEmpty) return (remaining: queue, rejections: <String>[], anchor: null);
    final batch = queue.take(200).toList();
    final outcome = await _r.sync(batch);
    final answered = {for (final r in outcome.results) r.clientActionId: r};
    final rejections = <String>[];
    final remaining = <QueuedAction>[];
    for (final a in queue) {
      final r = answered[a.clientActionId];
      if (r == null) {
        remaining.add(a);
        continue;
      }
      if (r.status == ActionStatus.rejected) rejections.add(r.message ?? 'rejected');
    }
    await _r.saveQueue(remaining);
    return (remaining: remaining, rejections: rejections, anchor: outcome.anchor);
  }
}

class RiderUseCases {
  RiderUseCases(RiderRepository r)
      : getRoute = GetRiderRoute(r),
        reorderRoute = ReorderRoute(r),
        getLeaderboard = GetLeaderboard(r),
        loadQueue = LoadQueue(r),
        recordAction = RecordDeliveryAction(r),
        syncQueue = SyncQueue(r);

  final GetRiderRoute getRoute;
  final ReorderRoute reorderRoute;
  final GetLeaderboard getLeaderboard;
  final LoadQueue loadQueue;
  final RecordDeliveryAction recordAction;
  final SyncQueue syncQueue;
}
