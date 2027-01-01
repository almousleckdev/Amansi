import 'package:amansi_network/amansi_network.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/table_visit.dart';
import '../../data/visit_outcome.dart';

class ClosedVisitsController extends PagedListController<TableVisit> {
  ClosedVisitsController(this._outcome);

  final VisitOutcome? _outcome;

  @override
  Future<ApiPage<TableVisit>> loadPage(int page) => ref
      .read(tableServiceRepositoryProvider)
      .closedVisits(outcome: _outcome, page: page, size: PagedListController.pageSize);

  @override
  Object idOf(TableVisit item) => item.id;
}
