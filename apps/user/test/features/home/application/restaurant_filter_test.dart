import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/home/application/restaurant_filter.dart';
import 'package:user_app/features/home/data/storefront_location_dto.dart';
import 'package:user_app/features/reviews/data/rating_summary_dto.dart';

StorefrontLocationDto _location(
  String name, {
  String availability = 'OPEN',
  bool acceptsBookings = false,
  double? rating,
  String address = 'ACI 2000',
  String branch = 'Main',
}) =>
    StorefrontLocationDto(
      businessId: 'business-1',
      id: name,
      name: branch,
      address: address,
      latitude: 12.6,
      longitude: -8.0,
      phoneNumber: '+22370000000',
      businessDisplayName: name,
      availability: availability,
      acceptsBookings: acceptsBookings,
      rating: rating == null ? null : RatingSummaryDto(average: rating, count: 10),
      canOrder: true,
    );

List<String> _names(RestaurantFilter filter, List<StorefrontLocationDto> all) =>
    filter.apply(all).map((location) => location.businessDisplayName).toList();

void main() {
  final all = [
    _location('Chez Fatou', rating: 4.8, acceptsBookings: true),
    _location('Le Baobab', availability: 'CLOSED', rating: 3.2),
    _location('Café Bamako', rating: 4.2, address: 'Hamdallaye'),
    _location('Grill Express'),
  ];

  test('without any filter everything is kept in the same order', () {
    expect(_names(const RestaurantFilter(), all), ['Chez Fatou', 'Le Baobab', 'Café Bamako', 'Grill Express']);
    expect(const RestaurantFilter().isActive, isFalse);
  });

  test('open now keeps only the restaurants that are open', () {
    expect(_names(const RestaurantFilter(openNow: true), all), ['Chez Fatou', 'Café Bamako', 'Grill Express']);
  });

  test('table booking keeps only the restaurants that take bookings', () {
    expect(_names(const RestaurantFilter(tableBooking: true), all), ['Chez Fatou']);
  });

  test('top rated keeps 4 stars and above, best first, and leaves out unrated ones', () {
    expect(_names(const RestaurantFilter(topRated: true), all), ['Chez Fatou', 'Café Bamako']);
  });

  test('exactly 4 stars counts as top rated', () {
    final four = [_location('Four', rating: 4.0), _location('Under', rating: 3.9)];

    expect(_names(const RestaurantFilter(topRated: true), four), ['Four']);
  });

  test('the search looks at the restaurant name, the branch and the address, ignoring case', () {
    expect(_names(const RestaurantFilter(query: 'baobab'), all), ['Le Baobab']);
    expect(_names(const RestaurantFilter(query: 'HAMDALLAYE'), all), ['Café Bamako']);
    expect(_names(const RestaurantFilter(query: 'main'), all), ['Chez Fatou', 'Le Baobab', 'Café Bamako', 'Grill Express']);
  });

  test('a search of only spaces is no search', () {
    expect(const RestaurantFilter(query: '   ').isActive, isFalse);
    expect(_names(const RestaurantFilter(query: '   '), all), hasLength(4));
  });

  test('filters combine', () {
    expect(_names(const RestaurantFilter(openNow: true, topRated: true, query: 'caf'), all), ['Café Bamako']);
    expect(_names(const RestaurantFilter(tableBooking: true, query: 'baobab'), all), isEmpty);
  });

  test('copyWith changes one thing and keeps the others', () {
    const filter = RestaurantFilter(query: 'a', openNow: true);

    final changed = filter.copyWith(tableBooking: true);

    expect(changed.query, 'a');
    expect(changed.openNow, isTrue);
    expect(changed.tableBooking, isTrue);
    expect(changed.topRated, isFalse);
    expect(changed.isActive, isTrue);
  });

  test('does not change the list it is given', () {
    final copy = List<StorefrontLocationDto>.of(all);

    const RestaurantFilter(topRated: true).apply(all);

    expect(all.map((l) => l.id).toList(), copy.map((l) => l.id).toList());
  });
}
