import 'package:fpdart/fpdart.dart';

import '../error/failures.dart';

/// Standard return type for all repository/usecase calls.
/// Left = failure, Right = success value.
typedef EitherFailure<T> = Future<Either<Failure, T>>;

/// JSON map shorthand.
typedef JsonMap = Map<String, dynamic>;
