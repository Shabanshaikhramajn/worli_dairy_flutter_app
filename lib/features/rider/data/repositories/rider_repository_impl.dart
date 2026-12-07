import '../../../../core/error/app_exception.dart';
import '../../domain/entities/rider_entities.dart';
import '../../domain/repositories/rider_repository.dart';
import '../datasources/rider_data_sources.dart';
import '../mappers/rider_mappers.dart';

class RiderRepositoryImpl implements RiderRepository {
  RiderRepositoryImpl(this._remote, this._local);
  final RiderRemoteDataSource _remote;
  final RiderLocalDataSource _local;

  @override
  Future<RiderRoute> getRoute() async {
    try {
      final json = await _remote.route();
      await _local.saveRoute(json);
      return routeFromJson(json);
    } on AppException catch (e) {
      if (!e.isNetwork) rethrow;
      final cached = await _local.loadRoute();
      if (cached == null) rethrow;
      return routeFromJson(cached, fromCache: true);
    }
  }

  @override
  Future<RiderRoute> reorder(String date, List<int> deliveryIds) async {
    final json = await _remote.reorder(date, deliveryIds);
    await _local.saveRoute(json);
    return routeFromJson(json);
  }

  @override
  Future<SyncOutcome> sync(List<QueuedAction> actions) async => outcomeFromJson(await _remote.sync(actions.map(actionToApi).toList()));

  @override
  Future<Leaderboard> getLeaderboard() async => leaderboardFromJson(await _remote.leaderboard());

  @override
  Future<List<QueuedAction>> loadQueue() async => (await _local.loadQueue()).map(actionFromJson).toList();

  @override
  Future<void> saveQueue(List<QueuedAction> queue) => _local.saveQueue(queue.map(actionToJson).toList());
}
