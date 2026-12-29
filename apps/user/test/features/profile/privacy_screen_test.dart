import 'package:amansi_network/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/external_actions_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/profile/presentation/screens/my_account_screen.dart';
import 'package:user_app/features/profile/presentation/screens/privacy_screen.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../core/platform/support/fake_external_actions.dart';
import '../../support/push_test_overrides.dart';
import 'support/fakes.dart';

Widget _harness(FakeExternalActions external, {bool signedIn = true}) {
  return ProviderScope(
    overrides: [
      externalActionsProvider.overrideWithValue(external),
      isSignedInProvider.overrideWithValue(signedIn),
      customerProfileRepositoryProvider.overrideWithValue(FakeCustomerProfileRepository()),
      authTokenStoreProvider.overrideWithValue(FakeAuthTokenStore()),
      ...pushTestOverrides(),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PrivacyScreen(),
    ),
  );
}

AppLocalizations _l10n(WidgetTester tester) => AppLocalizations.of(tester.element(find.byType(PrivacyScreen)));

void main() {
  testWidgets('groups the real privacy actions under their own headings', (tester) async {
    await tester.pumpWidget(_harness(FakeExternalActions()));
    await tester.pumpAndSettle();

    final l10n = _l10n(tester);
    expect(find.text(l10n.personalInformationSectionTitle), findsOneWidget);
    expect(find.text(l10n.systemManagementSectionTitle), findsOneWidget);
    expect(find.text(l10n.privacyNoticesSectionTitle), findsOneWidget);
    expect(find.byType(Switch), findsNothing);
  });

  testWidgets('reviewing my information opens the account screen', (tester) async {
    await tester.pumpWidget(_harness(FakeExternalActions()));
    await tester.pumpAndSettle();

    await tester.tap(find.text(_l10n(tester).personalInfoReviewTitle));
    await tester.pumpAndSettle();

    expect(find.byType(MyAccountScreen), findsOneWidget);
  });

  testWidgets('asking for a copy of my data opens an email to the Naddina team', (tester) async {
    final external = FakeExternalActions();
    await tester.pumpWidget(_harness(external));
    await tester.pumpAndSettle();

    await tester.tap(find.text(_l10n(tester).personalInfoDownloadTitle));
    await tester.pump();

    final link = external.openedLinks.single;
    expect(link.scheme, 'mailto');
    expect(link.path, 'info@naddinaexpress.com');
    expect(link.queryParameters['subject'], _l10n(tester).dataCopyRequestSubject);
  });

  testWidgets('system permissions open the phone settings', (tester) async {
    final external = FakeExternalActions();
    await tester.pumpWidget(_harness(external));
    await tester.pumpAndSettle();

    await tester.tap(find.text(_l10n(tester).systemPermissionsTitle));
    await tester.pump();

    expect(external.openedAppSettings, 1);
  });

  testWidgets('the notices open the privacy policy, the terms and the cookies policy on the website', (tester) async {
    final external = FakeExternalActions();
    await tester.pumpWidget(_harness(external));
    await tester.pumpAndSettle();

    final l10n = _l10n(tester);
    await tester.scrollUntilVisible(find.text(l10n.cookiesPolicyTitle), 200);
    for (final label in [l10n.privacyPolicyAction, l10n.termsOfUseTitle, l10n.cookiesPolicyTitle]) {
      await tester.tap(find.text(label));
      await tester.pump();
    }

    expect(external.openedLinks.map((uri) => uri.toString()), [
      'https://naddinaexpress.com/en/legal/privacy',
      'https://naddinaexpress.com/en/legal/terms',
      'https://naddinaexpress.com/en/legal/cookies',
    ]);
  });
}
