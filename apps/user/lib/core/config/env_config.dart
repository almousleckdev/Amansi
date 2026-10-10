class EnvConfig {
  const EnvConfig({required this.apiBaseUrl, required this.environment, required this.placesApiKey});

  final String apiBaseUrl;
  final String environment;
  final String placesApiKey;

  factory EnvConfig.fromDartDefines() {
    return EnvConfig(
      apiBaseUrl: const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://192.168.1.72:8080'),
      environment: const String.fromEnvironment('ENVIRONMENT', defaultValue: 'development'),
      placesApiKey: const String.fromEnvironment(
        'PLACES_API_KEY',
        defaultValue: 'AIzaSyDbBmzf4ArFhyzopkJb46iwRkdAo_B5MCg',
      ),
    );
  }
}
