import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/token_storage.dart';
import '../../../data/services/auth_service.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required TokenStorage tokenStorage,
    required SharedPreferences prefs,
    required AuthService authService,
  }) : _tokenStorage = tokenStorage,
       _prefs = prefs,
       _authService = authService,
       super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoggedIn>(_onLoggedIn);
    on<AuthLoggedOut>(_onLoggedOut);
  }

  final TokenStorage _tokenStorage;
  final SharedPreferences _prefs;
  final AuthService _authService;

  static const _hasLaunchedKey = 'hasLaunchedBefore';

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    // 앱 최초 실행 시 키체인 초기화 (재설치 시 잔존 토큰 제거)
    final launched = _prefs.getBool(_hasLaunchedKey) ?? false;
    if (!launched) {
      await _tokenStorage.clear();
      await _prefs.setBool(_hasLaunchedKey, true);
    }

    final hasToken = await _tokenStorage.hasToken;
    emit(
      state.copyWith(
        status: hasToken
            ? AuthStatus.authenticated
            : AuthStatus.unauthenticated,
      ),
    );
  }

  void _onLoggedIn(AuthLoggedIn event, Emitter<AuthState> emit) {
    emit(state.copyWith(status: AuthStatus.authenticated));
  }

  Future<void> _onLoggedOut(
    AuthLoggedOut event,
    Emitter<AuthState> emit,
  ) async {
    final refresh = await _tokenStorage.refreshToken;
    if (refresh != null) {
      try {
        await _authService.signOut(refresh);
      } catch (_) {
        // 서버 호출 실패는 무시하고 로컬 토큰만 지워서 로그아웃 처리
      }
    }
    await _tokenStorage.clear();
    emit(state.copyWith(status: AuthStatus.unauthenticated));
  }
}
