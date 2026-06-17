/// Base exception for all app exceptions.
abstract class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException({required this.message, this.statusCode});

  @override
  String toString() => '$runtimeType(statusCode: $statusCode, message: $message)';
}

/// Server returned error response (4xx/5xx).
class ServerException extends AppException {
  const ServerException({required super.message, super.statusCode});
}

/// Local cache read/write failure.
class CacheException extends AppException {
  const CacheException({required super.message}) : super(statusCode: null);
}

/// No internet / socket / timeout failures.
class NetworkException extends AppException {
  const NetworkException({required super.message}) : super(statusCode: null);
}

/// 401 returned and token refresh also failed.
class UnauthorizedException extends AppException {
  const UnauthorizedException({
    super.message = 'Session expired. Please login again.',
  }) : super(statusCode: 401);
}
