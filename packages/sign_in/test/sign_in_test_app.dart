import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pumpSignIn(WidgetTester tester, Widget home, {Locale locale = const Locale('fr')}) => tester.pumpWidget(
  MaterialApp(
    locale: locale,
    supportedLocales: const [Locale('fr'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: home,
  ),
);
