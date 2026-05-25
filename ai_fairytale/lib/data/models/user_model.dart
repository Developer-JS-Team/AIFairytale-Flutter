import 'api_response.dart';

class UserProfileResponse {
  final String loginId;
  final String nickname;
  final String? email;
  final String? profileImageUrl;

  const UserProfileResponse({
    required this.loginId,
    required this.nickname,
    this.email,
    this.profileImageUrl,
  });

  factory UserProfileResponse.fromJson(JsonMap json) => UserProfileResponse(
    loginId: json['loginId'] as String,
    nickname: json['nickname'] as String? ?? '',
    email: json['email'] as String?,
    profileImageUrl: json['profileImageUrl'] as String?,
  );
}
