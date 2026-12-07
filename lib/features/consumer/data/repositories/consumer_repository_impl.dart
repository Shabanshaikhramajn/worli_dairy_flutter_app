import '../../domain/entities/catalog.dart';
import '../../domain/entities/history.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/repositories/consumer_repository.dart';
import '../datasources/consumer_remote_data_source.dart';
import '../mappers/consumer_mappers.dart';

class ConsumerRepositoryImpl implements ConsumerRepository {
  ConsumerRepositoryImpl(this._remote);
  final ConsumerRemoteDataSource _remote;

  List<Map<String, dynamic>> _list(dynamic v) => ((v as List?) ?? const []).cast<Map<String, dynamic>>();

  @override
  Future<ConsumerProfile> getProfile() async => profileFromJson(await _remote.me());

  @override
  Future<void> saveProfile({required String name, required String address, String instructions = '', double? lat, double? lng}) =>
      _remote.saveMe({'name': name, 'address': address, 'instructions': instructions, if (lat != null) 'lat': lat, if (lng != null) 'lng': lng});

  @override
  Future<List<Product>> getProducts() async => _list((await _remote.products())['products']).map(productFromJson).toList();

  @override
  Future<List<Offer>> getOffers() async => _list((await _remote.offers())['offers']).map(offerFromJson).toList();

  @override
  Future<SubscriptionsOverview> getSubscriptions() async => overviewFromJson(await _remote.subscriptions());

  @override
  Future<String> subscribe({required int productId, required int qty, required Frequency frequency, List<int> weekdays = const []}) async {
    final res = await _remote.subscribe({'product_id': productId, 'qty': qty, 'frequency': frequency.name, if (frequency == Frequency.weekdays) 'weekdays': weekdays});
    return res['message'] as String;
  }

  @override
  Future<String> changeQuantity(int id, int qty) async => ((await _remote.changeQuantity(id, qty))['message'] as String?) ?? '';

  @override
  Future<String> skipDay(int id, String date) async => (await _remote.skip(id, date))['message'] as String;

  @override
  Future<void> unskipDay(int id, String date) => _remote.unskip(id, date);

  @override
  Future<String> pause(int id, String from, String to) async => (await _remote.pause(id, from, to))['message'] as String;

  @override
  Future<void> removePause(int id, int pauseId) => _remote.removePause(id, pauseId);

  @override
  Future<void> cancelSubscription(int id) => _remote.cancel(id);

  @override
  Future<String> addOneTime({required int productId, required int qty, String? date}) async =>
      (await _remote.addOneTime({'product_id': productId, 'qty': qty, if (date != null) 'date': date}))['message'] as String;

  @override
  Future<void> removeAddon(int id) => _remote.removeAddon(id);

  @override
  Future<WalletLedger> getWallet() async {
    final j = await _remote.wallet();
    return WalletLedger(status: walletStatusFromJson(j), transactions: _list(j['transactions']).map(txnFromJson).toList());
  }

  @override
  Future<RechargeQuote> quoteRecharge(int amountPaise) async => quoteFromJson(await _remote.quote(amountPaise));

  @override
  Future<RechargeOrder> createRechargeOrder(int amountPaise) async => orderFromJson(await _remote.createOrder(amountPaise));

  @override
  Future<PaymentProof> mockPay(String orderId) async {
    final j = await _remote.mockPay(orderId);
    return PaymentProof(orderId: j['razorpay_order_id'] as String, paymentId: j['razorpay_payment_id'] as String?, signature: j['razorpay_signature'] as String?);
  }

  @override
  Future<RechargeResult> verifyRecharge(PaymentProof proof, int amountPaise) async {
    final j = await _remote.verify({'razorpay_order_id': proof.orderId, 'razorpay_payment_id': proof.paymentId, 'razorpay_signature': proof.signature});
    return RechargeResult(creditedPaise: amountPaise, bonusPaise: (j['bonus_paise'] as num?)?.toInt() ?? 0);
  }

  @override
  Future<List<CalendarDay>> getCalendar(String month) async => _list((await _remote.calendar(month))['days']).map(calendarDayFromJson).toList();

  @override
  Future<Statement> getStatement(String month) async => statementFromJson(await _remote.statement(month));

  @override
  Future<List<AppNotification>> getNotifications() async => _list((await _remote.notifications())['notifications']).map(notificationFromJson).toList();

  @override
  Future<void> markNotificationsRead() => _remote.markNotificationsRead();

  @override
  Future<List<Complaint>> getComplaints() async => _list((await _remote.complaints())['complaints']).map(complaintFromJson).toList();

  @override
  Future<void> submitComplaint({required ComplaintType type, required String note, String? deliveryDate, String? photoBase64}) =>
      _remote.createComplaint({'type': type.name, 'note': note, if (deliveryDate != null) 'delivery_date': deliveryDate, if (photoBase64 != null) 'photo_b64': photoBase64});
}
