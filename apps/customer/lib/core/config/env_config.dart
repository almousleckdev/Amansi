import 'package:amansi_env_config/amansi_env_config.dart';

class EnvConfig {
  const EnvConfig({required this.apiBaseUrl, required this.environment});

  final String apiBaseUrl;
  final String environment;

  factory EnvConfig.fromDartDefines() {
    final validator = EnvValidator(const {
      'API_BASE_URL': String.fromEnvironment('API_BASE_URL'),
      'ENVIRONMENT': String.fromEnvironment('ENVIRONMENT'),
    });
    validator.requireAll(['API_BASE_URL', 'ENVIRONMENT']);
    return EnvConfig(
      apiBaseUrl: validator.require('API_BASE_URL'),
      environment: validator.require('ENVIRONMENT'),
    );
  }
}
