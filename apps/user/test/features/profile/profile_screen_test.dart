import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/selected_address_provider.dart';
import 'package:user_app/features/addresses/presentation/screens/address_list_screen.dart';
import 'package:user_app/features/feedback/presentation/screens/feedback_screen.dart';
import 'package:user_app/features/profile/presentation/screens/my_account_screen.dart';
import 'package:user_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:user_app/features/profile/presentation/screens/settings_screen.dart';
import 'package:user_app/features/wishlist/presentation/screens/wishlist_screen.dart';
import 'package:user_app/features/user_auth/presentation/screens/phone_entry_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../addresses/support/fakes.dart';
import '../wishlist/support/fake_wishlist_repository.dart';
import '../user_auth/support/fakes.dart';
import 'support/fakes.dart';
import '../../support/push_test_overrides.dart';
import '../../support/chat_test_overrides.dart';

Widget _harness(FakeCustomerProfileRepository repository, {TargetPlatform platform = TargetPlatform.android}) {
  return ProviderScope(
    overrides: [
      ...pushTestOverrides(),
      ...chatTestOverrides(),
      addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
      selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
      customerProfileRepositoryProvider.overrideWithValue(repository),
      wishlistRepositoryProvider.overrideWithValue(FakeWishlistRepository()),
      authTokenStoreProvider.overrideWithValue(FakeAuthTokenStore()),
    ],
    child: MaterialApp(
      theme: ThemeData(platform: platform),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ProfileScreen(),
    ),
  );
}

Future<AppLocalizations> _pumpProfile(
  WidgetTester tester, {
  FakeCustomerProfileRepository? repository,
  TargetPlatform platform = TargetPlatform.android,
}) async {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_harness(repository ?? FakeCustomerProfileRepository(), platform: platform));
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(ProfileScreen)));
}

void main() {
  testWidgets('shows the phone number in the header', (tester) async {
    await _pumpProfile(tester);

    expect(find.text('70000000'), findsOneWidget);
    expect(find.textContaining('+223'), findsNothing);
  });

  testWidgets('tapping the header opens the account screen', (tester) async {
    await _pumpProfile(tester);

    await tester.tap(find.text('70000000'));
    await tester.pumpAndSettle();

    expect(find.byType(MyAccountScreen), findsOneWidget);
  });

  testWidgets('tapping the settings gear opens the settings screen', (tester) async {
    await _pumpProfile(tester);

    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('lists the requested tiles under My features, My services and Recommendations', (tester) async {
    final l10n = await _pumpProfile(tester);

    for (final label in [
      l10n.myFeaturesTitle,
      l10n.myAddressesTitle,
      l10n.footprintTitle,
      l10n.tipHistoryTitle,
      l10n.myReviewsTitle,
      l10n.invoicesTitle,
      l10n.myServicesTitle,
      l10n.helpFeedbackTitle,
      l10n.customerSupportTitle,
      l10n.settingsTitle,
      l10n.deleteAccountAction,
      l10n.recommendationsTitle,
      l10n.inviteTitle,
      l10n.openShopTitle,
      l10n.joinRiderTitle,
      l10n.partnerUpTitle,
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('no longer offers the language tile, which now lives in Settings', (tester) async {
    final l10n = await _pumpProfile(tester);

    expect(find.text(l10n.languageFeatureLabel), findsNothing);
  });

  testWidgets('tapping My addresses opens the address list screen', (tester) async {
    final l10n = await _pumpProfile(tester);

    await tester.tap(find.text(l10n.myAddressesTitle));
    await tester.pumpAndSettle();

    expect(find.byType(AddressListScreen), findsOneWidget);
  });

  testWidgets('tapping the Settings tile opens the settings screen', (tester) async {
    final l10n = await _pumpProfile(tester);

    await tester.tap(find.text(l10n.settingsTitle));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('tiles for features that are not built yet show a coming-soon message', (tester) async {
    final l10n = await _pumpProfile(tester);

    for (final label in [
      l10n.footprintTitle,
      l10n.tipHistoryTitle,
      l10n.customerSupportTitle,
      l10n.inviteTitle,
      l10n.openShopTitle,
      l10n.joinRiderTitle,
      l10n.partnerUpTitle,
    ]) {
      await tester.tap(find.text(label));
      await tester.pump();
      expect(find.text(l10n.featureComingSoonMessage), findsOneWidget, reason: label);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    }
  });

  testWidgets('the Help and feedback tile opens the feedback screen', (tester) async {
    final l10n = await _pumpProfile(tester);

    await tester.tap(find.text(l10n.helpFeedbackTitle));
    await tester.pumpAndSettle();

    expect(find.byType(FeedbackScreen), findsOneWidget);
  });

  testWidgets('the My reviews and Invoices tiles open their own screens', (tester) async {
    final l10n = await _pumpProfile(tester);

    for (final label in [l10n.myReviewsTitle, l10n.invoicesTitle]) {
      await tester.tap(find.text(label));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(AmansiAppBar), findsOneWidget, reason: label);
      expect(find.text(l10n.featureComingSoonMessage), findsNothing, reason: label);
      Navigator.of(tester.element(find.byType(AmansiAppBar))).pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the Delete tile asks for confirmation, deletes the account and returns to sign-in', (tester) async {
    final repository = FakeCustomerProfileRepository();
    final l10n = await _pumpProfile(tester, repository: repository);

    await tester.tap(find.text(l10n.deleteAccountAction));
    await tester.pumpAndSettle();
    expect(repository.deleteCalled, isFalse);
    await tester.tap(find.text(l10n.deleteAccountAction).last);
    await tester.pumpAndSettle();

    expect(repository.deleteCalled, isTrue);
    expect(find.byType(PhoneEntryScreen), findsOneWidget);
  });

  testWidgets('declining the delete confirmation keeps the account', (tester) async {
    final repository = FakeCustomerProfileRepository();
    final l10n = await _pumpProfile(tester, repository: repository);

    await tester.tap(find.text(l10n.deleteAccountAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cancelAction));
    await tester.pumpAndSettle();

    expect(repository.deleteCalled, isFalse);
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('the log out button sits below every section and returns to sign-in once confirmed', (tester) async {
    final l10n = await _pumpProfile(tester);

    final logOut = find.widgetWithText(AmansiButton, l10n.logOutAction);
    expect(logOut, findsOneWidget);
    expect(tester.getTopLeft(logOut).dy, greaterThan(tester.getBottomLeft(find.text(l10n.partnerUpTitle)).dy));

    await tester.tap(logOut);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.logOutAction).last);
    await tester.pumpAndSettle();

    expect(find.byType(PhoneEntryScreen), findsOneWidget);
  });

  testWidgets('declining the log out confirmation stays on the profile', (tester) async {
    final l10n = await _pumpProfile(tester);

    await tester.tap(find.widgetWithText(AmansiButton, l10n.logOutAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cancelAction));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('uses Material icons on Android', (tester) async {
    await _pumpProfile(tester);

    expect(find.byIcon(Icons.person_add_alt_outlined), findsOneWidget);
    expect(find.byIcon(Icons.volunteer_activism_outlined), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.person_add), findsNothing);
    expect(find.byIcon(CupertinoIcons.delete), findsNothing);
  });

  testWidgets('uses Cupertino icons on iOS', (tester) async {
    await _pumpProfile(tester, platform: TargetPlatform.iOS);

    expect(find.byIcon(CupertinoIcons.person_add), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.money_dollar_circle), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.delete), findsOneWidget);
    expect(find.byIcon(Icons.person_add_alt_outlined), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
  });

  testWidgets('My Features lists the wishlist and opens it', (tester) async {
    final l10n = await _pumpProfile(tester);

    await tester.tap(find.text(l10n.wishlistTitle));
    await tester.pumpAndSettle();

    expect(find.byType(WishlistScreen), findsOneWidget);
  });
}
