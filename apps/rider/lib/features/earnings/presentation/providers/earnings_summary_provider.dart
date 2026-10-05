import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/earnings_period.dart';
import '../../data/earnings_summary_dto.dart';

final earningsSummaryProvider = FutureProvider.autoDispose.family<EarningsSummaryDto, EarningsPeriod>(
  (ref, period) => ref.watch(earningsRepositoryProvider).summary(period),
);
