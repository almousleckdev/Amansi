import 'package:amansi_env_config/amansi_env_config.dart';

class CustomerEnvConfig extends EnvConfig {
  const CustomerEnvConfig({
    required super.apiBaseUrl,
    super.placesApiKey,
    super.websiteUrl,
    super.supportPhone,
    super.supportEmail,
    this.googleServerClientId = '',
    this.useDeviceLocation = true,
    this.privacyEmail = _privacyEmail,
    this.playStoreUrl = _playStoreUrl,
    this.appStoreUrl = '',
  });

  CustomerEnvConfig.fromDartDefines()
    : googleServerClientId = const String.fromEnvironment(
        'GOOGLE_SERVER_CLIENT_ID',
        defaultValue: '484281872426-solemale7mac4dt1rie7pqalh4dt1uhm.apps.googleusercontent.com',
      ),
      useDeviceLocation = const bool.fromEnvironment('USE_DEVICE_LOCATION', defaultValue: true),
      privacyEmail = const String.fromEnvironment('PRIVACY_EMAIL', defaultValue: _privacyEmail),
      playStoreUrl = const String.fromEnvironment('PLAY_STORE_URL', defaultValue: _playStoreUrl),
      appStoreUrl = const String.fromEnvironment('APP_STORE_URL'),
      super.fromDartDefines();

  static const _privacyEmail = 'info@naddinaexpress.com';
  static const _playStoreUrl = 'https://play.google.com/store/apps/details?id=com.amansi.user';

  final String googleServerClientId;
  final bool useDeviceLocation;
  final String privacyEmail;
  final String playStoreUrl;
  final String appStoreUrl;
}
