import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_app/core/providers/locale_provider.dart';
import 'package:user_app/features/profile/presentation/screens/privacy_screen.dart';
import 'package:user_app/features/profile/presentation/screens/settings_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

Widget _harness({VoidCallback? clearCache, TargetPlatform platform = TargetPlatform.android}) {
  return ProviderScope(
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
      appName: 'Amansi',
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

  testWidgets('tapping a not-yet-implemented row shows a coming-soon message', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = _l10n(tester);
    await tester.tap(find.text(l10n.networkDiagnosticsTitle));
    await tester.pump();

    expect(find.text(l10n.featureComingSoonMessage), findsOneWidget);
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
