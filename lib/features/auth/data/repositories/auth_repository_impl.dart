import 'package:fpdart/fpdart.dart';
import '../../../../core/error/error_handler.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/services/token_service.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/login_request_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final TokenService _tokenService;

  const AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required TokenService tokenService,
  })  : _remote = remote,
        _tokenService = tokenService;

  @override
  EitherFailure<UserEntity> login({
    required String email,
    required String password,
  }) async {
    try {
      final model = await _remote.login(
        LoginRequestModel(email: email, password: password),
      );

      // Persist tokens immediately after login
      await _tokenService.saveTokens(
        accessToken: model.accessToken,
        refreshToken: model.refreshToken,
      );

      return Right(model);
    } on AppException catch (e) {
      return Left(ErrorHandler.toFailure(e));
    }
  }

  @override
  EitherFailure<void> logout() async {
    try {
      await _remote.logout();
      await _tokenService.clearTokens();
      return const Right(null);
    } on AppException catch (e) {
      // Clear tokens even if API call fails
      await _tokenService.clearTokens();
      return Left(ErrorHandler.toFailure(e));
    }
  }
}
