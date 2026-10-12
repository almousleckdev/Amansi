import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_app/core/providers/locale_provider.dart';
import 'package:user_app/core/providers/external_actions_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/diagnostics/presentation/providers/network_diagnostics_provider.dart';
import 'package:user_app/features/diagnostics/presentation/screens/network_diagnostics_screen.dart';
import 'package:user_app/features/profile/presentation/screens/privacy_screen.dart';
import 'package:user_app/features/profile/presentation/screens/settings_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../core/platform/support/fake_external_actions.dart';
import '../../support/push_test_overrides.dart';
import '../diagnostics/support/fake_location_service.dart';
import '../diagnostics/support/fake_server_probe.dart';

Widget _harness({
  VoidCallback? clearCache,
  TargetPlatform platform = TargetPlatform.android,
  FakeExternalActions? external,
}) {
  return ProviderScope(
    overrides: [
      ...pushTestOverrides(),
      serverProbeProvider.overrideWithValue(FakeServerProbe()),
      locationServiceProvider.overrideWithValue(FakeLocationService()),
      if (external != null) externalActionsProvider.overrideWithValue(external),
    ],
    child: MaterialApp(
      theme: ThemeData(platform: platform),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: clearCache == null ? const SettingsScreen() : SettingsScreen(clearCache: clearCache),
    ),
  );
}

AppLocalizations _l10n(WidgetTester tester) => AppLocalizations.of(tester.element(find.byType(SettingsScreen)));

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'Naddina',
      packageName: 'com.amansi.user',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  testWidgets('shows the app version once loaded', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.textContaining('1.0.0'), findsOneWidget);
  });

  testWidgets('tapping Privacy management opens the privacy screen', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.text(_l10n(tester).privacyManagementTitle));
    await tester.pumpAndSettle();

    expect(find.byType(PrivacyScreen), findsOneWidget);
  });

  testWidgets('Network diagnostics opens the diagnostics screen', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.text(_l10n(tester).networkDiagnosticsTitle));
    await tester.pumpAndSettle();

    expect(find.byType(NetworkDiagnosticsScreen), findsOneWidget);
  });

  testWidgets('Terms of use and Privacy Policy open the matching website pages', (tester) async {
    final external = FakeExternalActions();
    await tester.pumpWidget(_harness(external: external));
    await tester.pumpAndSettle();

    final l10n = _l10n(tester);
    await tester.tap(find.text(l10n.termsOfUseTitle));
    await tester.pump();
    await tester.tap(find.text(l10n.privacyPolicyAction));
    await tester.pump();

    expect(external.openedLinks.map((uri) => uri.toString()), [
      'https://naddinaexpress.com/en/legal/terms',
      'https://naddinaexpress.com/en/legal/privacy',
    ]);
  });

  testWidgets('Rate us opens the store listing', (tester) async {
    final external = FakeExternalActions();
    await tester.pumpWidget(_harness(external: external));
    await tester.pumpAndSettle();

    await tester.tap(find.text(_l10n(tester).rateUsTitle));
    await tester.pump();

    expect(external.openedLinks.single.toString(), contains('play.google.com'));
  });

  testWidgets('tapping Clear cache actually clears the image cache and shows a confirmation', (tester) async {
    var cleared = false;
    await tester.pumpWidget(_harness(clearCache: () => cleared = true));
    await tester.pumpAndSettle();

    final l10n = _l10n(tester);
    await tester.tap(find.text(l10n.clearCacheAction));
    await tester.pump();

    expect(cleared, isTrue);
    expect(find.text(l10n.cacheClearedMessage), findsOneWidget);
  });

  testWidgets('shows the current language on the language row', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = _l10n(tester);
    expect(find.text(l10n.languageFeatureLabel), findsOneWidget);
    expect(find.text(l10n.englishLanguageLabel), findsOneWidget);
  });

  testWidgets('choosing French on Android saves the language from a Material bottom sheet', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = _l10n(tester);
    await tester.tap(find.text(l10n.languageFeatureLabel));
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoActionSheet), findsNothing);
    await tester.tap(find.widgetWithText(ListTile, l10n.frenchLanguageLabel));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(find.byType(SettingsScreen)));
    expect(container.read(localeProvider).value, const Locale('fr'));
  });

  testWidgets('choosing English on iOS saves the language from a Cupertino action sheet', (tester) async {
    await tester.pumpWidget(_harness(platform: TargetPlatform.iOS));
    await tester.pumpAndSettle();

    final l10n = _l10n(tester);
    await tester.tap(find.text(l10n.languageFeatureLabel));
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoActionSheet), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
    await tester.tap(find.text(l10n.englishLanguageLabel).last);
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(find.byType(SettingsScreen)));
    expect(container.read(localeProvider).value, const Locale('en'));
  });
}
