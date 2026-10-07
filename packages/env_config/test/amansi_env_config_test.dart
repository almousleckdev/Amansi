import 'package:amansi_env_config/amansi_env_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EnvValidator', () {
    test('require returns the value when present and non-empty', () {
      final validator = EnvValidator({'API_BASE_URL': 'https://api.example.com'});

      expect(validator.require('API_BASE_URL'), 'https://api.example.com');
    });

    test('require throws EnvValidationException when the value is missing', () {
      final validator = EnvValidator({});

      expect(
        () => validator.require('API_BASE_URL'),
        throwsA(isA<EnvValidationException>()),
      );
    });

    test('requireAll throws listing every missing key at once', () {
      final validator = EnvValidator({'API_BASE_URL': 'https://api.example.com'});

      expect(
        () => validator.requireAll(['API_BASE_URL', 'ENVIRONMENT']),
        throwsA(
          isA<EnvValidationException>()
              .having((e) => e.missingKeys, 'missingKeys', ['ENVIRONMENT']),
        ),
      );
    });

    test('requireAll does not throw when every key is present and non-empty', () {
      final validator = EnvValidator({
        'API_BASE_URL': 'https://api.example.com',
        'ENVIRONMENT': 'development',
      });

      expect(() => validator.requireAll(['API_BASE_URL', 'ENVIRONMENT']), returnsNormally);
    });

    test('treats an empty string the same as a missing key', () {
      final validator = EnvValidator({'API_BASE_URL': ''});

      expect(
        () => validator.require('API_BASE_URL'),
        throwsA(isA<EnvValidationException>()),
      );
    });
  });
}
