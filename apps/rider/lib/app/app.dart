import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/rider_onboarding/presentation/screens/rider_onboarding_flow.dart';
import '../l10n/generated/app_localizations.dart';

class RiderApp extends ConsumerWidget {
  const RiderApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => 'Amansi Driver',
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AmansiColors.primary,
          primary: AmansiColors.primary,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: AmansiColors.surface,
      ),
      home: RiderOnboardingFlow(
        onApproved: () {},
      ),
    );
  }
}
