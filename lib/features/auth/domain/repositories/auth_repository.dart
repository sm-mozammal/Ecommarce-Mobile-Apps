import '../../../../core/utils/typedefs.dart';
import '../entities/user_entity.dart';

abstract interface class AuthRepository {
  /// POST /auth/login → [UserEntity] or [Failure]
  EitherFailure<UserEntity> login({
    required String email,
    required String password,
  });

  /// POST /auth/logout
  EitherFailure<void> logout();
}
