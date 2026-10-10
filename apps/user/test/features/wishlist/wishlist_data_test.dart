import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/wishlist/data/wishlist_page_dto.dart';
import 'package:user_app/features/wishlist/data/wishlist_repository.dart';

import '../../support/recording_http_adapter.dart';

Map<String, dynamic> _entryJson({bool available = true}) => {
  'businessId': 'b-1',
  'locationId': available ? 'loc-1' : null,
  'displayName': 'Chez Awa',
  'logoUrl': null,
  'coverImageUrl': null,
  'address': available ? 'ACI 2000' : null,
  'available': available,
  'availability': available ? 'OPEN' : null,
  'canOrder': available,
  'distanceMeters': available ? 850.5 : null,
  'ratingAverage': available ? 4.5 : null,
  'ratingCount': available ? 12 : 0,
  'addedAt': '2026-10-08T12:00:00Z',
};

void main() {
  group('WishlistPageDto', () {
    test('reads the entries and works out whether there is more', () {
      final page = WishlistPageDto.fromJson({
        'items': [_entryJson()],
        'page': 0,
        'size': 1,
        'total': 3,
      });

      expect(page.items.single.displayName, 'Chez Awa');
      expect(page.items.single.locationId, 'loc-1');
      expect(page.items.single.isOpen, isTrue);
      expect(page.items.single.distanceMeters, 850.5);
      expect(page.hasMore, isTrue);
    });

    test('the last page has no more', () {
      final page = WishlistPageDto.fromJson({
        'items': [_entryJson()],
        'page': 2,
        'size': 1,
        'total': 3,
      });

      expect(page.hasMore, isFalse);
    });

    test('an entry whose restaurant is no longer public carries no location', () {
      final page = WishlistPageDto.fromJson({
        'items': [_entryJson(available: false)],
        'page': 0,
        'size': 20,
        'total': 1,
      });

      expect(page.items.single.available, isFalse);
      expect(page.items.single.locationId, isNull);
      expect(page.items.single.isOpen, isFalse);
    });
  });

  group('WishlistRepository', () {
    late RecordingHttpAdapter http;
    late WishlistRepository repository;

    setUp(() {
      http = RecordingHttpAdapter();
      repository = WishlistRepository(http.client);
    });

    test('asks for a page with the position of the customer', () async {
      http.nextResponse = {'items': <Object>[], 'page': 1, 'size': 20, 'total': 0};

      await repository.page(page: 1, latitude: 12.6, longitude: -8.0);

      expect(http.method, 'GET');
      expect(http.path, '/api/v1/customer/wishlist');
      expect(http.queryParameters, {'page': 1, 'size': 20, 'lat': 12.6, 'lng': -8.0});
    });

    test('leaves the position out when it is unknown', () async {
      http.nextResponse = {'items': <Object>[], 'page': 0, 'size': 20, 'total': 0};

      await repository.page(page: 0);

      expect(http.queryParameters, {'page': 0, 'size': 20});
    });

    test('reads whether a restaurant is saved', () async {
      http.nextResponse = {'wishlisted': true};

      expect(await repository.isWishlisted('b-1'), isTrue);
      expect(http.path, '/api/v1/customer/wishlist/b-1');
    });

    test('saves and removes with PUT and DELETE', () async {
      http.statusCode = 204;
      http.nextResponse = null;

      await repository.add('b-1');
      expect((http.method, http.path), ('PUT', '/api/v1/customer/wishlist/b-1'));

      await repository.remove('b-1');
      expect((http.method, http.path), ('DELETE', '/api/v1/customer/wishlist/b-1'));
    });
  });
}
