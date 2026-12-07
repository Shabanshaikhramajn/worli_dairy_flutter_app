import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money.dart';
import '../../../../shared/widgets/common.dart';
import '../../../../shared/widgets/fx.dart';
import '../../../../shared/widgets/product_art.dart';
import '../bloc/consumer_bloc.dart';

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ConsumerBloc>().state.profile!;
    final colors = context.colors;
    // The ring fills toward the next milestone that has not been earned yet.
    final next = p.badges.where((b) => !b.earned).toList();
    final target = next.isEmpty ? (p.badges.isEmpty ? 7 : p.badges.last.days) : next.first.days;
    final progress = target == 0 ? 1.0 : p.streak / target;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('more.rewards'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        FadeSlide(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 26),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: colors.warningSoft),
            child: Column(children: [
              ProgressRing(
                progress: progress,
                size: 176,
                center: Column(mainAxisSize: MainAxisSize.min, children: [
                  const FlameIcon(size: 40),
                  CountUpInt(value: p.streak, style: context.text.displaySmall?.copyWith(fontWeight: FontWeight.w900)),
                  Text(context.tr('rewards.days'), style: TextStyle(color: colors.muted)),
                ]),
              ),
              const SizedBox(height: 14),
              Text(next.isEmpty ? context.tr('rewards.all') : context.tr('rewards.toNext', {'days': next.first.remainingDays, 'amount': rupees(next.first.rewardPaise)}), style: const TextStyle(fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        FadeSlide(delayMs: 150, child: InfoBanner(text: context.tr('rewards.vacation'), kind: BannerKind.info, icon: Icons.beach_access_rounded)),
        SectionTitle(context.tr('rewards.milestones')),
        for (var i = 0; i < p.badges.length; i++)
          FadeSlide(
            delayMs: 200 + 100 * i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: IconTile(icon: p.badges[i].earned ? Icons.emoji_events_rounded : Icons.lock_rounded, color: p.badges[i].earned ? const Color(0xFFF59E0B) : colors.muted, size: 48),
                  title: Text(context.tr('rewards.milestone', {'days': p.badges[i].days, 'label': p.badges[i].label}), style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(p.badges[i].earned ? context.tr('rewards.earned', {'amount': rupees(p.badges[i].rewardPaise)}) : context.tr('rewards.toEarn', {'days': p.badges[i].remainingDays, 'amount': rupees(p.badges[i].rewardPaise)})),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
