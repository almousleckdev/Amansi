import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/selected_address_provider.dart';
import 'package:user_app/features/addresses/presentation/screens/address_list_screen.dart';
import 'package:user_app/features/profile/data/customer_profile_dto.dart';
import 'package:user_app/features/profile/data/customer_profile_repository.dart';
import 'package:user_app/features/profile/presentation/screens/my_account_screen.dart';
import 'package:user_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:user_app/features/profile/presentation/screens/settings_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../addresses/support/fakes.dart';

class _FakeCustomerProfileRepository implements CustomerProfileRepository {
  @override
  Future<CustomerProfileDto> getProfile() async {
    return const CustomerProfileDto(id: 'u1', phoneNumber: '+22370000000');
  }

  @override
  Future<CustomerProfileDto> updateProfile({String? name, String? email}) async {
    return CustomerProfileDto(id: 'u1', name: name, email: email);
  }

  @override
  Future<CustomerProfileDto> replaceAvatar(String filePath) async {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteAccount() async {}
}

Widget _harness() {
  return ProviderScope(
    overrides: [
      addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
      selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
      customerProfileRepositoryProvider.overrideWithValue(_FakeCustomerProfileRepository()),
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

  testWidgets('tapping My Account opens the account screen', (tester) async {
    await tester.pumpWidget(_harness());

    final l10n = AppLocalizations.of(tester.element(find.byType(ProfileScreen)));
    await tester.tap(find.text(l10n.myAccountTitle));
    await tester.pumpAndSettle();

    expect(find.byType(MyAccountScreen), findsOneWidget);
  });

  testWidgets('tapping My Addresses opens the address list screen', (tester) async {
    await tester.pumpWidget(_harness());

    final l10n = AppLocalizations.of(tester.element(find.byType(ProfileScreen)));
    await tester.tap(find.text(l10n.myAddressesTitle));
    await tester.pumpAndSettle();

    expect(find.byType(AddressListScreen), findsOneWidget);
  });

  testWidgets('shows a language row with the current selection', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(ProfileScreen)));
    expect(find.text(l10n.languageFeatureLabel), findsOneWidget);
  });

  testWidgets('tapping the language row offers French and English', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(ProfileScreen)));
    await tester.tap(find.text(l10n.languageFeatureLabel));
    await tester.pumpAndSettle();

    expect(find.text(l10n.frenchLanguageLabel), findsOneWidget);
    expect(find.text(l10n.englishLanguageLabel), findsOneWidget);
  });

  testWidgets('tapping Settings opens the settings screen', (tester) async {
    await tester.pumpWidget(_harness());

    final l10n = AppLocalizations.of(tester.element(find.byType(ProfileScreen)));
    await tester.tap(find.text(l10n.settingsTitle));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
  });
}
