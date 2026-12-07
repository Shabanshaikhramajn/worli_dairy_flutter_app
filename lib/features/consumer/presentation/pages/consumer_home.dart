import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/bloc/simple_cubits.dart';
import '../../../../shared/widgets/common.dart';
import '../../../../shared/widgets/nav_bar.dart';
import '../../../../shared/widgets/shimmer_box.dart';
import '../bloc/consumer_bloc.dart';
import '../nav.dart';
import 'home_tab.dart';
import 'more_tab.dart';
import 'notifications_page.dart';
import 'plan_tab.dart';
import 'profile_page.dart';
import 'wallet_tab.dart';

/// The customer app shell: four tabs, a notifications bell, and a first-run profile form.
/// The selected tab lives in an [IndexCubit]; messages from saves are shown by one [NoticeListener].
class ConsumerHome extends StatelessWidget {
  const ConsumerHome({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => IndexCubit(),
        child: NoticeListener<ConsumerBloc, ConsumerState>(pick: (s) => s.notice, child: const _Shell()),
      );
}

class _Shell extends StatelessWidget {
  const _Shell();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ConsumerBloc>();
    final c = context.watch<ConsumerBloc>().state;
    if (c.loading) return const Scaffold(body: SafeArea(child: HomeSkeleton()));
    if (c.error != null && c.profile == null) {
      return Scaffold(body: ErrorView(message: errorText(context, c.error!), onRetry: () => bloc.add(const ConsumerRefreshed())));
    }
    // A brand-new customer must give a name and address before anything else.
    if (!c.profile!.isComplete) return const ProfilePage(firstTime: true);

    final tab = context.watch<IndexCubit>().state;
    final tabs = context.read<IndexCubit>();
    final titles = [context.tr('tab.home'), context.tr('tab.plan'), context.tr('tab.wallet'), context.tr('tab.more')];
    final unread = c.profile!.unreadNotifications;
    Future<void> openBell() async {
      await openConsumerPage(context, const NotificationsPage());
      bloc.add(const ConsumerRefreshed());
    }

    return Scaffold(
      // Home draws its own coloured header; the other tabs use a plain app bar.
      appBar: tab == 0
          ? null
          : AppBar(
              title: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: Text(titles[tab], key: ValueKey(tab))),
              actions: [
                IconButton(
                  tooltip: context.tr('notifications.title'),
                  icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.notifications_none_rounded)),
                  onPressed: openBell,
                ),
                const SizedBox(width: 4),
              ],
            ),
      body: RefreshIndicator(
        onRefresh: bloc.reload,
        // Every tab stays alive but fades in when you switch to it.
        child: Stack(children: [
          for (var i = 0; i < 4; i++)
            Positioned.fill(
              child: IgnorePointer(
                ignoring: tab != i,
                child: AnimatedOpacity(
                  opacity: tab == i ? 1 : 0,
                  duration: const Duration(milliseconds: 220),
                  child: [HomeTab(onGoTo: tabs.select, onBell: openBell), const PlanTab(), const WalletTab(), const MoreTab()][i],
                ),
              ),
            ),
        ]),
      ),
      bottomNavigationBar: FloatingNavBar(
        index: tab,
        onChanged: tabs.select,
        items: [
          NavItem(Icons.home_outlined, Icons.home_rounded, titles[0]),
          NavItem(Icons.water_drop_outlined, Icons.water_drop_rounded, titles[1]),
          NavItem(Icons.account_balance_wallet_outlined, Icons.account_balance_wallet_rounded, titles[2]),
          NavItem(Icons.grid_view_outlined, Icons.grid_view_rounded, titles[3]),
        ],
      ),
    );
  }
}
