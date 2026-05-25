import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../data/services/auth_service.dart';
import '../../../common/enums/login_text_field_type.dart';
import '../../../common/widgets/login_text_field.dart';
import '../bloc/signup_bloc.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignUpBloc(authService: getIt<AuthService>()),
      child: const _SignUpView(),
    );
  }
}

class _SignUpView extends StatefulWidget {
  const _SignUpView();
  @override
  State<_SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<_SignUpView> {
  final _loginIdFocus = FocusNode();
  final _nicknameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _passwordConfirmFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _loginIdFocus.addListener(_onLoginIdFocus);
    _nicknameFocus.addListener(_onNicknameFocus);
    _emailFocus.addListener(_onEmailFocus);
    _passwordFocus.addListener(_onPasswordFocus);
    _passwordConfirmFocus.addListener(_onPasswordConfirmFocus);
  }

  void _onLoginIdFocus() {
    if (!_loginIdFocus.hasFocus) {
      context.read<SignUpBloc>().add(const SignUpLoginIdFocusLost());
    }
  }

  void _onNicknameFocus() {
    if (!_nicknameFocus.hasFocus) {
      context.read<SignUpBloc>().add(const SignUpNicknameFocusLost());
    }
  }

  void _onEmailFocus() {
    if (!_emailFocus.hasFocus) {
      context.read<SignUpBloc>().add(const SignUpEmailFocusLost());
    }
  }

  void _onPasswordFocus() {
    if (!_passwordFocus.hasFocus) {
      context.read<SignUpBloc>().add(const SignUpPasswordFocusLost());
    }
  }

  void _onPasswordConfirmFocus() {
    if (!_passwordConfirmFocus.hasFocus) {
      context.read<SignUpBloc>().add(const SignUpPasswordConfirmFocusLost());
    }
  }

  @override
  void dispose() {
    _loginIdFocus.dispose();
    _nicknameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _passwordConfirmFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('회원가입'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SafeArea(
        child: BlocListener<SignUpBloc, SignUpState>(
          listenWhen: (p, c) => p.status != c.status,
          listener: (context, state) {
            if (state.status == SignUpStatus.success) {
              Navigator.of(context).pop();
            }
          },
          child: BlocBuilder<SignUpBloc, SignUpState>(
            builder: (context, state) {
              final bloc = context.read<SignUpBloc>();
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 12,
                ),
                child: Column(
                  children: [
                    _fieldWithMessage(
                      placeholder: '아이디 (영문/숫자 4~20자)',
                      type: LoginTextFieldType.id,
                      value: state.loginId,
                      onChanged: (v) => bloc.add(SignUpLoginIdChanged(v)),
                      focus: _loginIdFocus,
                      isChecking: state.isLoginIdChecking,
                      errorMessage: state.loginIdErrorMessage,
                      successMessage: state.loginIdSuccessMessage,
                    ),
                    _fieldWithMessage(
                      placeholder: '닉네임 (2~20자)',
                      type: LoginTextFieldType.id,
                      value: state.nickname,
                      onChanged: (v) => bloc.add(SignUpNicknameChanged(v)),
                      focus: _nicknameFocus,
                      isChecking: state.isNicknameChecking,
                      errorMessage: state.nicknameErrorMessage,
                      successMessage: state.nicknameSuccessMessage,
                    ),
                    _fieldWithMessage(
                      placeholder: '이메일 (선택)',
                      type: LoginTextFieldType.id,
                      value: state.email,
                      onChanged: (v) => bloc.add(SignUpEmailChanged(v)),
                      focus: _emailFocus,
                      isChecking: state.isEmailChecking,
                      errorMessage: state.emailErrorMessage,
                      successMessage: state.emailSuccessMessage,
                    ),
                    _fieldWithMessage(
                      placeholder: '비밀번호 (4~30자)',
                      type: LoginTextFieldType.password,
                      value: state.password,
                      onChanged: (v) => bloc.add(SignUpPasswordChanged(v)),
                      focus: _passwordFocus,
                      isChecking: false,
                      errorMessage: state.passwordErrorMessage,
                      successMessage: null,
                    ),
                    _fieldWithMessage(
                      placeholder: '비밀번호 확인',
                      type: LoginTextFieldType.password,
                      value: state.passwordConfirm,
                      onChanged: (v) =>
                          bloc.add(SignUpPasswordConfirmChanged(v)),
                      focus: _passwordConfirmFocus,
                      isChecking: false,
                      errorMessage: state.passwordConfirmErrorMessage,
                      successMessage: null,
                    ),
                    const SizedBox(height: 8),
                    if (state.errorMessage != null)
                      Text(
                        state.errorMessage!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: state.isFormValid
                                ? Colors.purple
                                : Colors.purple.withValues(alpha: 0.4),
                            disabledBackgroundColor:
                                Colors.purple.withValues(alpha: 0.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          onPressed: state.isFormValid && !state.isLoading
                              ? () => bloc.add(const SignUpSubmitted())
                              : null,
                          child: state.isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  '회원가입',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _fieldWithMessage({
    required String placeholder,
    required LoginTextFieldType type,
    required String value,
    required ValueChanged<String> onChanged,
    required FocusNode focus,
    required bool isChecking,
    required String? errorMessage,
    required String? successMessage,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LoginTextField(
            placeholder: placeholder,
            type: type,
            value: value,
            onChanged: onChanged,
            focusNode: focus,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
            child: SizedBox(
              height: 16,
              child: Builder(
                builder: (_) {
                  if (isChecking) {
                    return Row(
                      children: const [
                        SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 1.5),
                        ),
                        SizedBox(width: 6),
                        Text(
                          '확인 중...',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    );
                  }
                  if (errorMessage != null) {
                    return Text(
                      errorMessage,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    );
                  }
                  if (successMessage != null) {
                    return Text(
                      successMessage,
                      style: const TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
