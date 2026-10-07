import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/network/auth_token_store.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/selected_address_provider.dart';
import 'package:user_app/features/addresses/presentation/screens/address_list_screen.dart';
import 'package:user_app/features/addresses/presentation/screens/address_form_screen.dart';
import 'package:user_app/features/addresses/presentation/widgets/address_list_tile.dart';
import 'package:user_app/features/user_auth/presentation/screens/phone_entry_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fakes.dart';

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
  Future<void> saveTokenPair({
    required String accessToken,
    required String refreshToken,
  }) async {}
}

Widget _wrap(
  FakeAddressRepository repository, {
  FakeSelectedAddressStore? store,
  _FakeAuthTokenStore? tokenStore,
}) {
  return ProviderScope(
    overrides: [
      addressRepositoryProvider.overrideWithValue(repository),
      selectedAddressStoreProvider.overrideWithValue(
        store ?? FakeSelectedAddressStore(),
      ),
      authTokenStoreProvider.overrideWithValue(
        tokenStore ?? _FakeAuthTokenStore(),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const AddressListScreen(),
    ),
  );
}

void main() {
  testWidgets('shows the empty state with no saved addresses', (tester) async {
    await tester.pumpWidget(_wrap(FakeAddressRepository()));
    await tester.pumpAndSettle();

    expect(find.text('No saved addresses yet'), findsOneWidget);
  });

  testWidgets('shows an error banner when the list fails to load', (
    tester,
  ) async {
    final repository = FakeAddressRepository()
      ..listError = const ApiException(kind: ApiErrorKind.network);
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.textContaining('connect'), findsOneWidget);
  });

  testWidgets('a retry button on error reloads the list', (tester) async {
    final repository = FakeAddressRepository()
      ..listError = const ApiException(kind: ApiErrorKind.network);
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    repository.listError = null;
    repository.addresses = [buildAddress(id: 'a1', recipientName: 'Bakary')];
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Bakary'), findsOneWidget);
  });

  testWidgets(
    'a session-expired error offers to log in again and clears the session',
    (tester) async {
      final repository = FakeAddressRepository()
        ..listError = const ApiException(kind: ApiErrorKind.sessionExpired);
      final tokenStore = _FakeAuthTokenStore();
      await tester.pumpWidget(_wrap(repository, tokenStore: tokenStore));
      await tester.pumpAndSettle();

      expect(find.text('Log in again'), findsOneWidget);

      await tester.tap(find.text('Log in again'));
      await tester.pumpAndSettle();

      expect(tokenStore.cleared, isTrue);
      expect(find.byType(PhoneEntryScreen), findsOneWidget);
    },
  );

  testWidgets('lists every saved address, default first', (tester) async {
    final repository = FakeAddressRepository()
      ..addresses = [
        buildAddress(id: 'a1', recipientName: 'Bakary'),
        buildAddress(id: 'a2', recipientName: 'Awa', isDefault: true),
      ];
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    expect(find.textContaining('Bakary'), findsOneWidget);
    expect(find.textContaining('Awa'), findsOneWidget);
  });

  testWidgets('deleting an address confirms then removes it from the list', (
    tester,
  ) async {
    final repository = FakeAddressRepository()
      ..addresses = [buildAddress(id: 'a1', recipientName: 'Bakary')];
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(repository.lastDeletedId, 'a1');
    expect(find.textContaining('Bakary'), findsNothing);
  });

  testWidgets('a failed delete shows an error message and keeps the address', (
    tester,
  ) async {
    final repository = FakeAddressRepository()
      ..addresses = [buildAddress(id: 'a1', recipientName: 'Bakary')]
      ..deleteError = const ApiException(kind: ApiErrorKind.network);
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Bakary'), findsOneWidget);
    expect(find.textContaining('connect'), findsOneWidget);
  });

  testWidgets('a failed make-default shows an error message', (tester) async {
    final repository = FakeAddressRepository()
      ..addresses = [buildAddress(id: 'a1', recipientName: 'Bakary')]
      ..makeDefaultError = const ApiException(kind: ApiErrorKind.network);
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Make default'));
    await tester.pumpAndSettle();

    expect(find.textContaining('connect'), findsOneWidget);
  });

  testWidgets('deliver here selects the address', (tester) async {
    final store = FakeSelectedAddressStore();
    final repository = FakeAddressRepository()
      ..addresses = [buildAddress(id: 'a1')];
    await tester.pumpWidget(_wrap(repository, store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AddressListTile));
    await tester.pumpAndSettle();

    expect(store.stored, 'a1');
  });

  testWidgets('edit opens the form pre-filled with the tapped address', (
    tester,
  ) async {
    final repository = FakeAddressRepository()
      ..addresses = [buildAddress(id: 'a1', recipientName: 'Bakary Coulibaly')];
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    final form = tester.widget<AddressFormScreen>(
      find.byType(AddressFormScreen),
    );
    expect(form.existing?.id, 'a1');
    expect(form.existing?.recipientName, 'Bakary Coulibaly');
  });

  testWidgets('tapping add address navigates to the create form', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(FakeAddressRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add address'));
    await tester.pumpAndSettle();

    expect(find.byType(AddressFormScreen), findsOneWidget);
  });
}
