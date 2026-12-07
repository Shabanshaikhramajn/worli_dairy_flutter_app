class StopItem {
  const StopItem({required this.name, required this.unit, required this.qty});
  final String name;
  final String unit;
  final int qty;
}

class RiderStop {
  const RiderStop({
    required this.deliveryId,
    required this.seq,
    required this.status,
    this.reasonCode,
    this.reasonLabel,
    required this.name,
    required this.address,
    this.lat,
    this.lng,
    this.phone,
    this.instructions,
    required this.items,
    required this.emptiesDue,
  });

  final int deliveryId;
  final int seq;
  final String status; // pending | delivered | not_delivered
  final String? reasonCode;
  final String? reasonLabel;
  final String name;
  final String address;
  final double? lat;
  final double? lng;
  final String? phone;
  final String? instructions;
  final List<StopItem> items;
  final int emptiesDue;
}

class LoadLine {
  const LoadLine({required this.name, required this.unit, required this.qty});
  final String name;
  final String unit;
  final int qty;
}

/// A server-signed "the time was X" stamp, used to prove when an offline action really happened.
class TimeAnchor {
  const TimeAnchor({required this.token, required this.serverMs});
  final String token;
  final int serverMs;
}

class RiderRoute {
  const RiderRoute({
    required this.date,
    required this.lockoutTime,
    required this.lockoutAtMs,
    required this.stops,
    required this.loadSummary,
    this.anchor,
    this.fromCache = false,
  });

  final String date;
  final String lockoutTime; // "07:00"
  final int? lockoutAtMs;
  final List<RiderStop> stops;
  final List<LoadLine> loadSummary;
  final TimeAnchor? anchor;

  /// True when there was no signal and this is the copy saved on the phone.
  final bool fromCache;
}

/// One thing the rider did, waiting to be sent to the server.
///
/// The [clientActionId] is generated once, when the rider taps the button, and never changes. The server
/// remembers every id it has processed, so sending the same action twice (a retry after a dropped
/// connection, an app restart mid-sync) can never deliver or charge twice.
///
/// The timing fields let the server judge an action that is synced after the 7:00 AM lockout:
///   anchorToken     – a server-signed time stamp the phone received earlier
///   anchorDeviceMs  – phone wall clock when that stamp arrived
///   elapsedMs       – time measured by a monotonic stopwatch since then (editing the clock cannot change it)
///   deviceMs        – phone wall clock when the rider tapped
class QueuedAction {
  const QueuedAction({
    required this.clientActionId,
    required this.deliveryId,
    required this.outcome,
    this.reason,
    this.proof,
    this.emptiesCollected = 0,
    this.anchorToken,
    this.elapsedMs,
    required this.deviceMs,
    this.anchorDeviceMs,
    required this.createdAtMs,
  });

  final String clientActionId;
  final int deliveryId;
  final String outcome; // delivered | not_delivered
  final String? reason;
  final Map<String, dynamic>? proof;
  final int emptiesCollected;
  final String? anchorToken;
  final int? elapsedMs;
  final int deviceMs;
  final int? anchorDeviceMs;
  final int createdAtMs;
}

enum ActionStatus { applied, duplicate, rejected }

class ActionResult {
  const ActionResult({required this.clientActionId, required this.status, this.message});
  final String clientActionId;
  final ActionStatus status;
  final String? message;
}

class SyncOutcome {
  const SyncOutcome({required this.results, this.anchor});
  final List<ActionResult> results;
  final TimeAnchor? anchor;
}

class LeaderboardEntry {
  const LeaderboardEntry({required this.riderId, required this.name, required this.streak, required this.earlyDays, required this.windowDays});
  final int riderId;
  final String name;
  final int streak;
  final int earlyDays;
  final int windowDays;
}

class Leaderboard {
  const Leaderboard({required this.riders, this.me});
  final List<LeaderboardEntry> riders;
  final LeaderboardEntry? me;
}
