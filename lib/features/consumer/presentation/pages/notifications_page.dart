import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/ist.dart';
import '../../../../shared/widgets/common.dart';
import '../../../../shared/widgets/product_art.dart';
import '../../domain/entities/history.dart';
import '../../domain/usecases/consumer_usecases.dart';

/// Opening this screen also marks everything read.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uc = context.read<ConsumerUseCases>();
    final colors = context.colors;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('notifications.title'))),
      body: AsyncView<List<AppNotification>>(
        load: uc.getNotifications.call,
        builder: (context, list) {
          if (list.isEmpty) return Center(child: EmptyState(icon: Icons.notifications_none_rounded, title: context.tr('notifications.empty'), subtitle: context.tr('notifications.emptyHint')));
          return ListView(padding: const EdgeInsets.all(16), children: [
            for (final n in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: IconTile(
                      icon: n.type == 'delivered' ? Icons.check_circle_rounded : n.type == 'not_delivered' ? Icons.cancel_rounded : Icons.notifications_rounded,
                      color: n.type == 'delivered' ? colors.success : n.type == 'not_delivered' ? colors.danger : colors.info,
                    ),
                    title: Text(n.title, style: TextStyle(fontWeight: n.read ? FontWeight.w600 : FontWeight.w900)),
                    subtitle: Text('${n.body}\n${istDateTime(n.createdAt)}'),
                    isThreeLine: true,
                  ),
                ),
              ),
          ]);
        },
      ),
    );
  }
}
