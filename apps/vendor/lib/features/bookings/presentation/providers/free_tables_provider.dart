import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/table_choice.dart';

final freeTablesProvider = FutureProvider.autoDispose
    .family<List<TableChoice>, ({String locationId, DateTime startsAt, int guests})>(
      (ref, wanted) =>
          ref.watch(bookingRepositoryProvider).freeTables(wanted.locationId, wanted.startsAt, wanted.guests),
    );
