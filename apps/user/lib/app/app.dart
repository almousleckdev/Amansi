import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/calls/customer_call_scope.dart';
import '../core/order_progress/order_progress_scope.dart';
import '../core/providers/locale_provider.dart';
import '../core/providers/root_navigator_key_provider.dart';
import '../features/table_visit/presentation/table_route.dart';
import '../l10n/generated/app_localizations.dart';
import 'start_routes.dart';

class CustomerApp extends ConsumerWidget {
  const CustomerApp({super.key, this.showsSplash = true});

  final bool showsSplash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomerCallScope(
      child: OrderProgressScope(
        child: MaterialApp(
          navigatorKey: ref.watch(rootNavigatorKeyProvider),
          title: 'Naddina',
          debugShowCheckedModeBanner: false,
          theme: AmansiTheme.material(),
          locale: AppLanguage.of(ref.watch(localeProvider).valueOrNull).locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => CallOverlay(
            child: AmansiSplashGate(
              enabled: showsSplash,
              child: AmansiSystemBarInset(child: child ?? const SizedBox.shrink()),
            ),
          ),
          onGenerateRoute: tableRouteOf,
          onGenerateInitialRoutes: startRoutes,
        ),
      ),
    );
  }
}
