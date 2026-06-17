import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';

class RetryInterceptor extends Interceptor {
  final Dio _dio; // same Dio instance with all interceptors
  final int maxRetries;
  final Duration initialDelay;
  final double backoffMultiplier;

  RetryInterceptor({
    required Dio dio,
    this.maxRetries = 3,
    this.initialDelay = const Duration(seconds: 1),
    this.backoffMultiplier = 2.0,
  }) : _dio = dio;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;

    if (options.method == 'POST') return handler.next(err);

    // Skip if caller explicitly opted out
    if (options.extra['no_retry'] == true) {
      return handler.next(err);
    }

    final retryCount = (options.extra['retry_count'] as int?) ?? 0;

    if (!_shouldRetry(err) || retryCount >= maxRetries) {
      return handler.next(err);
    }

    // Increment and persist retry count on the request
    options.extra['retry_count'] = retryCount + 1;

    // Exponential backoff: 1s → 2s → 4s
    final delay = Duration(
      milliseconds:
          (initialDelay.inMilliseconds * _pow(backoffMultiplier, retryCount))
              .round(),
    );

    log(
      '[RetryInterceptor] Attempt ${retryCount + 1}/$maxRetries '
      'in ${delay.inMilliseconds}ms for ${options.path}',
    );

    await Future<void>.delayed(delay);

    try {
      // Use same _dio so auth + other interceptors still run
      // final response = await _dio.fetch<dynamic>(options);
      final response = await _dio.request<dynamic>(
        options.path,
        data: options.data,
        queryParameters: options.queryParameters,
        options: Options(
          method: options.method,
          headers: options.headers,
          responseType: options.responseType,
          contentType: options.contentType,
          extra: options.extra,
          validateStatus: options.validateStatus,
          receiveDataWhenStatusError: options.receiveDataWhenStatusError,
        ),
      );
      return handler.resolve(response);
    } on DioException catch (e) {
      return handler.next(e);
    }
  }

  bool _shouldRetry(DioException err) {
    return switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.unknown => err.error is SocketException,
      _ => false,
    };
  }

  // Simple pow without dart:math import
  double _pow(double base, int exp) {
    double result = 1;
    for (int i = 0; i < exp; i++) {
      result *= base;
    }
    return result;
  }
}
