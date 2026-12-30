import 'package:amansi_reviews/amansi_reviews.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/refreshable_controller.dart';

class RatingSummaryController extends RefreshableController<RatingSummaryDto> {
  @override
  Future<RatingSummaryDto> load() => ref.read(reviewRepositoryProvider).summary();
}
