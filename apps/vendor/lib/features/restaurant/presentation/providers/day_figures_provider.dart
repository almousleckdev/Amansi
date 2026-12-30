import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../money/data/sales_figures.dart';
import 'day_figures_controller.dart';

final dayFiguresProvider = AsyncNotifierProvider.autoDispose<DayFiguresController, SalesFigures>(
  DayFiguresController.new,
);
