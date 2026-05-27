part of 'signup_bloc.dart';

sealed class SignUpEvent extends Equatable {
  const SignUpEvent();
  @override
  List<Object?> get props => const [];
}

class SignUpLoginIdChanged extends SignUpEvent {
  const SignUpLoginIdChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class SignUpNicknameChanged extends SignUpEvent {
  const SignUpNicknameChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class SignUpEmailChanged extends SignUpEvent {
  const SignUpEmailChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class SignUpPasswordChanged extends SignUpEvent {
  const SignUpPasswordChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class SignUpPasswordConfirmChanged extends SignUpEvent {
  const SignUpPasswordConfirmChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class SignUpLoginIdFocusLost extends SignUpEvent {
  const SignUpLoginIdFocusLost();
}

class SignUpNicknameFocusLost extends SignUpEvent {
  const SignUpNicknameFocusLost();
}

class SignUpEmailFocusLost extends SignUpEvent {
  const SignUpEmailFocusLost();
}

class SignUpPasswordFocusLost extends SignUpEvent {
  const SignUpPasswordFocusLost();
}

class SignUpPasswordConfirmFocusLost extends SignUpEvent {
  const SignUpPasswordConfirmFocusLost();
}

class SignUpSubmitted extends SignUpEvent {
  const SignUpSubmitted();
}

class SignUpEmailCodeChanged extends SignUpEvent {
  const SignUpEmailCodeChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class SignUpSendEmailCode extends SignUpEvent {
  const SignUpSendEmailCode();
}

class SignUpVerifyEmailCode extends SignUpEvent {
  const SignUpVerifyEmailCode();
}
