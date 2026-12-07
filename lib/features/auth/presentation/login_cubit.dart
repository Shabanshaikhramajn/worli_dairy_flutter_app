import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/bloc/notice.dart';
import '../domain/entities/session_user.dart';
import '../domain/usecases/auth_usecases.dart';

class LoginState extends Equatable {
  const LoginState({this.otpSent = false, this.busy = false, this.hint, this.notice, this.user});
  final bool otpSent;
  final bool busy;
  final String? hint;
  final Notice? notice; // a failure to show
  final SessionUser? user; // set once sign-in worked

  LoginState copyWith({bool? otpSent, bool? busy, String? hint, Notice? notice, SessionUser? user}) =>
      LoginState(otpSent: otpSent ?? this.otpSent, busy: busy ?? this.busy, hint: hint ?? this.hint, notice: notice, user: user ?? this.user);

  @override
  List<Object?> get props => [otpSent, busy, hint, notice, user?.id];
}

/// The two-step sign-in form: phone number, then OTP.
class LoginCubit extends Cubit<LoginState> {
  LoginCubit({required this.requestOtp, required this.signIn}) : super(const LoginState());
  final RequestOtp requestOtp;
  final SignIn signIn;

  Future<void> sendOtp(String phone) async {
    emit(state.copyWith(busy: true));
    try {
      final hint = await requestOtp(phone.trim());
      emit(LoginState(otpSent: true, hint: hint));
    } catch (e) {
      emit(state.copyWith(busy: false, notice: Notice.failure(e)));
    }
  }

  Future<void> verify(String phone, String otp) async {
    emit(state.copyWith(busy: true));
    try {
      final user = await signIn(phone.trim(), otp.trim());
      emit(state.copyWith(busy: false, user: user));
    } catch (e) {
      emit(state.copyWith(busy: false, notice: Notice.failure(e)));
    }
  }

  void useDifferentNumber() => emit(const LoginState());
}
