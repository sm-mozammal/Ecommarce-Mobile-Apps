/// Environment configuration loaded from compile-time defines.
/// Pass via: flutter run --dart-define=BASE_URL=https://api.example.com
class Env {
  Env._();

  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: "http://10.0.2.2:8000/api",
  );

  static const String environment = String.fromEnvironment(
    'ENV',
    defaultValue: 'development',
  );

  static bool get isProduction => environment == 'production';
  static bool get isDevelopment => environment == 'development';
}
