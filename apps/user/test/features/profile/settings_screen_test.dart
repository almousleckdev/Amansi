import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:user_app/features/profile/presentation/screens/privacy_screen.dart';
import 'package:user_app/features/profile/presentation/screens/settings_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Amansi',
      packageName: 'com.amansi.user',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  testWidgets('shows the app version once loaded', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SettingsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('1.0.0'), findsOneWidget);
  });

  testWidgets('tapping Privacy management opens the privacy screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SettingsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(SettingsScreen)));
    await tester.tap(find.text(l10n.privacyManagementTitle));
    await tester.pumpAndSettle();

    expect(find.byType(PrivacyScreen), findsOneWidget);
  });

  testWidgets('tapping a not-yet-implemented row shows a coming-soon message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SettingsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(SettingsScreen)));
    await tester.tap(find.text(l10n.networkDiagnosticsTitle));
    await tester.pump();

    expect(find.text(l10n.featureComingSoonMessage), findsOneWidget);
  });

  testWidgets('tapping Clear cache actually clears the image cache and shows a confirmation', (tester) async {
    var cleared = false;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(clearCache: () => cleared = true),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(SettingsScreen)));
    await tester.tap(find.text(l10n.clearCacheAction));
    await tester.pump();

    expect(cleared, isTrue);
    expect(find.text(l10n.cacheClearedMessage), findsOneWidget);
  });
}
