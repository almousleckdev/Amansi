import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/table_choice.dart';

final tableChoicesProvider = FutureProvider.autoDispose.family<List<TableChoice>, String>(
  (ref, bookingId) => ref.watch(bookingRepositoryProvider).tableChoices(bookingId),
);
