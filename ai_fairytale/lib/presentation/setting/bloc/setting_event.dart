part of 'setting_bloc.dart';

sealed class SettingEvent extends Equatable {
  const SettingEvent();
  @override
  List<Object?> get props => const [];
}

class SettingProfileRequested extends SettingEvent {
  const SettingProfileRequested();
}

class SettingProfileExpandedToggled extends SettingEvent {
  const SettingProfileExpandedToggled();
}

class SettingPasswordExpandedToggled extends SettingEvent {
  const SettingPasswordExpandedToggled();
}

class SettingEditNicknameChanged extends SettingEvent {
  const SettingEditNicknameChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class SettingEditEmailChanged extends SettingEvent {
  const SettingEditEmailChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class SettingCurrentPasswordChanged extends SettingEvent {
  const SettingCurrentPasswordChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class SettingNewPasswordChanged extends SettingEvent {
  const SettingNewPasswordChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class SettingNewPasswordConfirmChanged extends SettingEvent {
  const SettingNewPasswordConfirmChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class SettingProfileUpdateSubmitted extends SettingEvent {
  const SettingProfileUpdateSubmitted();
}

class SettingPasswordChangeSubmitted extends SettingEvent {
  const SettingPasswordChangeSubmitted();
}

class SettingProfileImagePicked extends SettingEvent {
  const SettingProfileImagePicked(this.filePath);
  final String filePath;
  @override
  List<Object?> get props => [filePath];
}
