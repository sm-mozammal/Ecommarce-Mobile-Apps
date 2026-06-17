import 'dart:developer';
import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../services/token_service.dart';
import '../utils/constants.dart';

/// Handles:
/// 1. Inject access token on every request.
/// 2. 401 → pause queue → refresh → retry all queued requests.
/// 3. Refresh failure → clear tokens + propagate UnauthorizedException.
class ApiInterceptor extends Interceptor {
  final Dio _dio;
  final TokenService _tokenService;

  /// Guards concurrent refresh: true while refresh is in-flight.
  bool _isRefreshing = false;

  /// Queue of (resolve, reject) pairs waiting for refresh to complete.
  final List<({void Function(String) resolve, void Function(DioException) reject})>
      _pendingQueue = [];

  ApiInterceptor({required Dio dio, required TokenService tokenService})
      : _dio = dio,
        _tokenService = tokenService;

  // ─── Request ────────────────────────────────────────────────────────────────

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip token injection for auth endpoints (login, refresh)
    if (_isAuthRoute(options.path)) {
      return handler.next(options);
    }

    final token = await _tokenService.getAccessToken();
    if (token != null) {
      options.headers[AppConfig.authorizationHeader] = 'Bearer $token';
      log('Authorization Token: $token');
    }
    return handler.next(options);
  }

  // ─── Response ───────────────────────────────────────────────────────────────

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    handler.next(response);
  }

  // ─── Error ──────────────────────────────────────────────────────────────────

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    // Skip refresh loop for the refresh endpoint itself to prevent recursion
    if (_isAuthRoute(err.requestOptions.path)) {
      await _handleRefreshFailure();
      return handler.reject(err);
    }

    final originalRequest = err.requestOptions;

    if (_isRefreshing) {
      // Queue this request — it will be retried after refresh completes
      log('${LogTags.auth} Queuing request: ${originalRequest.path}');
      return _enqueue(originalRequest, handler);
    }

    _isRefreshing = true;
    log('${LogTags.auth} 401 detected. Starting token refresh...');

    try {
      final newToken = await _refreshTokens();

      // Retry all queued requests with new token
      _drainQueue(newToken);

      // Retry original request
      originalRequest.headers[AppConfig.authorizationHeader] = 'Bearer $newToken';
      final response = await _dio.fetch<dynamic>(originalRequest);
      handler.resolve(response);
    } on DioException catch (refreshError) {
      log('${LogTags.auth} Refresh failed. Clearing tokens.');
      await _handleRefreshFailure();
      _rejectQueue(refreshError);
      handler.reject(refreshError);
    } finally {
      _isRefreshing = false;
    }
  }

  // ─── Internals ───────────────────────────────────────────────────────────────

  /// Call refresh endpoint and persist new tokens. Returns new access token.
  Future<String> _refreshTokens() async {
    final refreshToken = await _tokenService.getRefreshToken();
    if (refreshToken == null) {
      throw DioException(
        requestOptions: RequestOptions(path: AppConfig.refreshTokenEndpoint),
        message: 'No refresh token available.',
      );
    }

    final response = await _dio.post<Map<String, dynamic>>(
      AppConfig.refreshTokenEndpoint,
      data: {'refresh': refreshToken},
    );

    final data = response.data;
    final newAccess = data?['access'] as String?;
    final newRefresh = data?['refresh'] as String?;

    if (newAccess == null || newRefresh == null) {
      throw DioException(
        requestOptions: RequestOptions(path: AppConfig.refreshTokenEndpoint),
        message: 'Invalid refresh token response.',
      );
    }

    await _tokenService.saveTokens(
      accessToken: newAccess,
      refreshToken: newRefresh,
    );

    log('${LogTags.auth} Tokens refreshed successfully.');
    return newAccess;
  }

  /// Enqueue a pending request waiting for refresh.
  void _enqueue(RequestOptions options, ErrorInterceptorHandler handler) {
    _pendingQueue.add((
      resolve: (token) async {
        options.headers[AppConfig.authorizationHeader] = 'Bearer $token';
        try {
          final res = await _dio.fetch<dynamic>(options);
          handler.resolve(res);
        } on DioException catch (e) {
          handler.reject(e);
        }
      },
      reject: handler.reject,
    ));
  }

  /// Retry all queued requests with new access token.
  void _drainQueue(String newToken) {
    for (final pending in _pendingQueue) {
      pending.resolve(newToken);
    }
    _pendingQueue.clear();
  }

  /// Reject all queued requests on refresh failure.
  void _rejectQueue(DioException error) {
    for (final pending in _pendingQueue) {
      pending.reject(error);
    }
    _pendingQueue.clear();
  }

  Future<void> _handleRefreshFailure() async {
    await _tokenService.clearTokens();
    // Feature auth layer should listen for 401 failures and navigate to login.
  }

  bool _isAuthRoute(String path) =>
      path.contains(AppConfig.refreshTokenEndpoint) ||
      path.contains(AppConfig.logoutEndpoint) ||
      path.contains('/auth/login');
}
