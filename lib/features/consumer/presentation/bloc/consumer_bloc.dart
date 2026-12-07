import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../shared/bloc/notice.dart';
import '../../domain/entities/catalog.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/usecases/consumer_usecases.dart';
import 'consumer_event.dart';
import 'consumer_state.dart';

export 'consumer_event.dart';
export 'consumer_state.dart';

/// The customer's data, loaded once and refreshed after every change. Screens read from here and
/// never calculate money or cutoff dates themselves: the server sends the answers.
class ConsumerBloc extends Bloc<ConsumerEvent, ConsumerState> {
  ConsumerBloc(this.uc) : super(const ConsumerState()) {
    on<ConsumerStarted>((event, emit) => _load(emit));
    on<ConsumerRefreshed>((event, emit) async {
      await _load(emit);
      event.done?.complete();
    });
    on<ConsumerChange>(_onChange);
  }

  final ConsumerUseCases uc;

  /// Reloads everything and completes when done. For pull-to-refresh.
  Future<void> reload() {
    final done = Completer<void>();
    add(ConsumerRefreshed(done: done));
    return done.future;
  }

  Future<void> _load(Emitter<ConsumerState> emit) async {
    try {
      final results = await Future.wait<Object>([uc.getProfile(), uc.getSubscriptions(), uc.getProducts(), uc.getOffers()]);
      emit(state.copyWith(
        loading: false,
        clearError: true,
        profile: results[0] as ConsumerProfile,
        overview: results[1] as SubscriptionsOverview,
        products: results[2] as List<Product>,
        offers: results[3] as List<Offer>,
      ));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e is AppException ? e : AppException(0, 'UNKNOWN', '$e')));
    }
  }

  /// Runs a change on the server, reloads everything so every screen shows the new truth, then tells the
  /// screen how it went through [ConsumerState.notice].
  Future<void> _onChange(ConsumerChange event, Emitter<ConsumerState> emit) async {
    emit(state.copyWith(busy: true));
    try {
      final serverMessage = await _perform(event);
      await _load(emit);
      final text = serverMessage ?? event.successMessage;
      emit(state.copyWith(busy: false, notice: text == null ? null : Notice.success(text)));
    } catch (e) {
      emit(state.copyWith(busy: false, notice: Notice.failure(e)));
    }
  }

  /// Returns the server's message when it sends one.
  Future<String?> _perform(ConsumerChange e) async {
    switch (e) {
      case ConsumerProfileSaved():
        await uc.saveProfile(name: e.name, address: e.address, instructions: e.instructions, lat: e.lat, lng: e.lng);
        return null;
      case ConsumerSubscribed():
        return uc.subscribe(productId: e.productId, qty: e.qty, frequency: e.frequency, weekdays: e.weekdays);
      case ConsumerQuantityChanged():
        return uc.changeQuantity(e.id, e.qty);
      case ConsumerDaySkipped():
        return uc.skipDay(e.id, e.date);
      case ConsumerDayUnskipped():
        await uc.unskipDay(e.id, e.date);
        return null;
      case ConsumerPaused():
        return uc.pause(e.id, e.from, e.to);
      case ConsumerPauseRemoved():
        await uc.removePause(e.id, e.pauseId);
        return null;
      case ConsumerSubscriptionCancelled():
        await uc.cancelSubscription(e.id);
        return null;
      case ConsumerAddonAdded():
        return uc.addOneTime(productId: e.productId, qty: e.qty, date: e.date);
      case ConsumerAddonRemoved():
        await uc.removeAddon(e.id);
        return null;
    }
  }
}
