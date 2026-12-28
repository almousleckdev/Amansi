import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/data/lat_lng.dart';
import 'package:user_app/features/addresses/data/location_permission_status.dart';
import 'package:user_app/features/addresses/presentation/providers/selected_address_provider.dart';
import 'package:user_app/features/home/presentation/providers/category_storefront_list_provider.dart';
import 'package:user_app/features/home/presentation/providers/nearby_storefront_list_provider.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';

import '../addresses/support/fakes.dart';
import 'support/fakes.dart';

void main() {
  group('nearbyStorefrontListProvider', () {
    test('uses the device GPS position when the customer has no saved address yet', () async {
      final storefront = FakeStorefrontRepository();
      final location = FakeLocationService(
        permission: LocationPermissionStatus.granted,
        position: const LatLng(latitude: 12.65, longitude: -7.99),
      );
      final container = ProviderContainer(
        overrides: [
          addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
          selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
          storefrontRepositoryProvider.overrideWithValue(storefront),
          locationServiceProvider.overrideWithValue(location),
        ],
      );
      addTearDown(container.dispose);

      await container.read(nearbyStorefrontListProvider.future);

      expect(storefront.lastLatitude, 12.65);
      expect(storefront.lastLongitude, -7.99);
    });

    test('prefers the device GPS position over a saved address when both exist', () async {
      final storefront = FakeStorefrontRepository();
      final location = FakeLocationService(
        permission: LocationPermissionStatus.granted,
        position: const LatLng(latitude: 12.65, longitude: -7.99),
      );
      final addressRepository = FakeAddressRepository()..addresses = [buildAddress(isDefault: true)];
      final container = ProviderContainer(
        overrides: [
          isSignedInProvider.overrideWithValue(true),
          addressRepositoryProvider.overrideWithValue(addressRepository),
          selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
          storefrontRepositoryProvider.overrideWithValue(storefront),
          locationServiceProvider.overrideWithValue(location),
        ],
      );
      addTearDown(container.dispose);

      await container.read(nearbyStorefrontListProvider.future);

      expect(storefront.lastLatitude, 12.65);
      expect(storefront.lastLongitude, -7.99);
    });

    test('falls back to the saved address when GPS permission is refused', () async {
      final storefront = FakeStorefrontRepository();
      final location = FakeLocationService(permission: LocationPermissionStatus.denied);
      final addressRepository = FakeAddressRepository()..addresses = [buildAddress(isDefault: true)];
      final container = ProviderContainer(
        overrides: [
          isSignedInProvider.overrideWithValue(true),
          addressRepositoryProvider.overrideWithValue(addressRepository),
          selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
          storefrontRepositoryProvider.overrideWithValue(storefront),
          locationServiceProvider.overrideWithValue(location),
        ],
      );
      addTearDown(container.dispose);

      await container.read(nearbyStorefrontListProvider.future);

      expect(storefront.lastLatitude, buildAddress().latitude);
      expect(storefront.lastLongitude, buildAddress().longitude);
    });

    test('falls back to no coordinates when GPS is refused and there is no saved address either', () async {
      final storefront = FakeStorefrontRepository();
      final location = FakeLocationService(permission: LocationPermissionStatus.denied);
      final container = ProviderContainer(
        overrides: [
          addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
          selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
          storefrontRepositoryProvider.overrideWithValue(storefront),
          locationServiceProvider.overrideWithValue(location),
        ],
      );
      addTearDown(container.dispose);

      await container.read(nearbyStorefrontListProvider.future);

      expect(storefront.lastLatitude, isNull);
      expect(storefront.lastLongitude, isNull);
    });
  });

  group('categoryStorefrontListProvider', () {
    test('prefers the device GPS position over a saved address when both exist', () async {
      final storefront = FakeStorefrontRepository();
      final location = FakeLocationService(
        permission: LocationPermissionStatus.granted,
        position: const LatLng(latitude: 12.65, longitude: -7.99),
      );
      final addressRepository = FakeAddressRepository()..addresses = [buildAddress(isDefault: true)];
      final container = ProviderContainer(
        overrides: [
          isSignedInProvider.overrideWithValue(true),
          addressRepositoryProvider.overrideWithValue(addressRepository),
          selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
          storefrontRepositoryProvider.overrideWithValue(storefront),
          locationServiceProvider.overrideWithValue(location),
        ],
      );
      addTearDown(container.dispose);

      await container.read(categoryStorefrontListProvider('food').future);

      expect(storefront.lastLatitude, 12.65);
      expect(storefront.lastLongitude, -7.99);
    });

    test('falls back to the saved address when GPS permission is refused', () async {
      final storefront = FakeStorefrontRepository();
      final location = FakeLocationService(permission: LocationPermissionStatus.denied);
      final addressRepository = FakeAddressRepository()..addresses = [buildAddress(isDefault: true)];
      final container = ProviderContainer(
        overrides: [
          isSignedInProvider.overrideWithValue(true),
          addressRepositoryProvider.overrideWithValue(addressRepository),
          selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
          storefrontRepositoryProvider.overrideWithValue(storefront),
          locationServiceProvider.overrideWithValue(location),
        ],
      );
      addTearDown(container.dispose);

      await container.read(categoryStorefrontListProvider('food').future);

      expect(storefront.lastLatitude, buildAddress().latitude);
      expect(storefront.lastLongitude, buildAddress().longitude);
    });
  });
}
