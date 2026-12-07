import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../domain/entities/history.dart';
import '../domain/entities/subscription.dart';
import '../domain/entities/wallet.dart';

/// Turns domain values into translated text.

String frequencyLabel(BuildContext context, Subscription s) {
  switch (s.frequency) {
    case Frequency.daily:
      return context.tr('freq.daily');
    case Frequency.alternate:
      return context.tr('freq.alternate');
    case Frequency.weekdays:
      return s.weekdays.map((d) => context.tr('day.short.${d % 7}')).join(', ');
  }
}

String reasonLabel(BuildContext context, String? code, String? fallback) {
  if (code == null) return fallback ?? context.tr('status.notDelivered');
  final key = 'reason.$code';
  final text = context.tr(key);
  return text == key ? (fallback ?? code) : text;
}

String complaintTypeLabel(BuildContext context, ComplaintType t) => context.tr('complaint.type.${t.name}');

IconData txnIcon(TxnType type) {
  switch (type) {
    case TxnType.delivery:
      return Icons.local_shipping_outlined;
    case TxnType.recharge:
      return Icons.add_card_rounded;
    case TxnType.offer:
    case TxnType.bonus:
      return Icons.local_offer_outlined;
    case TxnType.reward:
      return Icons.emoji_events_outlined;
    case TxnType.refund:
      return Icons.undo_rounded;
    default:
      return Icons.swap_horiz_rounded;
  }
}
