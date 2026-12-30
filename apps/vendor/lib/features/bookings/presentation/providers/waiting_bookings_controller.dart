import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/refreshable_controller.dart';

class WaitingBookingsController extends RefreshableController<int> {
  @override
  Future<int> load() => ref.read(bookingRepositoryProvider).waitingCount();
}
