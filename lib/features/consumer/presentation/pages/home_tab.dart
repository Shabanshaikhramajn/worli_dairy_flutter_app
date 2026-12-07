import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/ist.dart';
import '../../../../core/utils/money.dart';
import '../../../../shared/widgets/common.dart';
import '../../../../shared/widgets/fx.dart';
import '../../../../shared/widgets/product_art.dart';
import '../../../../shared/widgets/settings_sheet.dart';
import '../bloc/consumer_bloc.dart';
import '../nav.dart';
import 'calendar_page.dart';
import 'rewards_page.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.onGoTo, required this.onBell});
  final void Function(int tab) onGoTo;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ConsumerBloc>().state;
    final p = c.profile!;
    final w = p.wallet;
    final next = c.subscriptions.where((x) => x.nextDate != null).toList()..sort((a, b) => a.nextDate!.compareTo(b.nextDate!));
    final first = (p.name ?? '').split(' ').first;
    final hour = istHour();
    final greeting = hour < 12 ? 'home.goodMorning' : hour < 17 ? 'home.goodAfternoon' : 'home.goodEvening';
    final top = MediaQuery.of(context).padding.top;
    var i = 0;
    Widget step(Widget child) => FadeSlide(delayMs: 80 * i++, child: child);
    void open(Widget page) => openConsumerPage(context, page);

    return ListView(padding: EdgeInsets.zero, physics: const AlwaysScrollableScrollPhysics(), children: [
      // Coloured header with moving waves, the greeting and a floating bottle; the balance card overlaps its lower edge.
      SizedBox(
        height: top + 262,
        child: Stack(clipBehavior: Clip.none, children: [
          WaveBackground(
            height: top + 190,
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, top + 10, 8, 0),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(context.tr(greeting), style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
                    Text(first.isEmpty ? context.tr('login.title') : first, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                  ]),
                ),
                IconButton(onPressed: () => showSettingsSheet(context), icon: const Icon(Icons.tune_rounded, color: Colors.white)),
                IconButton(
                  onPressed: onBell,
                  icon: Badge(isLabelVisible: p.unreadNotifications > 0, label: Text('${p.unreadNotifications}'), child: const Icon(Icons.notifications_none_rounded, color: Colors.white)),
                ),
              ]),
            ),
          ),
          Positioned(right: 18, top: top + 56, child: const FloatingBottle(size: 92)),
          Positioned(left: 16, right: 16, top: top + 112, child: step(_HeroCard(balancePaise: w.balancePaise, daysCovered: w.daysCovered, streak: p.streak, onAdd: () => onGoTo(2)))),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          step(Row(children: [
            _Quick(icon: Icons.add_card_rounded, colors: const [Color(0xFF3B4FE0), Color(0xFF6F8BFF)], label: context.tr('wallet.addMoney'), onTap: () => onGoTo(2)),
            _Quick(icon: Icons.water_drop_rounded, colors: const [Color(0xFF0EA5C6), Color(0xFF5ADBF2)], label: context.tr('tab.plan'), onTap: () => onGoTo(1)),
            _Quick(icon: Icons.calendar_month_rounded, colors: const [Color(0xFF7C3AED), Color(0xFFB589FF)], label: context.tr('home.qCalendar'), onTap: () => open(const CalendarPage())),
            _Quick(icon: Icons.emoji_events_rounded, colors: const [Color(0xFFF59E0B), Color(0xFFFFD166)], label: context.tr('more.rewards'), onTap: () => open(const RewardsPage())),
          ])),
          const SizedBox(height: 16),
          step(InfoBanner(text: p.window.message, kind: BannerKind.info, icon: p.window.tomorrowLocked ? Icons.lock_clock_rounded : Icons.schedule_rounded)),
          if (w.warning) ...[
            const SizedBox(height: 12),
            step(Pressable(
              onTap: () => onGoTo(2),
              child: InfoBanner(
                text: '${w.message ?? context.tr('wallet.lowBalance')}${w.topupSuggestionPaise > 0 ? ' ${context.tr('wallet.suggested', {'amount': rupees(w.topupSuggestionPaise)})}' : ''}',
                kind: BannerKind.danger,
              ),
            )),
          ],
          step(SectionTitle(context.tr('home.comingUp'))),
          if (next.isEmpty)
            step(Card(child: EmptyState(icon: Icons.water_drop_outlined, title: context.tr('home.noUpcoming'), subtitle: context.tr('home.noUpcomingHint'))))
          else ...[
            step(Pressable(onTap: () => onGoTo(1), child: _NextDeliveryCard(name: next.first.productName, qty: next.first.nextQty ?? 1, unit: next.first.unit, date: next.first.nextDate!))),
            for (final sub in next.skip(1).take(3))
              step(Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Card(
                  child: ListTile(
                    leading: ProductArt(name: sub.productName, size: 46),
                    title: Text('${sub.nextQty} × ${sub.productName}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(friendlyDate(sub.nextDate!)),
                  ),
                ),
              )),
          ],
          if (p.bottlesDue > 0) ...[
            const SizedBox(height: 12),
            step(InfoBanner(text: context.tr('home.bottlesDue', {'count': p.bottlesDue}), kind: BannerKind.info, icon: Icons.recycling_rounded)),
          ],
          if (c.offers.any((o) => o.eligible)) ...[
            step(SectionTitle(context.tr('home.offers'))),
            for (final o in c.offers.where((o) => o.eligible).take(2))
              step(Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _OfferCard(name: o.name, description: o.description, onTap: () => onGoTo(2)),
              )),
          ],
          const SizedBox(height: 24),
        ]),
      ),
    ]);
  }
}

class _Quick extends StatelessWidget {
  const _Quick({required this.icon, required this.colors, required this.label, required this.onTap});
  final IconData icon;
  final List<Color> colors;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Pressable(
          onTap: onTap,
          child: Column(children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: colors.first.withAlpha(80), blurRadius: 14, offset: const Offset(0, 6))],
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 8),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ]),
        ),
      );
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.name, required this.description, required this.onTap});
  final String name;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFB020), Color(0xFFFF7A45)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: const Color(0xFFFF9A3D).withAlpha(70), blurRadius: 16, offset: const Offset(0, 6))],
          ),
          child: Row(children: [
            const Icon(Icons.local_offer_rounded, color: Colors.white, size: 30),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                const SizedBox(height: 2),
                Text(description, style: const TextStyle(color: Colors.white, fontSize: 13)),
              ]),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white),
          ]),
        ),
      );
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.balancePaise, required this.daysCovered, required this.streak, required this.onAdd});
  final int balancePaise;
  final int daysCovered;
  final int streak;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onTap: onAdd,
      child: Container(
        height: 142,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Theme.of(context).brightness == Brightness.dark ? Border.all(color: colors.border) : null,
          boxShadow: [BoxShadow(color: kBrand.withAlpha(60), blurRadius: 26, offset: const Offset(0, 10))],
        ),
        child: Row(children: [
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.tr('wallet.balance'), style: TextStyle(color: colors.muted, fontWeight: FontWeight.w600)),
              CountUpRupees(paise: balancePaise, style: TextStyle(color: balancePaise < 0 ? colors.danger : context.scheme.onSurface, fontSize: 32, fontWeight: FontWeight.w900)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: colors.successSoft, borderRadius: BorderRadius.circular(20)),
                child: Text(context.tr('wallet.covers', {'count': daysCovered}), style: TextStyle(color: colors.success, fontSize: 12, fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: colors.warningSoft, borderRadius: BorderRadius.circular(18)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const FlameIcon(size: 30),
              CountUpInt(value: streak, style: TextStyle(color: colors.warning, fontSize: 22, fontWeight: FontWeight.w900)),
              Text(context.tr('home.dayStreak'), style: TextStyle(color: colors.warning, fontSize: 9, fontWeight: FontWeight.w800)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _NextDeliveryCard extends StatelessWidget {
  const _NextDeliveryCard({required this.name, required this.qty, required this.unit, required this.date});
  final String name;
  final int qty;
  final String unit;
  final String date;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isTomorrow = date == addDays(istToday(), 1);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          ProductArt(name: name, size: 72),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: c.successSoft, borderRadius: BorderRadius.circular(10)),
                child: Text(isTomorrow ? context.tr('home.tomorrowMorning') : friendlyDate(date), style: TextStyle(color: c.success, fontSize: 11, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 8),
              Text('$qty × $name', style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              Text(unit, style: TextStyle(color: c.muted)),
            ]),
          ),
          Icon(Icons.local_shipping_rounded, color: context.scheme.primary),
        ]),
      ),
    );
  }
}
