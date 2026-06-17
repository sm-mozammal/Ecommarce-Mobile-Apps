import 'env.dart';

/// Central app config. All timeout/header constants live here.
class AppConfig {
  AppConfig._();

  static String get baseUrl => Env.baseUrl;

  // Timeouts (milliseconds)
  static const int connectTimeoutMs = 10000;
  static const int receiveTimeoutMs = 15000;
  static const int sendTimeoutMs = 10000;

  // Auth
  static const String refreshTokenEndpoint = '/users/token/refresh/';
  static const String loginEndpoint = '/login/';
  static const String logoutEndpoint = '/auth/logout';

  // Headers
  static const String authorizationHeader = 'Authorization';
  static const String contentTypeHeader = 'Content-Type';
  static const String acceptHeader = 'Accept';
  static const String contentTypeJson = 'application/json';

  // Retry
  static const int maxRetryAttempts = 3;
  static const int retryBaseDelayMs = 1000; // doubles each attempt
}
