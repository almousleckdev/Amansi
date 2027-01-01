import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/review_filter.dart';
import '../../data/vendor_review.dart';
import 'review_list_controller.dart';

final reviewListProviders = {
  for (final filter in ReviewFilter.values)
    filter: AsyncNotifierProvider.autoDispose<ReviewListController, PagedList<VendorReview>>(
      () => ReviewListController(filter),
    ),
};
