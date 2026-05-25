import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

import '../../../../data/services/auth_service.dart';

part 'signup_event.dart';
part 'signup_state.dart';

class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  SignUpBloc({required AuthService authService})
    : _authService = authService,
      super(const SignUpState()) {
    on<SignUpLoginIdChanged>(
      (e, emit) => emit(
        state.copyWith(
          loginId: e.value,
          clearLoginIdAvailable: true,
        ),
      ),
    );
    on<SignUpNicknameChanged>(
      (e, emit) => emit(
        state.copyWith(
          nickname: e.value,
          clearNicknameAvailable: true,
        ),
      ),
    );
    on<SignUpEmailChanged>(
      (e, emit) => emit(
        state.copyWith(
          email: e.value,
          clearEmailAvailable: true,
        ),
      ),
    );
    on<SignUpPasswordChanged>(
      (e, emit) => emit(state.copyWith(password: e.value)),
    );
    on<SignUpPasswordConfirmChanged>(
      (e, emit) => emit(state.copyWith(passwordConfirm: e.value)),
    );

    on<SignUpLoginIdFocusLost>(_onLoginIdFocusLost);
    on<SignUpNicknameFocusLost>(_onNicknameFocusLost);
    on<SignUpEmailFocusLost>(_onEmailFocusLost);
    on<SignUpPasswordFocusLost>(
      (e, emit) => emit(state.copyWith(didAttemptPassword: true)),
    );
    on<SignUpPasswordConfirmFocusLost>(
      (e, emit) => emit(state.copyWith(didAttemptPasswordConfirm: true)),
    );

    on<SignUpSubmitted>(_onSubmitted);
  }

  final AuthService _authService;

  Future<void> _onLoginIdFocusLost(
    SignUpLoginIdFocusLost event,
    Emitter<SignUpState> emit,
  ) async {
    emit(state.copyWith(didAttemptLoginId: true, clearLoginIdAvailable: true));
    if (!state.isLoginIdValid) return;

    emit(state.copyWith(isLoginIdChecking: true));
    try {
      final res = await _authService.checkLoginId(state.loginId);
      if (res.success && res.data != null) {
        emit(state.copyWith(isLoginIdAvailable: res.data!.available));
      }
    } catch (_) {
      emit(state.copyWith(clearLoginIdAvailable: true));
    } finally {
      emit(state.copyWith(isLoginIdChecking: false));
    }
  }

  Future<void> _onNicknameFocusLost(
    SignUpNicknameFocusLost event,
    Emitter<SignUpState> emit,
  ) async {
    emit(
      state.copyWith(didAttemptNickname: true, clearNicknameAvailable: true),
    );
    if (!state.isNicknameValid) return;

    emit(state.copyWith(isNicknameChecking: true));
    try {
      final res = await _authService.checkNickname(state.nickname);
      if (res.success && res.data != null) {
        emit(state.copyWith(isNicknameAvailable: res.data!.available));
      }
    } catch (_) {
      emit(state.copyWith(clearNicknameAvailable: true));
    } finally {
      emit(state.copyWith(isNicknameChecking: false));
    }
  }

  Future<void> _onEmailFocusLost(
    SignUpEmailFocusLost event,
    Emitter<SignUpState> emit,
  ) async {
    emit(state.copyWith(didAttemptEmail: true, clearEmailAvailable: true));
    if (state.email.isEmpty || !state.isEmailValid) return;

    emit(state.copyWith(isEmailChecking: true));
    try {
      final res = await _authService.checkEmail(state.email);
      if (res.success && res.data != null) {
        emit(state.copyWith(isEmailAvailable: res.data!.available));
      }
    } catch (_) {
      emit(state.copyWith(clearEmailAvailable: true));
    } finally {
      emit(state.copyWith(isEmailChecking: false));
    }
  }

  Future<void> _onSubmitted(
    SignUpSubmitted event,
    Emitter<SignUpState> emit,
  ) async {
    if (!state.isFormValid) {
      emit(
        state.copyWith(
          status: SignUpStatus.failure,
          errorMessage: '입력 정보를 다시 확인해주세요.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: SignUpStatus.loading, clearError: true));

    try {
      final res = await _authService.signUp(
        loginId: state.loginId,
        nickname: state.nickname,
        password: state.password,
        email: state.email.isEmpty ? null : state.email,
      );
      if (res.success) {
        emit(state.copyWith(status: SignUpStatus.success));
      } else {
        emit(
          state.copyWith(
            status: SignUpStatus.failure,
            errorMessage: res.message ?? '회원가입에 실패했습니다.',
          ),
        );
      }
    } on DioException catch (e) {
      emit(
        state.copyWith(
          status: SignUpStatus.failure,
          errorMessage: _mapDioError(e),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SignUpStatus.failure,
          errorMessage: '알 수 없는 오류가 발생했습니다.',
        ),
      );
    }
  }

  String _mapDioError(DioException e) {
    final status = e.response?.statusCode;
    if (status != null) return '서버 오류가 발생했습니다. ($status)';
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return '네트워크 연결을 확인해주세요.';
    }
    return '네트워크 오류가 발생했습니다.';
  }
}
