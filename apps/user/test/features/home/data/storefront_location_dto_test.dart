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

  test('parses a closed location with a cannotOrderReason and no logo', () {
    final dto = StorefrontLocationDto.fromJson({
      'id': 'loc-2',
      'name': 'Far Kitchen',
      'address': 'Somewhere',
      'city': 'Bamako',
      'province': 'District',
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
}
