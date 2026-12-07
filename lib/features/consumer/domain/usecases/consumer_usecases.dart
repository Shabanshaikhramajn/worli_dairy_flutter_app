import '../entities/catalog.dart';
import '../entities/history.dart';
import '../entities/profile.dart';
import '../entities/subscription.dart';
import '../entities/wallet.dart';
import '../repositories/consumer_repository.dart';

/// One small class per thing a customer can do. Controllers call these; they call the repository.
/// Business rules (cutoff, charges, offers) stay on the server; use cases only coordinate.

class GetProfile {
  GetProfile(this._r);
  final ConsumerRepository _r;
  Future<ConsumerProfile> call() => _r.getProfile();
}

class SaveProfile {
  SaveProfile(this._r);
  final ConsumerRepository _r;
  Future<void> call({required String name, required String address, String instructions = '', double? lat, double? lng}) =>
      _r.saveProfile(name: name, address: address, instructions: instructions, lat: lat, lng: lng);
}

class GetProducts {
  GetProducts(this._r);
  final ConsumerRepository _r;
  Future<List<Product>> call() => _r.getProducts();
}

class GetOffers {
  GetOffers(this._r);
  final ConsumerRepository _r;
  Future<List<Offer>> call() => _r.getOffers();
}

class GetSubscriptions {
  GetSubscriptions(this._r);
  final ConsumerRepository _r;
  Future<SubscriptionsOverview> call() => _r.getSubscriptions();
}

class Subscribe {
  Subscribe(this._r);
  final ConsumerRepository _r;
  Future<String> call({required int productId, required int qty, required Frequency frequency, List<int> weekdays = const []}) =>
      _r.subscribe(productId: productId, qty: qty, frequency: frequency, weekdays: weekdays);
}

class ChangeQuantity {
  ChangeQuantity(this._r);
  final ConsumerRepository _r;
  Future<String> call(int subscriptionId, int qty) => _r.changeQuantity(subscriptionId, qty);
}

class SkipDay {
  SkipDay(this._r);
  final ConsumerRepository _r;
  Future<String> call(int subscriptionId, String date) => _r.skipDay(subscriptionId, date);
}

class UnskipDay {
  UnskipDay(this._r);
  final ConsumerRepository _r;
  Future<void> call(int subscriptionId, String date) => _r.unskipDay(subscriptionId, date);
}

class PauseSubscription {
  PauseSubscription(this._r);
  final ConsumerRepository _r;
  Future<String> call(int subscriptionId, String from, String to) => _r.pause(subscriptionId, from, to);
}

class RemovePause {
  RemovePause(this._r);
  final ConsumerRepository _r;
  Future<void> call(int subscriptionId, int pauseId) => _r.removePause(subscriptionId, pauseId);
}

class CancelSubscription {
  CancelSubscription(this._r);
  final ConsumerRepository _r;
  Future<void> call(int subscriptionId) => _r.cancelSubscription(subscriptionId);
}

class AddOneTime {
  AddOneTime(this._r);
  final ConsumerRepository _r;
  Future<String> call({required int productId, required int qty, String? date}) => _r.addOneTime(productId: productId, qty: qty, date: date);
}

class RemoveAddon {
  RemoveAddon(this._r);
  final ConsumerRepository _r;
  Future<void> call(int addonId) => _r.removeAddon(addonId);
}

class GetWallet {
  GetWallet(this._r);
  final ConsumerRepository _r;
  Future<WalletLedger> call() => _r.getWallet();
}

/// Shows the customer exactly what they will receive, including any bonus, BEFORE they pay.
class QuoteRecharge {
  QuoteRecharge(this._r);
  final ConsumerRepository _r;
  Future<RechargeQuote> call(int amountPaise) => _r.quoteRecharge(amountPaise);
}

/// The recharge flow: the server creates the order, we collect payment, the server verifies and credits.
/// Nothing here credits money itself.
class RechargeWallet {
  RechargeWallet(this._r, this._checkout);
  final ConsumerRepository _r;
  final PaymentCheckout _checkout;

  Future<RechargeResult> call({required int amountPaise, required String phone, String? name}) async {
    final order = await _r.createRechargeOrder(amountPaise);
    final proof = order.isMock ? await _r.mockPay(order.orderId) : await _checkout.open(order, phone: phone, name: name);
    return _r.verifyRecharge(proof, amountPaise);
  }
}

class GetCalendar {
  GetCalendar(this._r);
  final ConsumerRepository _r;
  Future<List<CalendarDay>> call(String month) => _r.getCalendar(month);
}

class GetStatement {
  GetStatement(this._r);
  final ConsumerRepository _r;
  Future<Statement> call(String month) => _r.getStatement(month);
}

/// Opening the notifications screen also marks everything read.
class GetNotifications {
  GetNotifications(this._r);
  final ConsumerRepository _r;
  Future<List<AppNotification>> call() async {
    final list = await _r.getNotifications();
    await _r.markNotificationsRead();
    return list;
  }
}

class GetComplaints {
  GetComplaints(this._r);
  final ConsumerRepository _r;
  Future<List<Complaint>> call() => _r.getComplaints();
}

class SubmitComplaint {
  SubmitComplaint(this._r);
  final ConsumerRepository _r;
  Future<void> call({required ComplaintType type, required String note, String? deliveryDate, String? photoBase64}) =>
      _r.submitComplaint(type: type, note: note, deliveryDate: deliveryDate, photoBase64: photoBase64);
}

/// All customer use cases in one bundle, so screens can ask for just the one they need.
class ConsumerUseCases {
  ConsumerUseCases(ConsumerRepository r, PaymentCheckout checkout)
      : getProfile = GetProfile(r),
        saveProfile = SaveProfile(r),
        getProducts = GetProducts(r),
        getOffers = GetOffers(r),
        getSubscriptions = GetSubscriptions(r),
        subscribe = Subscribe(r),
        changeQuantity = ChangeQuantity(r),
        skipDay = SkipDay(r),
        unskipDay = UnskipDay(r),
        pause = PauseSubscription(r),
        removePause = RemovePause(r),
        cancelSubscription = CancelSubscription(r),
        addOneTime = AddOneTime(r),
        removeAddon = RemoveAddon(r),
        getWallet = GetWallet(r),
        quoteRecharge = QuoteRecharge(r),
        rechargeWallet = RechargeWallet(r, checkout),
        getCalendar = GetCalendar(r),
        getStatement = GetStatement(r),
        getNotifications = GetNotifications(r),
        getComplaints = GetComplaints(r),
        submitComplaint = SubmitComplaint(r);

  final GetProfile getProfile;
  final SaveProfile saveProfile;
  final GetProducts getProducts;
  final GetOffers getOffers;
  final GetSubscriptions getSubscriptions;
  final Subscribe subscribe;
  final ChangeQuantity changeQuantity;
  final SkipDay skipDay;
  final UnskipDay unskipDay;
  final PauseSubscription pause;
  final RemovePause removePause;
  final CancelSubscription cancelSubscription;
  final AddOneTime addOneTime;
  final RemoveAddon removeAddon;
  final GetWallet getWallet;
  final QuoteRecharge quoteRecharge;
  final RechargeWallet rechargeWallet;
  final GetCalendar getCalendar;
  final GetStatement getStatement;
  final GetNotifications getNotifications;
  final GetComplaints getComplaints;
  final SubmitComplaint submitComplaint;
}
