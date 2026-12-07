import 'dart:async';

import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/repositories/consumer_repository.dart';

/// Opens Razorpay Checkout and returns what it gives back. It never credits anything: the server
/// verifies the signature and credits the wallet (see RechargeWallet).
class RazorpayCheckout implements PaymentCheckout {
  @override
  Future<PaymentProof> open(RechargeOrder order, {required String phone, String? name}) {
    final completer = Completer<PaymentProof>();
    final razorpay = Razorpay();

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse r) {
      razorpay.clear();
      completer.complete(PaymentProof(orderId: r.orderId ?? order.orderId, paymentId: r.paymentId, signature: r.signature));
    });
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
      razorpay.clear();
      completer.completeError(AppException(0, 'PAYMENT_FAILED', r.message ?? 'Payment was not completed.'));
    });
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse r) {});

    razorpay.open({
      'key': order.keyId,
      'order_id': order.orderId,
      'amount': order.amountPaise,
      'currency': 'INR',
      'name': 'Dairy Delivery',
      'description': 'Wallet recharge',
      'prefill': {'contact': phone, if (name != null) 'name': name},
    });
    return completer.future;
  }
}
