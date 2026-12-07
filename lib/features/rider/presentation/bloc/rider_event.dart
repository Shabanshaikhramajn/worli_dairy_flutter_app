import 'dart:async';

import '../../domain/entities/rider_entities.dart';

sealed class RiderEvent {
  const RiderEvent();
}

class RiderStarted extends RiderEvent {
  const RiderStarted();
}

class RiderRefreshed extends RiderEvent {
  const RiderRefreshed({this.done});

  /// Completed when the reload has finished (pull-to-refresh waits on this).
  final Completer<void>? done;
}

/// Delivered / Not delivered. Saved to the on-disk queue at once; the network comes later.
class RiderMarked extends RiderEvent {
  const RiderMarked(this.stop, {required this.outcome, this.reason, this.proof, this.empties = 0});
  final RiderStop stop;
  final String outcome;
  final String? reason;
  final Map<String, dynamic>? proof;
  final int empties;
}

class RiderSyncRequested extends RiderEvent {
  const RiderSyncRequested();
}

class RiderReordered extends RiderEvent {
  const RiderReordered(this.oldIndex, this.newIndex);
  final int oldIndex;
  final int newIndex;
}

class RiderNoticesCleared extends RiderEvent {
  const RiderNoticesCleared();
}
