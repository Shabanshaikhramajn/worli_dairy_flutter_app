import '../entities/rider_entities.dart';

abstract class RiderRepository {
  /// Today's route. With no signal it returns the copy saved on the phone (RiderRoute.fromCache = true).
  Future<RiderRoute> getRoute();

  Future<RiderRoute> reorder(String date, List<int> deliveryIds);

  /// Sends queued actions. The server answers each one: applied, duplicate or rejected.
  Future<SyncOutcome> sync(List<QueuedAction> actions);

  Future<Leaderboard> getLeaderboard();

  // The offline queue lives on the phone's disk so it survives signal loss and app restarts.
  Future<List<QueuedAction>> loadQueue();
  Future<void> saveQueue(List<QueuedAction> queue);
}
