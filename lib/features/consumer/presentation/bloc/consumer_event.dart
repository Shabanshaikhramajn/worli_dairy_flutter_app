import 'dart:async';

import '../../domain/entities/subscription.dart';

sealed class ConsumerEvent {
  const ConsumerEvent();
}

class ConsumerStarted extends ConsumerEvent {
  const ConsumerStarted();
}

/// Pull-to-refresh, or "something else changed (a recharge, a delivery)".
class ConsumerRefreshed extends ConsumerEvent {
  const ConsumerRefreshed({this.done});

  /// Completed when the reload has finished (pull-to-refresh waits on this).
  final Completer<void>? done;
}

/// Events that change something on the server. [successMessage] is the already-translated text shown when
/// the server gives no message of its own (skip, pause and subscribe do; remove and cancel do not).
sealed class ConsumerChange extends ConsumerEvent {
  const ConsumerChange({this.successMessage});
  final String? successMessage;
}

class ConsumerProfileSaved extends ConsumerChange {
  const ConsumerProfileSaved({required this.name, required this.address, this.instructions = '', this.lat, this.lng, super.successMessage});
  final String name;
  final String address;
  final String instructions;
  final double? lat;
  final double? lng;
}

class ConsumerSubscribed extends ConsumerChange {
  const ConsumerSubscribed({required this.productId, required this.qty, required this.frequency, this.weekdays = const []});
  final int productId;
  final int qty;
  final Frequency frequency;
  final List<int> weekdays;
}

class ConsumerQuantityChanged extends ConsumerChange {
  const ConsumerQuantityChanged(this.id, this.qty);
  final int id;
  final int qty;
}

class ConsumerDaySkipped extends ConsumerChange {
  const ConsumerDaySkipped(this.id, this.date);
  final int id;
  final String date;
}

class ConsumerDayUnskipped extends ConsumerChange {
  const ConsumerDayUnskipped(this.id, this.date, {super.successMessage});
  final int id;
  final String date;
}

class ConsumerPaused extends ConsumerChange {
  const ConsumerPaused(this.id, this.from, this.to);
  final int id;
  final String from;
  final String to;
}

class ConsumerPauseRemoved extends ConsumerChange {
  const ConsumerPauseRemoved(this.id, this.pauseId, {super.successMessage});
  final int id;
  final int pauseId;
}

class ConsumerSubscriptionCancelled extends ConsumerChange {
  const ConsumerSubscriptionCancelled(this.id, {super.successMessage});
  final int id;
}

class ConsumerAddonAdded extends ConsumerChange {
  const ConsumerAddonAdded({required this.productId, required this.qty, this.date});
  final int productId;
  final int qty;
  final String? date;
}

class ConsumerAddonRemoved extends ConsumerChange {
  const ConsumerAddonRemoved(this.id, {super.successMessage});
  final int id;
}
