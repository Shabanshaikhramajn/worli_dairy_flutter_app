import '../entities/rider_entities.dart';

/// Server time, kept honest with a monotonic stopwatch. Each time the phone hears from the server it
/// remembers the server's signed time anchor; "elapsed" then comes from [Stopwatch], which keeps counting
/// even if the user changes the phone's date or time.
class TimeAnchorTracker {
  TimeAnchor? _anchor;
  int? anchorDeviceMs;
  final Stopwatch _watch = Stopwatch();

  bool get hasAnchor => _anchor != null;
  String? get token => _anchor?.token;

  void update(TimeAnchor anchor) {
    _anchor = anchor;
    anchorDeviceMs = DateTime.now().millisecondsSinceEpoch;
    _watch
      ..reset()
      ..start();
  }

  /// Best guess of the server's current time (epoch ms), or null if the phone has never heard from the server.
  int? estimatedServerNowMs() => _anchor == null ? null : _anchor!.serverMs + _watch.elapsedMilliseconds;

  /// The timing fields to attach to an action created right now.
  ({String? token, int? elapsedMs, int deviceMs, int? anchorDeviceMs}) stamp() => (
        token: _anchor?.token,
        elapsedMs: hasAnchor ? _watch.elapsedMilliseconds : null,
        deviceMs: DateTime.now().millisecondsSinceEpoch,
        anchorDeviceMs: anchorDeviceMs,
      );
}
