import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/storage/token_storage.dart';
import '../../../../data/services/auth_service.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({
    required AuthService authService,
    required TokenStorage tokenStorage,
  }) : _authService = authService,
       _tokenStorage = tokenStorage,
       super(const LoginState()) {
    on<LoginIdChanged>(
      (e, emit) => emit(state.copyWith(loginId: e.value, clearError: true)),
    );
    on<LoginPasswordChanged>(
      (e, emit) => emit(state.copyWith(password: e.value, clearError: true)),
    );
    on<LoginSubmitted>(_onSubmitted);
  }

  final AuthService _authService;
  final TokenStorage _tokenStorage;

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    if (!state.isFormValid) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: '아이디와 비밀번호를 입력해주세요.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: LoginStatus.loading, clearError: true));

    try {
      final response = await _authService.signIn(
        loginId: state.loginId,
        password: state.password,
      );
      final data = response.data;
      if (response.success && data != null) {
        await _tokenStorage.save(
          accessToken: data.accessToken,
          refreshToken: data.refreshToken,
        );
        emit(state.copyWith(status: LoginStatus.success));
      } else {
        emit(
          state.copyWith(
            status: LoginStatus.failure,
            errorMessage: response.message ?? '로그인에 실패했습니다.',
          ),
        );
      }
    } on DioException catch (e) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: _mapDioError(e),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: '알 수 없는 오류가 발생했습니다.',
        ),
      );
    }
  }

  String _mapDioError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) {
      return '아이디 또는 비밀번호가 올바르지 않습니다.';
    }
    if (status != null) {
      return '서버 오류가 발생했습니다. ($status)';
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return '네트워크 연결을 확인해주세요.';
    }
    return '네트워크 오류가 발생했습니다.';
  }
}
