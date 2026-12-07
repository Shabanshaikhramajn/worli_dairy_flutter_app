import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/ist.dart';
import '../../../../core/utils/money.dart';
import '../../../../shared/bloc/simple_cubits.dart';
import '../../../../shared/widgets/common.dart';
import '../../../../shared/widgets/fx.dart';
import '../../../../shared/widgets/product_art.dart';
import '../../domain/entities/catalog.dart';
import '../../domain/entities/subscription.dart';
import '../bloc/consumer_bloc.dart';
import '../nav.dart';
import '../labels.dart';
import '../widgets/product_picker.dart';

/// Subscriptions: create, change quantity, skip, pause, cancel, plus one-time add-ons.
class PlanTab extends StatelessWidget {
  const PlanTab({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ConsumerBloc>().state;
    final bloc = context.read<ConsumerBloc>();
    final w = c.window!;
    return ListView(padding: const EdgeInsets.all(16), physics: const AlwaysScrollableScrollPhysics(), children: [
      InfoBanner(text: w.message, kind: BannerKind.info, icon: w.tomorrowLocked ? Icons.lock_clock_rounded : Icons.schedule_rounded),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: FilledButton.icon(onPressed: () => openConsumerSheet(context, const _NewSubscriptionSheet()), icon: const Icon(Icons.add_rounded), label: Text(context.tr('plan.subscribe')))),
        const SizedBox(width: 10),
        Expanded(child: OutlinedButton.icon(onPressed: () => openConsumerSheet(context, const _AddOnSheet()), icon: const Icon(Icons.shopping_bag_outlined), label: Text(context.tr('plan.addOnce')))),
      ]),
      SectionTitle(context.tr('plan.subscriptions')),
      if (c.subscriptions.isEmpty) Card(child: EmptyState(icon: Icons.water_drop_outlined, title: context.tr('plan.empty'), subtitle: context.tr('plan.emptyHint'))),
      for (var i = 0; i < c.subscriptions.length; i++)
        FadeSlide(delayMs: 70 * i, child: Padding(padding: const EdgeInsets.only(bottom: 12), child: _SubscriptionCard(sub: c.subscriptions[i]))),
      if (c.overview!.addons.isNotEmpty) ...[
        SectionTitle(context.tr('plan.addons')),
        for (final a in c.overview!.addons)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                leading: ProductArt(name: a.productName, size: 44),
                title: Text('${a.qty} × ${a.productName}', style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(friendlyDate(a.date)),
                trailing: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => bloc.add(ConsumerAddonRemoved(a.id, successMessage: context.tr('plan.removed')))),
              ),
            ),
          ),
      ],
      const SizedBox(height: 24),
    ]);
  }
}

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({required this.sub});
  final Subscription sub;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ConsumerBloc>();
    final colors = context.colors;
    final w = bloc.state.window!;
    // If tomorrow's order is already locked, "skip" really means the next day we can still change.
    final skipDate = w.earliest;
    final alreadySkipped = sub.skips.contains(skipDate);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            ProductArt(name: sub.productName, size: 60),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(sub.productName, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                Text('${sub.currentQty} × ${sub.unit} · ${frequencyLabel(context, sub)}'),
                if (sub.nextDate != null) Text(context.tr('plan.next', {'date': friendlyDate(sub.nextDate!)}), style: TextStyle(color: colors.muted)),
              ]),
            ),
            Text('${rupees(sub.unitPricePaise)}\n/ ${sub.unit}', textAlign: TextAlign.right, style: TextStyle(color: colors.muted, fontSize: 12)),
          ]),
          if (sub.qty != sub.currentQty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(context.tr('plan.qtyChanges', {'qty': sub.qty, 'date': friendlyDate(w.earliest)}), style: TextStyle(color: colors.muted))),
          for (final d in sub.skips)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(children: [
                Icon(Icons.skip_next_rounded, size: 18, color: colors.muted),
                const SizedBox(width: 6),
                Expanded(child: Text(context.tr('plan.skipping', {'date': friendlyDate(d)}))),
                TextButton(onPressed: () => bloc.add(ConsumerDayUnskipped(sub.id, d, successMessage: context.tr('plan.skipRemoved'))), child: Text(context.tr('common.undo'))),
              ]),
            ),
          for (final p in sub.pauses)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(children: [
                Icon(Icons.pause_circle_outline_rounded, size: 18, color: colors.muted),
                const SizedBox(width: 6),
                Expanded(child: Text(context.tr('plan.paused', {'from': friendlyDate(p.from), 'to': friendlyDate(p.to)}))),
                TextButton(onPressed: () => bloc.add(ConsumerPauseRemoved(sub.id, p.id, successMessage: context.tr('plan.pauseRemoved'))), child: Text(context.tr('plan.resume'))),
              ]),
            ),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 4, children: [
            ActionChip(
              avatar: const Icon(Icons.skip_next_rounded, size: 18),
              label: Text(w.tomorrowLocked ? context.tr('plan.skipDate', {'date': friendlyDate(skipDate)}) : context.tr('plan.skipTomorrow')),
              onPressed: alreadySkipped ? null : () => bloc.add(ConsumerDaySkipped(sub.id, skipDate)),
            ),
            ActionChip(avatar: const Icon(Icons.pause_rounded, size: 18), label: Text(context.tr('plan.pause')), onPressed: () => _pause(context, bloc)),
            ActionChip(avatar: const Icon(Icons.exposure_rounded, size: 18), label: Text(context.tr('plan.quantity')), onPressed: () => _quantity(context, bloc)),
            ActionChip(
              avatar: Icon(Icons.delete_outline_rounded, size: 18, color: colors.danger),
              label: Text(context.tr('common.cancel')),
              onPressed: () async {
                final ok = await confirm(context, title: context.tr('plan.cancelTitle'), body: context.tr('plan.cancelBody', {'date': friendlyDate(w.earliest)}), yes: context.tr('plan.cancelYes'));
                if (ok && context.mounted) bloc.add(ConsumerSubscriptionCancelled(sub.id, successMessage: context.tr('plan.cancelled')));
              },
            ),
          ]),
          if (w.tomorrowLocked) Padding(padding: const EdgeInsets.only(top: 10), child: Text(context.tr('plan.lockedNote'), style: TextStyle(fontSize: 12, color: colors.muted))),
        ]),
      ),
    );
  }

  Future<void> _pause(BuildContext context, ConsumerBloc bloc) async {
    final first = parseDateKey(bloc.state.window!.earliest);
    final range = await showDateRangePicker(context: context, firstDate: first, lastDate: first.add(const Duration(days: 365)), helpText: context.tr('plan.pauseHelp'));
    if (range == null || !context.mounted) return;
    bloc.add(ConsumerPaused(sub.id, formatDateKey(range.start), formatDateKey(range.end)));
  }

  Future<void> _quantity(BuildContext context, ConsumerBloc bloc) async {
    final picked = await showDialog<int>(
      context: context,
      builder: (ctx) => BlocProvider(
        create: (_) => IndexCubit(sub.qty), // just a counter: the quantity being chosen
        child: Builder(
          builder: (ctx) {
            final qty = ctx.watch<IndexCubit>().state;
            return AlertDialog(
              title: Text(context.tr('plan.howMany', {'name': sub.productName})),
              content: Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [QuantityStepper(value: qty, onChanged: ctx.read<IndexCubit>().select)]),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.tr('common.cancel'))),
                FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(96, 44)), onPressed: () => Navigator.pop(ctx, qty), child: Text(context.tr('common.save'))),
              ],
            );
          },
        ),
      ),
    );
    if (picked == null || picked == sub.qty) return;
    bloc.add(ConsumerQuantityChanged(sub.id, picked));
  }
}

/// What is being chosen in the "start a subscription" and "add once" sheets.
class OrderFormState extends Equatable {
  const OrderFormState({this.product, this.qty = 1, this.frequency = Frequency.daily, this.days = const {1, 2, 3, 4, 5}});
  final Product? product;
  final int qty;
  final Frequency frequency;
  final Set<int> days;

  OrderFormState copyWith({Product? product, int? qty, Frequency? frequency, Set<int>? days}) =>
      OrderFormState(product: product ?? this.product, qty: qty ?? this.qty, frequency: frequency ?? this.frequency, days: days ?? this.days);

  @override
  List<Object?> get props => [product?.id, qty, frequency, days];
}

class OrderFormCubit extends Cubit<OrderFormState> {
  OrderFormCubit() : super(const OrderFormState());
  void pick(Product p) => emit(state.copyWith(product: p));
  void setQty(int q) => emit(state.copyWith(qty: q));
  void setFrequency(Frequency f) => emit(state.copyWith(frequency: f));
  void toggleDay(int d, bool on) => emit(state.copyWith(days: on ? {...state.days, d} : ({...state.days}..remove(d))));
}

/// Wraps a sheet: creates its form cubit and closes the sheet after the bloc reports a successful save.
class _SheetScope extends StatelessWidget {
  const _SheetScope({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => OrderFormCubit(),
        child: BlocListener<ConsumerBloc, ConsumerState>(
          listenWhen: (prev, next) => prev.busy && !next.busy && next.notice != null && !next.notice!.isError,
          listener: (context, _) => Navigator.pop(context),
          child: child,
        ),
      );
}

class _NewSubscriptionSheet extends StatelessWidget {
  const _NewSubscriptionSheet();

  @override
  Widget build(BuildContext context) => _SheetScope(child: const _NewSubscriptionBody());
}

class _NewSubscriptionBody extends StatelessWidget {
  const _NewSubscriptionBody();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ConsumerBloc>().state;
    final f = context.watch<OrderFormCubit>().state;
    final form = context.read<OrderFormCubit>();
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(context.tr('plan.startTitle'), style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(c.window!.message, style: TextStyle(color: context.colors.muted)),
          const SizedBox(height: 14),
          ProductPicker(products: c.products, selected: f.product, onChanged: form.pick),
          const SizedBox(height: 14),
          Row(children: [Expanded(child: Text(context.tr('plan.quantity'), style: const TextStyle(fontWeight: FontWeight.w700))), QuantityStepper(value: f.qty, onChanged: form.setQty)]),
          const SizedBox(height: 14),
          SegmentedButton<Frequency>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: Frequency.daily, label: Text(context.tr('freq.daily.short'))),
              ButtonSegment(value: Frequency.alternate, label: Text(context.tr('freq.alternate.short'))),
              ButtonSegment(value: Frequency.weekdays, label: Text(context.tr('freq.pick'))),
            ],
            selected: {f.frequency},
            onSelectionChanged: (v) => form.setFrequency(v.first),
          ),
          if (f.frequency == Frequency.weekdays)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Wrap(spacing: 6, children: [
                for (var d = 0; d < 7; d++) FilterChip(label: Text(context.tr('day.short.$d')), selected: f.days.contains(d), onSelected: (on) => form.toggleDay(d, on)),
              ]),
            ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: c.busy || f.product == null
                ? null
                : () => context.read<ConsumerBloc>().add(ConsumerSubscribed(productId: f.product!.id, qty: f.qty, frequency: f.frequency, weekdays: (f.days.toList()..sort()))),
            child: Text(c.busy ? context.tr('common.saving') : context.tr('plan.startButton')),
          ),
        ]),
      ),
    );
  }
}

class _AddOnSheet extends StatelessWidget {
  const _AddOnSheet();

  @override
  Widget build(BuildContext context) => _SheetScope(child: const _AddOnBody());
}

class _AddOnBody extends StatelessWidget {
  const _AddOnBody();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ConsumerBloc>().state;
    final f = context.watch<OrderFormCubit>().state;
    final form = context.read<OrderFormCubit>();
    final w = c.window!;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(context.tr('plan.addTitle'), style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('${context.tr('plan.addArrives', {'date': friendlyDate(w.earliest)})}${w.tomorrowLocked ? ' ${context.tr('plan.addLocked')}' : ''}', style: TextStyle(color: context.colors.muted)),
          const SizedBox(height: 14),
          ProductPicker(products: c.products, selected: f.product, onChanged: form.pick),
          const SizedBox(height: 14),
          Row(children: [Expanded(child: Text(context.tr('plan.quantity'), style: const TextStyle(fontWeight: FontWeight.w700))), QuantityStepper(value: f.qty, max: 10, onChanged: form.setQty)]),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: c.busy || f.product == null ? null : () => context.read<ConsumerBloc>().add(ConsumerAddonAdded(productId: f.product!.id, qty: f.qty, date: w.earliest)),
            child: Text(c.busy ? context.tr('plan.adding') : context.tr('plan.addButton')),
          ),
        ]),
      ),
    );
  }
}
