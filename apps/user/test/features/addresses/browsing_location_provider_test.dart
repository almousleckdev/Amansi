import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/data/browsing_source.dart';
import 'package:user_app/features/addresses/data/lat_lng.dart';
import 'package:user_app/features/addresses/data/location_permission_status.dart';
import 'package:user_app/features/addresses/presentation/providers/browsing_location_provider.dart';
import 'package:user_app/features/addresses/presentation/providers/current_device_location_provider.dart';
import 'package:user_app/features/addresses/presentation/providers/chosen_address_provider.dart';
import 'package:user_app/features/footprint/presentation/providers/footprint_list_controller.dart';
import 'package:user_app/features/home/presentation/providers/nearby_storefront_list_provider.dart';
import 'package:user_app/features/restaurant/presentation/providers/restaurant_menu_provider.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/features/wishlist/presentation/providers/wishlist_list_controller.dart';

import '../footprint/support/fake_footprint_repository.dart';
import '../home/support/fakes.dart';
import '../wishlist/support/fake_wishlist_repository.dart';
import 'support/fakes.dart';

const _home = LatLng(latitude: 12.6392, longitude: -8.0029);
const _nextDoor = LatLng(latitude: 12.6401, longitude: -8.0029);
const _acrossTown = LatLng(latitude: 12.5800, longitude: -7.9300);

void main() {
  late FakeAddressRepository addresses;
  late FakeStorefrontRepository storefront;
  late FakeWishlistRepository wishlist;
  late FakeFootprintRepository footprint;
  late FakeSelectedAddressStore store;

  setUp(() {
    addresses = FakeAddressRepository()
      ..addresses = [buildAddress(latitude: _home.latitude, longitude: _home.longitude, isDefault: true)];
    storefront = FakeStorefrontRepository();
    wishlist = FakeWishlistRepository();
    footprint = FakeFootprintRepository();
    store = FakeSelectedAddressStore();
  });

  ProviderContainer containerWith(FakeLocationService location) {
    final container = ProviderContainer(
      overrides: [
        isSignedInProvider.overrideWithValue(true),
        addressRepositoryProvider.overrideWithValue(addresses),
        selectedAddressStoreProvider.overrideWithValue(store),
        storefrontRepositoryProvider.overrideWithValue(storefront),
        wishlistRepositoryProvider.overrideWithValue(wishlist),
        footprintRepositoryProvider.overrideWithValue(footprint),
        locationServiceProvider.overrideWithValue(location),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  FakeLocationService phoneAt(LatLng position) =>
      FakeLocationService(permission: LocationPermissionStatus.granted, position: position);

  test('uses the saved address when the customer is at that address', () async {
    final location = await containerWith(phoneAt(_nextDoor)).read(browsingLocationProvider.future);

    expect(location.position?.latitude, _home.latitude);
    expect(location.source, BrowsingSource.savedAddress);
  });

  test('uses the real position when the customer is away from the saved address', () async {
    final location = await containerWith(phoneAt(_acrossTown)).read(browsingLocationProvider.future);

    expect(location.position?.latitude, _acrossTown.latitude);
    expect(location.position?.longitude, _acrossTown.longitude);
    expect(location.source, BrowsingSource.device);
  });

  test('uses the saved address when the customer does not share the phone position', () async {
    final location = await containerWith(FakeLocationService()).read(browsingLocationProvider.future);

    expect(location.position?.latitude, _home.latitude);
    expect(location.source, BrowsingSource.savedAddress);
  });

  test('uses the phone position when the saved addresses cannot be loaded', () async {
    addresses.listError = Exception('offline');

    final location = await containerWith(phoneAt(_acrossTown)).read(browsingLocationProvider.future);

    expect(location.position?.latitude, _acrossTown.latitude);
    expect(location.source, BrowsingSource.device);
  });

  test('never pretends the customer is at home when the phone cannot find its position', () async {
    final phone = phoneAt(_home)..positionError = Exception('no fix');

    final location = await containerWith(phone).read(browsingLocationProvider.future);

    expect(location.position, isNull);
    expect(location.source, BrowsingSource.searching);
  });

  test('shows the restaurants around an address the customer chose, wherever the phone is', () async {
    store.stored = addresses.addresses.single.id;
    final container = containerWith(phoneAt(_acrossTown));

    final location = await container.read(browsingLocationProvider.future);
    await container.read(nearbyStorefrontListProvider.future);

    expect(location.source, BrowsingSource.savedAddress);
    expect(storefront.lastLatitude, _home.latitude);
  });

  test('a chosen address does not wait for the phone to find its position', () async {
    store.stored = addresses.addresses.single.id;
    final phone = phoneAt(_acrossTown)..positionError = Exception('no fix');

    final location = await containerWith(phone).read(browsingLocationProvider.future);

    expect(location.position?.latitude, _home.latitude);
  });

  test('changing the address reloads the restaurants, and going back to the phone does too', () async {
    final container = containerWith(phoneAt(_acrossTown));
    container.listen(nearbyStorefrontListProvider, (_, _) {});
    await container.read(nearbyStorefrontListProvider.future);
    expect(storefront.lastLatitude, _acrossTown.latitude);

    await container.read(chosenAddressProvider.notifier).choose(addresses.addresses.single);
    await container.read(nearbyStorefrontListProvider.future);
    expect(storefront.lastLatitude, _home.latitude);

    await container.read(chosenAddressProvider.notifier).followPhone();
    await container.read(nearbyStorefrontListProvider.future);
    expect(storefront.lastLatitude, _acrossTown.latitude);
    expect(store.stored, isNull);
  });

  test('looks for the position again by itself until the phone finds it', () {
    fakeAsync((async) {
      final phone = phoneAt(_acrossTown)..positionError = Exception('no fix');
      final container = containerWith(phone);
      container.listen(browsingLocationProvider, (_, _) {});
      async.flushMicrotasks();
      expect(container.read(browsingLocationProvider).value?.source, BrowsingSource.searching);

      phone.positionError = null;
      async.elapse(const Duration(seconds: 15));

      expect(container.read(browsingLocationProvider).value?.source, BrowsingSource.device);
      expect(container.read(browsingLocationProvider).value?.position?.latitude, _acrossTown.latitude);
    });
  });

  test('the wishlist and the recently viewed list measure from the same place as the home list', () async {
    final container = containerWith(phoneAt(_acrossTown));

    await container.read(nearbyStorefrontListProvider.future);
    await container.read(wishlistListProvider.future);
    await container.read(footprintListProvider.future);

    expect(storefront.lastLatitude, _acrossTown.latitude);
    expect(wishlist.lastLatitude, _acrossTown.latitude);
    expect(footprint.lastLatitude, _acrossTown.latitude);
  });

  test('the restaurant page measures from the same place as the home list', () async {
    storefront.menuError = Exception('menu not needed');
    final container = containerWith(phoneAt(_acrossTown));

    await expectLater(container.read(restaurantMenuProvider('loc-1').future), throwsException);

    expect(storefront.menuCalls, greaterThan(0));
    expect(storefront.lastLatitude, _acrossTown.latitude);
  });

  group('refreshing the phone position', () {
    test('reloads the restaurants from the new place after the customer moved', () async {
      final phone = phoneAt(_home);
      final container = containerWith(phone);
      container.listen(nearbyStorefrontListProvider, (_, _) {});
      await container.read(nearbyStorefrontListProvider.future);

      phone.position = _acrossTown;
      await container.read(currentDeviceLocationProvider.notifier).refresh();
      await container.read(nearbyStorefrontListProvider.future);

      expect(storefront.lastLatitude, _acrossTown.latitude);
    });

    test('does not reload the restaurants when the customer has not really moved', () async {
      final phone = phoneAt(_acrossTown);
      final container = containerWith(phone);
      container.listen(nearbyStorefrontListProvider, (_, _) {});
      await container.read(nearbyStorefrontListProvider.future);
      final callsBefore = storefront.listCalls;

      phone.position = LatLng(latitude: _acrossTown.latitude + 0.0002, longitude: _acrossTown.longitude);
      await container.read(currentDeviceLocationProvider.notifier).refresh();
      await container.read(nearbyStorefrontListProvider.future);

      expect(storefront.listCalls, callsBefore);
    });

    test('goes back to the saved address when the permission is removed', () async {
      final phone = phoneAt(_acrossTown);
      final container = containerWith(phone);
      container.listen(browsingLocationProvider, (_, _) {});
      await container.read(browsingLocationProvider.future);

      phone.permission = LocationPermissionStatus.deniedForever;
      await container.read(currentDeviceLocationProvider.notifier).refresh();

      final location = await container.read(browsingLocationProvider.future);
      expect(location.position?.latitude, _home.latitude);
    });
  });
}
