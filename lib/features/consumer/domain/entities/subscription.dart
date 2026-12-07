/// Tells the customer which date their next change will really apply from (the 8 PM cutoff rule).
class EditWindow {
  const EditWindow({required this.today, required this.tomorrow, required this.earliest, required this.tomorrowLocked, required this.message});

  final String today;
  final String tomorrow;
  final String earliest;
  final bool tomorrowLocked;

  /// English explanation written by the server.
  final String message;
}

class SubscriptionPause {
  const SubscriptionPause({required this.id, required this.from, required this.to});
  final int id;
  final String from;
  final String to;
}

enum Frequency { daily, alternate, weekdays }

class Subscription {
  const Subscription({
    required this.id,
    required this.productName,
    required this.unit,
    required this.qty,
    required this.currentQty,
    required this.frequency,
    required this.weekdays,
    required this.unitPricePaise,
    this.nextDate,
    this.nextQty,
    required this.skips,
    required this.pauses,
  });

  final int id;
  final String productName;
  final String unit;
  final int qty;
  final int currentQty;
  final Frequency frequency;
  final List<int> weekdays; // 0 = Sunday … 6 = Saturday
  final int unitPricePaise;
  final String? nextDate;
  final int? nextQty;
  final List<String> skips;
  final List<SubscriptionPause> pauses;
}

class Addon {
  const Addon({required this.id, required this.date, required this.qty, required this.productName, required this.unit});
  final int id;
  final String date;
  final int qty;
  final String productName;
  final String unit;
}

class SubscriptionsOverview {
  const SubscriptionsOverview({required this.window, required this.subscriptions, required this.addons});
  final EditWindow window;
  final List<Subscription> subscriptions;
  final List<Addon> addons;
}
