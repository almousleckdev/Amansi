import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_language.dart';

class LanguageNotifier extends AsyncNotifier<Locale> {
  LanguageNotifier({required this.storageKey});

  final String storageKey;

  @override
  Future<Locale> build() async {
    final saved = (await SharedPreferences.getInstance()).getString(storageKey);
    return AppLanguage.of(saved == null ? null : Locale(saved)).locale;
  }

  Future<void> choose(Locale locale) async {
    state = AsyncData(locale);
    await (await SharedPreferences.getInstance()).setString(storageKey, locale.languageCode);
  }
}
