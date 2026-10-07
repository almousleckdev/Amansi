import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/day_summary_dto.dart';
import 'dispatch_timing.dart';

final daySummaryProvider = FutureProvider.autoDispose<DaySummaryDto>((ref) {
  final timer = Timer(DispatchTiming.summaryRefresh, ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ref.watch(dispatchRepositoryProvider).daySummary();
});
