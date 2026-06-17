import '../../../../core/utils/typedefs.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repository;

  const LoginUseCase({required AuthRepository repository})
      : _repository = repository;

  EitherFailure<UserEntity> call({
    required String email,
    required String password,
  }) =>
      _repository.login(email: email, password: password);
}
