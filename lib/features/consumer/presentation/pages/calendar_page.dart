import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/ist.dart';
import '../../../../core/utils/money.dart';
import '../../../../shared/bloc/simple_cubits.dart';
import '../../../../shared/widgets/common.dart';
import '../../../../shared/widgets/fx.dart';
import '../../domain/entities/history.dart';
import '../../domain/usecases/consumer_usecases.dart';
import '../labels.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) {
          final t = parseDateKey(istToday());
          return MonthCubit(DateTime.utc(t.year, t.month, 1));
        },
        child: const _Body(),
      );
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    final month = context.watch<MonthCubit>().state;
    final shift = context.read<MonthCubit>().shift;
    final key = monthKey(month);
    final uc = context.read<ConsumerUseCases>();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('more.calendar'))),
      body: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          IconButton(onPressed: () => shift(-1), icon: const Icon(Icons.chevron_left_rounded)),
          Text(monthTitle(month), style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          IconButton(onPressed: () => shift(1), icon: const Icon(Icons.chevron_right_rounded)),
        ]),
        Expanded(
          child: AsyncView<List<CalendarDay>>(
            key: ValueKey(key),
            load: () => uc.getCalendar(key),
            builder: (context, days) => ListView(padding: const EdgeInsets.all(16), children: [
              Wrap(spacing: 14, runSpacing: 6, children: [
                _Legend(DayStatus.delivered, context.tr('status.delivered')),
                _Legend(DayStatus.notDelivered, context.tr('status.notDelivered')),
                _Legend(DayStatus.scheduled, context.tr('status.scheduled')),
                _Legend(DayStatus.skipped, context.tr('status.skippedPaused')),
              ]),
              const SizedBox(height: 14),
              _MonthGrid(month: month, days: days),
              const SizedBox(height: 16),
              for (final d in days.where((d) => d.status != DayStatus.none)) FadeSlide(dy: 12, child: Padding(padding: const EdgeInsets.only(bottom: 8), child: _DayTile(day: d))),
            ]),
          ),
        ),
      ]),
    );
  }
}

Color statusColor(BuildContext context, DayStatus s) {
  final c = context.colors;
  switch (s) {
    case DayStatus.delivered:
      return c.success;
    case DayStatus.notDelivered:
      return c.danger;
    case DayStatus.scheduled:
      return c.info;
    case DayStatus.skipped:
    case DayStatus.paused:
      return c.muted;
    case DayStatus.none:
      return Colors.transparent;
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.status, this.label);
  final DayStatus status;
  final String label;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: statusColor(context, status), shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 12)),
      ]);
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.month, required this.days});
  final DateTime month;
  final List<CalendarDay> days;

  @override
  Widget build(BuildContext context) {
    final byDay = {for (final d in days) int.parse(d.date.substring(8)): d.status};
    final lead = month.weekday % 7; // Sunday-first grid
    final count = DateTime.utc(month.year, month.month + 1, 0).day;
    final muted = context.colors.muted;
    final cells = <Widget>[
      for (var d = 0; d < 7; d++) Center(child: Text(context.tr('day.letter.$d'), style: TextStyle(color: muted, fontWeight: FontWeight.w700))),
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (var d = 1; d <= count; d++) _cell(context, d, byDay[d] ?? DayStatus.none),
    ];
    return GridView.count(crossAxisCount: 7, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: cells);
  }

  Widget _cell(BuildContext context, int d, DayStatus s) {
    final has = s != DayStatus.none;
    final color = statusColor(context, s);
    return Container(
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: has ? color.withAlpha(34) : Colors.transparent,
        border: Border.all(color: has ? color : context.colors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(child: Text('$d', style: TextStyle(fontWeight: has ? FontWeight.w800 : FontWeight.w500))),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({required this.day});
  final CalendarDay day;

  @override
  Widget build(BuildContext context) {
    final label = switch (day.status) {
      DayStatus.delivered => context.tr('status.delivered'),
      DayStatus.notDelivered => reasonLabel(context, day.reasonCode, day.reasonLabel),
      DayStatus.scheduled => context.tr('status.scheduled'),
      DayStatus.skipped => context.tr('status.skipped'),
      DayStatus.paused => context.tr('status.paused'),
      DayStatus.none => '',
    };
    final text = day.items.map((i) => '${i.qty} × ${i.name}').join(', ');
    return Card(
      child: ListTile(
        leading: Icon(Icons.circle, color: statusColor(context, day.status), size: 14),
        title: Text('${friendlyDate(day.date)} · $label', style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: text.isEmpty ? null : Text(text),
        trailing: day.status == DayStatus.delivered ? Text(rupees(day.amountPaise), style: const TextStyle(fontWeight: FontWeight.w800)) : null,
      ),
    );
  }
}
