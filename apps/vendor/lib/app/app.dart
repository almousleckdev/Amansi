import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/locale_provider.dart';
import '../l10n/generated/app_localizations.dart';
import 'session_gate.dart';

class VendorApp extends ConsumerWidget {
  const VendorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: AppLanguage.of(ref.watch(localeProvider).valueOrNull).locale,
      theme: AmansiTheme.material(),
      builder: (context, child) => AmansiTextScaleGuard(
        child: AmansiSplashGate(child: AmansiSystemBarInset(child: child ?? const SizedBox.shrink())),
      ),
      home: const SessionGate(),
    );
  }
}
