import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/day_figures.dart';
import 'day_figures_controller.dart';

final dayFiguresProvider = AsyncNotifierProvider.autoDispose<DayFiguresController, DayFigures>(
  DayFiguresController.new,
);
