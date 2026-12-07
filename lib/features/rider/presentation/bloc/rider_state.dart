import 'package:equatable/equatable.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/rider_entities.dart';

class RiderState extends Equatable {
  const RiderState({
    this.route,
    this.queue = const [],
    this.notices = const [],
    this.loading = true,
    this.syncing = false,
    this.offline = false,
    this.error,
  });

  final RiderRoute? route;
  final List<QueuedAction> queue;
  final List<String> notices; // server rejections the rider should read
  final bool loading;
  final bool syncing;
  final bool offline;
  final AppException? error;

  List<RiderStop> get stops => route?.stops ?? const [];

  /// Local view of a stop: what the server says, unless an action for it is still waiting to sync.
  String statusOf(RiderStop s) {
    final pending = queue.where((a) => a.deliveryId == s.deliveryId);
    return pending.isNotEmpty ? pending.last.outcome : s.status;
  }

  bool isQueued(RiderStop s) => queue.any((a) => a.deliveryId == s.deliveryId);
  int get doneCount => stops.where((s) => statusOf(s) != 'pending').length;

  RiderState copyWith({
    RiderRoute? route,
    List<QueuedAction>? queue,
    List<String>? notices,
    bool? loading,
    bool? syncing,
    bool? offline,
    AppException? error,
    bool clearError = false,
  }) =>
      RiderState(
        route: route ?? this.route,
        queue: queue ?? this.queue,
        notices: notices ?? this.notices,
        loading: loading ?? this.loading,
        syncing: syncing ?? this.syncing,
        offline: offline ?? this.offline,
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [route, queue, notices, loading, syncing, offline, error];
}
