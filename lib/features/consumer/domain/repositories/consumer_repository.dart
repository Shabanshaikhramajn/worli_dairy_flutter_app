import '../entities/catalog.dart';
import '../entities/history.dart';
import '../entities/profile.dart';
import '../entities/subscription.dart';
import '../entities/wallet.dart';

/// Everything the customer app needs from the outside world. The presentation layer depends on this
/// interface only; the HTTP details live in data/.
abstract class ConsumerRepository {
  Future<ConsumerProfile> getProfile();
  Future<void> saveProfile({required String name, required String address, String instructions = '', double? lat, double? lng});

  Future<List<Product>> getProducts();
  Future<List<Offer>> getOffers();

  Future<SubscriptionsOverview> getSubscriptions();

  /// The next methods return the server's own explanation (e.g. the real start date when the cutoff moved it).
  Future<String> subscribe({required int productId, required int qty, required Frequency frequency, List<int> weekdays = const []});
  Future<String> changeQuantity(int subscriptionId, int qty);
  Future<String> skipDay(int subscriptionId, String date);
  Future<void> unskipDay(int subscriptionId, String date);
  Future<String> pause(int subscriptionId, String from, String to);
  Future<void> removePause(int subscriptionId, int pauseId);
  Future<void> cancelSubscription(int subscriptionId);
  Future<String> addOneTime({required int productId, required int qty, String? date});
  Future<void> removeAddon(int addonId);

  Future<WalletLedger> getWallet();
  Future<RechargeQuote> quoteRecharge(int amountPaise);
  Future<RechargeOrder> createRechargeOrder(int amountPaise);
  Future<PaymentProof> mockPay(String orderId);
  Future<RechargeResult> verifyRecharge(PaymentProof proof, int amountPaise);

  Future<List<CalendarDay>> getCalendar(String month);
  Future<Statement> getStatement(String month);
  Future<List<AppNotification>> getNotifications();
  Future<void> markNotificationsRead();
  Future<List<Complaint>> getComplaints();
  Future<void> submitComplaint({required ComplaintType type, required String note, String? deliveryDate, String? photoBase64});
}

/// Opens the payment screen (Razorpay Checkout). Kept as an interface so the domain never imports a plugin.
abstract class PaymentCheckout {
  Future<PaymentProof> open(RechargeOrder order, {required String phone, String? name});
}
