import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/table_visit.dart';
import '../../data/visit_outcome.dart';
import 'closed_visits_controller.dart';

final closedVisitsProviders = {
  for (final outcome in [null, VisitOutcome.leftUnpaid])
    outcome: AsyncNotifierProvider.autoDispose<ClosedVisitsController, PagedList<TableVisit>>(
      () => ClosedVisitsController(outcome),
    ),
};
