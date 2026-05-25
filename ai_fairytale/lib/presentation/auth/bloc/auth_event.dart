part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => const [];
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthLoggedIn extends AuthEvent {
  const AuthLoggedIn();
}

class AuthLoggedOut extends AuthEvent {
  const AuthLoggedOut();
}
