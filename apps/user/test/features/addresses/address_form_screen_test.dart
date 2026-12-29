import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/config/env_config.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/data/recipient_gender.dart';
import 'package:user_app/features/addresses/data/location_permission_status.dart';
import 'package:user_app/features/addresses/data/lat_lng.dart';
import 'package:user_app/features/addresses/data/location_service.dart';
import 'package:user_app/features/addresses/data/place_prediction.dart';
import 'package:user_app/features/addresses/data/resolved_place.dart';
import 'package:user_app/features/addresses/data/place_autocomplete_service.dart';
import 'package:user_app/features/addresses/presentation/providers/selected_address_provider.dart';
import 'package:user_app/features/addresses/presentation/screens/address_form_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fakes.dart';

class _FakeLocationService implements LocationService {
  _FakeLocationService({this.permission = LocationPermissionStatus.denied});

  final LocationPermissionStatus permission;
  int positionReads = 0;

  @override
  Future<LocationPermissionStatus> checkPermission() async => permission;

  @override
  Future<LocationPermissionStatus> requestPermission() async => LocationPermissionStatus.denied;

  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LatLng> currentPosition() async {
    positionReads++;
    return const LatLng(latitude: 12.6, longitude: -8.0);
  }

  @override
  Future<void> openAppSettings() async {}
}

class _FakePlaceAutocompleteService implements PlaceAutocompleteService {
  @override
  Future<List<PlacePrediction>> suggest(
    String query, {
    required double biasLatitude,
    required double biasLongitude,
  }) async => const [];

  @override
  Future<ResolvedPlace> details(String placeId) async => const ResolvedPlace(latitude: 12.7, longitude: -8.1);

  @override
  Future<ResolvedPlace> reverseGeocode(double latitude, double longitude) async =>
      ResolvedPlace(latitude: latitude, longitude: longitude);
}

Widget _wrap(
  FakeAddressRepository repository, {
  FakeSelectedAddressStore? store,
  AddressFormScreen? screen,
  _FakeLocationService? locationService,
  bool useDeviceLocation = true,
}) {
  return ProviderScope(
    overrides: [
      envConfigProvider.overrideWithValue(
        EnvConfig(
          apiBaseUrl: 'http://localhost:8080',
          environment: 'test',
          placesApiKey: 'test-key',
          useDeviceLocation: useDeviceLocation,
        ),
      ),
      addressRepositoryProvider.overrideWithValue(repository),
      selectedAddressStoreProvider.overrideWithValue(store ?? FakeSelectedAddressStore()),
      locationServiceProvider.overrideWithValue(locationService ?? _FakeLocationService()),
      placeAutocompleteServiceProvider.overrideWithValue(_FakePlaceAutocompleteService()),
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

  testWidgets('the save button reacts when the phone field is the last one edited', (tester) async {
    await tester.pumpWidget(_wrap(FakeAddressRepository()));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Recipient name'), 'Awa Traore');
    await tester.enterText(find.widgetWithText(TextField, 'Landmark'), 'blue gate near Total');
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextField, 'Recipient phone'), '70000000');
    await tester.pump();

    final enabledButton = tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save'));
    expect(enabledButton.onPressed, isNotNull);
  });

  testWidgets('a custom label longer than 50 characters keeps the save button disabled', (tester) async {
    await tester.pumpWidget(_wrap(FakeAddressRepository()));
    await tester.pumpAndSettle();

    await _fillRequiredFields(tester);
    await tester.ensureVisible(find.text('Custom'));
    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(TextField, 'Address name'));
    await tester.enterText(find.widgetWithText(TextField, 'Address name'), 'x' * 51);
    await tester.pump();

    final disabledButton = tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save'));
    expect(disabledButton.onPressed, isNull);
  });

  testWidgets('submitting a valid new address calls create, offers to make it active, and pops on confirm', (
    tester,
  ) async {
    final repository = FakeAddressRepository();
    final store = FakeSelectedAddressStore();
    await tester.pumpWidget(_wrap(repository, store: store));
    await tester.pumpAndSettle();

    await _fillRequiredFields(tester);
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.addresses, hasLength(1));
    expect(repository.addresses.first.recipientPhone, '+22370000000');
    expect(find.text('Set as active delivery address?'), findsOneWidget);

    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();

    expect(store.stored, repository.addresses.first.id);
  });

  testWidgets('declining to make a new address active leaves the selection unchanged', (tester) async {
    final repository = FakeAddressRepository();
    final store = FakeSelectedAddressStore();
    await tester.pumpWidget(_wrap(repository, store: store));
    await tester.pumpAndSettle();

    await _fillRequiredFields(tester);
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    expect(store.stored, isNull);
  });

  testWidgets('a 409 conflict shows the address-limit message', (tester) async {
    final repository = FakeAddressRepository()
      ..createError = const ApiException(
        kind: ApiErrorKind.domainRuleViolated,
        code: 'CONFLICT',
        detail: 'a customer may save at most 10 addresses',
      );
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    await _fillRequiredFields(tester);
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('10 saved addresses'), findsOneWidget);
  });

  testWidgets('a plain 400 validation error shows the generic message, not the conflict one', (tester) async {
    final repository = FakeAddressRepository()
      ..createError = const ApiException(kind: ApiErrorKind.validation, detail: 'Validation failed');
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    await _fillRequiredFields(tester);
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Validation failed'), findsOneWidget);
    expect(find.textContaining('10 saved addresses'), findsNothing);
  });

  testWidgets('editing a saved address calls update with the edited fields and pops without asking to activate', (
    tester,
  ) async {
    final existing = buildAddress(id: 'a1', recipientName: 'Bakary Coulibaly', recipientPhone: '+22371111111');
    final repository = FakeAddressRepository()..addresses = [existing];
    await tester.pumpWidget(_wrap(repository, screen: AddressFormScreen(existing: existing)));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Recipient name'), 'Bakary Traore');
    await tester.pump();
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.addresses.single.recipientName, 'Bakary Traore');
    expect(find.text('Set as active delivery address?'), findsNothing);
  });

  testWidgets('editing a saved address prefills its fields', (tester) async {
    final existing = buildAddress(recipientName: 'Bakary Coulibaly', recipientPhone: '+22371111111');
    await tester.pumpWidget(_wrap(FakeAddressRepository(), screen: AddressFormScreen(existing: existing)));
    await tester.pumpAndSettle();

    expect(find.text('Bakary Coulibaly'), findsOneWidget);
  });

  testWidgets('tapping the location trigger opens the search screen and applies the picked location', (tester) async {
    await tester.pumpWidget(_wrap(FakeAddressRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Select delivery address'), findsOneWidget);

    await tester.tap(find.text('Select delivery address'));
    await tester.pumpAndSettle();

    expect(find.text('Use this location'), findsOneWidget);

    await tester.tap(find.text('Use this location'));
    await tester.pumpAndSettle();

    expect(find.text('Select delivery address'), findsNothing);
    expect(find.text('Location pinned'), findsOneWidget);
  });

  testWidgets('a new address centres the map on the phone location when it is allowed', (tester) async {
    final location = _FakeLocationService(permission: LocationPermissionStatus.granted);
    await tester.pumpWidget(_wrap(FakeAddressRepository(), locationService: location));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Select delivery address'));
    await tester.pumpAndSettle();

    expect(location.positionReads, 1);
  });

  testWidgets('a new address leaves the map where it is when device location is switched off', (tester) async {
    final location = _FakeLocationService(permission: LocationPermissionStatus.granted);
    await tester.pumpWidget(_wrap(FakeAddressRepository(), locationService: location, useDeviceLocation: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Select delivery address'));
    await tester.pumpAndSettle();

    expect(location.positionReads, 0);
  });

  Future<void> save(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('the form shows the phone without the country code and saves it with the code', (tester) async {
    final repository = FakeAddressRepository();
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    expect(find.text('+223'), findsNothing);

    await _fillRequiredFields(tester);
    await save(tester);

    expect(repository.addresses.single.recipientPhone, '+22370000000');
  });

  testWidgets('editing shows the saved number without the country code', (tester) async {
    final existing = buildAddress(recipientPhone: '+22371111111');
    await tester.pumpWidget(_wrap(FakeAddressRepository(), screen: AddressFormScreen(existing: existing)));
    await tester.pumpAndSettle();

    expect(find.text('71111111'), findsOneWidget);
    expect(find.textContaining('+223'), findsNothing);
  });

  testWidgets('the title is optional: nothing is chosen by default and nothing is saved', (tester) async {
    final repository = FakeAddressRepository();
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    await _fillRequiredFields(tester);
    await save(tester);

    expect(repository.addresses.single.recipientGender, isNull);
  });

  testWidgets('choosing Mrs. saves it with the address', (tester) async {
    final repository = FakeAddressRepository();
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();
    await _fillRequiredFields(tester);

    await tester.ensureVisible(find.text('Mrs.'));
    await tester.tap(find.text('Mrs.'));
    await tester.pump();
    await save(tester);

    expect(repository.addresses.single.recipientGender, RecipientGender.female);
  });

  testWidgets('tapping the chosen title again clears it', (tester) async {
    final repository = FakeAddressRepository();
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();
    await _fillRequiredFields(tester);

    await tester.ensureVisible(find.text('Mr.'));
    await tester.tap(find.text('Mr.'));
    await tester.pump();
    await tester.tap(find.text('Mr.'));
    await tester.pump();
    await save(tester);

    expect(repository.addresses.single.recipientGender, isNull);
  });

  testWidgets('editing an address keeps its title and saves a changed one', (tester) async {
    final repository = FakeAddressRepository();
    final existing = buildAddress(recipientGender: RecipientGender.male);
    repository.addresses = [existing];
    await tester.pumpWidget(_wrap(repository, screen: AddressFormScreen(existing: existing)));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Mrs.'));
    await tester.tap(find.text('Mrs.'));
    await tester.pump();
    await save(tester);

    expect(repository.addresses.single.recipientGender, RecipientGender.female);
  });

  testWidgets('saving an edit without touching the title keeps it', (tester) async {
    final repository = FakeAddressRepository();
    final existing = buildAddress(recipientGender: RecipientGender.male);
    repository.addresses = [existing];
    await tester.pumpWidget(_wrap(repository, screen: AddressFormScreen(existing: existing)));
    await tester.pumpAndSettle();

    await save(tester);

    expect(repository.addresses.single.recipientGender, RecipientGender.male);
  });

  testWidgets('the fields follow the short order, from the label down to the phone', (tester) async {
    await tester.pumpWidget(_wrap(FakeAddressRepository()));
    await tester.pumpAndSettle();

    final reading = [
      find.text('Home'),
      find.text('Mr.'),
      for (final hint in ['Landmark', 'Recipient name', 'City', 'Street', 'Neighborhood', 'Recipient phone'])
        find.widgetWithText(TextField, hint),
    ].map(tester.getTopLeft).map((place) => place.dy * 1000 + place.dx).toList();

    expect(reading, [...reading]..sort());
    expect(find.widgetWithText(TextField, 'Building, floor, door'), findsNothing);
  });

  testWidgets('the building and the instructions open on demand', (tester) async {
    await tester.pumpWidget(_wrap(FakeAddressRepository()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Add building or instructions'));
    await tester.tap(find.text('Add building or instructions'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, 'Building, floor, door'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Delivery instructions'), findsOneWidget);
  });

  testWidgets('saved instructions are shown when editing', (tester) async {
    final existing = buildAddress(deliveryNote: 'Call at the gate');
    await tester.pumpWidget(_wrap(FakeAddressRepository(), screen: AddressFormScreen(existing: existing)));
    await tester.pumpAndSettle();

    expect(find.text('Call at the gate'), findsOneWidget);
  });
}
