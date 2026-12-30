import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/refreshable_controller.dart';
import '../../../../core/time/mali_time.dart';
import '../../data/day_figures.dart';

class DayFiguresController extends RefreshableController<DayFigures> {
  @override
  Future<DayFigures> load() => ref.read(dayFiguresRepositoryProvider).salesOf(maliTimeOf(ref.read(clockProvider)()));
}
