import 'package:amansi_network/amansi_network.dart';
import '../../../../core/providers/network_providers.dart';

class WaitingBookingsController extends RefreshableController<int> {
  @override
  Future<int> load() => ref.read(bookingRepositoryProvider).waitingCount();
}
