import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/home/data/storefront_location_dto.dart';

void main() {
  test('parses the fields the backend actually returns', () {
    final dto = StorefrontLocationDto.fromJson({
      'id': 'loc-1',
      'name': 'Chez Fatou - ACI 2000',
      'address': 'ACI 2000',
      'city': 'Bamako',
      'province': 'District',
      'latitude': 12.6392,
      'longitude': -8.0029,
      'phoneNumber': '+22370000000',
      'openingHours': [],
      'business': {'id': 'biz-1', 'displayName': 'Chez Fatou', 'logoUrl': 'https://x/logo.png', 'type': 'RESTAURANT'},
      'availability': 'OPEN',
      'nextOpensAt': null,
      'distanceMeters': 1200.0,
      'deliverable': true,
      'canOrder': true,
      'cannotOrderReason': null,
    });

    expect(dto.id, 'loc-1');
    expect(dto.name, 'Chez Fatou - ACI 2000');
    expect(dto.address, 'ACI 2000');
    expect(dto.businessDisplayName, 'Chez Fatou');
    expect(dto.businessLogoUrl, 'https://x/logo.png');
    expect(dto.availability, 'OPEN');
    expect(dto.distanceMeters, 1200.0);
    expect(dto.canOrder, isTrue);
  });

  test('reads the dish previews and accepts a server that does not send them', () {
    Map<String, dynamic> json(Map<String, dynamic> extra) => {
      'id': 'loc-1',
      'name': 'ACI',
      'address': 'ACI 2000',
      'latitude': 12.6,
      'longitude': -8.0,
      'phoneNumber': '+22370000000',
      'openingHours': <Object>[],
      'business': {'id': 'biz-1', 'displayName': 'Chez Fatou'},
      'availability': 'OPEN',
      'canOrder': true,
      ...extra,
    };

    final dto = StorefrontLocationDto.fromJson(
      json({
        'previewProducts': [
          {
            'id': 'p-1',
            'name': 'Yassa',
            'price': {'amountMinorUnits': 2500, 'currency': 'XOF'},
            'imageUrl': 'https://x/yassa.jpg',
          },
        ],
      }),
    );

    expect(dto.previewProducts.single.name, 'Yassa');
    expect(dto.previewProducts.single.price.amountMinorUnits, 2500);
    expect(StorefrontLocationDto.fromJson(json(const {})).previewProducts, isEmpty);
  });

  test('parses a closed location with a cannotOrderReason and no logo', () {
    final dto = StorefrontLocationDto.fromJson({
      'id': 'loc-2',
      'name': 'Far Kitchen',
      'address': 'Somewhere',
      'city': 'Bamako',
      'province': 'District',
      'latitude': 12.6392,
      'longitude': -8.0029,
      'phoneNumber': '+22370000000',
      'openingHours': [],
      'business': {'id': 'biz-2', 'displayName': 'Far Kitchen', 'logoUrl': null, 'type': 'RESTAURANT'},
      'availability': 'CLOSED',
      'nextOpensAt': '2026-09-28T08:00:00Z',
      'distanceMeters': null,
      'deliverable': false,
      'canOrder': false,
      'cannotOrderReason': 'Outside delivery radius',
    });

    expect(dto.businessLogoUrl, isNull);
    expect(dto.distanceMeters, isNull);
    expect(dto.nextOpensAt, DateTime.parse('2026-09-28T08:00:00Z'));
    expect(dto.canOrder, isFalse);
    expect(dto.cannotOrderReason, 'Outside delivery radius');
  });

  test('parses the cover image and the rating when present', () {
    final dto = StorefrontLocationDto.fromJson({
      'id': 'loc-3',
      'name': 'Sky Buffet',
      'address': 'ACI 2000',
      'city': 'Bamako',
      'province': 'District',
      'latitude': 12.6392,
      'longitude': -8.0029,
      'phoneNumber': '+22370000000',
      'openingHours': [],
      'business': {
        'id': 'biz-3',
        'displayName': 'Sky Buffet',
        'logoUrl': null,
        'coverImageUrl': 'https://x/cover.jpg',
        'type': 'RESTAURANT',
      },
      'availability': 'OPEN',
      'nextOpensAt': null,
      'distanceMeters': null,
      'deliverable': null,
      'canOrder': true,
      'cannotOrderReason': null,
      'rating': {'average': 4.5, 'count': 2},
    });

    expect(dto.businessCoverImageUrl, 'https://x/cover.jpg');
    expect(dto.rating?.average, 4.5);
    expect(dto.rating?.count, 2);
  });

  test('a location without a cover image or reviews has neither', () {
    final dto = StorefrontLocationDto.fromJson({
      'id': 'loc-4',
      'name': 'Plain',
      'address': 'Rue 1',
      'city': 'Bamako',
      'province': 'District',
      'latitude': 12.6392,
      'longitude': -8.0029,
      'phoneNumber': '+22370000000',
      'openingHours': [],
      'business': {'id': 'biz-4', 'displayName': 'Plain', 'logoUrl': null, 'coverImageUrl': null, 'type': 'RESTAURANT'},
      'availability': 'OPEN',
      'canOrder': true,
      'rating': null,
    });

    expect(dto.businessCoverImageUrl, isNull);
    expect(dto.rating, isNull);
  });

  test('knows whether the restaurant takes table bookings', () {
    Map<String, dynamic> json(Object? accepts) => {
      'id': 'loc-5',
      'name': 'Booking',
      'address': 'Rue 1',
      'city': 'Bamako',
      'province': 'District',
      'latitude': 12.6392,
      'longitude': -8.0029,
      'phoneNumber': '+22370000000',
      'openingHours': [],
      'business': {'id': 'biz-5', 'displayName': 'Booking', 'logoUrl': null, 'type': 'RESTAURANT'},
      'availability': 'OPEN',
      'canOrder': true,
      'acceptsBookings': accepts,
    };

    expect(StorefrontLocationDto.fromJson(json(true)).acceptsBookings, isTrue);
    expect(StorefrontLocationDto.fromJson(json(false)).acceptsBookings, isFalse);
    expect(StorefrontLocationDto.fromJson(json(null)).acceptsBookings, isFalse);
  });

  test('parses the coordinates, the phone number and the weekly opening hours', () {
    final dto = StorefrontLocationDto.fromJson({
      'id': 'loc-7',
      'name': 'Chez Fatou',
      'address': 'ACI 2000',
      'city': 'Bamako',
      'province': 'District',
      'latitude': 12.6392,
      'longitude': -8.0029,
      'phoneNumber': '+22370000000',
      'openingHours': [
        {'day': 'MONDAY', 'opensAt': '08:00:00', 'closesAt': '22:00:00'},
        {'day': 'SUNDAY', 'opensAt': '10:30:00', 'closesAt': '02:00:00'},
      ],
      'business': {'id': 'biz-7', 'displayName': 'Chez Fatou', 'logoUrl': null, 'type': 'RESTAURANT'},
      'availability': 'OPEN',
      'canOrder': true,
    });

    expect(dto.latitude, 12.6392);
    expect(dto.longitude, -8.0029);
    expect(dto.phoneNumber, '+22370000000');
    expect(dto.openingHours, hasLength(2));
    expect(dto.openingHours.first.weekday, DateTime.monday);
    expect(dto.openingHours.first.opensAt, '08:00');
    expect(dto.openingHours.first.closesAt, '22:00');
    expect(dto.openingHours.last.weekday, DateTime.sunday);
    expect(dto.openingHours.last.opensAt, '10:30');
    expect(dto.openingHours.last.closesAt, '02:00');
  });
}
