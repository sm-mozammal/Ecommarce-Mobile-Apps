import 'package:equatable/equatable.dart';

/// Domain-layer error types. Features depend on these, never on exceptions.
abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;

  const Failure({required this.message, this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];

  @override
  String toString() => '$runtimeType(message: $message)';
}

class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.statusCode});
}

class NetworkFailure extends Failure {
  const NetworkFailure({required super.message}) : super(statusCode: null);
}

class CacheFailure extends Failure {
  const CacheFailure({required super.message}) : super(statusCode: null);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    super.message = 'Session expired. Please login again.',
  }) : super(statusCode: 401);
}
