part of 'signup_bloc.dart';

enum SignUpStatus { idle, loading, success, failure }

class SignUpState extends Equatable {
  const SignUpState({
    this.loginId = '',
    this.nickname = '',
    this.email = '',
    this.password = '',
    this.passwordConfirm = '',
    this.emailCode = '',
    this.status = SignUpStatus.idle,
    this.errorMessage,
    this.isLoginIdChecking = false,
    this.isNicknameChecking = false,
    this.isEmailChecking = false,
    this.isLoginIdAvailable,
    this.isNicknameAvailable,
    this.isEmailAvailable,
    this.didAttemptLoginId = false,
    this.didAttemptNickname = false,
    this.didAttemptEmail = false,
    this.didAttemptPassword = false,
    this.didAttemptPasswordConfirm = false,
    this.isEmailCodeSending = false,
    this.isEmailCodeSent = false,
    this.isEmailCodeVerifying = false,
    this.isEmailVerified = false,
    this.emailCodeErrorMessage,
    this.emailCodeInfoMessage,
  });

  final String loginId;
  final String nickname;
  final String email;
  final String password;
  final String passwordConfirm;
  final String emailCode;
  final SignUpStatus status;
  final String? errorMessage;

  final bool isLoginIdChecking;
  final bool isNicknameChecking;
  final bool isEmailChecking;

  final bool? isLoginIdAvailable;
  final bool? isNicknameAvailable;
  final bool? isEmailAvailable;

  final bool didAttemptLoginId;
  final bool didAttemptNickname;
  final bool didAttemptEmail;
  final bool didAttemptPassword;
  final bool didAttemptPasswordConfirm;

  final bool isEmailCodeSending;
  final bool isEmailCodeSent;
  final bool isEmailCodeVerifying;
  final bool isEmailVerified;
  final String? emailCodeErrorMessage;
  final String? emailCodeInfoMessage;

  bool get isLoading => status == SignUpStatus.loading;

  bool get isLoginIdValid =>
      RegExp(r'^[a-zA-Z][a-zA-Z0-9]{3,19}$').hasMatch(loginId);
  bool get isNicknameValid => nickname.length >= 2 && nickname.length <= 20;
  bool get isEmailValid =>
      RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
          .hasMatch(email);
  bool get isPasswordValid => password.length >= 4 && password.length <= 30;
  bool get isPasswordMatch =>
      password.isNotEmpty && password == passwordConfirm;
  bool get isEmailCodeValid => RegExp(r'^[0-9]{6}$').hasMatch(emailCode);

  bool get canSendEmailCode =>
      isEmailValid &&
      isEmailAvailable == true &&
      !isEmailVerified &&
      !isEmailCodeSending;

  bool get canVerifyEmailCode =>
      isEmailCodeSent &&
      isEmailCodeValid &&
      !isEmailVerified &&
      !isEmailCodeVerifying;

  String? get loginIdErrorMessage {
    if (!didAttemptLoginId || loginId.isEmpty) return null;
    if (!isLoginIdValid) return '영문으로 시작하고 영문/숫자 4~20자로 입력해주세요.';
    if (isLoginIdAvailable == false) return '이미 사용 중인 아이디입니다.';
    return null;
  }

  String? get loginIdSuccessMessage {
    if (!didAttemptLoginId || !isLoginIdValid) return null;
    return isLoginIdAvailable == true ? '사용 가능한 아이디입니다.' : null;
  }

  String? get nicknameErrorMessage {
    if (!didAttemptNickname || nickname.isEmpty) return null;
    if (!isNicknameValid) return '닉네임은 2~20자로 입력해주세요.';
    if (isNicknameAvailable == false) return '이미 사용 중인 닉네임입니다.';
    return null;
  }

  String? get nicknameSuccessMessage {
    if (!didAttemptNickname || !isNicknameValid) return null;
    return isNicknameAvailable == true ? '사용 가능한 닉네임입니다.' : null;
  }

  String? get emailErrorMessage {
    if (!didAttemptEmail || email.isEmpty) return null;
    if (!isEmailValid) return '올바른 이메일 형식으로 입력해주세요. (예: example@naver.com)';
    if (isEmailAvailable == false) return '이미 사용 중인 이메일입니다.';
    return null;
  }

  String? get emailSuccessMessage {
    if (!didAttemptEmail || !isEmailValid) return null;
    if (isEmailVerified) return '이메일 인증이 완료되었습니다.';
    return isEmailAvailable == true ? '사용 가능한 이메일입니다.' : null;
  }

  String? get passwordErrorMessage {
    if (!didAttemptPassword || password.isEmpty || isPasswordValid) return null;
    return '비밀번호는 4~30자로 입력해주세요.';
  }

  String? get passwordConfirmErrorMessage {
    if (!didAttemptPasswordConfirm ||
        passwordConfirm.isEmpty ||
        isPasswordMatch) {
      return null;
    }
    return '비밀번호가 일치하지 않습니다.';
  }

  bool get isFormValid =>
      isLoginIdValid &&
      isNicknameValid &&
      isPasswordValid &&
      isPasswordMatch &&
      isLoginIdAvailable == true &&
      isNicknameAvailable == true &&
      (email.isEmpty ||
          (isEmailValid && isEmailAvailable == true && isEmailVerified));

  SignUpState copyWith({
    String? loginId,
    String? nickname,
    String? email,
    String? password,
    String? passwordConfirm,
    String? emailCode,
    SignUpStatus? status,
    String? errorMessage,
    bool clearError = false,
    bool? isLoginIdChecking,
    bool? isNicknameChecking,
    bool? isEmailChecking,
    bool? isLoginIdAvailable,
    bool? isNicknameAvailable,
    bool? isEmailAvailable,
    bool clearLoginIdAvailable = false,
    bool clearNicknameAvailable = false,
    bool clearEmailAvailable = false,
    bool? didAttemptLoginId,
    bool? didAttemptNickname,
    bool? didAttemptEmail,
    bool? didAttemptPassword,
    bool? didAttemptPasswordConfirm,
    bool? isEmailCodeSending,
    bool? isEmailCodeSent,
    bool? isEmailCodeVerifying,
    bool? isEmailVerified,
    String? emailCodeErrorMessage,
    String? emailCodeInfoMessage,
    bool clearEmailCodeMessages = false,
  }) {
    return SignUpState(
      loginId: loginId ?? this.loginId,
      nickname: nickname ?? this.nickname,
      email: email ?? this.email,
      password: password ?? this.password,
      passwordConfirm: passwordConfirm ?? this.passwordConfirm,
      emailCode: emailCode ?? this.emailCode,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isLoginIdChecking: isLoginIdChecking ?? this.isLoginIdChecking,
      isNicknameChecking: isNicknameChecking ?? this.isNicknameChecking,
      isEmailChecking: isEmailChecking ?? this.isEmailChecking,
      isLoginIdAvailable: clearLoginIdAvailable
          ? null
          : (isLoginIdAvailable ?? this.isLoginIdAvailable),
      isNicknameAvailable: clearNicknameAvailable
          ? null
          : (isNicknameAvailable ?? this.isNicknameAvailable),
      isEmailAvailable: clearEmailAvailable
          ? null
          : (isEmailAvailable ?? this.isEmailAvailable),
      didAttemptLoginId: didAttemptLoginId ?? this.didAttemptLoginId,
      didAttemptNickname: didAttemptNickname ?? this.didAttemptNickname,
      didAttemptEmail: didAttemptEmail ?? this.didAttemptEmail,
      didAttemptPassword: didAttemptPassword ?? this.didAttemptPassword,
      didAttemptPasswordConfirm:
          didAttemptPasswordConfirm ?? this.didAttemptPasswordConfirm,
      isEmailCodeSending: isEmailCodeSending ?? this.isEmailCodeSending,
      isEmailCodeSent: isEmailCodeSent ?? this.isEmailCodeSent,
      isEmailCodeVerifying: isEmailCodeVerifying ?? this.isEmailCodeVerifying,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      emailCodeErrorMessage: clearEmailCodeMessages
          ? null
          : (emailCodeErrorMessage ?? this.emailCodeErrorMessage),
      emailCodeInfoMessage: clearEmailCodeMessages
          ? null
          : (emailCodeInfoMessage ?? this.emailCodeInfoMessage),
    );
  }

  @override
  List<Object?> get props => [
    loginId,
    nickname,
    email,
    password,
    passwordConfirm,
    emailCode,
    status,
    errorMessage,
    isLoginIdChecking,
    isNicknameChecking,
    isEmailChecking,
    isLoginIdAvailable,
    isNicknameAvailable,
    isEmailAvailable,
    didAttemptLoginId,
    didAttemptNickname,
    didAttemptEmail,
    didAttemptPassword,
    didAttemptPasswordConfirm,
    isEmailCodeSending,
    isEmailCodeSent,
    isEmailCodeVerifying,
    isEmailVerified,
    emailCodeErrorMessage,
    emailCodeInfoMessage,
  ];
}
