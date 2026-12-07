import '../../../../core/network/api_client.dart';

/// Raw HTTP calls for the customer endpoints. Returns JSON; the mappers turn it into entities.
class ConsumerRemoteDataSource {
  ConsumerRemoteDataSource(this._api);
  final ApiClient _api;

  Future<Map<String, dynamic>> _map(Future<dynamic> f) async => await f as Map<String, dynamic>;

  Future<Map<String, dynamic>> me() => _map(_api.get('/consumer/me'));
  Future<void> saveMe(Map<String, dynamic> body) => _api.put('/consumer/me', body: body);
  Future<Map<String, dynamic>> products() => _map(_api.get('/consumer/products'));
  Future<Map<String, dynamic>> offers() => _map(_api.get('/consumer/offers'));
  Future<Map<String, dynamic>> subscriptions() => _map(_api.get('/consumer/subscriptions'));

  Future<Map<String, dynamic>> subscribe(Map<String, dynamic> body) => _map(_api.post('/consumer/subscriptions', body: body));
  Future<Map<String, dynamic>> changeQuantity(int id, int qty) => _map(_api.patch('/consumer/subscriptions/$id/quantity', body: {'qty': qty}));
  Future<Map<String, dynamic>> skip(int id, String date) => _map(_api.post('/consumer/subscriptions/$id/skip', body: {'date': date}));
  Future<void> unskip(int id, String date) => _api.delete('/consumer/subscriptions/$id/skip/$date');
  Future<Map<String, dynamic>> pause(int id, String from, String to) => _map(_api.post('/consumer/subscriptions/$id/pause', body: {'from': from, 'to': to}));
  Future<void> removePause(int id, int pauseId) => _api.delete('/consumer/subscriptions/$id/pause/$pauseId');
  Future<void> cancel(int id) => _api.delete('/consumer/subscriptions/$id');
  Future<Map<String, dynamic>> addOneTime(Map<String, dynamic> body) => _map(_api.post('/consumer/addons', body: body));
  Future<void> removeAddon(int id) => _api.delete('/consumer/addons/$id');

  Future<Map<String, dynamic>> wallet() => _map(_api.get('/consumer/wallet'));
  Future<Map<String, dynamic>> quote(int amountPaise) => _map(_api.post('/consumer/wallet/recharge/quote', body: {'amount_paise': amountPaise}));
  Future<Map<String, dynamic>> createOrder(int amountPaise) => _map(_api.post('/consumer/wallet/recharge/order', body: {'amount_paise': amountPaise}));
  Future<Map<String, dynamic>> mockPay(String orderId) => _map(_api.post('/consumer/wallet/recharge/mock-pay', body: {'razorpay_order_id': orderId}));
  Future<Map<String, dynamic>> verify(Map<String, dynamic> body) => _map(_api.post('/consumer/wallet/recharge/verify', body: body));

  Future<Map<String, dynamic>> calendar(String month) => _map(_api.get('/consumer/calendar', query: {'month': month}));
  Future<Map<String, dynamic>> statement(String month) => _map(_api.get('/consumer/statement', query: {'month': month}));
  Future<Map<String, dynamic>> notifications() => _map(_api.get('/consumer/notifications'));
  Future<void> markNotificationsRead() => _api.post('/consumer/notifications/read');
  Future<Map<String, dynamic>> complaints() => _map(_api.get('/consumer/complaints'));
  Future<void> createComplaint(Map<String, dynamic> body) => _api.post('/consumer/complaints', body: body);
}
