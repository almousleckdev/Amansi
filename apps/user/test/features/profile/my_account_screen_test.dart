import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/auth_token_store.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/profile/data/customer_profile_dto.dart';
import 'package:user_app/features/profile/data/customer_profile_repository.dart';
import 'package:user_app/features/profile/presentation/screens/my_account_screen.dart';
import 'package:user_app/features/user_auth/presentation/screens/phone_entry_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

class _FakeCustomerProfileRepository implements CustomerProfileRepository {
  bool deleteCalled = false;
  String? savedName;
  String? savedEmail;
  CustomerProfileDto profile = const CustomerProfileDto(
    id: 'u1',
    phoneNumber: '+22370000000',
    name: 'Existing Name',
    email: 'existing@example.com',
  );
  Exception? getProfileError;

  @override
  Future<CustomerProfileDto> getProfile() async {
    if (getProfileError != null) throw getProfileError!;
    return profile;
  }

  @override
  Future<CustomerProfileDto> updateProfile({String? name, String? email}) async {
    savedName = name;
    savedEmail = email;
    return CustomerProfileDto(id: 'u1', name: name, email: email);
  }

  @override
  Future<CustomerProfileDto> replaceAvatar(String filePath) async {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteAccount() async {
    deleteCalled = true;
  }
}

class _FakeAuthTokenStore extends AuthTokenStore {
  bool cleared = false;

  @override
  Future<void> clear() async {
    cleared = true;
  }

  @override
  Future<String?> readAccessToken() async => 'token';

  @override
  Future<String?> readRefreshToken() async => 'refresh';

  @override
  Future<void> saveTokenPair({required String accessToken, required String refreshToken}) async {}
}

Widget _harness(_FakeCustomerProfileRepository repository) {
  return ProviderScope(
    overrides: [
      customerProfileRepositoryProvider.overrideWithValue(repository),
      authTokenStoreProvider.overrideWithValue(_FakeAuthTokenStore()),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MyAccountScreen(),
    ),
  );
}

void main() {
  testWidgets('prefills name, email, and phone from the loaded profile', (tester) async {
    final repository = _FakeCustomerProfileRepository();
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    final nameField = tester.widget<TextField>(find.byType(TextField).first);
    expect(nameField.controller!.text, 'Existing Name');
    expect(find.textContaining('+22370000000'), findsOneWidget);
  });

  testWidgets('shows an error with retry when the profile fails to load', (tester) async {
    final repository = _FakeCustomerProfileRepository()..getProfileError = Exception('boom');
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    expect(find.text(l10n.errorGeneric), findsOneWidget);
    expect(find.text(l10n.tryAgainAction), findsOneWidget);

    repository.getProfileError = null;
    await tester.tap(find.text(l10n.tryAgainAction));
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorGeneric), findsNothing);
  });

  testWidgets('saving the name and email calls updateProfile with the current field values', (tester) async {
    final repository = _FakeCustomerProfileRepository();
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(AmansiTextField).first, 'Aïcha Traoré');
    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    await tester.tap(find.widgetWithText(AmansiButton, l10n.saveAction));
    await tester.pumpAndSettle();

    expect(repository.savedName, 'Aïcha Traoré');
    expect(repository.savedEmail, 'existing@example.com');
  });

  testWidgets('confirming account deletion calls deleteAccount and returns to phone entry', (tester) async {
    final repository = _FakeCustomerProfileRepository();
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    await tester.scrollUntilVisible(find.text(l10n.deleteAccountAction), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text(l10n.deleteAccountAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.deleteAccountAction).last);
    await tester.pumpAndSettle();

    expect(repository.deleteCalled, isTrue);
    expect(find.byType(PhoneEntryScreen), findsOneWidget);
  });

  testWidgets('declining the delete confirmation does not call deleteAccount', (tester) async {
    final repository = _FakeCustomerProfileRepository();
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    await tester.scrollUntilVisible(find.text(l10n.deleteAccountAction), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text(l10n.deleteAccountAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cancelAction));
    await tester.pumpAndSettle();

    expect(repository.deleteCalled, isFalse);
    expect(find.byType(MyAccountScreen), findsOneWidget);
  });
}
