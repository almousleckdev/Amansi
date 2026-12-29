import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/calls/rider_call_scope.dart';
import '../features/settings/presentation/providers/locale_controller.dart';
import '../l10n/generated/app_localizations.dart';
import 'session_gate.dart';

class RiderApp extends ConsumerWidget {
  const RiderApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RiderCallScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) => 'Naddina Rider',
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        locale: ref.watch(localeProvider).valueOrNull ?? LocaleController.defaultLocale,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AmansiTheme.material(),
        builder: (context, child) => AmansiTextScaleGuard(
          child: CallOverlay(child: AmansiSystemBarInset(child: child ?? const SizedBox.shrink())),
        ),
        home: const SessionGate(),
      ),
    );
  }
}
