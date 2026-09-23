
class EnvConfig {
  const EnvConfig({required this.apiBaseUrl, required this.environment});

  final String apiBaseUrl;
  final String environment;

  factory EnvConfig.fromDartDefines() {
    return EnvConfig(
      apiBaseUrl: const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://192.168.1.72:8080'),
      //192.168.1.72
      environment: const String.fromEnvironment('ENVIRONMENT', defaultValue: 'development'),
    );
  }
}
