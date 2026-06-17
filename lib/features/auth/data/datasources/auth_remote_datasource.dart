import 'package:dio/dio.dart';

import '../../../../core/error/error_handler.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/typedefs.dart';
import '../models/auth_response_model.dart';
import '../models/login_request_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthResponseModel> login(LoginRequestModel request);
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioClient _client;

  const AuthRemoteDataSourceImpl({required DioClient client}) : _client = client;

  @override
  Future<AuthResponseModel> login(LoginRequestModel request) async {
    try {
      final res = await _client.post<JsonMap>(
        '/users/login/',
        data: request.toJson(),
      );
      return AuthResponseModel.fromJson(res.data!['data'] as JsonMap);
    } on DioException catch (e) {
      throw ErrorHandler.fromDioException(e);
    } catch (e) {
      throw ServerException(message: 'Unexpected error: $e');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _client.post<void>('/auth/logout');
    } on DioException catch (e) {
      throw ErrorHandler.fromDioException(e);
    }
  }
}
