import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/di/injection.dart';
import 'core/storage/token_storage.dart';
import 'presentation/auth/bloc/auth_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  late AuthBloc authBloc;

  await configureDependencies(
    onForceLogout: () {
      authBloc.add(const AuthLoggedOut());
    },
  );

  authBloc = AuthBloc(
    tokenStorage: getIt<TokenStorage>(),
    prefs: getIt<SharedPreferences>(),
  )..add(const AuthStarted());

  runApp(AIFairytaleApp(authBloc: authBloc));
}
