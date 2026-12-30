import 'package:amansi_env_config/amansi_env_config.dart';
import 'package:flutter/foundation.dart';

class EnvConfig {
  const EnvConfig({
    required this.apiBaseUrl,
    this.placesApiKey = '',
    this.websiteUrl = defaultWebsiteUrl,
    this.supportPhone = defaultSupportPhone,
    this.supportEmail = defaultSupportEmail,
  });

  factory EnvConfig.fromDartDefines() => EnvConfig(
    apiBaseUrl: resolveApiBaseUrl(configured: const String.fromEnvironment('API_BASE_URL'), isRelease: kReleaseMode),
    placesApiKey: const String.fromEnvironment('PLACES_API_KEY'),
    websiteUrl: const String.fromEnvironment('WEBSITE_URL', defaultValue: defaultWebsiteUrl),
    supportPhone: const String.fromEnvironment('SUPPORT_PHONE', defaultValue: defaultSupportPhone),
    supportEmail: const String.fromEnvironment('SUPPORT_EMAIL', defaultValue: defaultSupportEmail),
  );

  final String apiBaseUrl;
  final String placesApiKey;
  final String websiteUrl;
  final String supportPhone;
  final String supportEmail;
}
