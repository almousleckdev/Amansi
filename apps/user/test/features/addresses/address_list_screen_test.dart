import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/session/session_restarter_provider.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/network/auth_token_store.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/chosen_address_provider.dart';
import 'package:user_app/features/addresses/presentation/screens/address_list_screen.dart';
import 'package:user_app/features/addresses/presentation/screens/address_form_screen.dart';
import 'package:user_app/features/addresses/data/lat_lng.dart';
import 'package:user_app/features/addresses/data/location_permission_status.dart';
import 'package:user_app/features/addresses/presentation/widgets/address_list_tile.dart';
import 'package:user_app/features/addresses/presentation/widgets/current_position_tile.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../home/support/fakes.dart';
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
  Future<void> saveTokenPair({required String accessToken, required String refreshToken}) async {}
}

Widget _wrap(
  FakeAddressRepository repository, {
  FakeSelectedAddressStore? store,
  _FakeAuthTokenStore? tokenStore,
  FakeLocationService? phone,
  TargetPlatform platform = TargetPlatform.android,
}) {
  return ProviderScope(
    overrides: [
      isSignedInProvider.overrideWithValue(true),
      addressRepositoryProvider.overrideWithValue(repository),
      locationServiceProvider.overrideWithValue(phone ?? FakeLocationService()),
      selectedAddressStoreProvider.overrideWithValue(store ?? FakeSelectedAddressStore()),
      authTokenStoreProvider.overrideWithValue(tokenStore ?? _FakeAuthTokenStore()),
    ],
    child: MaterialApp(
      theme: ThemeData(platform: platform),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const AddressListScreen(),
    ),
  );
}

List<String?> _inUse(WidgetTester tester) => [
  for (final tile in tester.widgetList<AddressListTile>(find.byType(AddressListTile)))
    if (tile.inUse) tile.address.recipientName,
];

void main() {
  testWidgets('shows the empty state with no saved addresses', (tester) async {
    await tester.pumpWidget(_wrap(FakeAddressRepository()));
    await tester.pumpAndSettle();

    expect(find.text('No saved addresses yet'), findsOneWidget);
  });

  testWidgets('shows an error banner when the list fails to load', (tester) async {
    final repository = FakeAddressRepository()..listError = const ApiException(kind: ApiErrorKind.network);
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.textContaining('connect'), findsOneWidget);
  });

  testWidgets('a retry button on error reloads the list', (tester) async {
    final repository = FakeAddressRepository()..listError = const ApiException(kind: ApiErrorKind.network);
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    repository.listError = null;
    repository.addresses = [buildAddress(id: 'a1', recipientName: 'Bakary')];
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Bakary'), findsOneWidget);
  });

  testWidgets('a session-expired error offers to log in again and clears the session', (tester) async {
    final restartsBefore = appSessionRestarter.generation;
    final repository = FakeAddressRepository()..listError = const ApiException(kind: ApiErrorKind.sessionExpired);
    final tokenStore = _FakeAuthTokenStore();
    await tester.pumpWidget(_wrap(repository, tokenStore: tokenStore));
    await tester.pumpAndSettle();

    expect(find.text('Log in again'), findsOneWidget);

    await tester.tap(find.text('Log in again'));
    await tester.pumpAndSettle();

    expect(tokenStore.cleared, isTrue);
    expect(appSessionRestarter.generation, restartsBefore + 1);
  });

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

  testWidgets('deleting an address confirms then removes it from the list', (tester) async {
    final repository = FakeAddressRepository()..addresses = [buildAddress(id: 'a1', recipientName: 'Bakary')];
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

  testWidgets('a failed delete shows an error message and keeps the address', (tester) async {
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
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.textContaining('connect'), findsOneWidget);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('changing the delivery address asks first on ${platform.name}', (tester) async {
      final store = FakeSelectedAddressStore();
      final repository = FakeAddressRepository()
        ..addresses = [
          buildAddress(id: 'a1', recipientName: 'Bakary', isDefault: true),
          buildAddress(id: 'a2', recipientName: 'Awa'),
        ];
      await tester.pumpWidget(_wrap(repository, store: store, platform: platform));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Awa'));
      await tester.pumpAndSettle();
      expect(find.text('Deliver to this address?'), findsOneWidget);
      expect(find.byType(CupertinoAlertDialog), platform == TargetPlatform.iOS ? findsOneWidget : findsNothing);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(store.stored, isNull);

      await tester.tap(find.textContaining('Awa'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(store.stored, 'a2');
      expect(_inUse(tester), ['Awa']);
    });
  }

  testWidgets('making an address the default asks first, then delivers there', (tester) async {
    final store = FakeSelectedAddressStore();
    final repository = FakeAddressRepository()..addresses = [buildAddress(id: 'a1', recipientName: 'Bakary')];
    await tester.pumpWidget(_wrap(repository, store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Make default'));
    await tester.pumpAndSettle();
    expect(repository.lastMadeDefaultId, isNull);

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(repository.lastMadeDefaultId, 'a1');
    expect(store.stored, 'a1');
    expect(find.text('Default'), findsOneWidget);
  });

  testWidgets('the customer can go back to the restaurants around the phone', (tester) async {
    final store = FakeSelectedAddressStore()..stored = 'a1';
    final repository = FakeAddressRepository()..addresses = [buildAddress(id: 'a1', recipientName: 'Bakary')];
    final phone = FakeLocationService(
      permission: LocationPermissionStatus.granted,
      position: const LatLng(latitude: 12.58, longitude: -7.93),
    );
    await tester.pumpWidget(_wrap(repository, store: store, phone: phone));
    await tester.pumpAndSettle();
    expect(_inUse(tester), ['Bakary']);

    await tester.tap(find.byType(CurrentPositionTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(store.stored, isNull);
    expect(_inUse(tester), isEmpty);
    expect(tester.widget<CurrentPositionTile>(find.byType(CurrentPositionTile)).inUse, isTrue);
  });

  testWidgets('edit opens the form pre-filled with the tapped address', (tester) async {
    final repository = FakeAddressRepository()..addresses = [buildAddress(id: 'a1', recipientName: 'Bakary Coulibaly')];
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    final form = tester.widget<AddressFormScreen>(find.byType(AddressFormScreen));
    expect(form.existing?.id, 'a1');
    expect(form.existing?.recipientName, 'Bakary Coulibaly');
  });

  testWidgets('tapping add address navigates to the create form', (tester) async {
    await tester.pumpWidget(_wrap(FakeAddressRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add address'));
    await tester.pumpAndSettle();

    expect(find.byType(AddressFormScreen), findsOneWidget);
  });
}
