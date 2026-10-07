import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/locale_provider.dart';
import '../core/providers/root_navigator_key_provider.dart';
import '../features/user_auth/presentation/screens/splash_screen.dart';
import '../l10n/generated/app_localizations.dart';

class CustomerApp extends ConsumerWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider).value;
    return MaterialApp(
      navigatorKey: ref.watch(rootNavigatorKeyProvider),
      title: 'Amansi',
      debugShowCheckedModeBanner: false,
      theme: AmansiTheme.material(),
      locale: locale,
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
