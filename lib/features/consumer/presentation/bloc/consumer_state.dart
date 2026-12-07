import 'package:equatable/equatable.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../shared/bloc/notice.dart';
import '../../domain/entities/catalog.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/subscription.dart';

class ConsumerState extends Equatable {
  const ConsumerState({
    this.loading = true,
    this.busy = false,
    this.error,
    this.profile,
    this.overview,
    this.products = const [],
    this.offers = const [],
    this.notice,
  });

  final bool loading; // first load only
  final bool busy; // a change is being saved
  final AppException? error;
  final ConsumerProfile? profile;
  final SubscriptionsOverview? overview;
  final List<Product> products;
  final List<Offer> offers;
  final Notice? notice;

  EditWindow? get window => overview?.window ?? profile?.window;
  List<Subscription> get subscriptions => overview?.subscriptions ?? const [];

  ConsumerState copyWith({
    bool? loading,
    bool? busy,
    AppException? error,
    bool clearError = false,
    ConsumerProfile? profile,
    SubscriptionsOverview? overview,
    List<Product>? products,
    List<Offer>? offers,
    Notice? notice,
  }) =>
      ConsumerState(
        loading: loading ?? this.loading,
        busy: busy ?? this.busy,
        error: clearError ? null : (error ?? this.error),
        profile: profile ?? this.profile,
        overview: overview ?? this.overview,
        products: products ?? this.products,
        offers: offers ?? this.offers,
        notice: notice, // a notice is only ever valid for the one state it was emitted with
      );

  @override
  List<Object?> get props => [loading, busy, error, profile, overview, products, offers, notice];
}
