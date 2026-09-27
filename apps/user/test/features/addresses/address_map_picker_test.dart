import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/addresses/data/location_service.dart';
import 'package:user_app/features/addresses/data/place_autocomplete_service.dart';
import 'package:user_app/features/addresses/presentation/widgets/address_map_picker.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

class _FakeLocationService implements LocationService {
  LocationPermissionStatus permission = LocationPermissionStatus.notRequested;
  bool serviceEnabled = true;
  bool positionThrows = false;
  LatLng position = const LatLng(latitude: 12.6392, longitude: -8.0029);
  int currentPositionCallCount = 0;

  @override
  Future<LocationPermissionStatus> checkPermission() async => permission;

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    permission = LocationPermissionStatus.granted;
    return permission;
  }

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LatLng> currentPosition() async {
    currentPositionCallCount++;
    if (positionThrows) {
      throw StateError('location unavailable');
    }
    return position;
  }

  @override
  Future<void> openAppSettings() async {}
}

class _FakePlaceAutocompleteService implements PlaceAutocompleteService {
  List<PlacePrediction> predictions = const [];
  ResolvedPlace resolved = const ResolvedPlace(
    latitude: 12.7,
    longitude: -8.1,
    street: 'Rue 1',
  );
  bool suggestThrows = false;

  @override
  Future<List<PlacePrediction>> suggest(
    String query, {
    required double biasLatitude,
    required double biasLongitude,
  }) async {
    if (suggestThrows) {
      throw const PlaceLookupException('boom');
    }
    return predictions;
  }

  @override
  Future<ResolvedPlace> details(String placeId) async => resolved;
}

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('shows the permission-not-requested prompt and requests on tap', (
    tester,
  ) async {
    final locationService = _FakeLocationService();
    await tester.pumpWidget(
      _wrap(
        AddressMapPicker(
          initial: const LatLng(latitude: 12.6, longitude: -8.0),
          onPicked: (_) {},
          locationService: locationService,
          placeService: _FakePlaceAutocompleteService(),
          mapBuilder: (center, onPinMoved) => const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Amansi uses your location to find you faster.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(locationService.permission, LocationPermissionStatus.granted);
  });

  testWidgets('shows the GPS-disabled message when location services are off', (
    tester,
  ) async {
    final locationService = _FakeLocationService()
      ..permission = LocationPermissionStatus.granted
      ..serviceEnabled = false;
    await tester.pumpWidget(
      _wrap(
        AddressMapPicker(
          initial: const LatLng(latitude: 12.6, longitude: -8.0),
          onPicked: (_) {},
          locationService: locationService,
          placeService: _FakePlaceAutocompleteService(),
          mapBuilder: (center, onPinMoved) => const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('GPS is turned off.'), findsOneWidget);
  });

  testWidgets(
    'shows the open-settings action when permission is denied forever',
    (tester) async {
      final locationService = _FakeLocationService()
        ..permission = LocationPermissionStatus.deniedForever;
      await tester.pumpWidget(
        _wrap(
          AddressMapPicker(
            initial: const LatLng(latitude: 12.6, longitude: -8.0),
            onPicked: (_) {},
            locationService: locationService,
            placeService: _FakePlaceAutocompleteService(),
            mapBuilder: (center, onPinMoved) => const SizedBox.shrink(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Open settings'), findsOneWidget);
    },
  );

  testWidgets('renders the map when permission is granted and GPS is on', (
    tester,
  ) async {
    final locationService = _FakeLocationService()
      ..permission = LocationPermissionStatus.granted;
    await tester.pumpWidget(
      _wrap(
        AddressMapPicker(
          initial: const LatLng(latitude: 12.6, longitude: -8.0),
          onPicked: (_) {},
          locationService: locationService,
          placeService: _FakePlaceAutocompleteService(),
          mapBuilder: (center, onPinMoved) =>
              Text('map:${center.latitude},${center.longitude}'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('map:12.6392,-8.0029'), findsOneWidget);
  });

  testWidgets(
    'shows the location-unavailable message and a retry when resolving GPS fails',
    (tester) async {
      final locationService = _FakeLocationService()
        ..permission = LocationPermissionStatus.granted
        ..positionThrows = true;
      await tester.pumpWidget(
        _wrap(
          AddressMapPicker(
            initial: const LatLng(latitude: 12.6, longitude: -8.0),
            onPicked: (_) {},
            locationService: locationService,
            placeService: _FakePlaceAutocompleteService(),
            mapBuilder: (center, onPinMoved) => const SizedBox.shrink(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Location unavailable.'), findsOneWidget);

      locationService.positionThrows = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Location unavailable.'), findsNothing);
    },
  );

  testWidgets(
    'typing a search query shows predictions and selecting one calls onPicked',
    (tester) async {
      PickedLocation? picked;
      final locationService = _FakeLocationService()
        ..permission = LocationPermissionStatus.granted;
      final placeService = _FakePlaceAutocompleteService()
        ..predictions = const [
          PlacePrediction(placeId: 'p1', description: 'ACI 2000, Bamako'),
        ];
      await tester.pumpWidget(
        _wrap(
          AddressMapPicker(
            initial: const LatLng(latitude: 12.6, longitude: -8.0),
            onPicked: (value) => picked = value,
            locationService: locationService,
            placeService: placeService,
            mapBuilder: (center, onPinMoved) => const SizedBox.shrink(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'ACI');
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('ACI 2000, Bamako'), findsOneWidget);

      await tester.tap(find.text('ACI 2000, Bamako'));
      await tester.pumpAndSettle();

      expect(picked?.latitude, 12.7);
      expect(picked?.street, 'Rue 1');
    },
  );

  testWidgets(
    'calls onPicked with the resolved position when GPS auto-locates',
    (tester) async {
      PickedLocation? picked;
      final locationService = _FakeLocationService()
        ..permission = LocationPermissionStatus.granted
        ..position = const LatLng(latitude: 12.7, longitude: -8.2);
      await tester.pumpWidget(
        _wrap(
          AddressMapPicker(
            initial: const LatLng(latitude: 12.6, longitude: -8.0),
            onPicked: (value) => picked = value,
            locationService: locationService,
            placeService: _FakePlaceAutocompleteService(),
            mapBuilder: (center, onPinMoved) => const SizedBox.shrink(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(picked?.latitude, 12.7);
      expect(picked?.longitude, -8.2);
    },
  );

  testWidgets('does not auto-locate when autoLocate is false', (tester) async {
    final locationService = _FakeLocationService()
      ..permission = LocationPermissionStatus.granted;
    await tester.pumpWidget(
      _wrap(
        AddressMapPicker(
          initial: const LatLng(latitude: 12.6, longitude: -8.0),
          onPicked: (_) {},
          autoLocate: false,
          locationService: locationService,
          placeService: _FakePlaceAutocompleteService(),
          mapBuilder: (center, onPinMoved) =>
              Text('map:${center.latitude},${center.longitude}'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(locationService.currentPositionCallCount, 0);
    expect(find.textContaining('map:12.6,-8.0'), findsOneWidget);
  });

  testWidgets(
    'the map is still usable when permission has not been requested yet',
    (tester) async {
      final locationService = _FakeLocationService();
      await tester.pumpWidget(
        _wrap(
          AddressMapPicker(
            initial: const LatLng(latitude: 12.6, longitude: -8.0),
            onPicked: (_) {},
            locationService: locationService,
            placeService: _FakePlaceAutocompleteService(),
            mapBuilder: (center, onPinMoved) => const Text('map-underneath'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Amansi uses your location to find you faster.'),
        findsOneWidget,
      );
      expect(find.text('map-underneath'), findsOneWidget);
    },
  );

  testWidgets('a failing search shows an error message instead of crashing', (
    tester,
  ) async {
    final locationService = _FakeLocationService()
      ..permission = LocationPermissionStatus.granted;
    final placeService = _FakePlaceAutocompleteService()..suggestThrows = true;
    await tester.pumpWidget(
      _wrap(
        AddressMapPicker(
          initial: const LatLng(latitude: 12.6, longitude: -8.0),
          onPicked: (_) {},
          locationService: locationService,
          placeService: placeService,
          mapBuilder: (center, onPinMoved) => const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ACI');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Search is unavailable right now.'), findsOneWidget);
  });
}
