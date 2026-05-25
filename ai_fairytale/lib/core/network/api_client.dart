import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import 'api_constants.dart';
import 'auth_interceptor.dart';

class ApiClient {
  ApiClient._(this.publicDio, this.authenticatedDio);

  /// 인증이 필요 없는 요청 (로그인, 회원가입, 중복체크, 토큰 갱신)
  final Dio publicDio;

  /// 인증이 필요한 요청 (access token 자동 추가 + 401 시 토큰 갱신)
  final Dio authenticatedDio;

  factory ApiClient.create({
    required TokenStorage tokenStorage,
    ForceLogoutCallback? onForceLogout,
  }) {
    final baseOptions = BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 60),
      headers: {'Content-Type': 'application/json'},
      validateStatus: (status) => status != null && status >= 200 && status < 300,
    );

    final publicDio = Dio(baseOptions);
    final refreshDio = Dio(baseOptions);
    final authDio = Dio(baseOptions);

    authDio.interceptors.add(
      AuthInterceptor(
        tokenStorage: tokenStorage,
        refreshDio: refreshDio,
        onForceLogout: onForceLogout,
      ),
    );

    return ApiClient._(publicDio, authDio);
  }
}
