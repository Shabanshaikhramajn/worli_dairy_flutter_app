import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/ist.dart';
import '../../../../core/utils/money.dart';
import '../../../../shared/bloc/async_cubit.dart';
import '../../../../shared/widgets/common.dart';
import '../../../../shared/widgets/fx.dart';
import '../../../../shared/widgets/product_art.dart';
import '../../../../shared/widgets/shimmer_box.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/usecases/consumer_usecases.dart';
import '../bloc/consumer_bloc.dart';
import '../labels.dart';
import '../widgets/recharge_sheet.dart';

typedef _Ledger = AsyncCubit<List<WalletTxn>>;

/// The wallet. The ledger lines are loaded by an [AsyncCubit]; whenever the balance changes (a delivery,
/// a recharge, a pull-to-refresh) the lines are reloaded quietly so they always match the balance.
class WalletTab extends StatelessWidget {
  const WalletTab({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<_Ledger>(
        create: (c) {
          final uc = c.read<ConsumerUseCases>();
          return _Ledger(() async => (await uc.getWallet()).transactions)..load();
        },
        child: BlocListener<ConsumerBloc, ConsumerState>(
          listenWhen: (prev, next) => prev.profile?.wallet.balancePaise != next.profile?.wallet.balancePaise,
          listener: (context, state) => context.read<_Ledger>().load(silent: true),
          child: const _WalletBody(),
        ),
      );
}

class _WalletBody extends StatelessWidget {
  const _WalletBody();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ConsumerBloc>().state;
    final w = c.profile!.wallet;
    final ledger = context.watch<_Ledger>().state;
    final txns = ledger.data;
    final error = ledger.status == LoadStatus.error && txns == null ? ledger.error : null;
    final colors = context.colors;
    return ListView(padding: const EdgeInsets.all(16), physics: const AlwaysScrollableScrollPhysics(), children: [
      FadeSlide(
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(gradient: brandGradient(), borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: kBrand.withAlpha(70), blurRadius: 24, offset: const Offset(0, 10))]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.tr('wallet.balance'), style: const TextStyle(color: Colors.white70)),
            CountUpRupees(paise: w.balancePaise, style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: w.balancePaise < 0 ? const Color(0xFFFECACA) : Colors.white)),
            Text(context.tr('wallet.enoughFor', {'count': w.daysCovered}), style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
            Pressable(
              onTap: () => _recharge(context),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: const _AddMoneyLabel(),
              ),
            ),
          ]),
        ),
      ),
      if (w.warning) ...[
        const SizedBox(height: 12),
        InfoBanner(text: w.message ?? context.tr('wallet.lowBalance'), kind: BannerKind.danger),
      ],
      SectionTitle(context.tr('wallet.activity')),
      if (error != null) Text(errorText(context, error)),
      if (txns == null && error == null) const SizedBox(height: 320, child: SkeletonList(count: 4)),
      if (txns != null && txns.isEmpty) Card(child: EmptyState(icon: Icons.account_balance_wallet_outlined, title: context.tr('wallet.empty'), subtitle: context.tr('wallet.emptyHint'))),
      if (txns != null)
        for (var i = 0; i < txns.length; i++)
          FadeSlide(
            delayMs: 40 * (i > 8 ? 8 : i),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: IconTile(icon: txnIcon(txns[i].type), color: txns[i].amountPaise >= 0 ? colors.success : colors.muted, size: 42),
                  title: Text(txns[i].description, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${istDateTime(txns[i].createdAt)} · ${context.tr('wallet.balanceAfter', {'amount': rupees(txns[i].balanceAfterPaise)})}', style: const TextStyle(fontSize: 12)),
                  trailing: Text(signedRupees(txns[i].amountPaise), style: TextStyle(fontWeight: FontWeight.w800, color: txns[i].amountPaise >= 0 ? colors.success : null)),
                ),
              ),
            ),
          ),
      const SizedBox(height: 24),
    ]);
  }

  Future<void> _recharge(BuildContext context) async {
    final bloc = context.read<ConsumerBloc>();
    final profile = bloc.state.profile!;
    final uc = context.read<ConsumerUseCases>();
    final done = await showModalBottomSheet<RechargeResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => RechargeSheet(uc: uc, suggestionPaise: profile.wallet.topupSuggestionPaise, phone: profile.phone, name: profile.name),
    );
    if (done == null) return;
    final text = done.bonusPaise > 0
        ? context.tr('wallet.addedBonus', {'amount': rupees(done.creditedPaise), 'bonus': rupees(done.bonusPaise)})
        : context.tr('wallet.added', {'amount': rupees(done.creditedPaise)});
    if (context.mounted) toast(context, text);
    bloc.add(const ConsumerRefreshed()); // the new balance also reloads the ledger lines above
  }
}

class _AddMoneyLabel extends StatelessWidget {
  const _AddMoneyLabel();

  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.add_circle_rounded, color: kBrand),
        const SizedBox(width: 8),
        Text(context.tr('wallet.addMoney'), style: const TextStyle(color: kBrand, fontWeight: FontWeight.w800, fontSize: 16)),
      ]);
}
