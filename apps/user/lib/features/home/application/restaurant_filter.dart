import '../data/storefront_location_dto.dart';

class RestaurantFilter {
  const RestaurantFilter({this.query = '', this.openNow = false, this.topRated = false, this.tableBooking = false});

  static const topRatedThreshold = 4.0;

  final String query;
  final bool openNow;
  final bool topRated;
  final bool tableBooking;

  bool get isActive => query.trim().isNotEmpty || openNow || topRated || tableBooking;

  RestaurantFilter copyWith({String? query, bool? openNow, bool? topRated, bool? tableBooking}) => RestaurantFilter(
        query: query ?? this.query,
        openNow: openNow ?? this.openNow,
        topRated: topRated ?? this.topRated,
        tableBooking: tableBooking ?? this.tableBooking,
      );

  List<StorefrontLocationDto> apply(List<StorefrontLocationDto> locations) {
    final term = query.trim().toLowerCase();
    final matching = locations.where((location) {
      if (term.isNotEmpty && !_matches(location, term)) return false;
      if (openNow && location.availability != 'OPEN') return false;
      if (tableBooking && !location.acceptsBookings) return false;
      if (topRated && (location.rating?.average ?? 0) < topRatedThreshold) return false;
      return true;
    }).toList();
    if (topRated) {
      matching.sort((a, b) => b.rating!.average.compareTo(a.rating!.average));
    }
    return matching;
  }

  static bool _matches(StorefrontLocationDto location, String term) =>
      location.businessDisplayName.toLowerCase().contains(term) ||
      location.name.toLowerCase().contains(term) ||
      location.address.toLowerCase().contains(term);
}
