import 'package:amansi_env_config/amansi_env_config.dart';
import 'package:flutter/foundation.dart';

class EnvConfig {
  const EnvConfig({
    required this.apiBaseUrl,
    required this.environment,
    required this.placesApiKey,
    this.websiteUrl = defaultWebsiteUrl,
    this.supportPhone = defaultSupportPhone,
    this.supportEmail = defaultSupportEmail,
  });

  final String apiBaseUrl;
  final String environment;
  final String placesApiKey;
  final String websiteUrl;
  final String supportPhone;
  final String supportEmail;

  factory EnvConfig.fromDartDefines() {
    return EnvConfig(
      apiBaseUrl: resolveApiBaseUrl(configured: const String.fromEnvironment('API_BASE_URL'), isRelease: kReleaseMode),
      environment: const String.fromEnvironment('ENVIRONMENT', defaultValue: 'development'),
      placesApiKey: const String.fromEnvironment('PLACES_API_KEY', defaultValue: ''),
      websiteUrl: const String.fromEnvironment('WEBSITE_URL', defaultValue: defaultWebsiteUrl),
      supportPhone: const String.fromEnvironment('SUPPORT_PHONE', defaultValue: defaultSupportPhone),
      supportEmail: const String.fromEnvironment('SUPPORT_EMAIL', defaultValue: defaultSupportEmail),
    );
  }
}
