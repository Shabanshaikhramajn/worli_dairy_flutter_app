import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/rider_entities.dart';
import '../../domain/services/time_anchor_tracker.dart';
import '../../domain/usecases/rider_usecases.dart';
import 'rider_event.dart';
import 'rider_state.dart';

export 'rider_event.dart';
export 'rider_state.dart';

/// Everything the rider screens need: today's route, the offline queue and the sync loop.
///
/// Rules that matter:
///  * Tapping Delivered / Not delivered never waits for the network. The action goes into the SQLite queue
///    with a fixed client_action_id, the stop shows "waiting to sync", and a sync sends it when it can.
///  * The server is the judge. If it rejects an action (for example it arrived after the 7:00 AM lockout
///    without proof of when it happened) the rider is told why and the queue entry is dropped.
class RiderBloc extends Bloc<RiderEvent, RiderState> {
  RiderBloc(this.uc, {Duration syncEvery = const Duration(seconds: 15)}) : _syncEvery = syncEvery, super(const RiderState()) {
    on<RiderStarted>(_onStarted);
    on<RiderRefreshed>((event, emit) async {
      await _refresh(emit);
      event.done?.complete();
    });
    on<RiderMarked>(_onMarked);
    on<RiderSyncRequested>(_onSync);
    on<RiderReordered>(_onReordered);
    on<RiderNoticesCleared>((event, emit) => emit(state.copyWith(notices: const [])));
  }

  final RiderUseCases uc;
  final Duration _syncEvery;
  final TimeAnchorTracker anchor = TimeAnchorTracker();
  Timer? _timer;

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  /// Reloads the route and completes when done. For pull-to-refresh.
  Future<void> reload() {
    final done = Completer<void>();
    add(RiderRefreshed(done: done));
    return done.future;
  }

  /// Milliseconds until the lockout, by our best estimate of server time. Negative once it has passed.
  int? msToLockout() {
    final now = anchor.estimatedServerNowMs();
    final at = state.route?.lockoutAtMs;
    return (now == null || at == null) ? null : at - now;
  }

  Future<void> _onStarted(RiderStarted event, Emitter<RiderState> emit) async {
    emit(state.copyWith(queue: await uc.loadQueue()));
    await _refresh(emit);
    _timer ??= Timer.periodic(_syncEvery, (_) {
      if (!isClosed) add(const RiderSyncRequested());
    });
  }

  Future<void> _refresh(Emitter<RiderState> emit) async {
    emit(state.copyWith(loading: state.route == null));
    try {
      // Send anything waiting first, so the route we then load already includes it.
      if (state.queue.isNotEmpty) await _flush(emit);
      final fresh = await uc.getRoute();
      if (fresh.anchor != null) anchor.update(fresh.anchor!);
      emit(state.copyWith(route: fresh, offline: fresh.fromCache, clearError: true, loading: false));
    } on AppException catch (e) {
      emit(e.isNetwork ? state.copyWith(offline: true, loading: false) : state.copyWith(error: e, loading: false));
    }
  }

  Future<void> _onMarked(RiderMarked e, Emitter<RiderState> emit) async {
    final queue = await uc.recordAction(
      queue: state.queue,
      deliveryId: e.stop.deliveryId,
      outcome: e.outcome,
      reason: e.reason,
      proof: e.proof,
      empties: e.empties,
      tracker: anchor,
    );
    emit(state.copyWith(queue: queue));
    add(const RiderSyncRequested());
  }

  /// Tries to send the queue. Safe to request as often as you like; only one run happens at a time.
  Future<void> _onSync(RiderSyncRequested event, Emitter<RiderState> emit) async {
    if (state.syncing || state.queue.isEmpty) return;
    emit(state.copyWith(syncing: true));
    try {
      await _flush(emit);
      await _refresh(emit);
    } finally {
      emit(state.copyWith(syncing: false));
    }
  }

  Future<void> _flush(Emitter<RiderState> emit) async {
    if (state.queue.isEmpty) return;
    try {
      final r = await uc.syncQueue(state.queue);
      if (r.anchor != null) anchor.update(r.anchor!);
      emit(state.copyWith(queue: r.remaining, notices: [...state.notices, ...r.rejections], offline: false));
    } on AppException catch (e) {
      // A network failure keeps everything queued; anything else is shown.
      emit(e.isNetwork ? state.copyWith(offline: true) : state.copyWith(error: e));
    }
  }

  Future<void> _onReordered(RiderReordered e, Emitter<RiderState> emit) async {
    final current = state.route;
    if (current == null) return;
    var newIndex = e.newIndex;
    final pending = state.stops.where((s) => state.statusOf(s) == 'pending').toList();
    final done = state.stops.where((s) => state.statusOf(s) != 'pending').toList();
    if (newIndex > e.oldIndex) newIndex -= 1;
    pending.insert(newIndex, pending.removeAt(e.oldIndex));
    final all = [...done, ...pending];
    emit(state.copyWith(
      route: RiderRoute(date: current.date, lockoutTime: current.lockoutTime, lockoutAtMs: current.lockoutAtMs, stops: all, loadSummary: current.loadSummary, anchor: current.anchor),
    ));
    try {
      emit(state.copyWith(route: await uc.reorderRoute(current.date, all.map((s) => s.deliveryId).toList())));
    } on AppException catch (err) {
      emit(state.copyWith(error: err));
      await _refresh(emit);
    }
  }
}
