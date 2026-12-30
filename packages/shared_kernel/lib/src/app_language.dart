import 'package:flutter/widgets.dart';

enum AppLanguage {
  french(Locale('fr'), 'Français'),
  english(Locale('en'), 'English');

  const AppLanguage(this.locale, this.label);

  factory AppLanguage.of(Locale? locale) =>
      values.firstWhere((language) => language.locale.languageCode == locale?.languageCode, orElse: () => french);

  final Locale locale;
  final String label;
}
