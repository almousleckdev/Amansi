import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import 'session_gate.dart';

class VendorApp extends StatelessWidget {
  const VendorApp({super.key});

  static const defaultLocale = Locale('fr');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: defaultLocale,
      theme: AmansiTheme.material(),
      builder: (context, child) =>
          AmansiTextScaleGuard(child: AmansiSystemBarInset(child: child ?? const SizedBox.shrink())),
      home: const SessionGate(),
    );
  }
}
