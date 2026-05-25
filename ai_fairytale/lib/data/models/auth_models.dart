import 'api_response.dart';

class LoginRequest {
  final String loginId;
  final String password;
  const LoginRequest({required this.loginId, required this.password});

  JsonMap toJson() => {'loginId': loginId, 'password': password};
}

class LoginResponse {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;

  const LoginResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
  });

  factory LoginResponse.fromJson(JsonMap json) => LoginResponse(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
    tokenType: json['tokenType'] as String? ?? 'Bearer',
    expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 0,
  );
}

class SignUpResponse {
  final int userId;
  final String userType;
  final String role;
  final String status;
  final String loginId;
  final String? email;
  final String nickname;
  final String createdAt;

  const SignUpResponse({
    required this.userId,
    required this.userType,
    required this.role,
    required this.status,
    required this.loginId,
    required this.nickname,
    required this.createdAt,
    this.email,
  });

  factory SignUpResponse.fromJson(JsonMap json) => SignUpResponse(
    userId: (json['userId'] as num).toInt(),
    userType: json['userType'] as String? ?? '',
    role: json['role'] as String? ?? '',
    status: json['status'] as String? ?? '',
    loginId: json['loginId'] as String,
    email: json['email'] as String?,
    nickname: json['nickname'] as String? ?? '',
    createdAt: json['createdAt'] as String? ?? '',
  );
}

class TokenRefreshResponse {
  final String accessToken;
  final String? refreshToken;
  final String tokenType;
  final int expiresIn;

  const TokenRefreshResponse({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    this.refreshToken,
  });

  factory TokenRefreshResponse.fromJson(JsonMap json) => TokenRefreshResponse(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String?,
    tokenType: json['tokenType'] as String? ?? 'Bearer',
    expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 0,
  );
}

class DuplicateCheckResponse {
  final bool available;
  const DuplicateCheckResponse({required this.available});

  factory DuplicateCheckResponse.fromJson(JsonMap json) =>
      DuplicateCheckResponse(available: json['available'] as bool? ?? false);
}
