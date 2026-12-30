import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final provider = AsyncNotifierProvider<LanguageNotifier, Locale>(() => LanguageNotifier(storageKey: 'app.locale'));

  Future<ProviderContainer> containerWith(Map<String, Object> saved) async {
    SharedPreferences.setMockInitialValues(saved);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(provider.future);
    return container;
  }

  test('starts in French, also when the saved language is not offered', () async {
    for (final saved in <Map<String, Object>>[
      {},
      {'app.locale': 'zh'},
    ]) {
      final container = await containerWith(saved);
      expect(container.read(provider).value, const Locale('fr'));
    }
  });

  test('finds the saved language again', () async {
    final container = await containerWith({'app.locale': 'en'});
    expect(container.read(provider).value, const Locale('en'));
  });

  test('a choice is used at once and remembered', () async {
    final container = await containerWith({});
    await container.read(provider.notifier).choose(const Locale('en'));

    expect(container.read(provider).value, const Locale('en'));
    expect((await SharedPreferences.getInstance()).getString('app.locale'), 'en');
  });

  test('each language is shown under its own name', () {
    expect(AppLanguage.values.map((language) => language.label), ['Français', 'English']);
    expect(AppLanguage.of(const Locale('en')), AppLanguage.english);
  });
}
