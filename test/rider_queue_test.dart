import 'package:dairy_delivery/core/error/app_exception.dart';
import 'package:dairy_delivery/features/rider/domain/entities/rider_entities.dart';
import 'package:dairy_delivery/features/rider/domain/repositories/rider_repository.dart';
import 'package:dairy_delivery/features/rider/domain/services/time_anchor_tracker.dart';
import 'package:dairy_delivery/features/rider/domain/usecases/rider_usecases.dart';
import 'package:dairy_delivery/features/rider/presentation/bloc/rider_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

const _stop = RiderStop(deliveryId: 1, seq: 1, status: 'pending', name: 'A', address: 'x', items: [], emptiesDue: 0);

/// A stand-in server + phone storage. [online] flips the "signal"; [disk] survives a controller restart.
class FakeRepo implements RiderRepository {
  bool online = true;
  final Set<String> processed = {};
  int applied = 0;
  List<QueuedAction> disk = [];

  @override
  Future<RiderRoute> getRoute() async {
    if (!online) throw AppException(0, 'NETWORK', 'offline');
    return const RiderRoute(date: '2026-12-08', lockoutTime: '07:00', lockoutAtMs: 9999999, stops: [_stop], loadSummary: [], anchor: TimeAnchor(token: 'anchor-token', serverMs: 1000));
  }

  @override
  Future<RiderRoute> reorder(String date, List<int> ids) => getRoute();

  @override
  Future<SyncOutcome> sync(List<QueuedAction> actions) async {
    if (!online) throw AppException(0, 'NETWORK', 'offline');
    final results = <ActionResult>[];
    for (final a in actions) {
      if (processed.contains(a.clientActionId)) {
        results.add(ActionResult(clientActionId: a.clientActionId, status: ActionStatus.duplicate));
      } else {
        processed.add(a.clientActionId);
        applied++;
        results.add(ActionResult(clientActionId: a.clientActionId, status: ActionStatus.applied));
      }
    }
    return SyncOutcome(results: results, anchor: const TimeAnchor(token: 'anchor-2', serverMs: 2000));
  }

  @override
  Future<Leaderboard> getLeaderboard() async => const Leaderboard(riders: []);

  @override
  Future<List<QueuedAction>> loadQueue() async => List.of(disk);

  @override
  Future<void> saveQueue(List<QueuedAction> queue) async => disk = List.of(queue);
}

/// A bloc that never starts its own 15 s timer during a test.
RiderBloc _bloc(FakeRepo repo) => RiderBloc(RiderUseCases(repo), syncEvery: const Duration(days: 1));

Future<void> _start(RiderBloc b) async {
  b.add(const RiderStarted());
  await pumpEventQueue();
}

void main() {
  test('an action taken offline stays queued and shows as done locally', () async {
    final repo = FakeRepo()..online = false;
    final rider = _bloc(repo);
    await _start(rider);

    rider.add(const RiderMarked(_stop, outcome: 'delivered', proof: {'type': 'gps', 'lat': 1.0, 'lng': 2.0}));
    await pumpEventQueue();

    expect(rider.state.queue.length, 1);
    expect(rider.state.statusOf(_stop), 'delivered'); // the rider sees it as done straight away
    expect(rider.state.isQueued(_stop), isTrue);
    expect(rider.state.offline, isTrue);
    expect(repo.applied, 0);
    await rider.close();
  });

  test('when signal returns the queue is sent once and cleared, with no duplicates', () async {
    final repo = FakeRepo()..online = false;
    final rider = _bloc(repo);
    await _start(rider);
    rider.add(const RiderMarked(_stop, outcome: 'delivered'));
    await pumpEventQueue();

    repo.online = true;
    rider.add(const RiderSyncRequested());
    await pumpEventQueue();
    rider.add(const RiderSyncRequested()); // a second run (the 15 s timer, say) finds nothing left to send
    await pumpEventQueue();

    expect(repo.applied, 1);
    expect(rider.state.queue, isEmpty);
    expect(rider.state.offline, isFalse);
    await rider.close();
  });

  test('re-sending an action the server already saw is harmless (same client_action_id)', () async {
    final repo = FakeRepo();
    const action = QueuedAction(clientActionId: 'abc-123', deliveryId: 1, outcome: 'delivered', deviceMs: 5, createdAtMs: 5);
    await repo.sync([action]);
    final again = await repo.sync([action]);

    expect(repo.applied, 1);
    expect(again.results.single.status, ActionStatus.duplicate);
  });

  test('the queue survives an app restart', () async {
    final repo = FakeRepo()..online = false;
    final first = _bloc(repo);
    await _start(first);
    first.add(const RiderMarked(_stop, outcome: 'not_delivered', reason: 'gate_locked'));
    await pumpEventQueue();
    final id = first.state.queue.single.clientActionId;
    await first.close();

    final second = _bloc(repo); // new bloc, same phone storage
    await _start(second);
    expect(second.state.queue.single.clientActionId, id);
    expect(second.state.queue.single.reason, 'gate_locked');
    await second.close();
  });

  test('TimeAnchorTracker estimates server time from the anchor plus a monotonic stopwatch', () async {
    final t = TimeAnchorTracker();
    expect(t.estimatedServerNowMs(), isNull);
    expect(t.stamp().token, isNull);
    t.update(const TimeAnchor(token: 'tok', serverMs: 100000));
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final est = t.estimatedServerNowMs()!;
    expect(est, greaterThanOrEqualTo(100050));
    expect(est, lessThan(101000));
    expect(t.stamp().token, 'tok');
  });
}
