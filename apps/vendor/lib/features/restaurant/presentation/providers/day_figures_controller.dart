import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/refreshable_controller.dart';
import '../../../money/data/report_period.dart';
import '../../../money/data/sales_figures.dart';

class DayFiguresController extends RefreshableController<SalesFigures> {
  @override
  Future<SalesFigures> load() async {
    final today = ReportPeriod.dayOf(ref.read(clockProvider)());
    return (await ref.read(moneyRepositoryProvider).sales(today)).current;
  }
}
