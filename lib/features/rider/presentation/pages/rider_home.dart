import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/common.dart';
import '../../../../shared/widgets/settings_sheet.dart';
import '../../../../shared/bloc/simple_cubits.dart';
import '../../../auth/presentation/session_bloc.dart';
import '../bloc/rider_bloc.dart';
import 'leaderboard_tab.dart';
import 'load_tab.dart';
import 'route_tab.dart';

class RiderHome extends StatelessWidget {
  const RiderHome({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(create: (_) => IndexCubit(), child: const _RiderShell());
}

class _RiderShell extends StatelessWidget {
  const _RiderShell();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RiderBloc>();
    final rider = context.watch<RiderBloc>().state;
    final tab = context.watch<IndexCubit>().state;
    final locale = Localizations.localeOf(context);
    final colors = AppColors.dark;
    final titles = [context.tr('rider.route'), context.tr('rider.load'), context.tr('rider.board')];
    return Theme(
      data: buildRiderTheme(locale),
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(titles[tab]),
            actions: [
              _SyncChip(rider: rider, onSync: () => bloc.add(const RiderSyncRequested())),
              IconButton(tooltip: context.tr('settings.title'), icon: const Icon(Icons.translate_rounded), onPressed: () => showSettingsSheet(context)),
              IconButton(
                tooltip: context.tr('more.signOut'),
                icon: const Icon(Icons.logout_rounded),
                onPressed: () async {
                  if (rider.queue.isNotEmpty) {
                    final ok = await confirm(context, title: context.tr('more.signOutTitle'), body: context.tr('rider.signOutQueued', {'count': rider.queue.length}), yes: context.tr('more.signOut'));
                    if (!ok) return;
                  }
                  if (context.mounted) context.read<SessionBloc>().add(const SessionSignedOut());
                },
              ),
            ],
          ),
          body: Column(children: [
            if (rider.offline) _Banner(text: context.tr('rider.offline'), color: colors.warningSoft, fg: colors.warning, icon: Icons.signal_wifi_off_rounded),
            if (rider.notices.isNotEmpty) _Banner(text: rider.notices.join('\n'), color: colors.dangerSoft, fg: colors.danger, icon: Icons.error_outline_rounded, onClose: () => bloc.add(const RiderNoticesCleared())),
            Expanded(child: const [RouteTab(), LoadTab(), LeaderboardTab()][tab]),
          ]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: context.read<IndexCubit>().select,
            destinations: [
              NavigationDestination(icon: const Icon(Icons.route_outlined), selectedIcon: const Icon(Icons.route_rounded), label: titles[0]),
              NavigationDestination(icon: const Icon(Icons.inventory_2_outlined), selectedIcon: const Icon(Icons.inventory_2_rounded), label: titles[1]),
              NavigationDestination(icon: const Icon(Icons.emoji_events_outlined), selectedIcon: const Icon(Icons.emoji_events_rounded), label: titles[2]),
            ],
          ),
        ),
      ),
    );
  }
}

class _SyncChip extends StatelessWidget {
  const _SyncChip({required this.rider, required this.onSync});
  final RiderState rider;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final n = rider.queue.length;
    if (rider.syncing) return const Padding(padding: EdgeInsets.all(16), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)));
    if (n == 0) return Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.cloud_done_rounded, color: AppColors.dark.success));
    return ActionChip(avatar: const Icon(Icons.cloud_upload_outlined, size: 18), label: Text(context.tr('rider.waiting', {'count': n})), onPressed: onSync);
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, required this.color, required this.fg, required this.icon, this.onClose});
  final String text;
  final Color color;
  final Color fg;
  final IconData icon;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        color: color,
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(children: [
          Icon(icon, color: fg, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.w600))),
          if (onClose != null) IconButton(icon: Icon(Icons.close_rounded, color: fg), onPressed: onClose),
        ]),
      );
}
