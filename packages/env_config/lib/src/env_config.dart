import 'package:flutter/foundation.dart';

import 'api_base_url.dart';
import 'public_contacts.dart';

class EnvConfig {
  const EnvConfig({
    required this.apiBaseUrl,
    this.placesApiKey = '',
    this.websiteUrl = defaultWebsiteUrl,
    this.supportPhone = defaultSupportPhone,
    this.supportEmail = defaultSupportEmail,
  });

  EnvConfig.fromDartDefines()
    : this(
        apiBaseUrl: resolveApiBaseUrl(
          configured: const String.fromEnvironment('API_BASE_URL'),
          isRelease: kReleaseMode,
        ),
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
