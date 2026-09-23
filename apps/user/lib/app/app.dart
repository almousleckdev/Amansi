import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../features/user_auth/presentation/screens/splash_screen.dart';
import '../l10n/generated/app_localizations.dart';

class CustomerApp extends StatelessWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Amansi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AmansiColors.primary,
          primary: AmansiColors.primary,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: AmansiColors.surface,
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: (deviceLocales, supportedLocales) {
        if (deviceLocales != null) {
          for (final deviceLocale in deviceLocales) {
            for (final supportedLocale in supportedLocales) {
              if (supportedLocale.languageCode == deviceLocale.languageCode) {
                return supportedLocale;
              }
            }
          }
        }
        return const Locale('fr');
      },
      home: const SplashScreen(),
    );
  }
}
