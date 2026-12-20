class EnvConfig {
  const EnvConfig({
    required this.apiBaseUrl,
    required this.environment,
    required this.placesApiKey,
    this.websiteUrl = 'https://naddinaexpress.com',
  });

  final String apiBaseUrl;
  final String environment;
  final String placesApiKey;
  final String websiteUrl;

  factory EnvConfig.fromDartDefines() {
    return EnvConfig(
      apiBaseUrl: const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://192.168.1.72:8080'),
      environment: const String.fromEnvironment('ENVIRONMENT', defaultValue: 'development'),
      placesApiKey: const String.fromEnvironment('PLACES_API_KEY', defaultValue: ''),
      websiteUrl: const String.fromEnvironment('WEBSITE_URL', defaultValue: 'https://naddinaexpress.com'),
    );
  }
}
