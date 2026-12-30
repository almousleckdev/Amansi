import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/rating_summary_provider.dart';
import 'providers/review_list_providers.dart';

Future<void> refreshReviews(WidgetRef ref) => Future.wait([
  for (final list in reviewListProviders.values)
    if (ref.exists(list)) ref.read(list.notifier).refreshQuietly(),
  if (ref.exists(ratingSummaryProvider)) ref.read(ratingSummaryProvider.notifier).refreshQuietly(),
]);
