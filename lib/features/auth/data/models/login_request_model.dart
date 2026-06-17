import '../../../../core/utils/typedefs.dart';

class LoginRequestModel {
  final String email;
  final String password;

  const LoginRequestModel({required this.email, required this.password});

  JsonMap toJson() => {'email': email, 'password': password};
}
