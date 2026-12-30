import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/restaurant/data/location_repository.dart';
import 'package:vendor_app/features/restaurant/data/location_status.dart';
import 'package:vendor_app/features/restaurant/data/new_location.dart';
import 'package:vendor_app/features/restaurant/data/opening_day.dart';
import 'package:vendor_app/features/restaurant/data/restaurant_address.dart';
import 'package:vendor_app/features/restaurant/data/restaurant_location.dart';

import 'test_location.dart';

class FakeLocationRepository implements LocationRepository {
  List<RestaurantLocation> locations = [testLocation()];
  ApiException? failure;
  final List<String> changes = [];
  final List<NewLocation> added = [];

  void _change(String entry, String locationId, RestaurantLocation Function(RestaurantLocation known) apply) {
    if (failure case final failure?) throw failure;
    changes.add(entry);
    locations = [for (final location in locations) location.id == locationId ? apply(location) : location];
  }

  @override
  Future<List<RestaurantLocation>> list() async => locations;

  @override
  Future<void> create(NewLocation location) async {
    if (failure case final failure?) throw failure;
    added.add(location);
    locations = [
      ...locations,
      RestaurantLocation(
        id: 'added-${added.length}',
        address: location.address,
        status: LocationStatus.closed,
        openingDays: location.openingDays,
        bookingSeats: 0,
      ),
    ];
  }

  @override
  Future<void> changeAddress(String locationId, RestaurantAddress address) async =>
      _change('address $locationId', locationId, (known) => known.copyWith(address: address));

  @override
  Future<void> changeBookingSeats(String locationId, int seats) async =>
      _change('seats $seats $locationId', locationId, (known) => known.copyWith(bookingSeats: seats));

  @override
  Future<void> setStatus(String locationId, LocationStatus status) async =>
      _change('${status.name} $locationId', locationId, (known) => known.copyWith(status: status));

  @override
  Future<void> changeOpeningDays(String locationId, List<OpeningDay> days) async =>
      _change('hours $locationId', locationId, (known) => known.copyWith(openingDays: days));
}
