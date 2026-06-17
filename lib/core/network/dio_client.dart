import 'dart:developer';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../utils/constants.dart';
import 'api_interceptor.dart';
import 'retry_interceptor.dart';

/// Configured Dio instance. Single source of truth for all HTTP calls.
/// Interceptor order (applied top→bottom on request, bottom→top on response/error):
///   1. RetryInterceptor  — outermost, retries transport failures
///   2. ApiInterceptor    — auth token injection + 401 refresh
class DioClient {
  late final Dio _dio;

  DioClient({
    required ApiInterceptor apiInterceptor,
    required RetryInterceptor retryInterceptor,
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(
          milliseconds: AppConfig.connectTimeoutMs,
        ),
        receiveTimeout: const Duration(
          milliseconds: AppConfig.receiveTimeoutMs,
        ),
        sendTimeout: const Duration(milliseconds: AppConfig.sendTimeoutMs),
        headers: {
          AppConfig.contentTypeHeader: AppConfig.contentTypeJson,
          AppConfig.acceptHeader: AppConfig.contentTypeJson,
        },
        responseType: ResponseType.json,
      ),
    );

    _dio.interceptors.addAll([
      apiInterceptor,
      retryInterceptor,
      /*if (!AppConfig.isProduction)*/ _buildLogInterceptor(),
    ]);

    log('${LogTags.dio} Initialized → base: ${AppConfig.baseUrl}');
  }

  Dio get dio => _dio;

  // ─── Convenience methods ─────────────────────────────────────────────────────

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => _dio.get<T>(path, queryParameters: queryParameters, options: options);

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => _dio.post<T>(
    path,
    data: data,
    queryParameters: queryParameters,
    options: options,
  );

  Future<Response<T>> put<T>(String path, {dynamic data, Options? options}) =>
      _dio.put<T>(path, data: data, options: options);

  Future<Response<T>> patch<T>(String path, {dynamic data, Options? options}) =>
      _dio.patch<T>(path, data: data, options: options);

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Options? options,
  }) => _dio.delete<T>(path, data: data, options: options);

  // ---------- private ----------

  LogInterceptor _buildLogInterceptor() => LogInterceptor(
    requestBody: true,
    responseBody: true,
    requestHeader: false, // avoid logging tokens in headers
    error: true,
    logPrint: (obj) => log('${LogTags.dio} $obj'),
  );
}
