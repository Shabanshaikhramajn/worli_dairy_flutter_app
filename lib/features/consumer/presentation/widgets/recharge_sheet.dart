import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money.dart';
import '../../../../shared/widgets/common.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/usecases/consumer_usecases.dart';
import 'recharge_cubit.dart';

/// Shows exactly what the customer will get, including any offer bonus, BEFORE they pay.
/// Quote / paying state is in [RechargeCubit]; the widget only owns the amount text field's controller.
class RechargeSheet extends StatelessWidget {
  const RechargeSheet({super.key, required this.uc, required this.suggestionPaise, required this.phone, this.name});
  final ConsumerUseCases uc;
  final int suggestionPaise;
  final String phone;
  final String? name;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => RechargeCubit(uc, phone: phone, name: name, suggestionPaise: suggestionPaise),
        child: BlocListener<RechargeCubit, RechargeState>(
          listenWhen: (prev, next) => next.result != null && prev.result == null,
          listener: (context, state) => Navigator.pop(context, state.result),
          child: const _RechargeForm(),
        ),
      );
}

class _RechargeForm extends StatefulWidget {
  const _RechargeForm();

  @override
  State<_RechargeForm> createState() => _RechargeFormState();
}

class _RechargeFormState extends State<_RechargeForm> {
  late final TextEditingController _controller = TextEditingController(text: context.read<RechargeCubit>().state.amount);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final cubit = context.read<RechargeCubit>();
    final st = context.watch<RechargeCubit>().state;
    final q = st.quote;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(context.tr('wallet.addMoney'), style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Wrap(spacing: 8, children: [
            for (final amt in [200, 500, 1000, 2000])
              ChoiceChip(
                label: Text('₹$amt'),
                selected: st.amount == '$amt',
                onSelected: (_) {
                  _controller.text = '$amt';
                  cubit.setAmount('$amt');
                },
              ),
          ]),
          const SizedBox(height: 14),
          TextField(controller: _controller, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: context.tr('wallet.amount'), prefixText: '₹ '), onChanged: cubit.setAmount),
          const SizedBox(height: 14),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            child: q == null
                ? const SizedBox(width: double.infinity)
                : Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [Expanded(child: Text(context.tr('wallet.youPay'))), Text(rupees(q.amountPaise), style: const TextStyle(fontWeight: FontWeight.w700))]),
                        if (q.bonusPaise > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Row(children: [
                              Expanded(child: Text(context.tr('wallet.bonus', {'offer': q.offerName ?? ''}), style: TextStyle(color: colors.success, fontWeight: FontWeight.w600))),
                              Text('+${rupees(q.bonusPaise)}', style: TextStyle(color: colors.success, fontWeight: FontWeight.w800)),
                            ]),
                          ),
                        const Divider(),
                        Row(children: [Expanded(child: Text(context.tr('wallet.addedToWallet'), style: const TextStyle(fontWeight: FontWeight.w700))), Text(rupees(q.totalCreditPaise), style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w900))]),
                        for (final o in q.otherOffers.where((o) => !o.eligible && o.shortfallPaise != null))
                          Padding(padding: const EdgeInsets.only(top: 8), child: Text(context.tr('wallet.unlock', {'amount': rupees(o.shortfallPaise!), 'offer': o.name}), style: TextStyle(fontSize: 12, color: colors.muted))),
                      ]),
                    ),
                  ),
          ),
          if (st.error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(errorText(context, st.error!), style: TextStyle(color: colors.danger, fontWeight: FontWeight.w600))),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: st.busy || st.paise == null ? null : cubit.pay,
            child: Text(st.busy ? context.tr('wallet.processing') : st.paise == null ? context.tr('wallet.enterAmount') : context.tr('wallet.pay', {'amount': rupees(st.paise!)})),
          ),
        ]),
      ),
    );
  }
}
