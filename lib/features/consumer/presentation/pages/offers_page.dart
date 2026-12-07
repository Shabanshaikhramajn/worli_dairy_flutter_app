import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common.dart';
import '../../../../shared/widgets/product_art.dart';
import '../bloc/consumer_bloc.dart';

class OffersPage extends StatelessWidget {
  const OffersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final offers = context.watch<ConsumerBloc>().state.offers;
    final colors = context.colors;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('more.offers'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(context.tr('offers.intro'), style: TextStyle(color: colors.muted)),
        const SizedBox(height: 14),
        if (offers.isEmpty) EmptyState(icon: Icons.local_offer_outlined, title: context.tr('offers.none'), subtitle: context.tr('offers.noneHint')),
        for (final o in offers)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                leading: IconTile(icon: Icons.local_offer_rounded, color: o.eligible ? colors.warning : colors.muted),
                title: Text(o.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text('${o.description}\n${o.eligible ? context.tr('offers.usesLeft', {'count': o.usesLeft}) : context.tr('offers.notAvailable')}'),
                isThreeLine: true,
              ),
            ),
          ),
      ]),
    );
  }
}
