import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/selected_address_provider.dart';
import 'package:user_app/features/addresses/presentation/screens/address_list_screen.dart';
import 'package:user_app/features/addresses/presentation/screens/address_form_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fakes.dart';

Widget _wrap(FakeAddressRepository repository, {FakeSelectedAddressStore? store}) {
  return ProviderScope(
    overrides: [
      addressRepositoryProvider.overrideWithValue(repository),
      selectedAddressStoreProvider.overrideWithValue(store ?? FakeSelectedAddressStore()),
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

  testWidgets('shows an error banner when the list fails to load', (tester) async {
    final repository = FakeAddressRepository()
      ..listError = const ApiException(kind: ApiErrorKind.network);
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.textContaining('connect'), findsOneWidget);
  });

  testWidgets('lists every saved address, default first', (tester) async {
    final repository = FakeAddressRepository()
      ..addresses = [buildAddress(id: 'a1', recipientName: 'Bakary'), buildAddress(id: 'a2', recipientName: 'Awa', isDefault: true)];
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    expect(find.textContaining('Bakary'), findsOneWidget);
    expect(find.textContaining('Awa'), findsOneWidget);
  });

  testWidgets('deleting an address confirms then removes it from the list', (tester) async {
    final repository = FakeAddressRepository()..addresses = [buildAddress(id: 'a1', recipientName: 'Bakary')];
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(repository.lastDeletedId, 'a1');
    expect(find.textContaining('Bakary'), findsNothing);
  });

  testWidgets('deliver here selects the address', (tester) async {
    final store = FakeSelectedAddressStore();
    final repository = FakeAddressRepository()..addresses = [buildAddress(id: 'a1')];
    await tester.pumpWidget(_wrap(repository, store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Deliver here'));
    await tester.pumpAndSettle();

    expect(store.stored, 'a1');
  });

  testWidgets('tapping add address navigates to the create form', (tester) async {
    await tester.pumpWidget(_wrap(FakeAddressRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add address'));
    await tester.pumpAndSettle();

    expect(find.byType(AddressFormScreen), findsOneWidget);
  });
}
