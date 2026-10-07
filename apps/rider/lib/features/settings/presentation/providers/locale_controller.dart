import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends AsyncNotifier<Locale> {
  static const _key = 'amansi.driver.locale';
  static const defaultLocale = Locale('fr');
  static const supported = [Locale('fr'), Locale('en')];

  @override
  Future<Locale> build() async {
    final stored = (await SharedPreferences.getInstance()).getString(_key);
    return supported.firstWhere((locale) => locale.languageCode == stored, orElse: () => defaultLocale);
  }

  Future<void> select(Locale locale) async {
    state = AsyncData(locale);
    await (await SharedPreferences.getInstance()).setString(_key, locale.languageCode);
  }
}

final localeProvider = AsyncNotifierProvider<LocaleController, Locale>(LocaleController.new);
