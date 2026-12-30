import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/refreshable_controller.dart';

class AverageRatingController extends RefreshableController<double?> {
  @override
  Future<double?> load() => ref.read(dayFiguresRepositoryProvider).averageRating();
}
