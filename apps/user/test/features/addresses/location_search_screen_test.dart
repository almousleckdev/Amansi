import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/addresses/data/location_permission_status.dart';
import 'package:user_app/features/addresses/data/lat_lng.dart';
import 'package:user_app/features/addresses/data/location_service.dart';
import 'package:user_app/features/addresses/data/place_prediction.dart';
import 'package:user_app/features/addresses/data/resolved_place.dart';
import 'package:user_app/features/addresses/data/place_lookup_exception.dart';
import 'package:user_app/features/addresses/data/place_autocomplete_service.dart';
import 'package:user_app/features/addresses/presentation/screens/picked_location.dart';
import 'package:user_app/features/addresses/presentation/screens/location_search_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

class _FakeLocationService implements LocationService {
  LocationPermissionStatus permission = LocationPermissionStatus.notRequested;
  LocationPermissionStatus answerToRequest = LocationPermissionStatus.granted;
  int requestPermissionCallCount = 0;
  bool serviceEnabled = true;
  bool positionThrows = false;
  LatLng position = const LatLng(latitude: 12.6392, longitude: -8.0029);
  int currentPositionCallCount = 0;

  @override
  Future<LocationPermissionStatus> checkPermission() async => permission;

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    requestPermissionCallCount++;
    permission = answerToRequest;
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
  ResolvedPlace resolved = const ResolvedPlace(latitude: 12.7, longitude: -8.1, street: 'Rue 1');
  ResolvedPlace? reverseGeocoded;
  bool suggestThrows = false;
  bool reverseGeocodeThrows = false;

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

  @override
  Future<ResolvedPlace> reverseGeocode(double latitude, double longitude) async {
    if (reverseGeocodeThrows) {
      throw const PlaceLookupException('boom');
    }
    return reverseGeocoded ?? ResolvedPlace(latitude: latitude, longitude: longitude);
  }
}

PickedLocation? _lastResult;

Widget _harness({
  required LocationService locationService,
  required PlaceAutocompleteService placeService,
  bool autoLocate = true,
}) {
  _lastResult = null;
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () async {
              _lastResult = await Navigator.of(context).push<PickedLocation>(
                MaterialPageRoute<PickedLocation>(
                  builder: (_) => LocationSearchScreen(
                    title: 'New address',
                    initial: const LatLng(latitude: 12.6, longitude: -8.0),
                    autoLocate: autoLocate,
                    locationService: locationService,
                    placeService: placeService,
                    mapBuilder: (center, onPinMoved) => Text('map:${center.latitude},${center.longitude}'),
                  ),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('asks for location permission with the system dialog as soon as the screen opens', (tester) async {
    final locationService = _FakeLocationService();
    await tester.pumpWidget(_harness(locationService: locationService, placeService: _FakePlaceAutocompleteService()));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(locationService.requestPermissionCallCount, 1);
    expect(find.text('Naddina uses your location to find you faster.'), findsNothing);
    expect(locationService.currentPositionCallCount, 1);
  });

  testWidgets('shows the prompt with Try again only after the system dialog was refused', (tester) async {
    final locationService = _FakeLocationService()..answerToRequest = LocationPermissionStatus.denied;
    await tester.pumpWidget(_harness(locationService: locationService, placeService: _FakePlaceAutocompleteService()));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(locationService.requestPermissionCallCount, 1);
    expect(find.text('Naddina uses your location to find you faster.'), findsOneWidget);

    locationService.answerToRequest = LocationPermissionStatus.granted;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(locationService.requestPermissionCallCount, 2);
    expect(locationService.permission, LocationPermissionStatus.granted);
  });

  testWidgets('does not open the system dialog on its own when autoLocate is off', (tester) async {
    final locationService = _FakeLocationService();
    await tester.pumpWidget(
      _harness(locationService: locationService, placeService: _FakePlaceAutocompleteService(), autoLocate: false),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(locationService.requestPermissionCallCount, 0);
    expect(find.text('Naddina uses your location to find you faster.'), findsNothing);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('shows the GPS-disabled message when location services are off', (tester) async {
    final locationService = _FakeLocationService()
      ..permission = LocationPermissionStatus.granted
      ..serviceEnabled = false;
    await tester.pumpWidget(_harness(locationService: locationService, placeService: _FakePlaceAutocompleteService()));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('GPS is turned off.'), findsOneWidget);
  });

  testWidgets('shows the open-settings action when permission is denied forever', (tester) async {
    final locationService = _FakeLocationService()..permission = LocationPermissionStatus.deniedForever;
    await tester.pumpWidget(_harness(locationService: locationService, placeService: _FakePlaceAutocompleteService()));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Open settings'), findsOneWidget);
  });

  testWidgets('renders the map when permission is granted and GPS is on', (tester) async {
    final locationService = _FakeLocationService()..permission = LocationPermissionStatus.granted;
    await tester.pumpWidget(_harness(locationService: locationService, placeService: _FakePlaceAutocompleteService()));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.textContaining('map:12.6392,-8.0029'), findsOneWidget);
  });

  testWidgets('typing a search query shows predictions and selecting one pops with the resolved place', (tester) async {
    final locationService = _FakeLocationService()..permission = LocationPermissionStatus.granted;
    final placeService = _FakePlaceAutocompleteService()
      ..predictions = const [PlacePrediction(placeId: 'p1', description: 'ACI 2000, Bamako')];
    await tester.pumpWidget(_harness(locationService: locationService, placeService: placeService));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ACI');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('ACI 2000, Bamako'), findsOneWidget);

    await tester.tap(find.text('ACI 2000, Bamako'));
    await tester.pumpAndSettle();

    expect(_lastResult?.latitude, 12.7);
    expect(_lastResult?.street, 'Rue 1');
  });

  testWidgets('with no search, confirming the pinned location reverse-geocodes the address fields', (tester) async {
    final locationService = _FakeLocationService()
      ..permission = LocationPermissionStatus.granted
      ..position = const LatLng(latitude: 12.7, longitude: -8.2);
    final placeService = _FakePlaceAutocompleteService()
      ..reverseGeocoded = const ResolvedPlace(
        latitude: 12.7,
        longitude: -8.2,
        street: 'Rue 456',
        neighborhood: 'Hamdallaye',
        city: 'Bamako',
      );
    await tester.pumpWidget(_harness(locationService: locationService, placeService: placeService));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use this location'));
    await tester.pumpAndSettle();

    expect(_lastResult?.latitude, 12.7);
    expect(_lastResult?.longitude, -8.2);
    expect(_lastResult?.street, 'Rue 456');
    expect(_lastResult?.neighborhood, 'Hamdallaye');
    expect(_lastResult?.city, 'Bamako');
  });

  testWidgets('confirming the pinned location still pops with its coordinates if reverse geocoding fails', (
    tester,
  ) async {
    final locationService = _FakeLocationService()
      ..permission = LocationPermissionStatus.granted
      ..position = const LatLng(latitude: 12.7, longitude: -8.2);
    final placeService = _FakePlaceAutocompleteService()..reverseGeocodeThrows = true;
    await tester.pumpWidget(_harness(locationService: locationService, placeService: placeService));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use this location'));
    await tester.pumpAndSettle();

    expect(_lastResult?.latitude, 12.7);
    expect(_lastResult?.longitude, -8.2);
    expect(_lastResult?.street, isNull);
  });

  testWidgets('does not auto-locate when autoLocate is false', (tester) async {
    final locationService = _FakeLocationService()..permission = LocationPermissionStatus.granted;
    await tester.pumpWidget(
      _harness(locationService: locationService, placeService: _FakePlaceAutocompleteService(), autoLocate: false),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(locationService.currentPositionCallCount, 0);
    expect(find.textContaining('map:12.6,-8.0'), findsOneWidget);
  });

  testWidgets('a failing search shows an error message instead of crashing', (tester) async {
    final locationService = _FakeLocationService()..permission = LocationPermissionStatus.granted;
    final placeService = _FakePlaceAutocompleteService()..suggestThrows = true;
    await tester.pumpWidget(_harness(locationService: locationService, placeService: placeService));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ACI');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Search is unavailable right now.'), findsOneWidget);
  });
}
