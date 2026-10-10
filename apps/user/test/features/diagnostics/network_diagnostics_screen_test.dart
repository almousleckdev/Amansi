import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/external_actions_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/data/location_permission_status.dart';
import 'package:user_app/features/diagnostics/presentation/providers/network_diagnostics_provider.dart';
import 'package:user_app/features/diagnostics/presentation/screens/network_diagnostics_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../core/platform/support/fake_external_actions.dart';
import '../../support/push_test_overrides.dart';
import 'support/fake_location_service.dart';
import 'support/fake_server_probe.dart';

void main() {
  Future<AppLocalizations> pump(
    WidgetTester tester, {
    FakeServerProbe? probe,
    FakeLocationService? location,
    FakeExternalActions? external,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...pushTestOverrides(),
          serverProbeProvider.overrideWithValue(probe ?? FakeServerProbe()),
          locationServiceProvider.overrideWithValue(location ?? FakeLocationService()),
          externalActionsProvider.overrideWithValue(external ?? FakeExternalActions()),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: NetworkDiagnosticsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byType(NetworkDiagnosticsScreen)));
  }

  testWidgets('reports a reachable server with its response time', (tester) async {
    final l10n = await pump(tester);

    expect(find.text(l10n.diagnosticsAllGood), findsOneWidget);
    expect(find.text(l10n.diagnosticsServerReachable(42)), findsOneWidget);
  });

  testWidgets('says plainly when the servers cannot be reached', (tester) async {
    final l10n = await pump(tester, probe: FakeServerProbe(reachable: false));

    expect(find.text(l10n.diagnosticsProblemFound), findsOneWidget);
    expect(find.text(l10n.diagnosticsServerUnreachable), findsOneWidget);
  });

  testWidgets('shows a blocked location permission', (tester) async {
    final l10n = await pump(tester, location: FakeLocationService(permission: LocationPermissionStatus.deniedForever));

    expect(find.text(l10n.pushStatusBlocked), findsWidgets);
  });

  testWidgets('running the check again probes the server once more', (tester) async {
    final probe = FakeServerProbe();
    await pump(tester, probe: probe);

    await tester.tap(find.byKey(NetworkDiagnosticsScreen.rerunKey));
    await tester.pumpAndSettle();

    expect(probe.checks, 2);
  });

  testWidgets('offers to open the phone settings', (tester) async {
    final external = FakeExternalActions();
    await pump(tester, external: external);

    await tester.tap(find.byKey(NetworkDiagnosticsScreen.settingsKey));
    await tester.pump();

    expect(external.openedAppSettings, 1);
  });
}
