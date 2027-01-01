import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/table_visit/application/table_link.dart';

void main() {
  const code = 'a1b2c3d4e5f6a1b2c3d4e5f6';

  for (final link in [
    'https://naddinaexpress.com/t/$code',
    ' https://naddinaexpress.com/t/$code ',
    'https://naddinaexpress.com/fr/t/$code',
    '/t/$code',
  ]) {
    test('"$link" is a table', () => expect(TableLink.codeIn(link), code));
  }

  for (final link in [
    null,
    '',
    '/',
    code,
    'https://naddinaexpress.com/r/$code',
    'https://naddinaexpress.com/t/',
    'https://naddinaexpress.com/t/$code/menu',
    'https://naddinaexpress.com/t/..%2Forders',
    'https://[',
  ]) {
    test('"$link" is not a table', () => expect(TableLink.codeIn(link), isNull));
  }
}
