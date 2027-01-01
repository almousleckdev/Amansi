import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final operatingTodayProvider = Provider.autoDispose<DateTime>((ref) => operatingDay(ref.watch(clockProvider)()));
