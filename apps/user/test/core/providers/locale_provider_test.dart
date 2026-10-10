import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_app/core/providers/locale_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('defaults to null (device locale) when nothing was ever saved', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final locale = await container.read(localeProvider.future);

    expect(locale, isNull);
  });

  test('setLocale persists the choice and updates state', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(localeProvider.future);

    await container.read(localeProvider.notifier).setLocale(const Locale('en'));

    expect(container.read(localeProvider).value, const Locale('en'));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('amansi.locale'), 'en');
  });

  test('a previously saved locale is restored on the next build', () async {
    SharedPreferences.setMockInitialValues({'amansi.locale': 'fr'});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final locale = await container.read(localeProvider.future);

    expect(locale, const Locale('fr'));
  });
}
