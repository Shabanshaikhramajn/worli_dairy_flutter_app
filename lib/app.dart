import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/l10n/app_localizations.dart';
import 'core/l10n/locale_cubit.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/session_bloc.dart';
import 'features/consumer/domain/usecases/consumer_usecases.dart';
import 'features/consumer/presentation/bloc/consumer_bloc.dart';
import 'features/consumer/presentation/pages/consumer_home.dart';
import 'features/rider/presentation/bloc/rider_bloc.dart';
import 'features/rider/presentation/pages/rider_home.dart';
import 'injection.dart';

class DairyApp extends StatelessWidget {
  const DairyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeCubit>().state;
    final locale = context.watch<LocaleCubit>().state;
    return MaterialApp(
      title: 'Dairy Delivery',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(brightness: Brightness.light, locale: locale),
      darkTheme: buildTheme(brightness: Brightness.dark, locale: locale),
      themeMode: mode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Everything a notch bigger than Flutter's default: text is scaled on top of the phone's own font-size setting.
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(data: mq.copyWith(textScaler: TextScaler.linear(mq.textScaler.scale(1) * 1.12)), child: child ?? const SizedBox.shrink());
      },
      home: const _Root(),
    );
  }
}

/// Chooses the first screen from who is signed in. Keys per user, so a different account
/// never sees the previous one's blocs.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionBloc>().state;
    if (!session.restored) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final user = session.user;
    if (user == null) return const LoginPage();
    if (user.isRider) {
      return BlocProvider<RiderBloc>(
        key: ValueKey('rider-${user.id}'),
        create: (c) => RiderBloc(c.read<AppContainer>().riderUseCasesFor(user.id))..add(const RiderStarted()),
        child: const RiderHome(),
      );
    }
    return BlocProvider<ConsumerBloc>(
      key: ValueKey('consumer-${user.id}'),
      create: (c) => ConsumerBloc(c.read<ConsumerUseCases>())..add(const ConsumerStarted()),
      child: const ConsumerHome(),
    );
  }
}
