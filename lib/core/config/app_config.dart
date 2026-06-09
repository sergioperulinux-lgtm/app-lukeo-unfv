import 'environment.dart';

class AppConfig {
  static const Environment environment = Environment.dev;
  static bool get useMockData => environment == Environment.dev;
}
