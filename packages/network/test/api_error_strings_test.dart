import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const french = FrenchApiErrorStrings();

  test('a lost connection, too many tries and an ended session each have their own words', () {
    String describe(ApiErrorKind kind) => french.describe(ApiException(kind: kind, detail: 'why'));

    expect(describe(ApiErrorKind.network), french.network);
    expect(describe(ApiErrorKind.rateLimited), french.rateLimited);
    expect(describe(ApiErrorKind.expired), french.codeExpired);
    expect(describe(ApiErrorKind.sessionExpired), french.sessionExpired);
    expect(describe(ApiErrorKind.unknown), french.generic);
  });

  test('a refused login uses the words of the screen', () {
    const failure = ApiException(kind: ApiErrorKind.invalidCredentials, detail: 'why');

    expect(french.describe(failure, invalidCredentialsMessage: 'Code incorrect'), 'Code incorrect');
    expect(french.describe(failure), 'why');
  });

  test('English has its own words', () {
    expect(const EnglishApiErrorStrings().network, isNot(french.network));
  });
}
