import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/l10n/locale_cubit.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/presentation/session_bloc.dart';
import 'features/consumer/domain/usecases/consumer_usecases.dart';
import 'injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final container = await AppContainer.create();

  final theme = ThemeCubit(container.settings);
  final lang = LocaleCubit(container.settings);
  final session = SessionBloc(restoreSession: container.restoreSession, signOut: container.signOut);
  // A token the server rejects (expired, revoked) signs the user out wherever they are.
  container.api.onUnauthorized = () {
    if (session.state.user != null) session.add(const SessionSignedOut());
  };
  await Future.wait([theme.load(), lang.load()]);
  session.add(const SessionStarted());

  runApp(MultiRepositoryProvider(
    providers: [
      RepositoryProvider<AppContainer>.value(value: container),
      // App-wide on purpose: pushed pages and sheets live in the Navigator, above any per-user provider.
      RepositoryProvider<ConsumerUseCases>.value(value: container.consumerUseCases),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: theme),
        BlocProvider<LocaleCubit>.value(value: lang),
        BlocProvider<SessionBloc>.value(value: session),
      ],
      child: const DairyApp(),
    ),
  ));
}
