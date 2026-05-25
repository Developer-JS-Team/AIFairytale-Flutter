part of 'setting_bloc.dart';

class SettingState extends Equatable {
  const SettingState({
    this.loginId = '',
    this.nickname = '',
    this.email = '',
    this.profileImageUrl,
    this.editNickname = '',
    this.editEmail = '',
    this.currentPassword = '',
    this.newPassword = '',
    this.newPasswordConfirm = '',
    this.isProfileExpanded = false,
    this.isPasswordExpanded = false,
    this.isLoading = false,
    this.successMessage,
    this.errorMessage,
  });

  final String loginId;
  final String nickname;
  final String email;
  final String? profileImageUrl;

  final String editNickname;
  final String editEmail;

  final String currentPassword;
  final String newPassword;
  final String newPasswordConfirm;

  final bool isProfileExpanded;
  final bool isPasswordExpanded;
  final bool isLoading;
  final String? successMessage;
  final String? errorMessage;

  bool get isProfileFormValid =>
      editNickname.length >= 2 && editNickname.length <= 20;

  bool get isPasswordFormValid =>
      currentPassword.isNotEmpty &&
      newPassword.length >= 4 &&
      newPassword.length <= 30 &&
      newPassword == newPasswordConfirm;

  bool get isPasswordMatch =>
      newPasswordConfirm.isNotEmpty && newPassword == newPasswordConfirm;

  SettingState copyWith({
    String? loginId,
    String? nickname,
    String? email,
    String? profileImageUrl,
    bool clearProfileImage = false,
    String? editNickname,
    String? editEmail,
    String? currentPassword,
    String? newPassword,
    String? newPasswordConfirm,
    bool? isProfileExpanded,
    bool? isPasswordExpanded,
    bool? isLoading,
    String? successMessage,
    String? errorMessage,
    bool clearMessages = false,
  }) {
    return SettingState(
      loginId: loginId ?? this.loginId,
      nickname: nickname ?? this.nickname,
      email: email ?? this.email,
      profileImageUrl: clearProfileImage
          ? null
          : (profileImageUrl ?? this.profileImageUrl),
      editNickname: editNickname ?? this.editNickname,
      editEmail: editEmail ?? this.editEmail,
      currentPassword: currentPassword ?? this.currentPassword,
      newPassword: newPassword ?? this.newPassword,
      newPasswordConfirm: newPasswordConfirm ?? this.newPasswordConfirm,
      isProfileExpanded: isProfileExpanded ?? this.isProfileExpanded,
      isPasswordExpanded: isPasswordExpanded ?? this.isPasswordExpanded,
      isLoading: isLoading ?? this.isLoading,
      successMessage:
          clearMessages ? null : (successMessage ?? this.successMessage),
      errorMessage:
          clearMessages ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    loginId,
    nickname,
    email,
    profileImageUrl,
    editNickname,
    editEmail,
    currentPassword,
    newPassword,
    newPasswordConfirm,
    isProfileExpanded,
    isPasswordExpanded,
    isLoading,
    successMessage,
    errorMessage,
  ];
}
