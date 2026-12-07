import 'core/config/app_config.dart';
import 'core/database/app_database.dart';
import 'core/database/settings_local_data_source.dart';
import 'core/network/api_client.dart';
import 'features/auth/data/datasources/auth_data_sources.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/usecases/auth_usecases.dart';
import 'features/consumer/data/datasources/consumer_remote_data_source.dart';
import 'features/consumer/data/payment/razorpay_checkout.dart';
import 'features/consumer/data/repositories/consumer_repository_impl.dart';
import 'features/consumer/domain/usecases/consumer_usecases.dart';
import 'features/rider/data/datasources/rider_data_sources.dart';
import 'features/rider/data/repositories/rider_repository_impl.dart';
import 'features/rider/domain/usecases/rider_usecases.dart';

/// The one place that knows which concrete class implements which interface.
/// Presentation only ever sees use cases; data sources and repositories stay behind them.
class AppContainer {
  AppContainer._(this.database) {
    final authRepo = AuthRepositoryImpl(api, AuthRemoteDataSource(api), AuthLocalDataSource(database));
    restoreSession = RestoreSession(authRepo);
    requestOtp = RequestOtp(authRepo);
    signIn = SignIn(authRepo);
    signOut = SignOut(authRepo);
    settings = SettingsLocalDataSource(database);
    consumerUseCases = ConsumerUseCases(ConsumerRepositoryImpl(ConsumerRemoteDataSource(api)), RazorpayCheckout());
  }

  /// Opens the SQLite database (creating the tables the first time) and wires everything to it.
  static Future<AppContainer> create({AppDatabase? database}) async => AppContainer._(database ?? await AppDatabase.open());

  final AppDatabase database;
  final ApiClient api = ApiClient(baseUrl: AppConfig.baseUrl);
  late final RestoreSession restoreSession;
  late final RequestOtp requestOtp;
  late final SignIn signIn;
  late final SignOut signOut;
  late final SettingsLocalDataSource settings;
  late final ConsumerUseCases consumerUseCases;

  /// Riders keep their offline queue per rider id, so the repository is built after sign-in.
  RiderUseCases riderUseCasesFor(int riderId) => RiderUseCases(RiderRepositoryImpl(RiderRemoteDataSource(api), RiderLocalDataSource(database, riderId)));
}
