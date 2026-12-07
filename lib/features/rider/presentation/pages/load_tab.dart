import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common.dart';
import '../../../../shared/widgets/fx.dart';
import '../../../../shared/widgets/product_art.dart';
import '../bloc/rider_bloc.dart';

class LoadTab extends StatelessWidget {
  const LoadTab({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<RiderBloc>().state.route?.loadSummary ?? const [];
    return RefreshIndicator(
      onRefresh: context.read<RiderBloc>().reload,
      child: ListView(padding: const EdgeInsets.all(14), children: [
        Text(context.tr('rider.loadIntro'), style: TextStyle(color: context.colors.muted, fontSize: 15)),
        const SizedBox(height: 12),
        if (items.isEmpty) EmptyState(icon: Icons.inventory_2_outlined, title: context.tr('rider.nothingToLoad')),
        for (var i = 0; i < items.length; i++)
          FadeSlide(
            delayMs: 60 * i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: ProductArt(name: items[i].name, size: 48),
                  title: Text(items[i].name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  subtitle: Text(items[i].unit),
                  trailing: Text('× ${items[i].qty}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
