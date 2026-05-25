import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import 'api_constants.dart';

typedef ForceLogoutCallback = void Function();

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.tokenStorage,
    required this.refreshDio,
    this.onForceLogout,
  });

  final TokenStorage tokenStorage;

  /// 토큰 갱신 전용 Dio (interceptor 미장착) — 무한 루프 방지
  final Dio refreshDio;
  final ForceLogoutCallback? onForceLogout;

  bool _isRefreshing = false;
  final List<_PendingRequest> _pending = [];

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await tokenStorage.accessToken;
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    final isAuthEndpoint = err.requestOptions.path.startsWith('/auth/');

    if (status != 401 || isAuthEndpoint) {
      return handler.next(err);
    }

    _pending.add(_PendingRequest(err.requestOptions, handler));

    if (_isRefreshing) return;
    _isRefreshing = true;

    final ok = await _refresh();
    _isRefreshing = false;

    if (!ok) {
      onForceLogout?.call();
      for (final p in _pending) {
        p.handler.reject(err);
      }
      _pending.clear();
      return;
    }

    final retries = List<_PendingRequest>.from(_pending);
    _pending.clear();

    for (final p in retries) {
      try {
        final newToken = await tokenStorage.accessToken;
        if (newToken != null) {
          p.options.headers['Authorization'] = 'Bearer $newToken';
        }
        final response = await refreshDio.fetch<dynamic>(p.options);
        p.handler.resolve(response);
      } catch (e) {
        if (e is DioException) {
          p.handler.reject(e);
        } else {
          p.handler.reject(err);
        }
      }
    }
  }

  Future<bool> _refresh() async {
    final refreshToken = await tokenStorage.refreshToken;
    if (refreshToken == null) return false;

    try {
      final response = await refreshDio.post<dynamic>(
        ApiConstants.tokenRefresh,
        data: {'refreshToken': refreshToken},
      );

      final body = response.data;
      if (body is! Map) return false;

      final data = body['data'];
      if (data is! Map) return false;

      final newAccess = data['accessToken'] as String?;
      if (newAccess == null) return false;

      final newRefresh = data['refreshToken'] as String? ?? refreshToken;
      await tokenStorage.save(
        accessToken: newAccess,
        refreshToken: newRefresh,
      );
      return true;
    } on DioException {
      return false;
    } catch (_) {
      return false;
    }
  }
}

class _PendingRequest {
  _PendingRequest(this.options, this.handler);
  final RequestOptions options;
  final ErrorInterceptorHandler handler;
}
