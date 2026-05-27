import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/di/injection.dart';
import '../core/storage/token_storage.dart';
import '../data/services/auth_service.dart';
import '../presentation/auth/bloc/auth_bloc.dart';
import '../presentation/auth/login/view/login_page.dart';
import '../presentation/root/root_page.dart';

class AIFairytaleApp extends StatelessWidget {
  const AIFairytaleApp({super.key, required this.authBloc});

  final AuthBloc authBloc;

  factory AIFairytaleApp.create() {
    final bloc = AuthBloc(
      tokenStorage: getIt<TokenStorage>(),
      prefs: getIt<SharedPreferences>(),
      authService: getIt<AuthService>(),
    )..add(const AuthStarted());
    return AIFairytaleApp(authBloc: bloc);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: authBloc,
      child: MaterialApp(
        title: 'AI Fairytale',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          scaffoldBackgroundColor: const Color(0xFFF2F2F7),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,
          ),
        ),
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            switch (state.status) {
              case AuthStatus.unknown:
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              case AuthStatus.authenticated:
                return const RootPage();
              case AuthStatus.unauthenticated:
                return const LoginPage();
            }
          },
        ),
      ),
    );
  }
}
