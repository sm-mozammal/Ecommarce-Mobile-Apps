import 'package:dio/dio.dart';

import 'exceptions.dart';
import 'failures.dart';

/// Centralised converter: DioException → AppException → Failure.
/// Features call [toFailure] directly from catch blocks.
class ErrorHandler {
  ErrorHandler._();

  /// DioException → typed AppException.
  static AppException fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException(message: 'Request timed out. Check connection.');

      case DioExceptionType.connectionError:
        return const NetworkException(message: 'No internet connection.');

      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final serverMessage = _extractMessage(e.response);

        if (statusCode == 401) {
          return UnauthorizedException(message: serverMessage ?? 'Unauthorized.');
        }
        return ServerException(
          message: serverMessage ?? 'Server error occurred.',
          statusCode: statusCode,
        );

      case DioExceptionType.cancel:
        return const NetworkException(message: 'Request was cancelled.');

      case DioExceptionType.unknown:
      default:
        // Wrap dart:io SocketException and others
        if (e.error != null && e.error.toString().contains('SocketException')) {
          return const NetworkException(message: 'No internet connection.');
        }
        return ServerException(
          message: e.message ?? 'An unexpected error occurred.',
        );
    }
  }

  /// AppException → domain Failure.
  static Failure toFailure(AppException exception) {
    return switch (exception) {
      UnauthorizedException() => UnauthorizedFailure(message: exception.message),
      NetworkException() => NetworkFailure(message: exception.message),
      CacheException() => CacheFailure(message: exception.message),
      ServerException() => ServerFailure(
          message: exception.message,
          statusCode: exception.statusCode,
        ),
      _ => ServerFailure(message: exception.message),
    };
  }

  /// DioException → Failure (convenience shortcut for use in repositories).
  static Failure handleDioException(DioException e) {
    return toFailure(fromDioException(e));
  }

  // ---------- private ----------

  static String? _extractMessage(Response? response) {
    try {
      final data = response?.data;
      if (data is Map<String, dynamic>) {
        return data['message'] as String? ??
            data['error'] as String? ??
            data['detail'] as String?;
      }
    } catch (_) {}
    return null;
  }
}
