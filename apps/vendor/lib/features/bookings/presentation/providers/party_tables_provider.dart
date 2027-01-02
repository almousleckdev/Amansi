import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/table_choice.dart';

final partyTablesProvider = FutureProvider.autoDispose.family<List<TableChoice>, ({String partyId, DateTime startsAt})>(
  (ref, wanted) => ref.watch(partyRepositoryProvider).tableChoices(wanted.partyId, wanted.startsAt),
);
