import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

import '../../../data/services/user_service.dart';

part 'setting_event.dart';
part 'setting_state.dart';

class SettingBloc extends Bloc<SettingEvent, SettingState> {
  SettingBloc({required UserService userService})
    : _userService = userService,
      super(const SettingState()) {
    on<SettingProfileRequested>(_onProfileRequested);
    on<SettingProfileExpandedToggled>(
      (e, emit) => emit(
        state.copyWith(isProfileExpanded: !state.isProfileExpanded),
      ),
    );
    on<SettingPasswordExpandedToggled>(
      (e, emit) => emit(
        state.copyWith(isPasswordExpanded: !state.isPasswordExpanded),
      ),
    );
    on<SettingEditNicknameChanged>(
      (e, emit) => emit(state.copyWith(editNickname: e.value)),
    );
    on<SettingEditEmailChanged>(
      (e, emit) => emit(state.copyWith(editEmail: e.value)),
    );
    on<SettingCurrentPasswordChanged>(
      (e, emit) => emit(state.copyWith(currentPassword: e.value)),
    );
    on<SettingNewPasswordChanged>(
      (e, emit) => emit(state.copyWith(newPassword: e.value)),
    );
    on<SettingNewPasswordConfirmChanged>(
      (e, emit) => emit(state.copyWith(newPasswordConfirm: e.value)),
    );
    on<SettingProfileUpdateSubmitted>(_onProfileUpdateSubmitted);
    on<SettingPasswordChangeSubmitted>(_onPasswordChangeSubmitted);
    on<SettingProfileImagePicked>(_onImagePicked);
  }

  final UserService _userService;

  Future<void> _onProfileRequested(
    SettingProfileRequested event,
    Emitter<SettingState> emit,
  ) async {
    try {
      final res = await _userService.getMyProfile();
      final data = res.data;
      if (data != null) {
        emit(
          state.copyWith(
            loginId: data.loginId,
            nickname: data.nickname,
            email: data.email ?? '',
            profileImageUrl: data.profileImageUrl,
            editNickname: data.nickname,
            editEmail: data.email ?? '',
          ),
        );
      }
    } catch (_) {
      // ignore — 화면 유지
    }
  }

  Future<void> _onProfileUpdateSubmitted(
    SettingProfileUpdateSubmitted event,
    Emitter<SettingState> emit,
  ) async {
    if (!state.isProfileFormValid) {
      emit(
        state.copyWith(
          errorMessage: '닉네임은 2~20자로 입력해주세요.',
          clearMessages: false,
        ),
      );
      return;
    }
    emit(state.copyWith(isLoading: true, clearMessages: true));
    try {
      final res = await _userService.updateProfile(
        nickname: state.editNickname,
        email: state.editEmail.isEmpty ? null : state.editEmail,
      );
      if (res.success) {
        emit(
          state.copyWith(
            isLoading: false,
            nickname: state.editNickname,
            email: state.editEmail,
            successMessage: '기본정보가 수정되었습니다.',
          ),
        );
      } else {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: res.message ?? '수정에 실패했습니다.',
          ),
        );
      }
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: '네트워크 오류가 발생했습니다.',
        ),
      );
    }
  }

  Future<void> _onPasswordChangeSubmitted(
    SettingPasswordChangeSubmitted event,
    Emitter<SettingState> emit,
  ) async {
    if (!state.isPasswordFormValid) {
      emit(state.copyWith(errorMessage: '입력 정보를 확인해주세요.'));
      return;
    }
    emit(state.copyWith(isLoading: true, clearMessages: true));
    try {
      final res = await _userService.changePassword(
        currentPassword: state.currentPassword,
        newPassword: state.newPassword,
      );
      if (res.success) {
        emit(
          state.copyWith(
            isLoading: false,
            currentPassword: '',
            newPassword: '',
            newPasswordConfirm: '',
            successMessage: '비밀번호가 변경되었습니다.',
          ),
        );
      } else {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: res.message ?? '비밀번호 변경에 실패했습니다.',
          ),
        );
      }
    } on DioException catch (e) {
      final message = e.response?.statusCode == 400
          ? '현재 비밀번호가 올바르지 않습니다.'
          : '네트워크 오류가 발생했습니다.';
      emit(state.copyWith(isLoading: false, errorMessage: message));
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: '알 수 없는 오류가 발생했습니다.',
        ),
      );
    }
  }

  Future<void> _onImagePicked(
    SettingProfileImagePicked event,
    Emitter<SettingState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearMessages: true));
    try {
      final res = await _userService.uploadProfileImage(
        filePath: event.filePath,
      );
      if (res.success) {
        emit(
          state.copyWith(
            isLoading: false,
            successMessage: '프로필 이미지가 변경되었습니다.',
          ),
        );
        add(const SettingProfileRequested());
      } else {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: res.message ?? '이미지 업로드에 실패했습니다.',
          ),
        );
      }
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: '네트워크 오류가 발생했습니다.',
        ),
      );
    }
  }
}
