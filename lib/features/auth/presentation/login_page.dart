import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/fx.dart';
import '../../../shared/widgets/settings_sheet.dart';
import '../../../injection.dart';
import 'login_cubit.dart';
import 'session_bloc.dart';

/// Phone number + OTP. The OTP is a fixed mock value (see the README); the screen shows it as a hint.
/// The form's state (OTP sent? busy?) lives in [LoginCubit]; this widget only owns the text controllers.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppContainer>();
    return BlocProvider(
      create: (_) => LoginCubit(requestOtp: app.requestOtp, signIn: app.signIn),
      child: BlocListener<LoginCubit, LoginState>(
        listenWhen: (prev, next) => next.user != null && prev.user?.id != next.user?.id,
        listener: (context, state) => context.read<SessionBloc>().add(SessionSignedIn(state.user!)),
        child: NoticeListener<LoginCubit, LoginState>(pick: (s) => s.notice, child: const _LoginForm()),
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _phone = TextEditingController();
  final _otp = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final cubit = context.read<LoginCubit>();
    final login = context.watch<LoginCubit>().state;
    final otpSent = login.otpSent;
    final busy = login.busy;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [
          WaveBackground(
            height: 340,
            child: SafeArea(
              child: Stack(children: [
                Align(alignment: Alignment.topRight, child: IconButton(onPressed: () => showSettingsSheet(context), icon: const Icon(Icons.translate_rounded, color: Colors.white))),
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const SizedBox(height: 8),
                  const FloatingBottle(size: 130),
                  const SizedBox(height: 14),
                  FadeSlide(delayMs: 150, child: Text(context.tr('login.title'), style: context.text.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800))),
                  const SizedBox(height: 4),
                  FadeSlide(delayMs: 300, child: Text(context.tr('login.tagline'), style: const TextStyle(color: Colors.white70))),
                  const SizedBox(height: 30),
                ]),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: FadeSlide(
                delayMs: 400,
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(otpSent ? context.tr('login.enterOtp') : context.tr('login.signIn'), style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(otpSent ? context.tr('login.sentTo', {'phone': _phone.text}) : context.tr('login.subtitle'), style: TextStyle(color: c.muted)),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _phone,
                      enabled: !otpSent,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: InputDecoration(labelText: context.tr('login.phone'), prefixIcon: const Icon(Icons.phone_iphone_rounded), prefixText: '+91 ', counterText: ''),
                    ),
                    if (otpSent) ...[
                      const SizedBox(height: 14),
                      TextField(controller: _otp, keyboardType: TextInputType.number, maxLength: 6, decoration: InputDecoration(labelText: context.tr('login.otp'), prefixIcon: const Icon(Icons.lock_outline_rounded), counterText: '')),
                      if (login.hint != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(login.hint!, style: TextStyle(color: c.muted))),
                    ],
                    const SizedBox(height: 18),
                    Pressable(
                      child: FilledButton(
                        onPressed: busy ? null : (otpSent ? () => cubit.verify(_phone.text, _otp.text) : () => cubit.sendOtp(_phone.text)),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: busy
                              ? const SizedBox(key: ValueKey('busy'), width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                              : Text(otpSent ? context.tr('login.signIn') : context.tr('login.sendOtp'), key: ValueKey(otpSent)),
                        ),
                      ),
                    ),
                    if (otpSent) TextButton(onPressed: busy ? null : cubit.useDifferentNumber, child: Text(context.tr('login.differentNumber'))),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
