import '../../domain/entities/catalog.dart';
import '../../domain/entities/history.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/wallet.dart';

/// JSON (as the server sends it) -> domain entities. All the field names of the API live here and only here.

int _int(dynamic v) => (v as num?)?.toInt() ?? 0;
List<Map<String, dynamic>> _list(dynamic v) => ((v as List?) ?? const []).cast<Map<String, dynamic>>();

Product productFromJson(Map<String, dynamic> j) => Product(
      id: _int(j['id']),
      name: j['name'] as String,
      unit: j['unit'] as String,
      pricePaise: _int(j['price_paise']),
      category: (j['category'] as String?) ?? '',
      returnable: j['returnable'] == true,
    );

Offer offerFromJson(Map<String, dynamic> j) => Offer(
      id: _int(j['id']),
      name: j['name'] as String,
      description: (j['description'] as String?) ?? '',
      eligible: j['eligible'] == true,
      usesLeft: _int(j['uses_left']),
    );

EditWindow editWindowFromJson(Map<String, dynamic> j) => EditWindow(
      today: j['today'] as String,
      tomorrow: j['tomorrow'] as String,
      earliest: j['earliest_editable_date'] as String,
      tomorrowLocked: j['tomorrow_locked'] == true,
      message: j['message'] as String,
    );

WalletStatus walletStatusFromJson(Map<String, dynamic> j) => WalletStatus(
      balancePaise: _int(j['balance_paise']),
      daysCovered: _int(j['days_covered']),
      warning: j['warning'] == true,
      message: j['message'] as String?,
      topupSuggestionPaise: _int(j['topup_suggestion_paise']),
    );

TxnType _txnType(String? t) {
  switch (t) {
    case 'delivery':
      return TxnType.delivery;
    case 'recharge':
      return TxnType.recharge;
    case 'offer':
      return TxnType.offer;
    case 'bonus':
      return TxnType.bonus;
    case 'reward':
      return TxnType.reward;
    case 'refund':
      return TxnType.refund;
    case 'admin_credit':
      return TxnType.adminCredit;
    case 'admin_debit':
      return TxnType.adminDebit;
    default:
      return TxnType.other;
  }
}

WalletTxn txnFromJson(Map<String, dynamic> j) => WalletTxn(
      id: _int(j['id']),
      type: _txnType(j['type'] as String?),
      amountPaise: _int(j['amount_paise']),
      balanceAfterPaise: _int(j['balance_after_paise']),
      description: (j['description'] as String?) ?? '',
      createdAt: _int(j['created_at']),
    );

RewardBadge badgeFromJson(Map<String, dynamic> j) => RewardBadge(
      days: _int(j['days']),
      label: j['label'] as String,
      rewardPaise: _int(j['reward_paise']),
      earned: j['earned'] == true,
      remainingDays: _int(j['remaining_days']),
    );

ConsumerProfile profileFromJson(Map<String, dynamic> j) => ConsumerProfile(
      phone: j['phone'] as String,
      name: j['name'] as String?,
      address: j['address'] as String?,
      instructions: j['instructions'] as String?,
      lat: (j['lat'] as num?)?.toDouble(),
      lng: (j['lng'] as num?)?.toDouble(),
      window: editWindowFromJson(j['edit_window'] as Map<String, dynamic>),
      wallet: walletStatusFromJson(j['wallet'] as Map<String, dynamic>),
      streak: _int(j['streak']),
      badges: _list(j['badges']).map(badgeFromJson).toList(),
      bottlesDue: _int(j['bottles_due']),
      unreadNotifications: _int(j['unread_notifications']),
    );

Frequency _frequency(String? f) => f == 'alternate' ? Frequency.alternate : f == 'weekdays' ? Frequency.weekdays : Frequency.daily;

Subscription subscriptionFromJson(Map<String, dynamic> j) {
  final next = j['next_delivery'] as Map<String, dynamic>?;
  return Subscription(
    id: _int(j['id']),
    productName: j['product_name'] as String,
    unit: j['unit'] as String,
    qty: _int(j['qty']),
    currentQty: _int(j['current_qty']),
    frequency: _frequency(j['frequency'] as String?),
    weekdays: ((j['weekdays'] as List?) ?? const []).map(_int).toList(),
    unitPricePaise: _int(j['unit_price_paise']),
    nextDate: next?['date'] as String?,
    nextQty: next == null ? null : _int(next['qty']),
    skips: _list(j['skips']).map((s) => s['date'] as String).toList(),
    pauses: _list(j['pauses']).map((p) => SubscriptionPause(id: _int(p['id']), from: p['from_date'] as String, to: p['to_date'] as String)).toList(),
  );
}

Addon addonFromJson(Map<String, dynamic> j) =>
    Addon(id: _int(j['id']), date: j['date'] as String, qty: _int(j['qty']), productName: (j['product_name'] as String?) ?? '', unit: (j['unit'] as String?) ?? '');

SubscriptionsOverview overviewFromJson(Map<String, dynamic> j) => SubscriptionsOverview(
      window: editWindowFromJson(j['edit_window'] as Map<String, dynamic>),
      subscriptions: _list(j['subscriptions']).map(subscriptionFromJson).toList(),
      addons: _list(j['addons']).map(addonFromJson).toList(),
    );

RechargeQuote quoteFromJson(Map<String, dynamic> j) => RechargeQuote(
      amountPaise: _int(j['amount_paise']),
      bonusPaise: _int(j['bonus_paise']),
      offerName: j['offer_name'] as String?,
      totalCreditPaise: _int(j['total_credit_paise']),
      otherOffers: _list(j['other_offers'])
          .map((o) => OfferHint(name: o['name'] as String, eligible: o['eligible'] == true, shortfallPaise: (o['shortfall_paise'] as num?)?.toInt()))
          .toList(),
    );

RechargeOrder orderFromJson(Map<String, dynamic> j) => RechargeOrder(
      mode: j['mode'] as String,
      orderId: j['order_id'] as String,
      amountPaise: _int(j['amount_paise']),
      keyId: j['key_id'] as String?,
      bonusPaise: _int(j['bonus_paise']),
    );

DayStatus _dayStatus(String? s) {
  switch (s) {
    case 'delivered':
      return DayStatus.delivered;
    case 'not_delivered':
      return DayStatus.notDelivered;
    case 'scheduled':
      return DayStatus.scheduled;
    case 'skipped':
      return DayStatus.skipped;
    case 'paused':
      return DayStatus.paused;
    default:
      return DayStatus.none;
  }
}

CalendarDay calendarDayFromJson(Map<String, dynamic> j) => CalendarDay(
      date: j['date'] as String,
      status: _dayStatus(j['status'] as String?),
      items: _list(j['items']).map((i) => DayItem(name: i['name'] as String, qty: _int(i['qty']))).toList(),
      reasonCode: j['reason'] as String?,
      reasonLabel: j['reason_label'] as String?,
      amountPaise: _int(j['amount_paise']),
      discountPaise: _int(j['discount_paise']),
    );

Statement statementFromJson(Map<String, dynamic> j) => Statement(
      month: j['month'] as String,
      openingBalancePaise: _int(j['opening_balance_paise']),
      closingBalancePaise: _int(j['closing_balance_paise']),
      rechargedPaise: _int(j['recharged_paise']),
      bonusAndRewardsPaise: _int(j['bonus_and_rewards_paise']),
      offerSavingsPaise: _int(j['offer_savings_paise']),
      refundsPaise: _int(j['refunds_paise']),
      deliveriesPaise: _int(j['deliveries_paise']),
      netSpendPaise: _int(j['net_spend_paise']),
      deliveredDays: _int(j['delivered_days']),
      transactions: _list(j['transactions']).map(txnFromJson).toList(),
    );

AppNotification notificationFromJson(Map<String, dynamic> j) => AppNotification(
      id: _int(j['id']),
      type: (j['type'] as String?) ?? '',
      title: (j['title'] as String?) ?? '',
      body: (j['body'] as String?) ?? '',
      createdAt: _int(j['created_at']),
      read: j['read_at'] != null,
    );

ComplaintType complaintTypeFromString(String? s) => ComplaintType.values.firstWhere((t) => t.name == s, orElse: () => ComplaintType.other);

Complaint complaintFromJson(Map<String, dynamic> j) => Complaint(
      id: _int(j['id']),
      type: complaintTypeFromString(j['type'] as String?),
      note: j['note'] as String?,
      resolved: j['status'] == 'resolved',
      resolutionNote: j['resolution_note'] as String?,
      refundPaise: _int(j['refund_paise']),
    );
