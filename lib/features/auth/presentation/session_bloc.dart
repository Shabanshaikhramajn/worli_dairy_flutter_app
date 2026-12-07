import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/session_user.dart';
import '../domain/usecases/auth_usecases.dart';

sealed class SessionEvent {
  const SessionEvent();
}

/// App start: look for the user saved in SQLite last time.
class SessionStarted extends SessionEvent {
  const SessionStarted();
}

class SessionSignedIn extends SessionEvent {
  const SessionSignedIn(this.user);
  final SessionUser user;
}

class SessionSignedOut extends SessionEvent {
  const SessionSignedOut();
}

class SessionState extends Equatable {
  const SessionState({this.restored = false, this.user});
  final bool restored;
  final SessionUser? user;

  @override
  List<Object?> get props => [restored, user?.id, user?.role];
}

/// Who is signed in. The app's root screen chooses customer / rider / sign-in from this.
class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc({required RestoreSession restoreSession, required SignOut signOut}) : super(const SessionState()) {
    on<SessionStarted>((event, emit) async => emit(SessionState(restored: true, user: await restoreSession())));
    on<SessionSignedIn>((event, emit) => emit(SessionState(restored: true, user: event.user)));
    on<SessionSignedOut>((event, emit) async {
      await signOut();
      emit(const SessionState(restored: true));
    });
  }
}
