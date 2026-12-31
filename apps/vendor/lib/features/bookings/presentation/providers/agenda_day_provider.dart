import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'operating_today_provider.dart';

final agendaDayProvider = StateProvider.autoDispose<DateTime>((ref) => ref.watch(operatingTodayProvider));
