import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/rider_entities.dart';

class DeliverResult {
  const DeliverResult(this.proof, this.empties);
  final Map<String, dynamic> proof;
  final int empties;
}

class DeliverState extends Equatable {
  const DeliverState({this.empties = 0, this.busy = false, this.errorKey});
  final int empties;
  final bool busy;
  final String? errorKey;

  @override
  List<Object?> get props => [empties, busy, errorKey];
}

/// Collects the proof of delivery (GPS or photo) and the empties count. [useGps] / [takePhoto] return the
/// finished [DeliverResult], or null when it failed (the reason is then in [DeliverState.errorKey]).
class DeliverCubit extends Cubit<DeliverState> {
  DeliverCubit(int emptiesDue) : super(DeliverState(empties: emptiesDue));

  void more() => emit(DeliverState(empties: state.empties + 1));
  void fewer() => emit(DeliverState(empties: state.empties > 0 ? state.empties - 1 : 0));

  Future<DeliverResult?> useGps() async {
    emit(DeliverState(empties: state.empties, busy: true));
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        emit(DeliverState(empties: state.empties, errorKey: 'deliver.locationOff'));
        return null;
      }
      final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 12)));
      return DeliverResult({'type': 'gps', 'lat': pos.latitude, 'lng': pos.longitude, 'gps_ms': pos.timestamp.millisecondsSinceEpoch}, state.empties);
    } catch (_) {
      emit(DeliverState(empties: state.empties, errorKey: 'deliver.gpsFailed'));
      return null;
    }
  }

  Future<DeliverResult?> takePhoto() async {
    emit(DeliverState(empties: state.empties, busy: true));
    try {
      final shot = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 55, maxWidth: 1024);
      if (shot == null) {
        emit(DeliverState(empties: state.empties));
        return null;
      }
      final bytes = await shot.readAsBytes();
      final proof = <String, dynamic>{'type': 'photo', 'photo_b64': base64Encode(bytes)};
      // Add GPS to the photo if it is quickly available; the photo alone is still valid proof.
      try {
        final pos = await Geolocator.getLastKnownPosition();
        if (pos != null) {
          proof['lat'] = pos.latitude;
          proof['lng'] = pos.longitude;
          proof['gps_ms'] = pos.timestamp.millisecondsSinceEpoch;
        }
      } catch (_) {}
      return DeliverResult(proof, state.empties);
    } catch (_) {
      emit(DeliverState(empties: state.empties, errorKey: 'deliver.cameraFailed'));
      return null;
    }
  }
}

/// Proof of delivery: a photo, or the phone's GPS position with the time it was taken.
class DeliverSheet extends StatelessWidget {
  const DeliverSheet({super.key, required this.stop});
  final RiderStop stop;

  @override
  Widget build(BuildContext context) => BlocProvider(create: (_) => DeliverCubit(stop.emptiesDue), child: _DeliverBody(stop: stop));
}

class _DeliverBody extends StatelessWidget {
  const _DeliverBody({required this.stop});
  final RiderStop stop;

  Future<void> _finish(BuildContext context, Future<DeliverResult?> run) async {
    final result = await run;
    if (result != null && context.mounted) Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final cubit = context.read<DeliverCubit>();
    final st = context.watch<DeliverCubit>().state;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 4, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(context.tr('deliver.title', {'name': stop.name}), style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(context.tr('deliver.proof'), style: TextStyle(color: colors.muted)),
          const SizedBox(height: 14),
          if (stop.emptiesDue > 0) ...[
            Row(children: [
              Expanded(child: Text(context.tr('deliver.empties'), style: const TextStyle(fontSize: 16))),
              IconButton(onPressed: st.empties > 0 ? cubit.fewer : null, icon: const Icon(Icons.remove_circle_outline_rounded)),
              Text('${st.empties}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              IconButton(onPressed: cubit.more, icon: const Icon(Icons.add_circle_outline_rounded)),
            ]),
            const SizedBox(height: 8),
          ],
          FilledButton.icon(onPressed: st.busy ? null : () => _finish(context, cubit.takePhoto()), icon: const Icon(Icons.photo_camera_rounded), label: Text(context.tr('deliver.photo'))),
          const SizedBox(height: 10),
          OutlinedButton.icon(onPressed: st.busy ? null : () => _finish(context, cubit.useGps()), icon: const Icon(Icons.my_location_rounded), label: Text(context.tr('deliver.gps'))),
          if (st.busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
          if (st.errorKey != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(context.tr(st.errorKey!), style: TextStyle(color: colors.danger, fontWeight: FontWeight.w600))),
        ]),
      ),
    );
  }
}
