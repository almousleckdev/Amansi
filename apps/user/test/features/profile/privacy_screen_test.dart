import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/profile/presentation/screens/privacy_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

Widget _harness() {
  return const MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: PrivacyScreen(),
  );
}

void main() {
  testWidgets('shows every section grouped under its own heading', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(PrivacyScreen)));
    expect(find.text(l10n.personalInformationSectionTitle), findsOneWidget);
    expect(find.text(l10n.systemManagementSectionTitle), findsOneWidget);
    expect(find.text(l10n.recommendationManagementSectionTitle), findsOneWidget);
    expect(find.text(l10n.privacyProtectionSectionTitle), findsOneWidget);

    await tester.scrollUntilVisible(find.text(l10n.privacyNoticesSectionTitle), 200);
    expect(find.text(l10n.privacyNoticesSectionTitle), findsOneWidget);
  });

  testWidgets('toggling personalized content flips the switch', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final beforeSwitch = tester.widget<Switch>(find.byType(Switch).first);
    expect(beforeSwitch.value, isTrue);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    final afterSwitch = tester.widget<Switch>(find.byType(Switch).first);
    expect(afterSwitch.value, isFalse);
  });

  testWidgets('tapping a chevron row shows a coming-soon message', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(PrivacyScreen)));
    await tester.tap(find.text(l10n.personalInfoDownloadTitle));
    await tester.pump();

    expect(find.text(l10n.featureComingSoonMessage), findsOneWidget);
  });
}
