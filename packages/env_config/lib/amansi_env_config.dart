export 'src/api_base_url.dart';
export 'src/env_config.dart';
export 'src/public_contacts.dart';

class EnvValidationException implements Exception {
  EnvValidationException(this.missingKeys);

  final List<String> missingKeys;

  @override
  String toString() => 'Missing required environment configuration: ${missingKeys.join(', ')}';
}

class EnvValidator {
  EnvValidator(this.values);

  final Map<String, String> values;

  bool _isMissing(String key) {
    final value = values[key];
    return value == null || value.isEmpty;
  }

  String require(String key) {
    if (_isMissing(key)) {
      throw EnvValidationException([key]);
    }
    return values[key]!;
  }

  void requireAll(List<String> keys) {
    final missing = keys.where(_isMissing).toList();
    if (missing.isNotEmpty) {
      throw EnvValidationException(missing);
    }
  }
}
