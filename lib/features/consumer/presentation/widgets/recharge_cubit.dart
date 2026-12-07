import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/wallet.dart';
import '../../domain/usecases/consumer_usecases.dart';

class RechargeState extends Equatable {
  const RechargeState({this.amount = '', this.quote, this.error, this.busy = false, this.result});
  final String amount; // what is typed, in rupees
  final RechargeQuote? quote;
  final Object? error;
  final bool busy;
  final RechargeResult? result; // set once the payment worked

  /// The typed amount in paise, or null when it is empty or not a positive number.
  int? get paise {
    final value = int.tryParse(amount.trim());
    return value == null || value <= 0 ? null : value * 100;
  }

  RechargeState copyWith({String? amount, RechargeQuote? quote, bool clearQuote = false, Object? error, bool clearError = false, bool? busy, RechargeResult? result}) => RechargeState(
        amount: amount ?? this.amount,
        quote: clearQuote ? null : (quote ?? this.quote),
        error: clearError ? null : (error ?? this.error),
        busy: busy ?? this.busy,
        result: result ?? this.result,
      );

  @override
  List<Object?> get props => [amount, quote, error, busy, result];
}

/// The "Add money" sheet: asks the server what an amount will really give (bonus included) before paying.
class RechargeCubit extends Cubit<RechargeState> {
  RechargeCubit(this._uc, {required this.phone, this.name, int suggestionPaise = 0}) : super(const RechargeState()) {
    if (suggestionPaise >= 10000) setAmount('${(suggestionPaise / 100).ceil()}');
  }

  final ConsumerUseCases _uc;
  final String phone;
  final String? name;
  int _seq = 0; // ignores a slow answer that arrives after a newer question

  Future<void> setAmount(String amount) async {
    emit(state.copyWith(amount: amount));
    final paise = state.paise;
    final seq = ++_seq;
    if (paise == null) {
      emit(state.copyWith(clearQuote: true));
      return;
    }
    try {
      final q = await _uc.quoteRecharge(paise);
      if (!isClosed && seq == _seq) emit(state.copyWith(quote: q, clearError: true));
    } catch (e) {
      if (!isClosed && seq == _seq) emit(state.copyWith(clearQuote: true, error: e));
    }
  }

  Future<void> pay() async {
    final paise = state.paise;
    if (paise == null) return;
    emit(state.copyWith(busy: true, clearError: true));
    try {
      final result = await _uc.rechargeWallet(amountPaise: paise, phone: phone, name: name);
      emit(state.copyWith(busy: false, result: result));
    } catch (e) {
      emit(state.copyWith(busy: false, error: e));
    }
  }
}
