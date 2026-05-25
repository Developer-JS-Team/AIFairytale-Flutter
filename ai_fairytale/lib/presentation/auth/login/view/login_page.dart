import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../data/services/auth_service.dart';
import '../../../common/enums/login_text_field_type.dart';
import '../../../common/widgets/login_text_field.dart';
import '../../bloc/auth_bloc.dart';
import '../../signup/view/sign_up_page.dart';
import '../bloc/login_bloc.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginBloc(
        authService: getIt<AuthService>(),
        tokenStorage: getIt<TokenStorage>(),
      ),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatelessWidget {
  const _LoginView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocListener<LoginBloc, LoginState>(
          listenWhen: (prev, cur) => prev.status != cur.status,
          listener: (context, state) {
            if (state.status == LoginStatus.success) {
              context.read<AuthBloc>().add(const AuthLoggedIn());
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                _TopView(),
                SizedBox(height: 32),
                _MiddleView(),
                SizedBox(height: 20),
                _BottomView(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopView extends StatelessWidget {
  const _TopView();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        Text(
          '나만의 스토리',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        Text(
          'jsTeam',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 10),
        Text(
          'jsTeam은 AI를 이용해 이미지와 스토리를\n생성해나가는 서비스입니다.\n나만의 스토리를 만들어보세요.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}

class _MiddleView extends StatelessWidget {
  const _MiddleView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginBloc, LoginState>(
      buildWhen: (p, c) =>
          p.loginId != c.loginId || p.password != c.password,
      builder: (context, state) {
        final bloc = context.read<LoginBloc>();
        return Column(
          children: [
            LoginTextField(
              placeholder: '아이디',
              type: LoginTextFieldType.id,
              value: state.loginId,
              onChanged: (v) => bloc.add(LoginIdChanged(v)),
            ),
            const SizedBox(height: 10),
            LoginTextField(
              placeholder: '비밀번호',
              type: LoginTextFieldType.password,
              value: state.password,
              onChanged: (v) => bloc.add(LoginPasswordChanged(v)),
            ),
          ],
        );
      },
    );
  }
}

class _BottomView extends StatelessWidget {
  const _BottomView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginBloc, LoginState>(
      builder: (context, state) {
        final bloc = context.read<LoginBloc>();
        final enabled = state.isFormValid && !state.isLoading;
        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      enabled ? Colors.purple : Colors.black,
                  disabledBackgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onPressed: enabled
                    ? () => bloc.add(const LoginSubmitted())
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
                        '로그인',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 16,
              child: state.errorMessage == null
                  ? null
                  : Text(
                      state.errorMessage!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '계정이 없으신가요?',
                  style: TextStyle(color: Colors.black, fontSize: 14),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SignUpPage(),
                      ),
                    );
                  },
                  child: const Text(
                    '회원가입',
                    style: TextStyle(
                      color: Colors.purple,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
