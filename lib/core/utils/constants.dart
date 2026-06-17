// App-wide string/int constants. Never scatter magic values in features.

class StorageKeys {
  StorageKeys._();

  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
}

class ApiFields {
  ApiFields._();

  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String data = 'data';
  static const String message = 'message';
  static const String errors = 'errors';
}

class LogTags {
  LogTags._();

  static const String dio = '[DioClient]';
  static const String auth = '[AuthInterceptor]';
  static const String retry = '[RetryInterceptor]';
  static const String token = '[TokenService]';
}
