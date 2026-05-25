part of 'login_bloc.dart';

enum LoginStatus { idle, loading, success, failure }

class LoginState extends Equatable {
  const LoginState({
    this.loginId = '',
    this.password = '',
    this.status = LoginStatus.idle,
    this.errorMessage,
  });

  final String loginId;
  final String password;
  final LoginStatus status;
  final String? errorMessage;

  bool get isFormValid => loginId.isNotEmpty && password.isNotEmpty;
  bool get isLoading => status == LoginStatus.loading;

  LoginState copyWith({
    String? loginId,
    String? password,
    LoginStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LoginState(
      loginId: loginId ?? this.loginId,
      password: password ?? this.password,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [loginId, password, status, errorMessage];
}
