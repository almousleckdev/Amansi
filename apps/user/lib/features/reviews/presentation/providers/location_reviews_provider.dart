import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/review_filter.dart';
import '../../data/location_reviews_dto.dart';

typedef ReviewsQuery = ({String locationId, ReviewFilter filter});

final locationReviewsProvider =
    FutureProvider.autoDispose.family<LocationReviewsDto, ReviewsQuery>((ref, query) {
  return ref.read(reviewRepositoryProvider).fetch(query.locationId, query.filter);
});
