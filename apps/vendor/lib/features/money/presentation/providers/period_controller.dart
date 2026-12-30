import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/refreshable_controller.dart';
import '../../data/money_repository.dart';
import '../../data/period_choice.dart';
import '../../data/report_period.dart';

class PeriodController<T> extends RefreshableController<T> {
  PeriodController(this._choice, this._read);

  final PeriodChoice _choice;
  final Future<T> Function(MoneyRepository money, ReportPeriod period) _read;

  @override
  Future<T> load() => _read(ref.read(moneyRepositoryProvider), _choice.endingAt(ref.read(clockProvider)()));
}
