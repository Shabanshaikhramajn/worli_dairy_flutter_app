import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/widgets/common.dart';
import '../../../../shared/widgets/fx.dart';
import '../../domain/entities/rider_entities.dart';
import '../bloc/rider_bloc.dart';

class LeaderboardTab extends StatelessWidget {
  const LeaderboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final uc = context.read<RiderBloc>().uc;
    return AsyncView<Leaderboard>(
      load: uc.getLeaderboard.call,
      builder: (context, board) => ListView(padding: const EdgeInsets.all(14), children: [
        if (board.me != null)
          FadeSlide(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  const FlameIcon(size: 32),
                  const SizedBox(width: 12),
                  Expanded(child: Text(context.tr('rider.myStreak', {'days': board.me!.streak}), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
                ]),
              ),
            ),
          ),
        const SizedBox(height: 12),
        for (var i = 0; i < board.riders.length; i++)
          FadeSlide(
            delayMs: 60 * i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${i + 1}')),
                  title: Text(board.riders[i].name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(context.tr('rider.earlyDays', {'early': board.riders[i].earlyDays, 'window': board.riders[i].windowDays})),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [const FlameIcon(size: 20), const SizedBox(width: 4), Text('${board.riders[i].streak}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))]),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
