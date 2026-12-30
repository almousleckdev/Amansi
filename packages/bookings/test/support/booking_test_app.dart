import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

Widget bookingTestApp(Widget child, {String locale = 'fr', TargetPlatform platform = TargetPlatform.android}) =>
    MaterialApp(
      theme: ThemeData(platform: platform),
      locale: Locale(locale),
      supportedLocales: const [Locale('fr'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
