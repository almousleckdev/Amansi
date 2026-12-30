import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'average_rating_controller.dart';

final averageRatingProvider = AsyncNotifierProvider.autoDispose<AverageRatingController, double?>(
  AverageRatingController.new,
);
