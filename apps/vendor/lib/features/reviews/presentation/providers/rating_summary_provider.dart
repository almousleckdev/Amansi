import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'rating_summary_controller.dart';

final ratingSummaryProvider = AsyncNotifierProvider.autoDispose<RatingSummaryController, RatingSummaryDto>(
  RatingSummaryController.new,
);
