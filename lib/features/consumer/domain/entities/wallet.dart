class WalletStatus {
  const WalletStatus({required this.balancePaise, required this.daysCovered, required this.warning, this.message, required this.topupSuggestionPaise});

  final int balancePaise;
  final int daysCovered;
  final bool warning;
  final String? message;
  final int topupSuggestionPaise;
}

enum TxnType { delivery, recharge, offer, bonus, reward, refund, adminCredit, adminDebit, other }

class WalletTxn {
  const WalletTxn({required this.id, required this.type, required this.amountPaise, required this.balanceAfterPaise, required this.description, required this.createdAt});

  final int id;
  final TxnType type;
  final int amountPaise;
  final int balanceAfterPaise;
  final String description;
  final int createdAt;
}

class WalletLedger {
  const WalletLedger({required this.status, required this.transactions});
  final WalletStatus status;
  final List<WalletTxn> transactions;
}

class RechargeQuote {
  const RechargeQuote({required this.amountPaise, required this.bonusPaise, this.offerName, required this.totalCreditPaise, required this.otherOffers});

  final int amountPaise;
  final int bonusPaise;
  final String? offerName;
  final int totalCreditPaise;
  final List<OfferHint> otherOffers;
}

/// "Add ₹X more to unlock <offer>".
class OfferHint {
  const OfferHint({required this.name, required this.eligible, this.shortfallPaise});
  final String name;
  final bool eligible;
  final int? shortfallPaise;
}

class RechargeOrder {
  const RechargeOrder({required this.mode, required this.orderId, required this.amountPaise, this.keyId, required this.bonusPaise});

  /// "razorpay" or "mock" (when the server has no Razorpay keys).
  final String mode;
  final String orderId;
  final int amountPaise;
  final String? keyId;
  final int bonusPaise;

  bool get isMock => mode != 'razorpay';
}

/// What Razorpay (or the mock gateway) returns after payment. The SERVER verifies the signature.
class PaymentProof {
  const PaymentProof({required this.orderId, required this.paymentId, required this.signature});
  final String orderId;
  final String? paymentId;
  final String? signature;
}

class RechargeResult {
  const RechargeResult({required this.creditedPaise, required this.bonusPaise});
  final int creditedPaise;
  final int bonusPaise;
}
