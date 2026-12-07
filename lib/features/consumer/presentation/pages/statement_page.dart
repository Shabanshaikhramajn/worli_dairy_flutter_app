import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/ist.dart';
import '../../../../core/utils/money.dart';
import '../../../../shared/bloc/simple_cubits.dart';
import '../../../../shared/widgets/common.dart';
import '../../../../shared/widgets/product_art.dart';
import '../../domain/entities/history.dart';
import '../../domain/usecases/consumer_usecases.dart';
import '../labels.dart';

class StatementPage extends StatelessWidget {
  const StatementPage({super.key});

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
    final colors = context.colors;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('more.statement'))),
      body: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          IconButton(onPressed: () => shift(-1), icon: const Icon(Icons.chevron_left_rounded)),
          Text(monthTitle(month), style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          IconButton(onPressed: () => shift(1), icon: const Icon(Icons.chevron_right_rounded)),
        ]),
        Expanded(
          child: AsyncView<Statement>(
            key: ValueKey(key),
            load: () => uc.getStatement(key),
            builder: (context, s) {
              Widget row(String label, int paise, {bool good = false, bool bold = false}) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      Expanded(child: Text(label, style: TextStyle(fontWeight: bold ? FontWeight.w800 : null))),
                      Text(rupees(paise), style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w700, color: good ? colors.success : null)),
                    ]),
                  );
              return ListView(padding: const EdgeInsets.all(16), children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(children: [
                      row(context.tr('statement.opening'), s.openingBalancePaise),
                      row(context.tr('statement.recharged'), s.rechargedPaise),
                      row(context.tr('statement.bonus'), s.bonusAndRewardsPaise, good: true),
                      row(context.tr('statement.refunds'), s.refundsPaise),
                      row(context.tr('statement.deliveries', {'days': s.deliveredDays}), s.deliveriesPaise),
                      row(context.tr('statement.saved'), s.offerSavingsPaise, good: true),
                      const Divider(),
                      row(context.tr('statement.spent'), s.netSpendPaise, bold: true),
                      row(context.tr('statement.closing'), s.closingBalancePaise, bold: true),
                    ]),
                  ),
                ),
                SectionTitle(context.tr('statement.lines')),
                if (s.transactions.isEmpty) EmptyState(icon: Icons.receipt_long_outlined, title: context.tr('statement.empty')),
                for (final t in s.transactions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Card(
                      child: ListTile(
                        dense: true,
                        leading: IconTile(icon: txnIcon(t.type), color: t.amountPaise >= 0 ? colors.success : colors.muted, size: 38),
                        title: Text(t.description),
                        subtitle: Text(istDateTime(t.createdAt)),
                        trailing: Text(signedRupees(t.amountPaise), style: TextStyle(fontWeight: FontWeight.w800, color: t.amountPaise >= 0 ? colors.success : null)),
                      ),
                    ),
                  ),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}
