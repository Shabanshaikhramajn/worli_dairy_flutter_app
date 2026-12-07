import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/widgets/common.dart';
import '../bloc/consumer_bloc.dart';

/// The pinned delivery location, or null when none is set.
class PinCubit extends Cubit<({double lat, double lng})?> {
  PinCubit(super.initial);
  void set(double lat, double lng) => emit((lat: lat, lng: lng));
}

/// Name, delivery address and delivery instructions ("leave at the gate", "don't ring the bell").
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.firstTime = false});
  final bool firstTime;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController _name;
  late final TextEditingController _address;
  late final TextEditingController _instructions;
  late final PinCubit _pin;

  @override
  void initState() {
    super.initState();
    final p = context.read<ConsumerBloc>().state.profile!;
    _name = TextEditingController(text: p.name ?? '');
    _address = TextEditingController(text: p.address ?? '');
    _instructions = TextEditingController(text: p.instructions ?? '');
    _pin = PinCubit(p.lat != null && p.lng != null ? (lat: p.lat!, lng: p.lng!) : null);
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _instructions.dispose();
    _pin.close();
    super.dispose();
  }

  Future<void> _locate() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        if (mounted) toast(context, context.tr('profile.locationOff'));
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      _pin.set(pos.latitude, pos.longitude);
      if (mounted) toast(context, context.tr('profile.pinned'));
    } catch (_) {
      if (mounted) toast(context, context.tr('profile.locationFailed'));
    }
  }

  void _save() {
    final pin = _pin.state;
    context.read<ConsumerBloc>().add(ConsumerProfileSaved(
          name: _name.text,
          address: _address.text,
          instructions: _instructions.text,
          lat: pin?.lat,
          lng: pin?.lng,
          successMessage: context.tr('common.saved'),
        ));
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select((ConsumerBloc b) => b.state.busy);
    // After a successful save the page closes itself (the first-run form is the home screen, so it stays).
    return BlocListener<ConsumerBloc, ConsumerState>(
      listenWhen: (prev, next) => prev.busy && !next.busy && next.notice != null && !next.notice!.isError,
      listener: (context, state) {
        if (!widget.firstTime) Navigator.pop(context);
      },
      child: _form(context, busy),
    );
  }

  Widget _form(BuildContext context, bool busy) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.firstTime ? context.tr('profile.welcome') : context.tr('more.address'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _name, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: context.tr('profile.name'), prefixIcon: const Icon(Icons.person_outline_rounded))),
        const SizedBox(height: 14),
        TextField(controller: _address, maxLines: 3, decoration: InputDecoration(labelText: context.tr('profile.address'), hintText: context.tr('profile.addressHint'), prefixIcon: const Padding(padding: EdgeInsets.only(bottom: 44), child: Icon(Icons.home_outlined)))),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: BlocBuilder<PinCubit, ({double lat, double lng})?>(
            bloc: _pin,
            builder: (context, pin) => TextButton.icon(onPressed: _locate, icon: const Icon(Icons.my_location_rounded), label: Text(pin == null ? context.tr('profile.pin') : context.tr('profile.pinUpdate'))),
          ),
        ),
        const SizedBox(height: 6),
        TextField(controller: _instructions, maxLines: 2, maxLength: 200, decoration: InputDecoration(labelText: context.tr('profile.instructions'), hintText: context.tr('profile.instructionsHint'))),
        const SizedBox(height: 16),
        FilledButton(onPressed: busy ? null : _save, child: Text(busy ? context.tr('common.saving') : context.tr('common.save'))),
      ]),
    );
  }
}
