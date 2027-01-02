import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../data/period_choice.dart';
import '../../data/report_period.dart';

class PeriodController<T> extends RefreshableController<T> {
  PeriodController(this._choice, this._read);

  final PeriodChoice _choice;
  final Future<T> Function(Ref ref, ReportPeriod period) _read;

  @override
  Future<T> load() => _read(ref, _choice.endingAt(ref.read(clockProvider)()));
}
