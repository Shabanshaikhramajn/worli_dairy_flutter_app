import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common.dart';
import '../../../../shared/widgets/fx.dart';
import '../../../../shared/widgets/product_art.dart';
import '../../../../shared/widgets/shimmer_box.dart';
import '../../domain/entities/rider_entities.dart';
import '../bloc/rider_bloc.dart';
import '../widgets/deliver_sheet.dart';

class RouteTab extends StatelessWidget {
  const RouteTab({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RiderBloc>();
    final rider = context.watch<RiderBloc>().state;
    if (rider.loading) return const SkeletonList(count: 4);
    if (rider.stops.isEmpty) {
      return RefreshIndicator(
        onRefresh: bloc.reload,
        child: ListView(children: [
          const SizedBox(height: 100),
          EmptyState(icon: Icons.two_wheeler_rounded, title: rider.error != null ? errorText(context, rider.error!) : context.tr('rider.noStops'), subtitle: context.tr('rider.pullRefresh')),
        ]),
      );
    }
    final pending = rider.stops.where((s) => rider.statusOf(s) == 'pending').toList();
    final done = rider.stops.where((s) => rider.statusOf(s) != 'pending').toList();
    return RefreshIndicator(
      onRefresh: bloc.reload,
      child: ListView(padding: const EdgeInsets.all(14), children: [
        _LockoutBar(rider: rider, bloc: bloc),
        const SizedBox(height: 14),
        if (pending.isNotEmpty) ...[
          Row(children: [
            Expanded(child: Text(context.tr('rider.nextUp', {'count': pending.length}), style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
            if (pending.length > 1) TextButton.icon(onPressed: () => _openReorder(context, bloc), icon: const Icon(Icons.swap_vert_rounded), label: Text(context.tr('rider.reorder'))),
          ]),
          const SizedBox(height: 8),
          for (var i = 0; i < pending.length; i++)
            FadeSlide(key: ValueKey('stop-${pending[i].deliveryId}'), delayMs: 70 * (i > 5 ? 5 : i), child: Padding(padding: const EdgeInsets.only(bottom: 12), child: _StopCard(stop: pending[i]))),
        ],
        if (done.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(context.tr('rider.done', {'count': done.length}), style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (final s in done) FadeSlide(key: ValueKey('done-${s.deliveryId}'), dy: 10, child: Padding(padding: const EdgeInsets.only(bottom: 8), child: _DoneRow(stop: s))),
        ],
        const SizedBox(height: 40),
      ]),
    );
  }

  void _openReorder(BuildContext context, RiderBloc bloc) {
    showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => BlocProvider.value(value: bloc, child: const _ReorderSheet()));
  }
}

class _ReorderSheet extends StatelessWidget {
  const _ReorderSheet();

  @override
  Widget build(BuildContext context) {
    final rider = context.watch<RiderBloc>().state;
    final pending = rider.stops.where((s) => rider.statusOf(s) == 'pending').toList();
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: Text(context.tr('rider.dragHint'), style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
          Expanded(
            child: ReorderableListView(
              onReorder: (from, to) => context.read<RiderBloc>().add(RiderReordered(from, to)),
              children: [for (final s in pending) ListTile(key: ValueKey(s.deliveryId), leading: const Icon(Icons.drag_handle_rounded), title: Text(s.name), subtitle: Text(s.address, maxLines: 1, overflow: TextOverflow.ellipsis))],
            ),
          ),
        ]),
      ),
    );
  }
}

/// Counts down to the 7:00 AM lockout using server time (not the phone clock). A periodic stream
/// rebuilds the text every 20 seconds, so no widget state is needed.
class _LockoutBar extends StatelessWidget {
  const _LockoutBar({required this.rider, required this.bloc});
  final RiderState rider;
  final RiderBloc bloc;

  String _time(String hhmm) {
    final p = hhmm.split(':');
    final h = int.parse(p[0]);
    return '${h % 12 == 0 ? 12 : h % 12}:${p[1]} ${h >= 12 ? 'PM' : 'AM'}';
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<int>(
        stream: Stream.periodic(const Duration(seconds: 20), (n) => n),
        builder: (context, _) => _bar(context),
      );

  Widget _bar(BuildContext context) {
    final r = rider;
    final colors = context.colors;
    final ms = bloc.msToLockout();
    final total = r.stops.length;
    final at = _time(r.route?.lockoutTime ?? '07:00');
    String text;
    Color color = colors.success;
    if (ms == null) {
      text = context.tr('rider.deliverBefore', {'time': at});
    } else if (ms <= 0) {
      text = context.tr('rider.lockoutPassed');
      color = colors.danger;
    } else {
      final mins = (ms / 60000).ceil();
      text = context.tr('rider.timeLeft', {'left': mins >= 60 ? '${mins ~/ 60} h ${mins % 60} min' : '$mins min', 'time': at});
      if (mins <= 20) color = colors.warning;
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Icon(Icons.timer_outlined, color: color), const SizedBox(width: 8), Expanded(child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 15)))]),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: total == 0 ? 0 : r.doneCount / total),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => LinearProgressIndicator(value: v, minHeight: 12, borderRadius: BorderRadius.circular(8)),
          ),
          const SizedBox(height: 8),
          Text(context.tr('rider.stopsDone', {'done': r.doneCount, 'total': total}), style: TextStyle(color: colors.muted)),
        ]),
      ),
    );
  }
}

class _DoneRow extends StatelessWidget {
  const _DoneRow({required this.stop});
  final RiderStop stop;

  @override
  Widget build(BuildContext context) {
    final rider = context.watch<RiderBloc>().state;
    final colors = context.colors;
    final queued = rider.isQueued(stop);
    final delivered = rider.statusOf(stop) == 'delivered';
    String subtitle;
    if (queued) {
      subtitle = context.tr('rider.waitingSync');
    } else if (delivered) {
      subtitle = context.tr('status.delivered');
    } else {
      final key = 'reason.${stop.reasonCode}';
      final t = context.tr(key);
      subtitle = stop.reasonCode == null ? context.tr('status.notDelivered') : (t == key ? (stop.reasonLabel ?? stop.reasonCode!) : t);
    }
    return Card(
      child: ListTile(
        leading: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.3, end: 1),
          duration: const Duration(milliseconds: 500),
          curve: Curves.elasticOut,
          builder: (context, v, child) => Transform.scale(scale: v, child: child),
          child: Icon(delivered ? Icons.check_circle_rounded : Icons.cancel_rounded, color: delivered ? colors.success : colors.danger, size: 32),
        ),
        title: Text(stop.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: queued ? const Icon(Icons.cloud_upload_outlined) : null,
      ),
    );
  }
}

class _StopCard extends StatelessWidget {
  const _StopCard({required this.stop});
  final RiderStop stop;

  @override
  Widget build(BuildContext context) {
    final rider = context.read<RiderBloc>();
    final colors = context.colors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(radius: 18, backgroundColor: colors.success, foregroundColor: Colors.black, child: Text('${stop.seq}', style: const TextStyle(fontWeight: FontWeight.w900))),
            const SizedBox(width: 12),
            Expanded(child: Text(stop.name, style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800))),
          ]),
          const SizedBox(height: 10),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.location_on_outlined, size: 18, color: colors.muted), const SizedBox(width: 6), Expanded(child: Text(stop.address, style: const TextStyle(fontSize: 15)))]),
          if (stop.instructions != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: colors.warningSoft, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [Icon(Icons.info_outline_rounded, size: 18, color: colors.warning), const SizedBox(width: 8), Expanded(child: Text(stop.instructions!, style: TextStyle(color: colors.warning, fontWeight: FontWeight.w600)))]),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final i in stop.items) Chip(avatar: ProductArt(name: i.name, size: 22), label: Text('${i.qty} × ${i.name}')),
            if (stop.emptiesDue > 0) Chip(avatar: const Icon(Icons.recycling_rounded, size: 16), label: Text(context.tr('rider.empties', {'count': stop.emptiesDue}))),
          ]),
          const SizedBox(height: 14),
          OutlinedButton.icon(onPressed: () => _navigate(context, stop), icon: const Icon(Icons.navigation_rounded), label: Text(context.tr('rider.navigate'))),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: FilledButton(style: FilledButton.styleFrom(backgroundColor: colors.success, foregroundColor: Colors.black), onPressed: () => _deliver(context, rider, stop), child: Text(context.tr('rider.delivered')))),
            const SizedBox(width: 10),
            Expanded(child: FilledButton(style: FilledButton.styleFrom(backgroundColor: colors.danger, foregroundColor: Colors.black), onPressed: () => _notDelivered(context, rider, stop), child: Text(context.tr('rider.notDelivered')))),
          ]),
        ]),
      ),
    );
  }
}

Future<void> _navigate(BuildContext context, RiderStop stop) async {
  final dest = (stop.lat != null && stop.lng != null) ? '${stop.lat},${stop.lng}' : Uri.encodeComponent(stop.address);
  final ok = await launchUrl(Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$dest&travelmode=driving'), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) toast(context, context.tr('rider.mapsFailed'));
}

Future<void> _deliver(BuildContext context, RiderBloc rider, RiderStop stop) async {
  final result = await showModalBottomSheet<DeliverResult>(context: context, isScrollControlled: true, builder: (_) => DeliverSheet(stop: stop));
  if (result == null) return;
  rider.add(RiderMarked(stop, outcome: 'delivered', proof: result.proof, empties: result.empties));
  if (context.mounted) toast(context, rider.state.offline ? context.tr('rider.savedOffline') : context.tr('rider.markedDelivered'));
}

Future<void> _notDelivered(BuildContext context, RiderBloc rider, RiderStop stop) async {
  const reasons = ['customer_unavailable', 'gate_locked', 'address_not_found'];
  final reason = await showModalBottomSheet<String>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: Text(context.tr('rider.why'), style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
        for (final r in reasons) ListTile(minTileHeight: 64, title: Text(context.tr('reason.$r'), style: const TextStyle(fontSize: 17)), trailing: const Icon(Icons.chevron_right_rounded), onTap: () => Navigator.pop(ctx, r)),
        const SizedBox(height: 8),
      ]),
    ),
  );
  if (reason == null) return;
  rider.add(RiderMarked(stop, outcome: 'not_delivered', reason: reason));
  if (context.mounted) toast(context, context.tr('rider.notCharged'));
}
