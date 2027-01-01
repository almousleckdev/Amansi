import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/table_visit.dart';

final tableVisitProvider = FutureProvider.autoDispose.family<TableVisit, String>(
  (ref, visitId) => ref.watch(tableServiceRepositoryProvider).visit(visitId),
);
