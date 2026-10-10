class EnvConfig {
  const EnvConfig({
    required this.apiBaseUrl,
    required this.environment,
    required this.placesApiKey,
    this.googleServerClientId = '',
    this.useDeviceLocation = true,
    this.websiteUrl = 'https://amansi.com',
    this.supportPhone = '+22371765809',
    this.supportEmail = 'info@amansi.com',
    this.playStoreUrl = 'https://play.google.com/store/apps/details?id=com.amansi.user',
    this.appStoreUrl = '',
  });

  final String apiBaseUrl;
  final String environment;
  final String placesApiKey;
  final String googleServerClientId;
  final bool useDeviceLocation;
  final String websiteUrl;
  final String supportPhone;
  final String supportEmail;
  final String playStoreUrl;
  final String appStoreUrl;

  factory EnvConfig.fromDartDefines() {
    return EnvConfig(
      apiBaseUrl: const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://192.168.1.72:8080'),
      environment: const String.fromEnvironment('ENVIRONMENT', defaultValue: 'development'),
      placesApiKey: const String.fromEnvironment('PLACES_API_KEY'),
      googleServerClientId: const String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID'),
      useDeviceLocation: const bool.fromEnvironment('USE_DEVICE_LOCATION', defaultValue: true),
      websiteUrl: const String.fromEnvironment('WEBSITE_URL', defaultValue: 'https://amansi.com'),
      supportPhone: const String.fromEnvironment('SUPPORT_PHONE', defaultValue: '+22371765809'),
      supportEmail: const String.fromEnvironment('SUPPORT_EMAIL', defaultValue: 'info@amansi.com'),
      playStoreUrl: const String.fromEnvironment(
        'PLAY_STORE_URL',
        defaultValue: 'https://play.google.com/store/apps/details?id=com.amansi.user',
      ),
      appStoreUrl: const String.fromEnvironment('APP_STORE_URL'),
    );
  }
}
