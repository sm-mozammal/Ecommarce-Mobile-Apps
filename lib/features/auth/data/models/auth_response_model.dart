import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/user_entity.dart';

class AuthResponseModel extends UserEntity {
  const AuthResponseModel({
    required super.id,
    required super.name,
    required super.email,
    required super.accessToken,
    required super.refreshToken,
  });

  factory AuthResponseModel.fromJson(JsonMap json) {
    // Supports both flat and nested { user: {}, tokens: {} } shapes
    final user = json['user'] as JsonMap? ?? json;
    final tokens = json['tokens'] as JsonMap? ?? json;

    return AuthResponseModel(
      id: user['id']?.toString() ?? '',
      name: user['name'] as String? ?? '',
      email: user['email'] as String? ?? '',
      accessToken: tokens['access_token'] as String? ?? '',
      refreshToken: tokens['refresh_token'] as String? ?? '',
    );
  }

  JsonMap toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'access_token': accessToken,
        'refresh_token': refreshToken,
      };
}
