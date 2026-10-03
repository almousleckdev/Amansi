import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/selected_address_provider.dart';
import 'package:user_app/features/addresses/presentation/screens/address_list_screen.dart';
import 'package:user_app/features/profile/presentation/screens/my_account_screen.dart';
import 'package:user_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:user_app/features/profile/presentation/screens/settings_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../addresses/support/fakes.dart';
import 'support/fakes.dart';

Widget _harness() {
  return ProviderScope(
    overrides: [
      addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
      selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
      customerProfileRepositoryProvider.overrideWithValue(FakeCustomerProfileRepository()),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ProfileScreen(),
    ),
  );
}

void main() {
  testWidgets('shows the phone number in the header', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.text('+22370000000'), findsOneWidget);
  });

  testWidgets('tapping the header opens the account screen', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.text('+22370000000'));
    await tester.pumpAndSettle();

    expect(find.byType(MyAccountScreen), findsOneWidget);
  });

  testWidgets('tapping My Addresses opens the address list screen', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(ProfileScreen)));
    await tester.tap(find.text(l10n.myAddressesTitle));
    await tester.pumpAndSettle();

    expect(find.byType(AddressListScreen), findsOneWidget);
  });

  testWidgets('shows a language tile with the current selection', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(ProfileScreen)));
    expect(find.text(l10n.languageFeatureLabel), findsOneWidget);
  });

  testWidgets('tapping the language tile offers French and English', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(ProfileScreen)));
    await tester.tap(find.text(l10n.languageFeatureLabel));
    await tester.pumpAndSettle();

    expect(find.text(l10n.frenchLanguageLabel), findsOneWidget);
    expect(find.text(l10n.englishLanguageLabel), findsOneWidget);
  });

  testWidgets('tapping the settings gear opens the settings screen', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('shows placeholder tiles for the not-yet-implemented features', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(ProfileScreen)));
    expect(find.text(l10n.myFavoritesTitle), findsOneWidget);
    expect(find.text(l10n.recentlyViewedTitle), findsOneWidget);
    expect(find.text(l10n.myReviewsTitle), findsOneWidget);
    expect(find.text(l10n.invoicesTitle), findsOneWidget);
    expect(find.text(l10n.rewardsTitle), findsOneWidget);
    expect(find.text(l10n.cutleryPreferencesTitle), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(l10n.helpFeedbackTitle),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(l10n.helpFeedbackTitle), findsOneWidget);
    expect(find.text(l10n.customerSupportTitle), findsOneWidget);

    await tester.tap(find.text(l10n.myFavoritesTitle));
    await tester.pumpAndSettle();
    expect(find.text(l10n.featureComingSoonMessage), findsOneWidget);
  });
}
