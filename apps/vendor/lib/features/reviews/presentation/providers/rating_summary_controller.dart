import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_reviews/amansi_reviews.dart';

import '../../../../core/providers/network_providers.dart';

class RatingSummaryController extends RefreshableController<RatingSummaryDto> {
  @override
  Future<RatingSummaryDto> load() => ref.read(reviewRepositoryProvider).summary();
}
