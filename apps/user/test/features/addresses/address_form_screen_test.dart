import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/selected_address_provider.dart';
import 'package:user_app/features/addresses/presentation/screens/address_form_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fakes.dart';

Widget _wrap(FakeAddressRepository repository, {FakeSelectedAddressStore? store, AddressFormScreen? screen}) {
  return ProviderScope(
    overrides: [
      addressRepositoryProvider.overrideWithValue(repository),
      selectedAddressStoreProvider.overrideWithValue(store ?? FakeSelectedAddressStore()),
    ],
    child: MaterialApp(
      theme: ThemeData(platform: TargetPlatform.android),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: screen ?? const AddressFormScreen(),
    ),
  );
}

Future<void> _fillRequiredFields(WidgetTester tester) async {
  await tester.enterText(find.widgetWithText(TextField, 'Recipient name'), 'Awa Traore');
  await tester.enterText(find.widgetWithText(TextField, 'Recipient phone'), '70000000');
  await tester.enterText(find.widgetWithText(TextField, 'Landmark'), 'blue gate near Total');
  await tester.pump();
}

void main() {
  testWidgets('the save button is disabled until required fields are valid', (tester) async {
    await tester.pumpWidget(_wrap(FakeAddressRepository()));
    await tester.pumpAndSettle();

    final saveButton = tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save'));
    expect(saveButton.onPressed, isNull);

    await _fillRequiredFields(tester);

    final enabledButton = tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save'));
    expect(enabledButton.onPressed, isNotNull);
  });

  testWidgets('submitting a valid new address calls create and pops', (tester) async {
    final repository = FakeAddressRepository();
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    await _fillRequiredFields(tester);
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.addresses, hasLength(1));
    expect(repository.addresses.first.recipientPhone, '+22370000000');
  });

  testWidgets('a 409 conflict shows the address-limit message', (tester) async {
    final repository = FakeAddressRepository()
      ..createError = const ApiException(kind: ApiErrorKind.domainRuleViolated, detail: 'CONFLICT');
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    await _fillRequiredFields(tester);
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('10 saved addresses'), findsOneWidget);
  });

  testWidgets('editing a saved address prefills its fields', (tester) async {
    final existing = buildAddress(recipientName: 'Bakary Coulibaly', recipientPhone: '+22371111111');
    await tester.pumpWidget(_wrap(FakeAddressRepository(), screen: AddressFormScreen(existing: existing)));
    await tester.pumpAndSettle();

    expect(find.text('Bakary Coulibaly'), findsOneWidget);
  });
}
