import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_constants.dart';
import '../models/api_response.dart';
import '../models/auth_models.dart';

class AuthService {
  AuthService(this._client);

  final ApiClient _client;

  Dio get _dio => _client.publicDio;
  Dio get _authDio => _client.authenticatedDio;

  Future<ApiResponse<LoginResponse>> signIn({
    required String loginId,
    required String password,
  }) async {
    final res = await _dio.post<JsonMap>(
      ApiConstants.signIn,
      data: {'loginId': loginId, 'password': password},
    );
    return ApiResponse.fromJson(
      res.data!,
      (d) => LoginResponse.fromJson(d as JsonMap),
    );
  }

  Future<ApiResponse<SignUpResponse>> signUp({
    required String loginId,
    required String nickname,
    required String password,
    String? email,
  }) async {
    final body = <String, dynamic>{
      'loginId': loginId,
      'nickname': nickname,
      'password': password,
    };
    if (email != null && email.isNotEmpty) {
      body['email'] = email;
    }
    final res = await _dio.post<JsonMap>(ApiConstants.signUp, data: body);
    return ApiResponse.fromJson(
      res.data!,
      (d) => SignUpResponse.fromJson(d as JsonMap),
    );
  }

  Future<ApiResponse<DuplicateCheckResponse>> checkLoginId(String value) =>
      _check(ApiConstants.checkLoginId, value);

  Future<ApiResponse<DuplicateCheckResponse>> checkNickname(String value) =>
      _check(ApiConstants.checkNickname, value);

  Future<ApiResponse<DuplicateCheckResponse>> checkEmail(String value) =>
      _check(ApiConstants.checkEmail, value);

  Future<ApiResponse<EmptyResponse>> sendEmailCode(String email) async {
    final res = await _dio.post<JsonMap>(
      ApiConstants.emailSend,
      data: {'email': email},
    );
    return ApiResponse.fromJson(res.data!, (_) => const EmptyResponse());
  }

  Future<ApiResponse<EmptyResponse>> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    final res = await _dio.post<JsonMap>(
      ApiConstants.emailVerify,
      data: {'email': email, 'code': code},
    );
    return ApiResponse.fromJson(res.data!, (_) => const EmptyResponse());
  }

  Future<ApiResponse<EmptyResponse>> signOut(String refreshToken) async {
    final res = await _authDio.post<JsonMap>(
      ApiConstants.signOut,
      data: {'refreshToken': refreshToken},
    );
    return ApiResponse.fromJson(res.data!, (_) => const EmptyResponse());
  }

  Future<ApiResponse<EmptyResponse>> withdraw(String password) async {
    final res = await _authDio.delete<JsonMap>(
      ApiConstants.withdraw,
      data: {'password': password},
    );
    return ApiResponse.fromJson(res.data!, (_) => const EmptyResponse());
  }

  Future<ApiResponse<DuplicateCheckResponse>> _check(
    String path,
    String value,
  ) async {
    final res = await _dio.get<JsonMap>(
      path,
      queryParameters: {'value': value},
    );
    return ApiResponse.fromJson(
      res.data!,
      (d) => DuplicateCheckResponse.fromJson(d as JsonMap),
    );
  }
}
