import 'wallet.dart';

enum DayStatus { delivered, notDelivered, scheduled, skipped, paused, none }

class DayItem {
  const DayItem({required this.name, required this.qty});
  final String name;
  final int qty;
}

class CalendarDay {
  const CalendarDay({required this.date, required this.status, required this.items, this.reasonCode, this.reasonLabel, required this.amountPaise, required this.discountPaise});

  final String date;
  final DayStatus status;
  final List<DayItem> items;
  final String? reasonCode; // customer_unavailable | gate_locked | address_not_found | missed_window
  final String? reasonLabel; // English label from the server, a fallback only
  final int amountPaise;
  final int discountPaise;
}

class Statement {
  const Statement({
    required this.month,
    required this.openingBalancePaise,
    required this.closingBalancePaise,
    required this.rechargedPaise,
    required this.bonusAndRewardsPaise,
    required this.offerSavingsPaise,
    required this.refundsPaise,
    required this.deliveriesPaise,
    required this.netSpendPaise,
    required this.deliveredDays,
    required this.transactions,
  });

  final String month;
  final int openingBalancePaise;
  final int closingBalancePaise;
  final int rechargedPaise;
  final int bonusAndRewardsPaise;
  final int offerSavingsPaise;
  final int refundsPaise;
  final int deliveriesPaise;
  final int netSpendPaise;
  final int deliveredDays;
  final List<WalletTxn> transactions;
}

class AppNotification {
  const AppNotification({required this.id, required this.type, required this.title, required this.body, required this.createdAt, required this.read});
  final int id;
  final String type;
  final String title;
  final String body;
  final int createdAt;
  final bool read;
}

enum ComplaintType { spoilt, leaked, missed, other }

class Complaint {
  const Complaint({required this.id, required this.type, this.note, required this.resolved, this.resolutionNote, required this.refundPaise});
  final int id;
  final ComplaintType type;
  final String? note;
  final bool resolved;
  final String? resolutionNote;
  final int refundPaise;
}
