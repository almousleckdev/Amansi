import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'session_gate.dart';
import '../features/settings/presentation/providers/locale_controller.dart';
import '../l10n/generated/app_localizations.dart';

class RiderApp extends ConsumerWidget {
  const RiderApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => 'Amansi Driver',
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      locale: ref.watch(localeProvider).valueOrNull,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AmansiColors.primary, primary: AmansiColors.primary),
        useMaterial3: true,
        scaffoldBackgroundColor: AmansiColors.surface,
      ),
      home: const SessionGate(),
    );
  }
}
