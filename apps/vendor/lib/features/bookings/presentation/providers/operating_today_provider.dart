import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final operatingTodayProvider = Provider.autoDispose<DateTime>((ref) {
  final now = operatingTime(ref.watch(clockProvider)());
  return DateTime.utc(now.year, now.month, now.day);
});
