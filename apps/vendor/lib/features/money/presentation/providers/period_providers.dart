import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/money_repository.dart';
import '../../data/period_choice.dart';
import '../../data/report_period.dart';
import 'period_controller.dart';

typedef PeriodProviders<T> = Map<PeriodChoice, AutoDisposeAsyncNotifierProvider<PeriodController<T>, T>>;

PeriodProviders<T> periodProviders<T>(Future<T> Function(MoneyRepository money, ReportPeriod period) read) => {
  for (final choice in PeriodChoice.values)
    choice: AsyncNotifierProvider.autoDispose<PeriodController<T>, T>(() => PeriodController(choice, read)),
};
