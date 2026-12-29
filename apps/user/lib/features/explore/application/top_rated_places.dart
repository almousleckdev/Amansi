import '../../home/application/restaurant_filter.dart';
import '../../home/data/storefront_location_dto.dart';

const _fewestForARanking = 2;
const _longestRanking = 10;

List<StorefrontLocationDto> topRatedPlaces(List<StorefrontLocationDto> places) {
  final rated = places.where((place) => (place.rating?.average ?? 0) >= RestaurantFilter.topRatedThreshold).toList()
    ..sort((a, b) {
      final byAverage = b.rating!.average.compareTo(a.rating!.average);
      return byAverage != 0 ? byAverage : b.rating!.count.compareTo(a.rating!.count);
    });
  return rated.length < _fewestForARanking ? const [] : rated.take(_longestRanking).toList();
}
